function toggleModal(modalId) {
    const el = document.getElementById(modalId);
    if (el) {
        el.classList.toggle('hidden');
    }
}

function toggleElement(elementId) {
    const el = document.getElementById(elementId);
    if (el) {
        el.classList.toggle('hidden');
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
    const ids = ['plusDropdownMenu', 'classCodeDropdown', 'createDropdownMenu'];
    ids.forEach(function(id) {
        if (id !== exceptId) {
            const el = document.getElementById(id);
            if (el) el.classList.add('hidden');
        }
    });
    const btns = {
        plusDropdownMenu: 'plusMenuBtn',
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

function openClassModal(modalId) {
    const menu = document.getElementById('plusDropdownMenu');
    if (menu) {
        menu.classList.add('hidden');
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

function toggleAudiencePicker(show) {
    const picker = document.getElementById('announcementAudiencePicker');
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

function openClassworkFormModal(modalId) {
    closeCreateMenu();
    const modal = document.getElementById(modalId);
    if (modal) modal.classList.remove('hidden');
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

function setAllAudienceCheckboxes(checked) {
    const picker = document.getElementById('announcementAudiencePicker');
    if (!picker) return;
    const boxes = picker.querySelectorAll('input[name="allowedUserIds"]');
    boxes.forEach(function(cb) {
        cb.checked = checked;
    });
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
    if (!input.files || !input.files[0]) return;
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

function formatIsoTimestamps() {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    document.querySelectorAll('.js-dt').forEach(function(el) {
        const raw = el.textContent ? el.textContent.trim() : '';
        const m = /^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})/.exec(raw);
        if (!m) return;
        const monthName = months[parseInt(m[2], 10) - 1];
        if (!monthName) return;
        const day = parseInt(m[3], 10);
        let hour = parseInt(m[4], 10);
        const minute = m[5];
        const ampm = hour >= 12 ? 'PM' : 'AM';
        hour = hour % 12 || 12;
        el.textContent = monthName + ' ' + day + ', ' + m[1] + ' · ' + hour + ':' + minute + ' ' + ampm;
        el.setAttribute('title', raw);
    });
}

document.addEventListener('DOMContentLoaded', function() {
    formatIsoTimestamps();
    const sidebar = document.getElementById('dashboardSidebar');
    if (sidebar && window.innerWidth > 900 && localStorage.getItem('myclassroom_sidebar_off') === 'true') {
        sidebar.classList.add('collapsed');
    }

    const manageForm = document.getElementById('profileManageForm');
    if (manageForm) {
        manageForm.addEventListener('submit', function(e) {
            const fullNameInput = document.getElementById('fullName');
            const nameError = document.getElementById('nameErrorMsg');
            nameError.classList.add('hidden');
            fullNameInput.classList.remove('input-invalid');

            const nameVal = fullNameInput.value.trim();
            if (nameVal.length < 2 || nameVal.length > 100) {
                nameError.textContent = 'Username must be between 2 and 100 characters.';
                nameError.classList.remove('hidden');
                fullNameInput.classList.add('input-invalid');
                e.preventDefault();
            }
        });
    }

    const pwdForm = document.getElementById('profilePasswordForm');
    if (pwdForm) {
        pwdForm.addEventListener('submit', function(e) {
            const currentPwd = document.getElementById('currentPassword');
            const newPwd = document.getElementById('newPassword');
            const confirmPwd = document.getElementById('confirmPassword');
            const pwdError = document.getElementById('passwordErrorMsg');

            pwdError.classList.add('hidden');
            currentPwd.classList.remove('input-invalid');
            newPwd.classList.remove('input-invalid');
            confirmPwd.classList.remove('input-invalid');

            if (!currentPwd.value) {
                pwdError.textContent = 'Enter your current password.';
                pwdError.classList.remove('hidden');
                currentPwd.classList.add('input-invalid');
                e.preventDefault();
            } else if (newPwd.value.length < 6) {
                pwdError.textContent = 'New password must be at least 6 characters.';
                pwdError.classList.remove('hidden');
                newPwd.classList.add('input-invalid');
                e.preventDefault();
            } else if (newPwd.value !== confirmPwd.value) {
                pwdError.textContent = 'New password and confirmation do not match.';
                pwdError.classList.remove('hidden');
                confirmPwd.classList.add('input-invalid');
                e.preventDefault();
            }
        });
    }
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
    }
});