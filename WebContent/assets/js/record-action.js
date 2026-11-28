(function () {
    'use strict';

    function closeOnBackdrop(dialog) {
        dialog.addEventListener('click', function (event) {
            if (event.target === dialog) {
                dialog.close();
            }
        });
    }

    document.querySelectorAll('dialog.record-dialog').forEach(closeOnBackdrop);

    document.querySelectorAll('[data-close-dialog]').forEach(function (btn) {
        btn.addEventListener('click', function () {
            var dlg = btn.closest('dialog');
            if (dlg && dlg.open) {
                dlg.close();
            }
        });
    });

    document.querySelectorAll('[data-print-trigger]').forEach(function (btn) {
        btn.addEventListener('click', function () {
            window.print();
        });
    });

    // 1. Auth Modal (index.jsp)
    var authDialog = document.getElementById('auth-dialog');
    if (authDialog) {
        var authTabs = authDialog.querySelectorAll('[data-auth-tab]');
        var authPanels = authDialog.querySelectorAll('[data-auth-panel]');

        function setAuthMode(mode) {
            authTabs.forEach(function (tab) {
                var active = tab.dataset.authTab === mode;
                tab.classList.toggle('is-active', active);
                tab.setAttribute('aria-selected', active ? 'true' : 'false');
            });
            authPanels.forEach(function (panel) {
                panel.hidden = panel.dataset.authPanel !== mode;
            });
        }

        authTabs.forEach(function (tab) {
            tab.addEventListener('click', function () {
                setAuthMode(tab.dataset.authTab);
            });
        });

        document.querySelectorAll('[data-open-auth]').forEach(function (trigger) {
            trigger.addEventListener('click', function (e) {
                e.preventDefault();
                setAuthMode(trigger.dataset.openAuth || 'login');
                authDialog.showModal();
            });
        });

        var autoMode = authDialog.dataset.autoOpen;
        if (autoMode === 'login' || autoMode === 'register') {
            setAuthMode(autoMode);
            authDialog.showModal();
        }
    }

    // 2. Generic Confirmation Modal (#confirm-action-dialog)
    var confirmDialog = document.getElementById('confirm-action-dialog');
    if (confirmDialog) {
        var confirmForm = document.getElementById('confirm-action-form');
        var kickerEl = document.getElementById('confirm-dialog-kicker');
        var titleEl = document.getElementById('confirm-dialog-title');
        var summaryEl = document.getElementById('confirm-dialog-summary');
        var subtitleEl = document.getElementById('confirm-dialog-subtitle');
        var descEl = document.getElementById('confirm-dialog-description');
        var warningEl = document.getElementById('confirm-dialog-warning');
        var submitBtn = document.getElementById('confirm-dialog-submit');
        var actionInput = document.getElementById('confirm-action-input');
        var idInput = document.getElementById('confirm-id-input');
        var extraInput = document.getElementById('confirm-extra-input');

        function openConfirmModal(cfg) {
            if (kickerEl) kickerEl.textContent = cfg.kicker || 'Confirm Action';
            if (titleEl) titleEl.textContent = cfg.title || 'Are you sure?';
            if (summaryEl) summaryEl.textContent = cfg.summary || '';
            if (subtitleEl) subtitleEl.textContent = cfg.subtitle || '';
            if (descEl) descEl.textContent = cfg.description || '';
            if (warningEl) {
                if (cfg.warning) {
                    warningEl.textContent = cfg.warning;
                    warningEl.hidden = false;
                } else {
                    warningEl.textContent = '';
                    warningEl.hidden = true;
                }
            }
            if (submitBtn) submitBtn.textContent = cfg.confirmLabel || 'Confirm';
            if (confirmForm) confirmForm.action = cfg.formAction || '';
            if (actionInput) actionInput.value = cfg.action || '';
            if (idInput) {
                idInput.name = cfg.idName || 'id';
                idInput.value = cfg.idValue || '';
            }
            if (extraInput) {
                if (cfg.extraName) {
                    extraInput.name = cfg.extraName;
                    extraInput.value = cfg.extraValue || '';
                    extraInput.disabled = false;
                } else {
                    extraInput.disabled = true;
                }
            }
            confirmDialog.showModal();
        }

        document.querySelectorAll('[data-confirm-trigger]').forEach(function (btn) {
            btn.addEventListener('click', function () {
                openConfirmModal({
                    kicker: btn.dataset.kicker,
                    title: btn.dataset.title,
                    summary: btn.dataset.summary,
                    subtitle: btn.dataset.subtitle,
                    description: btn.dataset.description,
                    warning: btn.dataset.warning,
                    confirmLabel: btn.dataset.confirmLabel,
                    formAction: btn.dataset.formAction,
                    action: btn.dataset.action,
                    idName: btn.dataset.idName,
                    idValue: btn.dataset.idValue,
                    extraName: btn.dataset.extraName,
                    extraValue: btn.dataset.extraValue
                });
            });
        });

        // Booking Management Status Update: skip no-ops and confirm before cancelling
        document.querySelectorAll('[data-status-submit]').forEach(function (btn) {
            btn.addEventListener('click', function (e) {
                var selectEl = document.getElementById(btn.dataset.selectId);
                var rowForm = document.getElementById(btn.dataset.formId);
                if (!selectEl || !rowForm) return;
                var currentStatus = btn.dataset.currentStatus || '';
                if (selectEl.value === currentStatus) {
                    e.preventDefault();
                    return;
                }
                if (selectEl.value === 'Cancelled' && currentStatus !== 'Cancelled') {
                    e.preventDefault();
                    var confirmQ = document.getElementById('confirm-q-input');
                    var confirmStatusFilter = document.getElementById('confirm-status-filter-input');
                    var confirmTripFilter = document.getElementById('confirm-trip-filter-input');
                    if (confirmQ) confirmQ.value = btn.dataset.filterQ || '';
                    if (confirmStatusFilter) confirmStatusFilter.value = btn.dataset.filterStatus || '';
                    if (confirmTripFilter) confirmTripFilter.value = btn.dataset.filterTripId || '0';
                    openConfirmModal({
                        kicker: 'Booking Management',
                        title: 'Cancel this passenger booking?',
                        summary: btn.dataset.summary || '',
                        subtitle: btn.dataset.subtitle || '',
                        description: 'Setting status to Cancelled releases this seat back to Available for other passengers.',
                        warning: 'If the passenger already paid online, verify refund handling before confirming.',
                        confirmLabel: 'Confirm Cancellation',
                        formAction: 'BookingServlet',
                        action: 'updateStatus',
                        idName: 'bookingId',
                        idValue: btn.dataset.bookingId,
                        extraName: 'status',
                        extraValue: 'Cancelled'
                    });
                }
            });
        });
    }

    // 3. Generic Detail / E-Ticket Modal (#detail-dialog)
    var detailDialog = document.getElementById('detail-dialog');
    if (detailDialog) {
        var detailEditTripLink = document.getElementById('detailEditTripLink');
        var detailTrackTripLink = document.getElementById('detailTrackTripLink');
        document.querySelectorAll('[data-detail-trigger]').forEach(function (btn) {
            btn.addEventListener('click', function () {
                detailDialog.querySelectorAll('[data-detail-field]').forEach(function (el) {
                    var key = el.dataset.detailField;
                    el.textContent = btn.dataset[key] || '-';
                });
                var statusBadge = detailDialog.querySelector('[data-detail-status-badge]');
                if (statusBadge) {
                    statusBadge.className = 'booking-status ' + (btn.dataset.statusClass || '');
                }
                if (btn.dataset.tripId) {
                    if (detailEditTripLink) detailEditTripLink.href = 'ScheduleServlet?view=edit&tripId=' + encodeURIComponent(btn.dataset.tripId);
                    if (detailTrackTripLink) detailTrackTripLink.href = 'ScheduleServlet?view=tracking&tripId=' + encodeURIComponent(btn.dataset.tripId);
                }
                detailDialog.showModal();
            });
        });
    }

    // 4. Generic Edit Modals (Fleet Bus & Driver Edit)
    document.querySelectorAll('[data-edit-trigger]').forEach(function (btn) {
        btn.addEventListener('click', function () {
            var targetId = btn.dataset.editTarget;
            var editDialog = targetId ? document.getElementById(targetId) : null;
            if (!editDialog) return;

            editDialog.querySelectorAll('[data-edit-field]').forEach(function (input) {
                var key = input.dataset.editField;
                if (btn.dataset[key] !== undefined) {
                    input.value = btn.dataset[key];
                }
            });
            editDialog.showModal();
        });
    });
})();
