use strict;
use warnings;

use Test::More;
use File::Temp qw/tempdir/;

# BSRedisnotify caches $BSConfig::bsdir at load time, so set it up first
BEGIN {
  require BSConfiguration;
  $BSConfig::bsdir = tempdir("obs-repostate-XXXXXX", TMPDIR => 1, CLEANUP => 1);
  $BSConfig::redisserver = 'redis://127.0.0.1';
}

use BSSched::Checker;
use BSFileQueue;

my $bsdir = $BSConfig::bsdir;
my $queuedir = "$bsdir/events/notifyforward";

# read the queued notifications, return the "redis" jobs as array refs
sub redisjobs {
  my $fn = "$queuedir/queue";
  return () unless -e $fn;
  my $fd = BSFileQueue::openqueue($fn);
  my @jobs;
  while (1) {
    my ($l, @r) = BSFileQueue::getnext($fd);
    last unless defined $l;
    next unless @r;
    push @jobs, \@r if $r[0] eq 'redis';
  }
  close($fd);
  return @jobs;
}

##############################################################################
# BSRedisnotify queue format

my @jobs = redisjobs();
is(scalar(@jobs), 0, 'queue starts out empty');

BSRedisnotify::updaterepostate('testproj/testrepo/x86_64', 'finished');
BSRedisnotify::updaterepostate('testproj/testrepo/x86_64', 'broken', 'no config (base)');
BSRedisnotify::updaterepostate('testproj/testrepo/x86_64', 'blocked', 'suspended: foo|bar');

@jobs = redisjobs();
is(scalar(@jobs), 3, 'three updaterepostate jobs queued');
is_deeply($jobs[0], ['redis', 'updaterepostate', 'testproj/testrepo/x86_64', 'excluded:finished'],
  'job without details');
is_deeply($jobs[1], ['redis', 'updaterepostate', 'testproj/testrepo/x86_64', 'excluded:broken:no config (base)'],
  'job with details');
is_deeply($jobs[2], ['redis', 'updaterepostate', 'testproj/testrepo/x86_64', 'excluded:blocked:suspended: foo|bar'],
  'details survive the queue encoding');

# updateresult must carry the repo state as _schedulerstate pseudo field,
# so that it survives the pruning in bs_redis
unlink("$queuedir/queue");
BSRedisnotify::updateresult('testproj/testrepo/x86_64', { 'a' => 'succeeded', 'b' => 'blocked' },
  { 'b' => 'waiting for foo' }, {}, 'https://example.com/repo', 'abc123', 'scheduling');
@jobs = redisjobs();
is(scalar(@jobs), 1, 'one updateresult job queued');
is_deeply($jobs[0], ['redis', 'updateresult', 'testproj/testrepo/x86_64',
  'a', 'succeeded', 'b', 'blocked:waiting for foo',
  '_scmsync', 'excluded:https://example.com/repo', '_scminfo', 'excluded:abc123',
  '_schedulerstate', 'excluded:scheduling'],
  'schedulerstate rides along like the scmsync pseudo packages');

# an empty repo still exports its state, so that consumers can tell
# "empty but healthy" from "repo is gone"
unlink("$queuedir/queue");
BSRedisnotify::updateresult('testproj/testrepo/x86_64', {}, {}, {}, undef, undef, 'finished');
@jobs = redisjobs();
is_deeply($jobs[0], ['redis', 'updateresult', 'testproj/testrepo/x86_64',
  '_schedulerstate', 'excluded:finished'],
  'empty repo keeps a state-only payload');

##############################################################################
# BSSched::Checker::set_repo_state only exports state changes

my $gdst = "$bsdir/build/testproj/testrepo/x86_64";
my $ctx = bless {
  'gctx' => {
    'arch' => 'x86_64',
    'reporoot' => "$bsdir/build",
    'projpacks' => {},
  },
  'prp' => 'testproj/testrepo',
  'project' => 'testproj',
  'repository' => 'testrepo',
  'gdst' => $gdst,
}, 'BSSched::Checker';

# delete old jobs, we only look at the set_repo_state ones now
unlink("$queuedir/queue");

$ctx->set_repo_state('scheduling');
@jobs = redisjobs();
is(scalar(@jobs), 1, 'first state is exported');
is_deeply($jobs[0], ['redis', 'updaterepostate', 'testproj/testrepo/x86_64', 'excluded:scheduling'],
  'exported state matches');
is_deeply($ctx->{'schedulerstate'}, { 'code' => 'scheduling' }, 'state is cached for the result payload');

$ctx->set_repo_state('scheduling');
is(scalar(redisjobs()), 1, 'unchanged state is not exported again');

$ctx->set_repo_state('broken', "repository 'foo/bar' is unavailable");
@jobs = redisjobs();
is(scalar(@jobs), 2, 'state change is exported');
is_deeply($jobs[1], ['redis', 'updaterepostate', 'testproj/testrepo/x86_64',
  "excluded:broken:repository 'foo/bar' is unavailable"],
  'broken state and details are exported');

$ctx->set_repo_state('broken', "repository 'foo/bar' is unavailable");
is(scalar(redisjobs()), 2, 'identical broken state is not exported again');

$ctx->set_repo_state('blocked', 'suspended: job1');
@jobs = redisjobs();
is(scalar(@jobs), 3, 'details-only change is exported');
is($jobs[2]->[3], 'excluded:blocked:suspended: job1', 'new details exported');

# this also triggers synthetic REPO_BUILD_* events, but those are not "redis" jobs
$ctx->set_repo_state('finished');
@jobs = redisjobs();
is(scalar(@jobs), 4, 'finished state is exported');
is_deeply($jobs[3], ['redis', 'updaterepostate', 'testproj/testrepo/x86_64', 'excluded:finished'],
  'finished state has no details');

# the state file itself must still be written as before
ok(-e "$gdst/:schedulerstate", ':schedulerstate written');

done_testing();
