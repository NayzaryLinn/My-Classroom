function toggleModal(modalId) {
    const el = document.getElementById(modalId);
    if (el) {
        const willShow = el.classList.contains('hidden');
        el.classList.toggle('hidden');
        if (willShow) {
            el.querySelectorAll('form').forEach(function(form) {
                if (typeof clearFormErrors === 'function') {
                    clearFormErrors(form);
                }
            });
            const focusTarget = el.querySelector('input:not([type="hidden"]):not(:disabled), textarea:not(:disabled), select:not(:disabled), button:not(.close-btn)');
            if (focusTarget && typeof focusTarget.focus === 'function') {
                setTimeout(function() { focusTarget.focus(); }, 20);
            }
        }
    }
}

function toggleElement(elementId) {
    const el = document.getElementById(elementId);
    if (el) {
        el.classList.toggle('hidden');
    }
}

function toggleTodoGroup(elementId, btn) {
    const el = document.getElementById(elementId);
    if (!el) return;
    const isNowHidden = el.classList.toggle('hidden');
    if (btn) {
        btn.setAttribute('aria-expanded', String(!isNowHidden));
    }
}

function toggleProfileSection(panelId, btn) {
    const panel = document.getElementById(panelId);
    if (!panel) return;
    const willOpen = panel.classList.contains('hidden');
    ['manageProfilePanel', 'passwordSecurityPanel'].forEach(function(id) {
        const p = document.getElementById(id);
        if (p) p.classList.add('hidden');
    });
    ['manageProfileBtn', 'passwordSecurityBtn'].forEach(function(btnId) {
        const b = document.getElementById(btnId);
        if (b) b.setAttribute('aria-expanded', 'false');
    });
    if (willOpen) {
        panel.classList.remove('hidden');
        if (btn) btn.setAttribute('aria-expanded', 'true');
    }
}

function closeAllDropdowns(exceptId) {
    const ids = ['plusDropdownMenu', 'notifDropdownMenu', 'classCodeDropdown', 'createDropdownMenu'];
    ids.forEach(function(id) {
        if (id !== exceptId) {
            const el = document.getElementById(id);
            if (el) el.classList.add('hidden');
        }
    });
    const btns = {
        plusDropdownMenu: 'plusMenuBtn',
        notifDropdownMenu: 'notifMenuBtn',
        classCodeDropdown: 'classCodeMenuBtn',
        createDropdownMenu: 'createMenuBtn'
    };
    Object.keys(btns).forEach(function(menuId) {
        if (menuId !== exceptId) {
            const b = document.getElementById(btns[menuId]);
            if (b) b.setAttribute('aria-expanded', 'false');
        }
    });
    document.querySelectorAll('.ann-dropdown').forEach(function(menu) {
        if (menu.id !== exceptId) menu.classList.add('hidden');
    });
    document.querySelectorAll('.grades-cell-kebab[aria-expanded="true"], .kebab-btn[aria-expanded="true"]').forEach(function(b) {
        if (!exceptId || !b.nextElementSibling || b.nextElementSibling.id !== exceptId) {
            b.setAttribute('aria-expanded', 'false');
        }
    });
}

function togglePlusMenu(event) {
    if (event) event.stopPropagation();
    closeAllDropdowns('plusDropdownMenu');
    const menu = document.getElementById('plusDropdownMenu');
    const btn = document.getElementById('plusMenuBtn');
    if (menu) {
        const isHidden = menu.classList.toggle('hidden');
        if (btn) btn.setAttribute('aria-expanded', String(!isHidden));
    }
}

function toggleNotifMenu(event) {
    if (event) event.stopPropagation();
    closeAllDropdowns('notifDropdownMenu');
    const menu = document.getElementById('notifDropdownMenu');
    const btn = document.getElementById('notifMenuBtn');
    if (menu) {
        const isHidden = menu.classList.toggle('hidden');
        if (btn) btn.setAttribute('aria-expanded', String(!isHidden));
    }
}

function openClassModal(modalId) {
    const menu = document.getElementById('plusDropdownMenu');
    if (menu) {
        menu.classList.add('hidden');
    }
    const modal = document.getElementById(modalId);
    if (modal) {
        const form = modal.querySelector('form');
        if (form) {
            form.reset();
            if (typeof clearFormErrors === 'function') {
                clearFormErrors(form);
            }
        }
    }
    toggleModal(modalId);
}

function toggleSidebar() {
    const sidebar = document.getElementById('dashboardSidebar');
    const backdrop = document.getElementById('sidebarBackdrop');
    if (!sidebar) return;

    if (window.innerWidth <= 900) {
        sidebar.classList.toggle('open');
        if (backdrop) {
            backdrop.classList.toggle('hidden');
        }
    } else {
        sidebar.classList.toggle('collapsed');
        localStorage.setItem('myclassroom_sidebar_off', sidebar.classList.contains('collapsed'));
    }
}

function toggleSidebarGroup(menuId, btn) {
    const targetMenu = document.getElementById(menuId);
    if (!targetMenu) return;
    const willOpen = targetMenu.classList.contains('hidden');

    ['teachingMenu', 'enrolledMenu', 'archivedMenu'].forEach(function(id) {
        const menu = document.getElementById(id);
        if (menu) menu.classList.add('hidden');
    });
    document.querySelectorAll('.sidebar-accordion-btn').forEach(function(b) {
        b.classList.remove('open');
        b.setAttribute('aria-expanded', 'false');
    });

    if (willOpen) {
        targetMenu.classList.remove('hidden');
        if (btn) {
            btn.classList.add('open');
            btn.setAttribute('aria-expanded', 'true');
        }
    }
}

function copyText(text, btn) {
    if (!navigator.clipboard) return;
    navigator.clipboard.writeText(text).then(function() {
        if (btn) {
            const original = btn.textContent;
            btn.textContent = 'Copied!';
            setTimeout(function() { btn.textContent = original; }, 1500);
        }
    });
}

function writeClipboard(text, onDone) {
    if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(onDone);
        return;
    }
    const ta = document.createElement('textarea');
    ta.value = text;
    ta.style.position = 'fixed';
    ta.style.opacity = '0';
    document.body.appendChild(ta);
    ta.select();
    try {
        document.execCommand('copy');
        onDone();
    } finally {
        document.body.removeChild(ta);
    }
}

function showClassCodeFeedback(msg) {
    const el = document.getElementById('classCodeFeedback');
    if (!el) return;
    el.textContent = msg;
    el.classList.remove('hidden');
    setTimeout(function() {
        el.classList.add('hidden');
    }, 2000);
}

function closeClassCodeMenu() {
    const menu = document.getElementById('classCodeDropdown');
    const btn = document.getElementById('classCodeMenuBtn');
    if (menu) menu.classList.add('hidden');
    if (btn) btn.setAttribute('aria-expanded', 'false');
}

function toggleClassCodeMenu(event) {
    if (event) event.stopPropagation();
    closeAllDropdowns('classCodeDropdown');
    const menu = document.getElementById('classCodeDropdown');
    const btn = document.getElementById('classCodeMenuBtn');
    if (!menu) return;
    const isHidden = menu.classList.toggle('hidden');
    if (btn) btn.setAttribute('aria-expanded', String(!isHidden));
}

function copyInviteLink(relativePath) {
    const url = window.location.origin + relativePath;
    writeClipboard(url, function() {
        closeClassCodeMenu();
        showClassCodeFeedback('Invite link copied!');
    });
}

function copyClassCode(code) {
    writeClipboard(code, function() {
        closeClassCodeMenu();
        showClassCodeFeedback('Class code copied!');
    });
}

function openAnnouncementModal() {
    const modal = document.getElementById('newAnnouncementModal');
    if (!modal) return;
    modal.classList.remove('hidden');
    const contentInput = document.getElementById('newAnnouncementContent');
    if (contentInput) contentInput.focus();
}

function toggleAnnMenu(event, annId) {
    if (event) event.stopPropagation();
    const menuId = 'annMenu-' + annId;
    closeAllDropdowns(menuId);
    const target = document.getElementById(menuId);
    if (target) target.classList.toggle('hidden');
}

function toggleStreamMenu(event, menuId) {
    if (event) event.stopPropagation();
    closeAllDropdowns(menuId);
    const target = document.getElementById(menuId);
    if (target) target.classList.toggle('hidden');
}

