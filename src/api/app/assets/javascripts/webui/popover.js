$(function () {
  initializePopovers('[data-bs-toggle="popover"]');
});

function initializePopovers(cssSelector, params) {
  var defaultParams = { trigger: 'hover click' };
  var newParams = $.extend({}, defaultParams, params);

  // Dispose existing instances before reinitializing popovers after a partial page reload.
  var popoverTriggerList = [].slice.call(document.querySelectorAll(cssSelector));
  popoverTriggerList.forEach(function (trigger) {
    var existingPopover = bootstrap.Popover.getInstance(trigger);
    if (existingPopover) {
      existingPopover.dispose();
    }
  });

  // Remove any remaining popover elements from the previous page state.
  $('div.popover').remove();
  popoverTriggerList.map(function (popoverTriggerEl) {
    var popover = new bootstrap.Popover(popoverTriggerEl, newParams);

    // Apply click-to-pin behaviour only once to Project Monitor popovers.
    if (
      popoverTriggerEl.closest('#project-monitor-table') &&
      !popoverTriggerEl.dataset.projectMonitorPopoverHandlers
    ) {
      popoverTriggerEl.addEventListener('click', function (e) {
        e.preventDefault();
        e.stopPropagation();

        // Close other pinned popovers before pinning this one.
        document.querySelectorAll(
          '#project-monitor-table [data-popover-pinned="true"]'
        ).forEach(function (el) {
          if (el !== popoverTriggerEl) {
            var otherPopover = bootstrap.Popover.getInstance(el);
            el.dataset.popoverPinned = 'false';
            if (otherPopover) otherPopover.hide();
          }
        });

        var currentPopover = bootstrap.Popover.getInstance(popoverTriggerEl);
        var isPinned = popoverTriggerEl.dataset.popoverPinned === 'true';

        if (isPinned) {
          popoverTriggerEl.dataset.popoverPinned = 'false';
          if (currentPopover) currentPopover.hide();
        } else {
          popoverTriggerEl.dataset.popoverPinned = 'true';
          if (currentPopover) currentPopover.show();
        }
      });

      // Prevent Bootstrap from hiding a pinned popover.
      popoverTriggerEl.addEventListener('hide.bs.popover', function (e) {
        if (popoverTriggerEl.dataset.popoverPinned === 'true') {
          e.preventDefault();
        }
      });

      popoverTriggerEl.dataset.projectMonitorPopoverHandlers = 'true';
    }

    return popover;
  });
}

// Close pinned Project Monitor popovers when clicking outside
document.addEventListener('click', function (e) {
  var pinnedPopovers = document.querySelectorAll(
    '#project-monitor-table [data-popover-pinned="true"]'
  );

  pinnedPopovers.forEach(function (el) {
    var popover = bootstrap.Popover.getInstance(el);
    var popoverElement = document.getElementById(el.getAttribute('aria-describedby'));

    if (
      popover &&
      !el.contains(e.target) &&
      (!popoverElement || !popoverElement.contains(e.target))
    ) {
      el.dataset.popoverPinned = 'false';
      popover.hide();
    }
  });
});

// Popovers listing request actions stay open while hovered, so long lists can be scrolled.
// Delegated events, so they also work after partial reloads of the requests list.
$(document).on('mouseenter click', '[data-request-actions-popover]', function () {
  window.clearTimeout(this.hidePopoverTimeout);
  var tip = document.getElementById(this.getAttribute('aria-describedby'));
  if (!tip || !tip.classList.contains('show')) {
    bootstrap.Popover.getOrCreateInstance(this, { trigger: 'manual' }).show();
  }
});

$(document).on('mouseleave', '[data-request-actions-popover]', function () {
  hideRequestActionsPopoverSoon(this);
});

$(document).on('mouseenter', '.request-actions-popover', function () {
  var trigger = document.querySelector('[aria-describedby="' + this.id + '"]');
  if (trigger) window.clearTimeout(trigger.hidePopoverTimeout);
});

$(document).on('mouseleave', '.request-actions-popover', function () {
  var trigger = document.querySelector('[aria-describedby="' + this.id + '"]');
  if (trigger) hideRequestActionsPopoverSoon(trigger);
});

// Leaves time to move the pointer from the trigger to the popover
function hideRequestActionsPopoverSoon(trigger) {
  window.clearTimeout(trigger.hidePopoverTimeout);
  trigger.hidePopoverTimeout = window.setTimeout(function () {
    bootstrap.Popover.getOrCreateInstance(trigger).hide();
  }, 300);
}
