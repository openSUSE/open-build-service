#
# Copyright (c) 2019 SUSE LLC
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License version 2 as
# published by the Free Software Foundation.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program (see the file COPYING); if not, write to the
# Free Software Foundation, Inc.,
# 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301, USA
#
package BSRedisnotify;

use BSConfiguration;
use BSUtil;
use BSFileQueue;

my $eventdir = "$BSConfig::bsdir/events";

my $notifyforwarddir = "$eventdir/notifyforward";

sub addforwardjob {
  mkdir_p($notifyforwarddir) unless -d $notifyforwarddir;
  my $needping = BSFileQueue::add("$notifyforwarddir/queue", @_);
  BSUtil::ping("$notifyforwarddir/.ping") if $needping;
}

# the repository scheduler state is exported to the result hash as a
# pseudo package field, similar to the _scmsync information
sub repostatevalue {
  my ($code, $details) = @_;
  return "excluded:$code" . ($details ? ":$details" : '');
}

sub updateresult {
  my ($prpa, $packstatus, $packerror, $jobs, $scmsync, $scminfo, $repocode, $repodetails) = @_;
  my @job = ('redis', 'updateresult', $prpa);
  for my $packid (sort keys %$packstatus) {
    my $code = $packstatus->{$packid};
    my $details = $code eq 'scheduled' ? $jobs->{$packid} : $packerror->{$packid};
    push @job, $packid, ($details ? "$code:$details" : $code);
  }
  push @job, '_scmsync', "excluded:$scmsync" if $scmsync;
  push @job, '_scminfo', "excluded:$scminfo" if $scmsync && $scminfo;
  push @job, '_schedulerstate', repostatevalue($repocode, $repodetails) if $repocode;
  addforwardjob(@job);
}

sub deleteresult {
  my ($prpa) = @_;
  my @job = ('redis', 'deleteresult', $prpa);
  addforwardjob(@job);
}

sub updateoneresult {
  my ($prpa, $packid, $codedetails, $job) = @_;
  my @job = ('redis', 'updateoneresult', $prpa, $packid, $codedetails);
  push @job, "scheduled:$job" if $job;
  addforwardjob(@job);
}

sub updaterepostate {
  my ($prpa, $code, $details) = @_;
  return unless $code;
  my @job = ('redis', 'updaterepostate', $prpa, repostatevalue($code, $details));
  addforwardjob(@job);
}

sub updatejobstatus {
  my ($prpa, $job, $codedetails) = @_;
  my @job = ('redis', 'updatejobstatus', $prpa, "scheduled:$job");
  push @job, $codedetails if $codedetails;
  addforwardjob(@job);
}

1;