function toggleGradeCellMenu(event, menuId) {
    if (event) event.stopPropagation();
    closeAllDropdowns(menuId);
    const menu = document.getElementById(menuId);
    if (!menu) return;
    const isNowHidden = menu.classList.toggle('hidden');
    const btn = event && event.currentTarget ? event.currentTarget : null;
    if (btn) btn.setAttribute('aria-expanded', String(!isNowHidden));
    if (!isNowHidden && btn && typeof btn.getBoundingClientRect === 'function') {
        const rect = btn.getBoundingClientRect();
        menu.style.position = 'fixed';
        menu.style.right = 'auto';
        menu.style.bottom = 'auto';
        const menuW = menu.offsetWidth || 150;
        const menuH = menu.offsetHeight || 84;
        const left = Math.max(8, Math.min(rect.right - menuW, (window.innerWidth || 1200) - menuW - 8));
        const spaceBelow = (window.innerHeight || 800) - rect.bottom;
        const top = spaceBelow < menuH + 10 ? Math.max(8, rect.top - menuH - 4) : rect.bottom + 4;
        menu.style.left = left + 'px';
        menu.style.top = top + 'px';
    }
}

function openGradeCellEdit(gradeKey) {
    const menu = document.getElementById('gradeCellMenu-' + gradeKey);
    if (menu) menu.classList.add('hidden');
    const saved = document.getElementById('gradeSavedView-' + gradeKey);
    const form = document.getElementById('gradeEditForm-' + gradeKey);
    if (saved) saved.classList.add('hidden');
    if (form) {
        form.classList.remove('hidden');
        const inp = document.getElementById('gradeMarkInput-' + gradeKey);
        if (inp) {
            inp.focus();
            if (typeof inp.select === 'function') inp.select();
        }
    }
}

function cancelGradeCellEdit(gradeKey) {
    const saved = document.getElementById('gradeSavedView-' + gradeKey);
    const form = document.getElementById('gradeEditForm-' + gradeKey);
    const inp = document.getElementById('gradeMarkInput-' + gradeKey);
    if (inp && inp.dataset && inp.dataset.savedMarks !== undefined) {
        inp.value = inp.dataset.savedMarks;
        if (typeof clearFieldError === 'function') clearFieldError(inp);
    }
    if (form) form.classList.add('hidden');
    if (saved) saved.classList.remove('hidden');
}

function openWorkGradeEdit(subId) {
    const menu = document.getElementById('workGradeMenu-' + subId);
    if (menu) menu.classList.add('hidden');
    const saved = document.getElementById('workGradeSaved-' + subId);
    const form = document.getElementById('workGradeEditForm-' + subId);
    if (saved) saved.classList.add('hidden');
    if (form) {
        form.classList.remove('hidden');
        const inp = document.getElementById('workMarkInput-' + subId);
        if (inp) {
            inp.focus();
            if (typeof inp.select === 'function') inp.select();
        }
    }
}

function cancelWorkGradeEdit(subId) {
    const saved = document.getElementById('workGradeSaved-' + subId);
    const form = document.getElementById('workGradeEditForm-' + subId);
    const inp = document.getElementById('workMarkInput-' + subId);
    if (inp && inp.dataset && inp.dataset.savedMarks !== undefined) {
        inp.value = inp.dataset.savedMarks;
        if (typeof clearFieldError === 'function') clearFieldError(inp);
    }
    const fb = document.getElementById('workFeedbackInput-' + subId);
    if (fb && fb.dataset && fb.dataset.savedFeedback !== undefined) {
        fb.value = fb.dataset.savedFeedback;
    }
    if (form) form.classList.add('hidden');
    if (saved) saved.classList.remove('hidden');
}

function copyStreamItemLink(relativePath, menuId) {
    const url = window.location.origin + relativePath;
    writeClipboard(url, function() {
        if (menuId) {
            const menu = document.getElementById(menuId);
            if (menu) menu.classList.add('hidden');
        }
        const wrap = menuId ? document.getElementById(menuId).closest('.stream-cw-card') : null;
        if (wrap) {
            const sub = wrap.querySelector('.stream-cw-submeta');
            if (sub) {
                const origHtml = sub.dataset.origHtml || sub.innerHTML;
                sub.dataset.origHtml = origHtml;
                sub.textContent = 'Link copied!';
                setTimeout(function() {
                    sub.innerHTML = origHtml;
                }, 1600);
            }
        }
    });
}

function copyClassworkLink(relativePath, menuId, metaId) {
    const url = window.location.origin + relativePath;
    writeClipboard(url, function() {
        if (menuId) {
            const menu = document.getElementById(menuId);
            if (menu) menu.classList.add('hidden');
        }
        const metaEl = metaId ? document.getElementById(metaId) : null;
        if (metaEl) {
            const origHtml = metaEl.dataset.origHtml || metaEl.innerHTML;
            metaEl.dataset.origHtml = origHtml;
            metaEl.textContent = 'Link copied!';
            setTimeout(function() {
                metaEl.innerHTML = origHtml;
            }, 1600);
        }
    });
}

function syncCollapseAllBtnLabel() {
    const btn = document.getElementById('cwCollapseAllBtn');
    const drawers = document.querySelectorAll('.cw-type-drawer');
    const topics = document.querySelectorAll('.cw-topic-body');
    if (!btn || (drawers.length === 0 && topics.length === 0)) return;
    const topicsVisible = Array.from(topics).every(function(t) {
        return !t.classList.contains('hidden') && !t.classList.contains('is-collapsed');
    });
    const drawersVisible = Array.from(drawers).every(function(d) {
        return !d.classList.contains('hidden') && !d.classList.contains('is-collapsed');
    });
    const allVisible = topicsVisible && drawersVisible;
    btn.innerHTML = allVisible ? '&#9652; Collapse all' : '&#9662; Expand all';
}

function collapseAllClassworkCards() {
    document.querySelectorAll('.cw-topic-body, .cw-files-body').forEach(function(panel) {
        panel.classList.remove('hidden');
        panel.classList.add('is-collapsed');
        panel.style.display = '';
    });
    document.querySelectorAll('.topic-collapse-btn, .cw-files-toggle-btn').forEach(function(btn) {
        btn.setAttribute('aria-expanded', 'false');
    });
    document.querySelectorAll('.cw-type-drawer').forEach(function(d) {
        d.classList.remove('hidden');
        d.classList.add('is-collapsed');
        d.style.display = '';
        const card = d.closest('.cw-type-card');
        if (card) card.classList.remove('cw-accordion-open');
    });
    syncCollapseAllBtnLabel();
}

function expandAllClassworkCards() {
    document.querySelectorAll('.cw-topic-body, .cw-files-body, .cw-file-body').forEach(function(panel) {
        panel.classList.remove('hidden', 'is-collapsed');
        panel.style.display = '';
    });
    document.querySelectorAll('.cw-file-item.is-file-collapsed').forEach(function(item) {
        item.classList.remove('is-file-collapsed');
    });
    document.querySelectorAll('.topic-collapse-btn, .cw-files-toggle-btn, .cw-file-item-toggle').forEach(function(btn) {
        btn.setAttribute('aria-expanded', 'true');
    });
    document.querySelectorAll('.cw-type-drawer').forEach(function(d) {
        d.classList.remove('hidden', 'is-collapsed');
        d.style.display = '';
        const card = d.closest('.cw-type-card');
        if (card) card.classList.add('cw-accordion-open');
    });
    syncCollapseAllBtnLabel();
}

function toggleClassworkCard(cwId, event) {
    if (event && event.target) {
        if (event.target.closest('.ann-menu-wrap') || event.target.closest('a') || event.target.closest('button')) {
            return;
        }
    }
    const card = document.getElementById('cw-card-' + cwId);
    const body = document.getElementById('cw-body-' + cwId);
    if (!card || !body) return;
    body.classList.remove('hidden');
    const isCollapsed = body.classList.toggle('is-collapsed');
    card.classList.toggle('cw-accordion-open', !isCollapsed);
    syncCollapseAllBtnLabel();
}

function toggleAllClassworkCards(btn) {
    const drawers = document.querySelectorAll('.cw-type-drawer');
    const topics = document.querySelectorAll('.cw-topic-body');
    if (drawers.length === 0 && topics.length === 0) return;
    const topicsVisible = Array.from(topics).every(function(t) {
        return !t.classList.contains('hidden') && !t.classList.contains('is-collapsed');
    });
    const drawersVisible = Array.from(drawers).every(function(d) {
        return !d.classList.contains('hidden') && !d.classList.contains('is-collapsed');
    });
    if (topicsVisible && drawersVisible) {
        collapseAllClassworkCards();
    } else {
        expandAllClassworkCards();
    }
}

function toggleTopicSection(btn) {
    if (!btn) return;
    const section = btn.closest('.topic-section');
    const body = section ? section.querySelector('.cw-topic-body') : null;
    if (!body) return;
    body.classList.remove('hidden');
    const isCollapsed = body.classList.toggle('is-collapsed');
    btn.setAttribute('aria-expanded', String(!isCollapsed));
    syncCollapseAllBtnLabel();
}

function toggleCardFilesGroup(btn) {
    if (!btn) return;
    const section = btn.closest('.cw-files-section');
    const body = section ? section.querySelector('.cw-files-body') : null;
    if (!body) return;
    body.classList.remove('hidden');
    const isCollapsed = body.classList.toggle('is-collapsed');
    btn.setAttribute('aria-expanded', String(!isCollapsed));
}

