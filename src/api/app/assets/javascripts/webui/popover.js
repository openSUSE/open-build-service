
$(function () {
  initializePopovers('[data-bs-toggle="popover"]');
});

function initializePopovers(cssSelector, params) {
  var defaultParams = { trigger: 'hover click' };
  var newParams = $.extend({}, defaultParams, params);

  // Remove all popovers as they might be stagnant due to a partial page reload
  // Dispose existing popover instances before reinitializing
// Dispose existing popover instances before reinitializing
var popoverTriggerList = [].slice.call(document.querySelectorAll(cssSelector));

popoverTriggerList.forEach(function (trigger) {
  var existingPopover = bootstrap.Popover.getInstance(trigger);
  if (existingPopover) {
    existingPopover.dispose();
  }
});

// Remove all popovers as they might be stagnant due to a partial page reload
$('div.popover').remove();
  var popoverTriggerList = [].slice.call(document.querySelectorAll(cssSelector));
  popoverTriggerList.map(function (popoverTriggerEl) {
    var popover = new bootstrap.Popover(popoverTriggerEl, newParams);

    // Apply click-to-pin behaviour only to Project Monitor popovers
    if (popoverTriggerEl.closest('#project-monitor-table')) {
      popoverTriggerEl.addEventListener('click', function (e) {
        e.preventDefault();
        e.stopPropagation();

        var isPinned = popoverTriggerEl.dataset.popoverPinned === 'true';

        if (isPinned) {
          popoverTriggerEl.dataset.popoverPinned = 'false';
          popover.hide();
        } else {
          popoverTriggerEl.dataset.popoverPinned = 'true';
          popover.show();
        }
      });

      // Prevent Bootstrap from hiding a pinned popover
      popoverTriggerEl.addEventListener('hide.bs.popover', function (e) {
        if (popoverTriggerEl.dataset.popoverPinned === 'true') {
          e.preventDefault();
        }
      });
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