function toggleSingleClassworkFile(btn) {
    if (!btn) return;
    const item = btn.closest('.cw-file-item');
    const body = item ? item.querySelector('.cw-file-body') : null;
    if (!item || !body) return;
    body.classList.remove('hidden');
    const isCollapsed = body.classList.toggle('is-collapsed');
    item.classList.toggle('is-file-collapsed', isCollapsed);
    btn.setAttribute('aria-expanded', String(!isCollapsed));
}

function toggleSavedEditFileRemoval(checkbox) {
    if (!checkbox) return;
    const row = checkbox.closest('.saved-file-edit-row');
    if (row) {
        row.classList.toggle('is-marked-remove', checkbox.checked);
        const label = row.querySelector('.saved-file-remove-label');
        if (label) {
            label.textContent = checkbox.checked ? 'Will remove' : 'Remove';
        }
    }
}

function openEditAnnouncement(annId) {
    const menu = document.getElementById('annMenu-' + annId);
    if (menu) menu.classList.add('hidden');
    toggleElement('edit-ann-' + annId);
}

function updateSelectedFileNames(input, targetId) {
    const el = document.getElementById(targetId);
    if (!el) return;
    if (!input.files || input.files.length === 0) {
        el.textContent = '';
        el.classList.add('hidden');
        return;
    }
    const names = Array.from(input.files).map(function(f) { return f.name; });
    el.textContent = 'Attached: ' + names.join(', ');
    el.classList.remove('hidden');
}

const submissionStagedFiles = [];
let pendingReplaceStagedIndex = null;
let pendingReplaceSavedFileId = null;

function formatFileSize(bytes) {
    if (!bytes && bytes !== 0) return '';
    if (bytes < 1024) return bytes + ' B';
    if (bytes < 1024 * 1024) return Math.round(bytes / 1024) + ' KB';
    return (bytes / (1024 * 1024)).toFixed(1) + ' MB';
}

function syncSubmissionFileInput() {
    const hiddenInput = document.getElementById('studentSubmissionFiles');
    if (!hiddenInput || typeof DataTransfer === 'undefined') return;
    const dt = new DataTransfer();
    submissionStagedFiles.forEach(function(file) {
        dt.items.add(file);
    });
    hiddenInput.files = dt.files;
}

function renderSelectedSubmissionFiles() {
    const listEl = document.getElementById('selectedFilesList');
    const countEl = document.getElementById('selectedFilesCount');
    if (!listEl || !countEl) return;

    listEl.innerHTML = '';
    if (submissionStagedFiles.length === 0) {
        listEl.classList.add('hidden');
        countEl.textContent = 'Select one or more files';
        return;
    }

    countEl.textContent = submissionStagedFiles.length + (submissionStagedFiles.length === 1 ? ' file ready to upload' : ' files ready to upload');
    listEl.classList.remove('hidden');

    submissionStagedFiles.forEach(function(file, idx) {
        const row = document.createElement('div');
        row.className = 'selected-file-row';

        const info = document.createElement('div');
        info.className = 'selected-file-info';
        const nameSpan = document.createElement('span');
        nameSpan.className = 'selected-file-name xsmall';
        nameSpan.textContent = file.name;
        const sizeSpan = document.createElement('span');
        sizeSpan.className = 'muted xsmall';
        sizeSpan.textContent = ' (' + formatFileSize(file.size) + ')';
        info.appendChild(nameSpan);
        info.appendChild(sizeSpan);

        const actions = document.createElement('div');
        actions.className = 'selected-file-actions';

        const replaceBtn = document.createElement('button');
        replaceBtn.type = 'button';
        replaceBtn.className = 'btn btn-xs btn-ghost';
        replaceBtn.textContent = 'Replace';
        replaceBtn.onclick = function() {
            replaceStagedSubmissionFile(idx);
        };

        const removeBtn = document.createElement('button');
        removeBtn.type = 'button';
        removeBtn.className = 'btn btn-xs btn-ghost selected-file-remove';
        removeBtn.title = 'Remove file';
        removeBtn.setAttribute('aria-label', 'Remove ' + file.name);
        removeBtn.textContent = '\u00d7';
        removeBtn.onclick = function() {
            removeStagedSubmissionFile(idx);
        };

        actions.appendChild(replaceBtn);
        actions.appendChild(removeBtn);
        row.appendChild(info);
        row.appendChild(actions);
        listEl.appendChild(row);
    });
}

function openSubmissionFilePicker() {
    const picker = document.getElementById('studentSubmissionFilePicker');
    if (picker) picker.click();
}

function handleSubmissionFilesAdded(picker) {
    if (!picker || !picker.files || picker.files.length === 0) return;
    Array.from(picker.files).forEach(function(file) {
        const exists = submissionStagedFiles.some(function(existing) {
            return existing.name === file.name && existing.size === file.size && existing.lastModified === file.lastModified;
        });
        if (!exists) {
            submissionStagedFiles.push(file);
        }
    });
    syncSubmissionFileInput();
    renderSelectedSubmissionFiles();
    picker.value = '';
}

function removeStagedSubmissionFile(idx) {
    if (idx < 0 || idx >= submissionStagedFiles.length) return;
    submissionStagedFiles.splice(idx, 1);
    syncSubmissionFileInput();
    renderSelectedSubmissionFiles();
}

function replaceStagedSubmissionFile(idx) {
    pendingReplaceStagedIndex = idx;
    pendingReplaceSavedFileId = null;
    const replacePicker = document.getElementById('studentSubmissionReplacePicker');
    if (replacePicker) replacePicker.click();
}

function replaceSavedSubmissionFile(savedFileId) {
    pendingReplaceSavedFileId = savedFileId;
    pendingReplaceStagedIndex = null;
    const replacePicker = document.getElementById('studentSubmissionReplacePicker');
    if (replacePicker) replacePicker.click();
}

function handleSubmissionFileReplaced(picker) {
    if (!picker || !picker.files || picker.files.length === 0) {
        pendingReplaceStagedIndex = null;
        pendingReplaceSavedFileId = null;
        return;
    }
    const newFile = picker.files[0];
    if (pendingReplaceStagedIndex !== null && pendingReplaceStagedIndex >= 0 && pendingReplaceStagedIndex < submissionStagedFiles.length) {
        submissionStagedFiles[pendingReplaceStagedIndex] = newFile;
        syncSubmissionFileInput();
        renderSelectedSubmissionFiles();
    } else if (pendingReplaceSavedFileId !== null) {
        const cb = document.getElementById('remove-saved-cb-' + pendingReplaceSavedFileId);
        if (cb) {
            cb.checked = true;
            onToggleSavedFileRemove(pendingReplaceSavedFileId, true);
        }
        submissionStagedFiles.push(newFile);
        syncSubmissionFileInput();
        renderSelectedSubmissionFiles();
    }
    pendingReplaceStagedIndex = null;
    pendingReplaceSavedFileId = null;
    picker.value = '';
}

function onToggleSavedFileRemove(savedFileId, checked) {
    const nameEl = document.getElementById('saved-file-name-' + savedFileId);
    if (nameEl) {
        nameEl.classList.toggle('saved-file-marked-remove', Boolean(checked));
    }
}

function toggleAudiencePicker(show, pickerId) {
    const picker = document.getElementById(pickerId || 'announcementAudiencePicker');
    if (!picker) return;
    picker.classList.toggle('hidden', !show);
}

function closeCreateMenu() {
    const menu = document.getElementById('createDropdownMenu');
    const btn = document.getElementById('createMenuBtn');
    if (menu) menu.classList.add('hidden');
    if (btn) btn.setAttribute('aria-expanded', 'false');
}

function toggleCreateMenu(event) {
    if (event) event.stopPropagation();
    closeAllDropdowns('createDropdownMenu');
    const menu = document.getElementById('createDropdownMenu');
    const btn = document.getElementById('createMenuBtn');
    if (!menu) return;
    const isHidden = menu.classList.toggle('hidden');
    if (btn) btn.setAttribute('aria-expanded', String(!isHidden));
}

const classworkStagedFiles = {
    assignment: [],
    material: [],
    question: [],
    reusePost: [],
    editCw: []
};

function syncClassworkFileInput(prefix) {
    const hiddenInput = document.getElementById(prefix + 'AttachFiles');
    if (!hiddenInput) return false;
    if (typeof DataTransfer === 'undefined') return false;
    try {
        const dt = new DataTransfer();
        (classworkStagedFiles[prefix] || []).forEach(function(file) {
            dt.items.add(file);
        });
        hiddenInput.files = dt.files;
        return hiddenInput.files.length === (classworkStagedFiles[prefix] || []).length;
    } catch (e) {
        return false;
    }
}

function createClassworkAttachRow(prefix, kindLabel, kindClass, nameText, metaText, onRemove) {
    const row = document.createElement('div');
    row.className = 'selected-file-row';

    const info = document.createElement('div');
    info.className = 'selected-file-info';

    const tag = document.createElement('span');
    tag.className = 'badge badge-xs ' + kindClass;
    tag.textContent = kindLabel;
    info.appendChild(tag);

    const nameSpan = document.createElement('span');
    nameSpan.className = 'selected-file-name xsmall';
    nameSpan.textContent = ' ' + nameText;
    info.appendChild(nameSpan);

    if (metaText) {
        const metaSpan = document.createElement('span');
        metaSpan.className = 'muted xsmall';
        const cleanMeta = metaText.replace(/^\(|\)$/g, '').trim();
        metaSpan.textContent = ' (' + cleanMeta + ')';
        info.appendChild(metaSpan);
    }

    const actions = document.createElement('div');
    actions.className = 'selected-file-actions';
    const removeBtn = document.createElement('button');
    removeBtn.type = 'button';
    removeBtn.className = 'btn btn-xs btn-ghost selected-file-remove';
    removeBtn.title = 'Remove';
    removeBtn.setAttribute('aria-label', 'Remove ' + nameText);
    removeBtn.textContent = '\u00d7';
    removeBtn.onclick = onRemove;
    actions.appendChild(removeBtn);

    row.appendChild(info);
    row.appendChild(actions);
    return row;
}

function renderClassworkAttachedItems(prefix) {
    const listEl = document.getElementById(prefix + 'AttachedList');
    if (!listEl) return;
    const files = classworkStagedFiles[prefix] || [];
    const reusePicker = document.getElementById(prefix + 'ReusePicker');
    const reusedBoxes = reusePicker
        ? Array.from(reusePicker.querySelectorAll('input[type="checkbox"]:checked'))
        : [];

    listEl.innerHTML = '';
    if (files.length === 0 && reusedBoxes.length === 0) {
        listEl.classList.add('hidden');
        return;
    }

    listEl.classList.remove('hidden');
    files.forEach(function(file, idx) {
        listEl.appendChild(createClassworkAttachRow(
            prefix,
            'Upload',
            'badge-material',
            file.name,
            formatFileSize(file.size),
            function() { removeClassworkStagedFile(prefix, idx); }
        ));
    });

    reusedBoxes.forEach(function(cb) {
        const rowEl = cb.closest('.audience-member-row');
        const labelEl = rowEl ? rowEl.querySelector('.js-reuse-label') : null;
        const metaEl = rowEl ? rowEl.querySelector('.js-reuse-meta') : null;
        const kind = cb.getAttribute('data-reuse-kind') === 'lesson' ? 'Reused Lesson' : 'Reused File';
        const label = (labelEl && labelEl.textContent ? labelEl.textContent.trim() : '') || cb.getAttribute('data-reuse-label') || 'Selected item';
        const meta = (metaEl && metaEl.textContent ? metaEl.textContent.trim() : '') || cb.getAttribute('data-reuse-meta') || '';
        listEl.appendChild(createClassworkAttachRow(
            prefix,
            kind,
            'badge-question',
            label,
            meta,
            function() {
                cb.checked = false;
                renderClassworkAttachedItems(prefix);
            }
        ));
    });
}

function openClassworkAttachPicker(prefix) {
    const picker = document.getElementById(prefix + 'AttachPicker');
    if (picker) picker.click();
}

function addClassworkStagedFiles(prefix, picker) {
    if (!picker || !picker.files || picker.files.length === 0) return;
    if (!classworkStagedFiles[prefix]) {
        classworkStagedFiles[prefix] = [];
    }
    let oversizeError = null;
    Array.from(picker.files).forEach(function(file) {
        if (file.size > MAX_ATTACHMENT_BYTES) {
            oversizeError = 'Each attachment must be 20 MB or smaller ("' + file.name + '" is too large).';
            return;
        }
        const exists = classworkStagedFiles[prefix].some(function(existing) {
            return existing.name === file.name && existing.size === file.size && existing.lastModified === file.lastModified;
        });
        if (!exists) {
            classworkStagedFiles[prefix].push(file);
        }
    });
    const synced = syncClassworkFileInput(prefix);
    renderClassworkAttachedItems(prefix);
    const hiddenInput = document.getElementById(prefix + 'AttachFiles');
    if (hiddenInput) {
        if (oversizeError && typeof showFieldError === 'function') {
            showFieldError(hiddenInput, oversizeError);
        } else if (typeof clearFieldError === 'function') {
            clearFieldError(hiddenInput);
        }
    }
    if (synced) {
        picker.value = '';
    } else if (hiddenInput) {
        hiddenInput.removeAttribute('name');
        picker.setAttribute('name', 'attachments');
    }
}

function removeClassworkStagedFile(prefix, idx) {
    const list = classworkStagedFiles[prefix];
    if (!list || idx < 0 || idx >= list.length) return;
    list.splice(idx, 1);
    syncClassworkFileInput(prefix);
    renderClassworkAttachedItems(prefix);
    const hiddenInput = document.getElementById(prefix + 'AttachFiles');
    if (hiddenInput && typeof clearFieldError === 'function') {
        clearFieldError(hiddenInput);
    }
}

function openReuseCourseBrowser(prefix, courseId) {
    const picker = document.getElementById(prefix + 'ReusePicker');
    if (!picker) return;
    const coursesView = document.getElementById(prefix + 'ReuseCoursesView');
    if (coursesView) coursesView.classList.add('hidden');
    picker.querySelectorAll('.cw-reuse-course-panel').forEach(function(panel) {
        panel.classList.add('hidden');
    });
    const targetPanel = document.getElementById(prefix + 'ReuseCoursePanel-' + courseId);
    if (targetPanel) targetPanel.classList.remove('hidden');
}

function backToReuseCourses(prefix) {
    const picker = document.getElementById(prefix + 'ReusePicker');
    if (!picker) return;
    picker.querySelectorAll('.cw-reuse-course-panel').forEach(function(panel) {
        panel.classList.add('hidden');
    });
    const coursesView = document.getElementById(prefix + 'ReuseCoursesView');
    if (coursesView) coursesView.classList.remove('hidden');
}

function resetClassworkAttachState(prefix) {
    classworkStagedFiles[prefix] = [];
    const picker = document.getElementById(prefix + 'AttachPicker');
    const hiddenInput = document.getElementById(prefix + 'AttachFiles');
    if (picker) {
        picker.removeAttribute('name');
        picker.value = '';
    }
    if (hiddenInput) {
        hiddenInput.setAttribute('name', 'attachments');
        hiddenInput.value = '';
    }
    syncClassworkFileInput(prefix);
    const reusePicker = document.getElementById(prefix + 'ReusePicker');
    const reuseBtn = document.getElementById(prefix + 'ReuseBtn');
    if (reusePicker) {
        reusePicker.querySelectorAll('input[type="checkbox"]').forEach(function(cb) {
            cb.checked = false;
        });
        reusePicker.classList.add('hidden');
    }
    backToReuseCourses(prefix);
    if (reuseBtn) reuseBtn.setAttribute('aria-expanded', 'false');
    renderClassworkAttachedItems(prefix);
}

function toggleClassworkReusePicker(prefix, btn) {
    const picker = document.getElementById(prefix + 'ReusePicker');
    if (!picker) return;
    const isHidden = picker.classList.toggle('hidden');
    if (!isHidden) {
        backToReuseCourses(prefix);
        if (typeof picker.scrollIntoView === 'function') {
            picker.scrollIntoView({ block: 'nearest', behavior: 'smooth' });
        }
    }
    if (btn) btn.setAttribute('aria-expanded', String(!isHidden));
}

function openClassworkFormModal(modalId) {
    closeCreateMenu();
    const modal = document.getElementById(modalId);
    if (!modal) return;
    const prefixMap = {
        assignmentModal: 'assignment',
        materialModal: 'material',
        questionModal: 'question',
        reuseModal: 'reusePost'
    };
    const prefix = prefixMap[modalId];
    const form = modal.querySelector('form');
    if (form) {
        if (prefix) {
            form.reset();
            resetClassworkAttachState(prefix);
        }
        if (typeof clearFormErrors === 'function') {
            clearFormErrors(form);
        }
    }
    modal.classList.remove('hidden');
}

function onSelectReusePost(cwId) {
    document.querySelectorAll('.reuse-item-files').forEach(function(panel) {
        panel.classList.add('hidden');
        panel.querySelectorAll('input[name="reusedFileIds"]').forEach(function(cb) {
            cb.disabled = true;
        });
    });
    const selectedPanel = document.getElementById('reuse-files-' + cwId);
    if (selectedPanel) {
        selectedPanel.classList.remove('hidden');
        selectedPanel.querySelectorAll('input[name="reusedFileIds"]').forEach(function(cb) {
            cb.disabled = false;
        });
    }
}

function openTopicModal() {
    closeCreateMenu();
    const modal = document.getElementById('topicModal');
    if (modal) modal.classList.remove('hidden');
}

function setAllAudienceCheckboxes(checked, pickerId) {
    const picker = document.getElementById(pickerId || 'announcementAudiencePicker');
    if (!picker) return;
    const boxes = picker.querySelectorAll('input[name="allowedUserIds"]');
    boxes.forEach(function(cb) {
        cb.checked = checked;
    });
    if (checked && typeof clearFieldError === 'function') {
        clearFieldError(picker);
    }
}

function handleProfilePhotoChange(input) {
    const fileError = document.getElementById('fileErrorMsg');
    if (fileError) {
        fileError.classList.add('hidden');
        fileError.textContent = '';
    }
    if (!input.files || !input.files[0]) return;

    const file = input.files[0];
    if (!file.type.startsWith('image/')) {
        if (fileError) {
            fileError.textContent = 'Please select a valid image file (PNG, JPG, GIF, or WebP).';
            fileError.classList.remove('hidden');
        }
        input.value = '';
        return;
    }
    if (file.size > 5 * 1024 * 1024) {
        if (fileError) {
            fileError.textContent = 'Profile picture must be smaller than 5 MB.';
            fileError.classList.remove('hidden');
        }
        input.value = '';
        return;
    }

    const reader = new FileReader();
    reader.onload = function(e) {
        const img = document.getElementById('profilePreviewImg');
        const placeholder = document.getElementById('profilePreviewPlaceholder');
        if (img) {
            img.src = e.target.result;
            img.classList.remove('hidden');
        }
        if (placeholder) {
            placeholder.classList.add('hidden');
        }
        const photoForm = document.getElementById('profilePhotoForm');
        if (photoForm) {
            photoForm.submit();
        }
    };
    reader.readAsDataURL(file);
}

function previewBannerImage(input, previewId) {
    if (!input || !input.files || !input.files[0]) return;
    if (typeof validateImageInput === 'function') {
        const err = validateImageInput(input);
        if (err) {
            showFieldError(input, err);
            const img = document.getElementById(previewId);
            if (img) img.classList.add('hidden');
            input.value = '';
            return;
        }
        clearFieldError(input);
    }
    const reader = new FileReader();
    reader.onload = function(e) {
        const img = document.getElementById(previewId);
        if (img) {
            img.src = e.target.result;
            img.classList.remove('hidden');
        }
    };
    reader.readAsDataURL(input.files[0]);
}

function onEditClassworkTypeChange(typeVal) {
    const isMaterial = typeVal === 'material';
    const titleEl = document.getElementById('editCwModalTitle');
    if (titleEl) {
        titleEl.textContent = isMaterial ? 'Edit Material' : (typeVal === 'question' ? 'Edit Question' : 'Edit Assignment');
    }
    const marksGroup = document.getElementById('editTotalMarksGroup');
    const marksInput = document.getElementById('editTotalMarksInput');
    if (marksGroup) marksGroup.classList.toggle('hidden', isMaterial);
    if (marksInput) {
        marksInput.disabled = isMaterial;
        if (isMaterial && typeof clearFieldError === 'function') clearFieldError(marksInput);
    }
    const dueRow = document.getElementById('editDueRow');
    if (dueRow) dueRow.classList.toggle('hidden', isMaterial);
    const dueGroup = document.getElementById('editDueDateGroup');
    const dueInput = document.getElementById('editDueDateInput');
    if (dueGroup) dueGroup.classList.toggle('hidden', isMaterial);
    if (dueInput) dueInput.disabled = isMaterial;
    const group = document.getElementById('editLatePolicyGroup');
    const lateSelect = document.getElementById('editLatePolicySelect');
    if (group) {
        group.classList.toggle('hidden', isMaterial);
    }
    if (lateSelect) lateSelect.disabled = isMaterial;
    const qGroup = document.getElementById('editQuestionSettingsGroup');
    if (qGroup) {
        qGroup.classList.toggle('hidden', typeVal !== 'question');
    }
}

function toggleQuestionOptionsPanel(panelId, questionTypeVal) {
    const panel = document.getElementById(panelId);
    if (!panel) return;
    const isMc = questionTypeVal === 'multiple_choice';
    panel.classList.toggle('hidden', !isMc);
    panel.querySelectorAll('input[name="questionOptionsList"]').forEach(function(inp) {
        inp.disabled = !isMc;
    });
}

function onEditQuestionTypeChange(val) {
    toggleQuestionOptionsPanel('editQuestionOptionsPanel', val);
}

function addQuestionOptionRow(listId) {
    const list = document.getElementById(listId);
    if (!list) return;
    const count = list.querySelectorAll('.cw-q-mc-row').length + 1;
    const row = document.createElement('div');
    row.className = 'cw-q-mc-row';

    const radio = document.createElement('span');
    radio.className = 'cw-q-mc-radio';
    radio.setAttribute('aria-hidden', 'true');

    const input = document.createElement('input');
    input.type = 'text';
    input.name = 'questionOptionsList';
    input.placeholder = 'Option ' + count;

    const btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'btn btn-xs btn-ghost';
    btn.title = 'Remove option';
    btn.textContent = '\u00d7';
    btn.onclick = function() {
        removeQuestionOptionRow(btn);
    };

    row.appendChild(radio);
    row.appendChild(input);
    row.appendChild(btn);
    list.appendChild(row);
    input.focus();
}

function removeQuestionOptionRow(btn) {
    const row = btn ? btn.closest('.cw-q-mc-row') : null;
    const list = row ? row.parentElement : null;
    if (!row || !list) return;
    if (list.querySelectorAll('.cw-q-mc-row').length <= 1) {
        const input = row.querySelector('input');
        if (input) input.value = '';
        return;
    }
    row.remove();
}

function formatIsoTimestamps() {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const now = new Date();
    const todayY = now.getFullYear();
    const todayM = now.getMonth() + 1;
    const todayD = now.getDate();

    document.querySelectorAll('.js-dt, .js-dt-sec, .js-dt-stream, .js-dt-date').forEach(function(el) {
        const raw = el.textContent ? el.textContent.trim() : '';
        const m = /^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})(?::(\d{2}))?/.exec(raw);
        if (!m) return;
        const yearNum = parseInt(m[1], 10);
        const monthNum = parseInt(m[2], 10);
        const monthName = months[monthNum - 1];
        if (!monthName) return;
        const day = parseInt(m[3], 10);
        let hour = parseInt(m[4], 10);
        const minute = m[5];
        const sec = m[6];
        const ampm = hour >= 12 ? 'PM' : 'AM';
        hour = hour % 12 || 12;

        if (el.classList.contains('js-dt-date')) {
            el.textContent = monthName + ' ' + day + ', ' + m[1];
        } else if (el.classList.contains('js-dt-stream')) {
            if (yearNum === todayY && monthNum === todayM && day === todayD) {
                el.textContent = hour + ':' + minute + ' ' + ampm;
            } else if (yearNum === todayY) {
                el.textContent = monthName + ' ' + day;
            } else {
                el.textContent = monthName + ' ' + day + ', ' + m[1];
            }
        } else {
            const timeStr = el.classList.contains('js-dt-sec') && sec
                ? (hour + ':' + minute + ':' + sec + ' ' + ampm)
                : (hour + ':' + minute + ' ' + ampm);
            el.textContent = monthName + ' ' + day + ', ' + m[1] + ' · ' + timeStr;
        }
        el.setAttribute('title', raw);
    });
}

const VALID_EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
const MAX_IMAGE_BYTES = 5 * 1024 * 1024;
const MAX_ATTACHMENT_BYTES = 20 * 1024 * 1024;
const ALLOWED_IMAGE_EXT_RE = /\.(png|jpe?g|gif|webp)$/i;

function getOrCreateFieldError(anchorEl, customErrorId) {
    if (customErrorId) {
        const existing = document.getElementById(customErrorId);
        if (existing) return existing;
    }
    if (!anchorEl) return null;
    const parent = anchorEl.parentNode;
    if (!parent) return null;
    let next = anchorEl.nextElementSibling;
    while (next) {
        if (next.classList && next.classList.contains('js-inline-error')) {
            return next;
        }
        next = next.nextElementSibling;
    }
    const span = document.createElement('span');
    span.className = 'field-error js-inline-error hidden';
    span.setAttribute('role', 'alert');
    anchorEl.insertAdjacentElement('afterend', span);
    return span;
}

function getFieldErrorAnchor(fieldEl) {
    if (!fieldEl) return null;
    const customAnchorId = fieldEl.getAttribute('data-error-anchor');
    if (customAnchorId) {
        const el = document.getElementById(customAnchorId);
        if (el) return el;
    }
    if (fieldEl.closest('.password-field-wrap')) {
        return fieldEl.closest('.password-field-wrap');
    }
    if (fieldEl.closest('.cw-attach-group')) {
        return fieldEl.closest('.cw-attach-group');
    }
    if (fieldEl.closest('.comment-form-pill')) {
        return fieldEl.closest('.comment-form-pill');
    }
    if (fieldEl.closest('.comment-form')) {
        return fieldEl.closest('.comment-form');
    }
    if (fieldEl.closest('.grades-inline-form')) {
        return fieldEl.closest('.grades-inline-form');
    }
    return fieldEl;
}

function showFieldError(fieldEl, message, customErrorId, extraInvalidEls) {
    const targets = [];
    if (fieldEl && fieldEl.nodeType === 1) targets.push(fieldEl);
    if (Array.isArray(extraInvalidEls)) {
        extraInvalidEls.forEach(function(el) {
            if (el && targets.indexOf(el) === -1) targets.push(el);
        });
    }
    targets.forEach(function(el) {
        el.classList.add('input-invalid');
        el.setAttribute('aria-invalid', 'true');
    });

    const anchor = getFieldErrorAnchor(fieldEl) || fieldEl;
    const errEl = getOrCreateFieldError(anchor, customErrorId);
    if (errEl) {
        errEl.textContent = message;
        errEl.classList.remove('hidden');
        if (fieldEl && fieldEl.closest && fieldEl.closest('.grades-inline-form')) {
            errEl.classList.add('cw-grade-error');
        }
    }
}

function clearFieldError(fieldEl, customErrorId, extraInvalidEls) {
    const targets = [];
    if (fieldEl && fieldEl.nodeType === 1) targets.push(fieldEl);
    if (Array.isArray(extraInvalidEls)) {
        extraInvalidEls.forEach(function(el) {
            if (el && targets.indexOf(el) === -1) targets.push(el);
        });
    }
    targets.forEach(function(el) {
        el.classList.remove('input-invalid');
        el.removeAttribute('aria-invalid');
    });

    const anchor = getFieldErrorAnchor(fieldEl) || fieldEl;
    if (customErrorId) {
        const customEl = document.getElementById(customErrorId);
        if (customEl) {
            customEl.textContent = '';
            customEl.classList.add('hidden');
            return;
        }
    }
    if (anchor && anchor.nextElementSibling && anchor.nextElementSibling.classList.contains('js-inline-error')) {
        anchor.nextElementSibling.textContent = '';
        anchor.nextElementSibling.classList.add('hidden');
    }
}

function clearFormErrors(form) {
    if (!form) return;
    form.querySelectorAll('.input-invalid').forEach(function(el) {
        el.classList.remove('input-invalid');
        el.removeAttribute('aria-invalid');
    });
    form.querySelectorAll('.js-inline-error, .field-error').forEach(function(el) {
        el.textContent = '';
        el.classList.add('hidden');
    });
}

function validateImageInput(fileInput) {
    if (!fileInput || !fileInput.files || !fileInput.files.length) return null;
    const f = fileInput.files[0];
    if ((f.type && !f.type.startsWith('image/')) && !ALLOWED_IMAGE_EXT_RE.test(f.name || '')) {
        return 'Please choose a valid image file (PNG, JPG, GIF, or WebP).';
    }
    if (f.size > MAX_IMAGE_BYTES) {
        return 'Image file must be smaller than 5 MB.';
    }
    return null;
}

function validateAttachmentsInput(fileInput) {
    if (!fileInput || !fileInput.files || !fileInput.files.length) return null;
    for (let i = 0; i < fileInput.files.length; i++) {
        if (fileInput.files[i].size > MAX_ATTACHMENT_BYTES) {
            return 'Each attachment must be 20 MB or smaller ("' + fileInput.files[i].name + '" is too large).';
        }
    }
    return null;
}

function validateFormByRules(form) {
    const action = form.getAttribute('action') || '';
    const errors = [];
    const addErr = function(fieldEl, message, customErrorId, extraEls) {
        if (!fieldEl) return;
        errors.push({ fieldEl: fieldEl, message: message, customErrorId: customErrorId, extraEls: extraEls });
    };

    if (form.id === 'profileManageForm') {
        const fullName = form.querySelector('#fullName');
        const val = fullName ? fullName.value.trim() : '';
        if (val.length < 2 || val.length > 100) {
            addErr(fullName, 'Username must be between 2 and 100 characters.', 'nameErrorMsg');
        }
    } else if (form.id === 'profilePasswordForm') {
        const cur = form.querySelector('#currentPassword');
        const np = form.querySelector('#newPassword');
        const cp = form.querySelector('#confirmPassword');
        if (!cur || !cur.value) {
            addErr(cur, 'Enter your current password.', 'passwordErrorMsg');
        } else if (!np || np.value.length < 6) {
            addErr(np, 'New password must be at least 6 characters.', 'passwordErrorMsg');
        } else if (!cp || np.value !== cp.value) {
            addErr(cp, 'New password and confirmation do not match.', 'passwordErrorMsg');
        }
    } else if (form.id === 'profilePhotoForm') {
        const fileEl = form.querySelector('#profilePhotoInput');
        if (!fileEl || !fileEl.files || !fileEl.files.length) {
            addErr(fileEl, 'Please choose an image file to upload.');
        } else {
            const imgErr = validateImageInput(fileEl);
            if (imgErr) addErr(fileEl, imgErr);
        }
    } else if (/\/login$/.test(action)) {
        const email = form.querySelector('input[name="email"]');
        const pwd = form.querySelector('input[name="password"]');
        if (!email || !VALID_EMAIL_RE.test(email.value.trim())) {
            addErr(email, 'Please enter a valid email address.');
        }
        if (!pwd || !pwd.value.trim()) {
            addErr(pwd, 'Please enter your password.');
        }
    } else if (/\/register$/.test(action)) {
        const fullName = form.querySelector('input[name="fullName"]');
        const email = form.querySelector('input[name="email"]');
        const pwd = form.querySelector('input[name="password"]');
        const cpwd = form.querySelector('input[name="confirmPassword"]');
        if (!fullName || fullName.value.trim().length < 2 || fullName.value.trim().length > 100) {
            addErr(fullName, 'Full name must be between 2 and 100 characters.');
        }
        if (!email || !VALID_EMAIL_RE.test(email.value.trim())) {
            addErr(email, 'Please enter a valid email address.');
        }
        if (!pwd || pwd.value.length < 6) {
            addErr(pwd, 'Password must be at least 6 characters.');
        }
        if (!cpwd || !cpwd.value) {
            addErr(cpwd, 'Please confirm your password.');
        } else if (pwd && pwd.value !== cpwd.value) {
            addErr(cpwd, 'Passwords do not match.');
        }
    } else if (/\/forgot-password$/.test(action)) {
        const email = form.querySelector('input[name="email"]');
        if (!email || !VALID_EMAIL_RE.test(email.value.trim())) {
            addErr(email, 'Please enter a valid email address.');
        }
    } else if (/\/reset-password$/.test(action)) {
        const email = form.querySelector('input[name="email"]');
        const code = form.querySelector('input[name="code"]');
        const np = form.querySelector('input[name="newPassword"]');
        if (!email || !VALID_EMAIL_RE.test(email.value.trim())) {
            addErr(email, 'Please enter a valid email address.');
        }
        if (!code || !/^\d{6}$/.test(code.value.trim())) {
            addErr(code, 'Verification code must be 6 digits.');
        }
        if (!np || np.value.length < 6) {
            addErr(np, 'New password must be at least 6 characters.');
        }
    } else if (/\/courses\/create$/.test(action) || /\/courses\/\d+\/edit$/.test(action)) {
        const name = form.querySelector('input[name="courseName"]');
        const section = form.querySelector('input[name="section"]');
        const subject = form.querySelector('input[name="subject"]');
        const img = form.querySelector('input[name="classImageFile"]');
        const cleanName = name ? name.value.trim() : '';
        if (!cleanName) {
            addErr(name, 'Class Name is required');
        } else if (cleanName.length > 150) {
            addErr(name, 'Class Name must be 150 characters or fewer.');
        }
        if (section && section.value.trim().length > 100) {
            addErr(section, 'Section must be 100 characters or fewer.');
        }
        if (subject && subject.value.trim().length > 100) {
            addErr(subject, 'Subject must be 100 characters or fewer.');
        }
        const imgErr = validateImageInput(img);
        if (imgErr) addErr(img, imgErr);
    } else if (/\/courses\/join$/.test(action)) {
        const code = form.querySelector('input[name="courseCode"]');
        const cleanCode = code ? code.value.trim() : '';
        if (cleanCode.length < 4 || !/^[A-Za-z0-9]+$/.test(cleanCode)) {
            addErr(code, 'Enter a valid class code (at least 4 letters or numbers).');
        }
    } else if (/\/announcements\/create$/.test(action) || /\/announcements\/\d+\/edit$/.test(action)) {
        const title = form.querySelector('input[name="title"]');
        const content = form.querySelector('textarea[name="content"]');
        const files = form.querySelector('input[name="attachments"]');
        if (/\/edit$/.test(action) && title && !title.value.trim()) {
            addErr(title, 'Announcement title is required.');
        } else if (title && title.value.trim().length > 200) {
            addErr(title, 'Title must be 200 characters or fewer.');
        }
        const contentVal = content ? content.value.trim() : '';
        if (!contentVal) {
            addErr(content, 'Please write announcement content before posting.');
        } else if (contentVal.length > 5000) {
            addErr(content, 'Announcement content must be 5,000 characters or fewer.');
        }
        const visChecked = form.querySelector('input[name="visibility"]:checked');
        if (visChecked && visChecked.value === 'selected') {
            const picked = form.querySelectorAll('input[name="allowedUserIds"]:checked');
            if (!picked.length) {
                const picker = form.querySelector('#announcementAudiencePicker, .audience-picker') || visChecked.closest('.form-group');
                addErr(picker, 'Please select at least one member for a restricted announcement.');
            }
        }
        const attErr = validateAttachmentsInput(files);
        if (attErr) addErr(files, attErr);
    } else if (/\/comments\/add$/.test(action)) {
        const content = form.querySelector('input[name="content"], textarea[name="content"]');
        const val = content ? content.value.trim() : '';
        if (!val) {
            addErr(content, 'Please enter a comment before sending.');
        } else if (val.length > 2000) {
            addErr(content, 'Comment must be 2,000 characters or fewer.');
        }
    } else if (/\/topics\/create$/.test(action)) {
        const name = form.querySelector('input[name="name"]');
        if (name && name.value.trim().length > 150) {
            addErr(name, 'Topic name must be 150 characters or fewer.');
        }
    } else if (/\/classwork\/create$/.test(action) || /\/classwork\/\d+\/edit$/.test(action)) {
        const typeEl = form.querySelector('input[name="type"], select[name="type"]');
        const cwType = typeEl ? typeEl.value : '';
        const title = form.querySelector('input[name="title"]');
        const marks = form.querySelector('input[name="totalMarks"]');
        const qType = form.querySelector('input[name="questionType"], select[name="questionType"]');
        const files = form.querySelector('input[name="attachments"]');
        const titleVal = title ? title.value.trim() : '';
        if (!titleVal) {
            addErr(title, cwType === 'question' ? 'Question title is required.' : 'Title is required.');
        } else if (titleVal.length > 200) {
            addErr(title, 'Title must be 200 characters or fewer.');
        }
        if (marks && !marks.disabled && cwType !== 'material' && marks.value.trim() !== '') {
            const num = Number(marks.value);
            if (!Number.isFinite(num) || num < 0) {
                addErr(marks, 'Total marks must be 0 or greater.');
            } else if (num > 100) {
                addErr(marks, 'Total marks cannot exceed 100.');
            }
        }
        if (cwType === 'question' && qType && qType.value === 'multiple_choice') {
            const optInputs = Array.from(form.querySelectorAll('input[name="questionOptionsList"]'));
            const nonEmpty = optInputs.filter(function(inp) { return inp.value.trim().length > 0; });
            if (nonEmpty.length < 2) {
                const mcContainer = form.querySelector('#editQuestionOptionsPanel, .cw-q-mc-panel') || optInputs[0];
                addErr(mcContainer, 'Multiple choice questions require at least 2 options.', null, optInputs);
            }
        }
        const attErr = validateAttachmentsInput(files);
        if (attErr) addErr(files, attErr);
    } else if (/\/classwork\/reuse$/.test(action)) {
        const selected = form.querySelector('input[name="sourceClassworkId"]:checked');
        const listEl = form.querySelector('.reuse-post-list');
        const files = form.querySelector('input[name="attachments"]');
        if (!selected && listEl) {
            addErr(listEl, 'Please select a post to reuse.');
        }
        const attErr = validateAttachmentsInput(files);
        if (attErr) addErr(files, attErr);
    } else if (/\/invite$/.test(action)) {
        const email = form.querySelector('input[name="invitedEmail"]');
        const role = form.querySelector('select[name="invitedRole"], input[name="invitedRole"]');
        if (!email || !VALID_EMAIL_RE.test(email.value.trim())) {
            addErr(email, 'Please enter a valid user email address.');
        }
        if (role && role.value !== 'student' && role.value !== 'teacher') {
            addErr(role, 'Please choose Student or Co-Teacher.');
        }
    } else if (form.id === 'studentSubmissionForm') {
        const actionInput = form.querySelector('#submitActionInput');
        const mode = actionInput ? actionInput.value : 'submit';
        const files = form.querySelector('#subFileInput');
        const attErr = validateAttachmentsInput(files);
        if (attErr) {
            addErr(files, attErr);
        }
        if (mode !== 'edit') {
            const radios = Array.from(form.querySelectorAll('input[type="radio"][name="comment"]'));
            if (radios.length > 0) {
                const checked = radios.some(function(r) { return r.checked; });
                if (!checked) {
                    const mcList = form.querySelector('.cw-q-student-options') || radios[0];
                    addErr(mcList, 'Please choose an answer option before submitting.', null, radios);
                }
            } else {
                const note = form.querySelector('textarea[name="comment"]');
                const noteVal = note ? note.value.trim() : '';
                const existingFiles = form.querySelectorAll('.sub-file-item').length;
                const removedFiles = form.querySelectorAll('.remove-file-cb:checked').length;
                const keptExisting = Math.max(0, existingFiles - removedFiles);
                const newFilesCount = (files && files.files) ? files.files.length : 0;
                if (!noteVal && keptExisting === 0 && newFilesCount === 0) {
                    const targetEl = files || note;
                    addErr(targetEl, note && note.placeholder && note.placeholder.toLowerCase().indexOf('answer') >= 0
                        ? 'Please enter an answer or attach a file before submitting.'
                        : 'Please attach at least one file or add a note before turning in.', null, note ? [note] : []);
                }
            }
        }
    } else if (/\/grade\/\d+$/.test(action)) {
        const marks = form.querySelector('input[name="marks"]');
        const raw = marks ? marks.value.trim() : '';
        const num = Number(raw);
        const maxAttr = marks ? marks.getAttribute('max') : null;
        const maxPoints = (maxAttr !== null && maxAttr !== '') ? Number(maxAttr) : null;
        if (!raw || !Number.isFinite(num) || num < 0) {
            addErr(marks, 'Enter a valid mark (0 or greater).');
        } else if (maxPoints !== null && Number.isFinite(maxPoints) && num > maxPoints) {
            addErr(marks, 'Marks cannot exceed ' + maxPoints + '.');
        }
    }

    return errors;
}

function handleFormFieldCorrection(form, el) {
    if (!el || el.nodeType !== 1) return;
    let customId = null;
    if (el.id === 'fullName' && form.id === 'profileManageForm') {
        customId = 'nameErrorMsg';
    } else if (form.id === 'profilePasswordForm' && (el.id === 'currentPassword' || el.id === 'newPassword' || el.id === 'confirmPassword')) {
        customId = 'passwordErrorMsg';
    }
    clearFieldError(el, customId);
    if (el.name === 'totalMarks' && !el.disabled && (/\/classwork\/create$/.test(form.getAttribute('action') || '') || /\/classwork\/\d+\/edit$/.test(form.getAttribute('action') || ''))) {
        const rawMarks = el.value.trim();
        if (rawMarks !== '') {
            const numMarks = Number(rawMarks);
            if (!Number.isFinite(numMarks) || numMarks < 0) {
                showFieldError(el, 'Total marks must be 0 or greater.');
            } else if (numMarks > 100) {
                showFieldError(el, 'Total marks cannot exceed 100.');
            }
        }
    }
    if (el.name === 'marks' && !el.disabled && /\/grade\/\d+$/.test(form.getAttribute('action') || '')) {
        const rawGrade = el.value.trim();
        if (rawGrade !== '') {
            const numGrade = Number(rawGrade);
            const maxAttr = el.getAttribute('max');
            const maxPoints = (maxAttr !== null && maxAttr !== '') ? Number(maxAttr) : null;
            if (!Number.isFinite(numGrade) || numGrade < 0) {
                showFieldError(el, 'Enter a valid mark (0 or greater).');
            } else if (maxPoints !== null && Number.isFinite(maxPoints) && numGrade > maxPoints) {
                showFieldError(el, 'Marks cannot exceed ' + maxPoints + '.');
            }
        }
    }
    if (form.id === 'profilePasswordForm') {
        ['currentPassword', 'newPassword', 'confirmPassword'].forEach(function(id) {
            const f = form.querySelector('#' + id);
            if (f) {
                f.classList.remove('input-invalid');
                f.removeAttribute('aria-invalid');
            }
        });
    }
    if (el.name === 'allowedUserIds' || el.name === 'visibility') {
        const picker = form.querySelector('#announcementAudiencePicker, .audience-picker');
        if (picker) clearFieldError(picker);
    }
    if (el.name === 'questionOptionsList' || el.name === 'questionType') {
        const mcContainer = form.querySelector('#editQuestionOptionsPanel, .cw-q-mc-panel');
        if (mcContainer) clearFieldError(mcContainer);
        form.querySelectorAll('input[name="questionOptionsList"]').forEach(function(o) {
            o.classList.remove('input-invalid');
            o.removeAttribute('aria-invalid');
        });
    }
    if (el.name === 'sourceClassworkId') {
        const listEl = form.querySelector('.reuse-post-list');
        if (listEl) clearFieldError(listEl);
    }
    if (form.id === 'studentSubmissionForm') {
        const mcList = form.querySelector('.cw-q-student-options');
        if (mcList) clearFieldError(mcList);
        const subFiles = form.querySelector('#subFileInput');
        const note = form.querySelector('textarea[name="comment"]');
        if (subFiles && (el === note || el.classList.contains('remove-file-cb'))) clearFieldError(subFiles);
        if (note && (el === subFiles || el.classList.contains('remove-file-cb'))) clearFieldError(note);
    }
}

function attachFormAutoClear(form) {
    if (!form || form.dataset.autoClearBound === 'true') return;
    form.dataset.autoClearBound = 'true';
    form.addEventListener('input', function(e) {
        handleFormFieldCorrection(form, e.target);
    });
    form.addEventListener('change', function(e) {
        handleFormFieldCorrection(form, e.target);
    });
}

function initAllFormValidation() {
    const forms = document.querySelectorAll('form');
    forms.forEach(function(form) {
        if ((form.method || 'get').toLowerCase() !== 'post') {
            return;
        }
        form.setAttribute('novalidate', 'novalidate');
        attachFormAutoClear(form);

        form.addEventListener('submit', function(e) {
            if (form.dataset.submitting === 'true') {
                e.preventDefault();
                return;
            }
            clearFormErrors(form);
            const errors = validateFormByRules(form);
            if (errors.length > 0) {
                e.preventDefault();
                errors.forEach(function(err) {
                    showFieldError(err.fieldEl, err.message, err.customErrorId, err.extraEls);
                });
                const firstField = errors[0].fieldEl;
                if (firstField && typeof firstField.focus === 'function') {
                    firstField.focus();
                }
                return;
            }

            form.dataset.submitting = 'true';
            setTimeout(function() {
                const fileInput = form.querySelector('input[type="file"][name="attachments"]');
                const hasUploads = fileInput && fileInput.files && fileInput.files.length > 0;
                form.querySelectorAll('button[type="submit"], button:not([type])').forEach(function(btn) {
                    if (!btn.classList.contains('comment-send-btn') && !btn.classList.contains('topbar-logout-link')) {
                        if (!btn.dataset.origText) {
                            btn.dataset.origText = btn.textContent;
                        }
                        if (hasUploads) {
                            btn.textContent = 'Uploading...';
                        } else if ((form.getAttribute('enctype') || '').toLowerCase() === 'multipart/form-data') {
                            btn.textContent = 'Saving...';
                        }
                        btn.disabled = true;
                    }
                });
            }, 0);
        });
    });
}

window.addEventListener('pageshow', function() {
    collapseAllClassworkCards();
    document.querySelectorAll('form[data-submitting="true"]').forEach(function(form) {
        form.dataset.submitting = 'false';
        form.querySelectorAll('button:disabled').forEach(function(btn) {
            if (btn.dataset.origText) {
                btn.textContent = btn.dataset.origText;
            }
            btn.disabled = false;
        });
    });
});

function buildEyeIconSvg(isVisible) {
    if (isVisible) {
        return '<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'
            + '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>'
            + '<circle cx="12" cy="12" r="3"></circle>'
            + '</svg>';
    }
    return '<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'
        + '<path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94"></path>'
        + '<path d="M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19"></path>'
        + '<line x1="1" y1="1" x2="23" y2="23"></line>'
        + '<path d="M14.12 14.12a3 3 0 1 1-4.24-4.24"></path>'
        + '</svg>';
}

function togglePasswordVisibility(input, btn) {
    if (!input || !btn) return;
    const willShow = input.type === 'password';
    input.type = willShow ? 'text' : 'password';
    btn.setAttribute('aria-pressed', String(willShow));
    btn.setAttribute('aria-label', willShow ? 'Hide password' : 'Show password');
    btn.setAttribute('title', willShow ? 'Hide password' : 'Show password');
    btn.innerHTML = buildEyeIconSvg(willShow);
}

function initPasswordToggles() {
    const inputs = document.querySelectorAll('input[type="password"]');
    inputs.forEach(function(input) {
        if (!input.parentNode || input.dataset.pwdToggleBound === 'true') return;
        input.dataset.pwdToggleBound = 'true';

        let wrap = input.closest('.password-field-wrap');
        if (!wrap) {
            wrap = document.createElement('div');
            wrap.className = 'password-field-wrap';
            input.parentNode.insertBefore(wrap, input);
            wrap.appendChild(input);
        }

        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'password-toggle-btn';
        btn.setAttribute('aria-label', 'Show password');
        btn.setAttribute('title', 'Show password');
        btn.setAttribute('aria-pressed', 'false');
        btn.innerHTML = buildEyeIconSvg(false);
        btn.addEventListener('click', function() {
            togglePasswordVisibility(input, btn);
        });
        wrap.appendChild(btn);
    });
}

document.addEventListener('DOMContentLoaded', function() {
    formatIsoTimestamps();
    collapseAllClassworkCards();
    document.querySelectorAll('.grades-table-wrap').forEach(function(wrap) {
        wrap.addEventListener('scroll', function() {
            closeAllDropdowns();
        }, { passive: true });
    });
    const editTypeSelect = document.querySelector('#editCwModal select[name="type"]');
    if (editTypeSelect) {
        onEditClassworkTypeChange(editTypeSelect.value);
    }
    initPasswordToggles();
    if (window.location.search && new URLSearchParams(window.location.search).get('edit') === 'true') {
        const editModal = document.getElementById('editCwModal');
        if (editModal) {
            editModal.classList.remove('hidden');
        }
    }
    const sidebar = document.getElementById('dashboardSidebar');
    if (sidebar && window.innerWidth > 900 && localStorage.getItem('myclassroom_sidebar_off') === 'true') {
        sidebar.classList.add('collapsed');
    }

    initAllFormValidation();
});

window.addEventListener('click', function(event) {
    if (event.target.classList.contains('modal')) {
        event.target.classList.add('hidden');
    }
    const plusMenu = document.getElementById('plusDropdownMenu');
    const plusBtn = document.getElementById('plusMenuBtn');
    if (plusMenu && !plusMenu.classList.contains('hidden')) {
        if (!plusMenu.contains(event.target) && event.target !== plusBtn) {
            plusMenu.classList.add('hidden');
        }
    }
    const notifMenu = document.getElementById('notifDropdownMenu');
    const notifBtn = document.getElementById('notifMenuBtn');
    if (notifMenu && !notifMenu.classList.contains('hidden')) {
        if (!notifMenu.contains(event.target) && (!notifBtn || !notifBtn.contains(event.target))) {
            notifMenu.classList.add('hidden');
            if (notifBtn) notifBtn.setAttribute('aria-expanded', 'false');
        }
    }
    const classMenu = document.getElementById('classCodeDropdown');
    const classBtn = document.getElementById('classCodeMenuBtn');
    if (classMenu && !classMenu.classList.contains('hidden')) {
        if (!classMenu.contains(event.target) && event.target !== classBtn) {
            closeClassCodeMenu();
        }
    }
    const createMenu = document.getElementById('createDropdownMenu');
    const createBtn = document.getElementById('createMenuBtn');
    if (createMenu && !createMenu.classList.contains('hidden')) {
        if (!createMenu.contains(event.target) && event.target !== createBtn) {
            closeCreateMenu();
        }
    }
    document.querySelectorAll('.ann-dropdown').forEach(function(menu) {
        if (!menu.classList.contains('hidden')) {
            const wrap = menu.closest('.ann-menu-wrap');
            if (!wrap || !wrap.contains(event.target)) {
                menu.classList.add('hidden');
            }
        }
    });
});

document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        closeAllDropdowns();
        document.querySelectorAll('.modal:not(.hidden)').forEach(function(m) {
            m.classList.add('hidden');
        });
        const sidebar = document.getElementById('dashboardSidebar');
        const backdrop = document.getElementById('sidebarBackdrop');
        if (sidebar && sidebar.classList.contains('open')) {
            sidebar.classList.remove('open');
            if (backdrop) backdrop.classList.add('hidden');
        }
    }
});