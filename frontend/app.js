/**
 * ContactHub - ADBMS Application Core
 * Implements client-side state machine, filtering, analytics, dossier modals,
 * and SQL generation mirroring MySQL 8.x schema.
 */

// Application State
let appData = {
    organizations: [],
    contact_groups: [],
    contacts: []
};

let currentTab = 'contacts';
let currentView = 'grid'; // 'grid' | 'table'
let activeDossierId = null;

// Avatar Color Palette
const AVATAR_COLORS = [
    '#3b82f6', '#8b5cf6', '#ec4899', '#10b981', '#f59e0b',
    '#06b6d4', '#6366f1', '#14b8a6', '#f43f5e', '#84cc16'
];

function getAvatarColor(id) {
    return AVATAR_COLORS[(id - 1) % AVATAR_COLORS.length] || '#3b82f6';
}

function getInitials(first, last) {
    return `${(first || '')[0] || ''}${(last || '')[0] || ''}`.toUpperCase();
}

// -----------------------------------------------------------------------------
// Initialization & Persistence
// -----------------------------------------------------------------------------

function initApp() {
    const saved = localStorage.getItem('contact_hub_db_v1');
    if (saved) {
        try {
            appData = JSON.parse(saved);
        } catch (e) {
            console.error('Error loading saved data, resetting to initial', e);
            appData = JSON.parse(JSON.stringify(INITIAL_DATA));
            saveData();
        }
    } else {
        appData = JSON.parse(JSON.stringify(INITIAL_DATA));
        saveData();
    }

    setupEventListeners();
    populateFilterDropdowns();
    renderAll();
}

function saveData() {
    localStorage.setItem('contact_hub_db_v1', JSON.stringify(appData));
}

function resetToBenchmark() {
    if (confirm('Are you sure you want to reset all data back to the original 25 ADBMS benchmark contacts?')) {
        appData = JSON.parse(JSON.stringify(INITIAL_DATA));
        saveData();
        populateFilterDropdowns();
        renderAll();
        showToast('Database reset to original 25 benchmark records.', 'success');
    }
}

// -----------------------------------------------------------------------------
// Event Listeners
// -----------------------------------------------------------------------------

function setupEventListeners() {
    // Navigation Tabs
    document.querySelectorAll('.nav-tab').forEach(tab => {
        tab.addEventListener('click', () => {
            const tabName = tab.dataset.tab;
            switchTab(tabName);
        });
    });

    // Global Search & Filters
    const searchInput = document.getElementById('globalSearch');
    const clearSearch = document.getElementById('clearSearch');

    searchInput.addEventListener('input', (e) => {
        const val = e.target.value.trim();
        clearSearch.style.display = val ? 'block' : 'none';
        renderContacts();
    });

    clearSearch.addEventListener('click', () => {
        searchInput.value = '';
        clearSearch.style.display = 'none';
        renderContacts();
    });

    document.getElementById('filterOrg').addEventListener('change', renderContacts);
    document.getElementById('filterGroup').addEventListener('change', renderContacts);
    document.getElementById('filterGender').addEventListener('change', renderContacts);
    document.getElementById('filterCity').addEventListener('change', renderContacts);

    // View Switching
    const viewGridBtn = document.getElementById('viewGridBtn');
    const viewTableBtn = document.getElementById('viewTableBtn');

    viewGridBtn.addEventListener('click', () => {
        currentView = 'grid';
        viewGridBtn.classList.add('active');
        viewTableBtn.classList.remove('active');
        document.getElementById('contactsGrid').style.display = 'grid';
        document.getElementById('contactsTableWrapper').style.display = 'none';
    });

    viewTableBtn.addEventListener('click', () => {
        currentView = 'table';
        viewTableBtn.classList.add('active');
        viewGridBtn.classList.remove('active');
        document.getElementById('contactsGrid').style.display = 'none';
        document.getElementById('contactsTableWrapper').style.display = 'block';
    });

    document.getElementById('btnResetData').addEventListener('click', resetToBenchmark);

    // Modals & Action Buttons
    document.getElementById('btnOpenAddModal').addEventListener('click', () => openContactFormModal());
    document.getElementById('contactForm').addEventListener('submit', handleSaveContact);
    document.getElementById('interactionForm').addEventListener('submit', handleSaveInteraction);
    document.getElementById('noteForm').addEventListener('submit', handleSaveNote);

    document.getElementById('btnLogInteraction').addEventListener('click', () => {
        if (!activeDossierId) return;
        document.getElementById('interactionContactId').value = activeDossierId;
        const now = new Date();
        now.setMinutes(now.getMinutes() - now.getTimezoneOffset());
        document.getElementById('interactionDate').value = now.toISOString().slice(0, 16);
        document.getElementById('interactionDesc').value = '';
        openModal('interactionModal');
    });

    document.getElementById('btnAddNote').addEventListener('click', () => {
        if (!activeDossierId) return;
        document.getElementById('noteContactId').value = activeDossierId;
        document.getElementById('noteText').value = '';
        openModal('noteModal');
    });

    document.getElementById('btnEditContactFromDossier').addEventListener('click', () => {
        if (!activeDossierId) return;
        closeModal('dossierModal');
        openContactFormModal(activeDossierId);
    });

    // SQL Export
    document.getElementById('btnExportSql').addEventListener('click', openSqlExportModal);
    document.getElementById('btnCopySqlExport').addEventListener('click', copySqlExport);
    document.getElementById('copySqlSample').addEventListener('click', copySampleQuery);

    // Click outside modal backdrop to close
    document.querySelectorAll('.modal-backdrop').forEach(modal => {
        modal.addEventListener('click', (e) => {
            if (e.target === modal) {
                closeModal(modal.id);
            }
        });
    });
}

// -----------------------------------------------------------------------------
// Tab Switching
// -----------------------------------------------------------------------------

function switchTab(tabName) {
    currentTab = tabName;
    document.querySelectorAll('.nav-tab').forEach(t => {
        t.classList.toggle('active', t.dataset.tab === tabName);
    });

    document.querySelectorAll('.tab-pane').forEach(p => {
        p.classList.remove('active');
    });

    const activePane = document.getElementById(`tab-${tabName}`);
    if (activePane) {
        activePane.classList.add('active');
    }

    if (tabName === 'organizations') renderOrganizations();
    if (tabName === 'groups') renderGroups();
    if (tabName === 'analytics') renderAnalytics();
}

function filterByTab(tabName) {
    switchTab(tabName);
}

// -----------------------------------------------------------------------------
// Filters & Data Population
// -----------------------------------------------------------------------------

function populateFilterDropdowns() {
    const orgSelect = document.getElementById('filterOrg');
    const groupSelect = document.getElementById('filterGroup');
    const citySelect = document.getElementById('filterCity');
    const formOrgSelect = document.getElementById('formOrg');

    // Organizations
    orgSelect.innerHTML = '<option value="ALL">All Organizations</option><option value="NONE">Independent / None</option>';
    formOrgSelect.innerHTML = '<option value="">Independent / None</option>';

    appData.organizations.forEach(org => {
        const opt = `<option value="${org.organization_id}">${escapeHtml(org.organization_name)}</option>`;
        orgSelect.insertAdjacentHTML('beforeend', opt);
        formOrgSelect.insertAdjacentHTML('beforeend', opt);
    });

    // Groups
    groupSelect.innerHTML = '<option value="ALL">All Groups</option>';
    appData.contact_groups.forEach(g => {
        groupSelect.insertAdjacentHTML('beforeend', `<option value="${g.group_id}">${escapeHtml(g.group_name)}</option>`);
    });

    // Form Group Checkboxes
    const formGroupCheckboxes = document.getElementById('formGroupCheckboxes');
    formGroupCheckboxes.innerHTML = appData.contact_groups.map(g => `
        <label class="checkbox-label">
            <input type="checkbox" name="contactGroups" value="${g.group_id}">
            <span>${escapeHtml(g.group_name)}</span>
        </label>
    `).join('');

    // Cities
    const cities = new Set();
    appData.contacts.forEach(c => {
        if (c.addresses) {
            c.addresses.forEach(a => { if (a.city) cities.add(a.city); });
        }
    });

    citySelect.innerHTML = '<option value="ALL">All Cities</option>';
    Array.from(cities).sort().forEach(city => {
        citySelect.insertAdjacentHTML('beforeend', `<option value="${escapeHtml(city)}">${escapeHtml(city)}</option>`);
    });
}

// -----------------------------------------------------------------------------
// Rendering Core
// -----------------------------------------------------------------------------

function renderAll() {
    renderStats();
    renderContacts();
    renderOrganizations();
    renderGroups();
    renderAnalytics();
}

function renderStats() {
    document.getElementById('statTotalContacts').innerText = appData.contacts.length;
    document.getElementById('statTotalOrgs').innerText = appData.organizations.length;
    document.getElementById('statTotalGroups').innerText = appData.contact_groups.length;

    let totalInteractions = 0;
    let contactsWithPhones = 0;

    appData.contacts.forEach(c => {
        if (c.interactions) totalInteractions += c.interactions.length;
        if (c.phones && c.phones.length > 0) contactsWithPhones++;
    });

    document.getElementById('statTotalInteractions').innerText = totalInteractions;
    document.getElementById('statActivePhones').innerText = contactsWithPhones;
}

// -----------------------------------------------------------------------------
// Contacts Directory & Cards
// -----------------------------------------------------------------------------

function getFilteredContacts() {
    const query = document.getElementById('globalSearch').value.toLowerCase().trim();
    const filterOrg = document.getElementById('filterOrg').value;
    const filterGroup = document.getElementById('filterGroup').value;
    const filterGender = document.getElementById('filterGender').value;
    const filterCity = document.getElementById('filterCity').value;

    return appData.contacts.filter(c => {
        // Query search
        if (query) {
            const org = appData.organizations.find(o => o.organization_id === c.organization_id);
            const orgName = org ? org.organization_name.toLowerCase() : 'independent';
            const fullName = `${c.first_name} ${c.last_name}`.toLowerCase();
            const job = (c.job_title || '').toLowerCase();
            const phones = (c.phones || []).map(p => p.phone_number.toLowerCase()).join(' ');
            const emails = (c.emails || []).map(e => e.email_address.toLowerCase()).join(' ');
            const addresses = (c.addresses || []).map(a => `${a.city} ${a.state}`).join(' ').toLowerCase();

            const matches = fullName.includes(query) ||
                orgName.includes(query) ||
                job.includes(query) ||
                phones.includes(query) ||
                emails.includes(query) ||
                addresses.includes(query);

            if (!matches) return false;
        }

        // Filter Organization
        if (filterOrg !== 'ALL') {
            if (filterOrg === 'NONE' && c.organization_id !== null) return false;
            if (filterOrg !== 'NONE' && String(c.organization_id) !== String(filterOrg)) return false;
        }

        // Filter Group
        if (filterGroup !== 'ALL') {
            const gId = parseInt(filterGroup, 10);
            if (!c.group_ids || !c.group_ids.includes(gId)) return false;
        }

        // Filter Gender
        if (filterGender !== 'ALL') {
            if (c.gender !== filterGender) return false;
        }

        // Filter City
        if (filterCity !== 'ALL') {
            const hasCity = (c.addresses || []).some(a => a.city === filterCity);
            if (!hasCity) return false;
        }

        return true;
    });
}

function renderContacts() {
    const filtered = getFilteredContacts();
    document.getElementById('resultsCount').innerText = `Showing ${filtered.length} of ${appData.contacts.length} contacts`;

    // Render Cards
    const grid = document.getElementById('contactsGrid');
    if (filtered.length === 0) {
        grid.innerHTML = `
            <div style="grid-column: 1 / -1; padding: 3rem 1rem; text-align: center; color: var(--text-muted);">
                <p style="font-size: 1.1rem; margin-bottom: 0.5rem;">No contacts match your active filters.</p>
                <button class="btn btn-secondary btn-sm" onclick="clearAllFilters()">Clear Filters</button>
            </div>
        `;
    } else {
        grid.innerHTML = filtered.map(c => {
            const org = appData.organizations.find(o => o.organization_id === c.organization_id);
            const orgName = org ? org.organization_name : 'Independent';
            const primaryPhone = (c.phones || []).find(p => p.is_primary) || (c.phones || [])[0];
            const primaryEmail = (c.emails || []).find(e => e.is_primary) || (c.emails || [])[0];
            const primaryAddr = (c.addresses || [])[0];
            const initials = getInitials(c.first_name, c.last_name);
            const avatarBg = getAvatarColor(c.contact_id);

            const groupChips = (c.group_ids || []).map(gid => {
                const group = appData.contact_groups.find(g => g.group_id === gid);
                return group ? `<span class="chip">${escapeHtml(group.group_name)}</span>` : '';
            }).join('');

            return `
                <div class="contact-card">
                    <div>
                        <div class="contact-card-top">
                            <div class="avatar" style="background:${avatarBg}">${initials}</div>
                            <div class="contact-card-meta">
                                <h3 class="contact-name" title="${escapeHtml(c.first_name + ' ' + c.last_name)}">${escapeHtml(c.first_name + ' ' + c.last_name)}</h3>
                                <p class="contact-title">${escapeHtml(c.job_title || 'No Title')}</p>
                                <span class="badge-org">${escapeHtml(orgName)}</span>
                            </div>
                        </div>

                        <div class="contact-details-list">
                            <div class="detail-row">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z"></path>
                                </svg>
                                <span>${primaryPhone ? escapeHtml(primaryPhone.phone_number) : '<span style="color:var(--text-muted)">No phone</span>'}</span>
                            </div>
                            <div class="detail-row">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"></path>
                                    <polyline points="22,6 12,13 2,6"></polyline>
                                </svg>
                                <span>${primaryEmail ? escapeHtml(primaryEmail.email_address) : '<span style="color:var(--text-muted)">No email</span>'}</span>
                            </div>
                            <div class="detail-row">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path>
                                    <circle cx="12" cy="10" r="3"></circle>
                                </svg>
                                <span>${primaryAddr ? escapeHtml(primaryAddr.city + ', ' + primaryAddr.state) : '<span style="color:var(--text-muted)">Location unlisted</span>'}</span>
                            </div>
                        </div>

                        ${groupChips ? `<div class="chips-container">${groupChips}</div>` : ''}
                    </div>

                    <div class="contact-card-actions">
                        <button class="btn-sm btn-secondary" onclick="openDossier(${c.contact_id})">View Dossier</button>
                        <div style="display:flex; gap:0.25rem;">
                            <button class="btn-outline-sm" onclick="openContactFormModal(${c.contact_id})" title="Edit Contact">Edit</button>
                            <button class="btn-outline-sm" style="color:var(--accent-rose); border-color:rgba(244,63,94,0.3);" onclick="deleteContact(${c.contact_id})" title="Delete Contact">&times;</button>
                        </div>
                    </div>
                </div>
            `;
        }).join('');
    }

    // Render Table
    const tbody = document.getElementById('contactsTableBody');
    tbody.innerHTML = filtered.map(c => {
        const org = appData.organizations.find(o => o.organization_id === c.organization_id);
        const orgName = org ? org.organization_name : 'Independent';
        const primaryPhone = (c.phones || []).find(p => p.is_primary) || (c.phones || [])[0];
        const primaryEmail = (c.emails || []).find(e => e.is_primary) || (c.emails || [])[0];
        const primaryAddr = (c.addresses || [])[0];
        const initials = getInitials(c.first_name, c.last_name);
        const avatarBg = getAvatarColor(c.contact_id);

        const groupCount = (c.group_ids || []).length;

        return `
            <tr>
                <td>
                    <div style="display:flex; align-items:center; gap:0.75rem;">
                        <div class="avatar" style="width:32px; height:32px; font-size:0.78rem; background:${avatarBg}">${initials}</div>
                        <div>
                            <strong style="color:var(--text-primary); cursor:pointer;" onclick="openDossier(${c.contact_id})">${escapeHtml(c.first_name + ' ' + c.last_name)}</strong>
                            <div style="font-size:0.72rem; color:var(--text-muted)">ID: #${c.contact_id}</div>
                        </div>
                    </div>
                </td>
                <td>${escapeHtml(c.job_title || '--')}</td>
                <td><span class="badge-org">${escapeHtml(orgName)}</span></td>
                <td>${primaryPhone ? escapeHtml(primaryPhone.phone_number) : '<span style="color:var(--text-muted)">--</span>'}</td>
                <td>${primaryEmail ? escapeHtml(primaryEmail.email_address) : '<span style="color:var(--text-muted)">--</span>'}</td>
                <td>${primaryAddr ? escapeHtml(primaryAddr.city + ', ' + primaryAddr.state) : '<span style="color:var(--text-muted)">--</span>'}</td>
                <td><span class="chip">${groupCount} groups</span></td>
                <td>
                    <div style="display:flex; gap:0.35rem;">
                        <button class="btn-outline-sm" onclick="openDossier(${c.contact_id})">Dossier</button>
                        <button class="btn-outline-sm" onclick="openContactFormModal(${c.contact_id})">Edit</button>
                        <button class="btn-outline-sm" style="color:var(--accent-rose);" onclick="deleteContact(${c.contact_id})">&times;</button>
                    </div>
                </td>
            </tr>
        `;
    }).join('');
}

function clearAllFilters() {
    document.getElementById('globalSearch').value = '';
    document.getElementById('clearSearch').style.display = 'none';
    document.getElementById('filterOrg').value = 'ALL';
    document.getElementById('filterGroup').value = 'ALL';
    document.getElementById('filterGender').value = 'ALL';
    document.getElementById('filterCity').value = 'ALL';
    renderContacts();
}

// -----------------------------------------------------------------------------
// Dossier Modal
// -----------------------------------------------------------------------------

function openDossier(contactId) {
    activeDossierId = contactId;
    const contact = appData.contacts.find(c => c.contact_id === contactId);
    if (!contact) return;

    const org = appData.organizations.find(o => o.organization_id === contact.organization_id);
    const orgName = org ? org.organization_name : 'Independent Professional';

    document.getElementById('dossierName').innerText = `${contact.first_name} ${contact.last_name}`;
    document.getElementById('dossierJobTitle').innerText = contact.job_title || 'No Job Title';
    document.getElementById('dossierOrgBadge').innerText = orgName;

    const avatar = document.getElementById('dossierAvatar');
    avatar.innerText = getInitials(contact.first_name, contact.last_name);
    avatar.style.background = getAvatarColor(contact.contact_id);

    document.getElementById('dossierDob').innerText = contact.date_of_birth || 'Not Specified';
    document.getElementById('dossierGender').innerText = contact.gender === 'M' ? 'Male (M)' : (contact.gender === 'F' ? 'Female (F)' : 'Other');
    document.getElementById('dossierOrg').innerText = org ? `${org.organization_name} (${org.city}, ${org.state})` : 'Independent / Unaffiliated';

    // Groups
    const groupContainer = document.getElementById('dossierGroups');
    if (contact.group_ids && contact.group_ids.length > 0) {
        groupContainer.innerHTML = contact.group_ids.map(gid => {
            const g = appData.contact_groups.find(x => x.group_id === gid);
            return g ? `<span class="chip">${escapeHtml(g.group_name)}</span>` : '';
        }).join('');
    } else {
        groupContainer.innerHTML = '<span class="text-muted" style="font-size:0.8rem">No group memberships</span>';
    }

    // Phones
    const phonesContainer = document.getElementById('dossierPhones');
    if (contact.phones && contact.phones.length > 0) {
        phonesContainer.innerHTML = contact.phones.map(p => `
            <div class="channel-item">
                <span><strong>${escapeHtml(p.phone_number)}</strong></span>
                <span class="channel-badge">${escapeHtml(p.phone_type)}${p.is_primary ? ' • Primary' : ''}</span>
            </div>
        `).join('');
    } else {
        phonesContainer.innerHTML = '<span class="text-muted" style="font-size:0.8rem">No phone numbers recorded</span>';
    }

    // Emails
    const emailsContainer = document.getElementById('dossierEmails');
    if (contact.emails && contact.emails.length > 0) {
        emailsContainer.innerHTML = contact.emails.map(e => `
            <div class="channel-item">
                <span><strong>${escapeHtml(e.email_address)}</strong></span>
                <span class="channel-badge">${escapeHtml(e.email_type)}${e.is_primary ? ' • Primary' : ''}</span>
            </div>
        `).join('');
    } else {
        emailsContainer.innerHTML = '<span class="text-muted" style="font-size:0.8rem">No email addresses recorded</span>';
    }

    // Addresses
    const addrContainer = document.getElementById('dossierAddresses');
    if (contact.addresses && contact.addresses.length > 0) {
        addrContainer.innerHTML = contact.addresses.map(a => `
            <div class="channel-item">
                <div>
                    <div><strong>${escapeHtml(a.house_no ? a.house_no + ' ' : '')}${escapeHtml(a.street || '')}</strong></div>
                    <div style="font-size:0.75rem; color:var(--text-muted);">${escapeHtml(a.city)}, ${escapeHtml(a.state)} ${escapeHtml(a.postal_code || '')}, ${escapeHtml(a.country || 'USA')}</div>
                </div>
                <span class="channel-badge">${escapeHtml(a.address_type)}</span>
            </div>
        `).join('');
    } else {
        addrContainer.innerHTML = '<span class="text-muted" style="font-size:0.8rem">No physical addresses on record</span>';
    }

    // Interactions
    const interactionsContainer = document.getElementById('dossierInteractions');
    if (contact.interactions && contact.interactions.length > 0) {
        interactionsContainer.innerHTML = contact.interactions.map(i => `
            <div class="timeline-item">
                <div class="timeline-header">
                    <span style="color:var(--accent-blue); font-weight:600;">${escapeHtml(i.interaction_type)}</span>
                    <span>${escapeHtml(i.interaction_date)}</span>
                </div>
                <div style="font-size:0.85rem; color:var(--text-primary);">${escapeHtml(i.description)}</div>
            </div>
        `).join('');
    } else {
        interactionsContainer.innerHTML = '<span class="text-muted" style="font-size:0.8rem">No communications logged yet.</span>';
    }

    // Notes
    const notesContainer = document.getElementById('dossierNotes');
    if (contact.notes && contact.notes.length > 0) {
        notesContainer.innerHTML = contact.notes.map(n => `
            <div class="note-item">
                <div class="timeline-header">
                    <span style="color:var(--accent-emerald); font-weight:600;">Dossier Entry</span>
                    <span>${escapeHtml(n.created_at || 'Recent')}</span>
                </div>
                <div style="font-size:0.85rem; color:var(--text-primary);">${escapeHtml(n.note_text)}</div>
            </div>
        `).join('');
    } else {
        notesContainer.innerHTML = '<span class="text-muted" style="font-size:0.8rem">No notes entered for this contact.</span>';
    }

    openModal('dossierModal');
}

// -----------------------------------------------------------------------------
// Add & Edit Contact Form
// -----------------------------------------------------------------------------

function openContactFormModal(contactId = null) {
    const title = document.getElementById('contactFormTitle');
    const formId = document.getElementById('formContactId');
    const firstName = document.getElementById('formFirstName');
    const lastName = document.getElementById('formLastName');
    const jobTitle = document.getElementById('formJobTitle');
    const orgSelect = document.getElementById('formOrg');
    const dob = document.getElementById('formDob');
    const gender = document.getElementById('formGender');
    const phone = document.getElementById('formPhone');
    const email = document.getElementById('formEmail');
    const city = document.getElementById('formCity');
    const state = document.getElementById('formState');

    // Uncheck all groups
    document.querySelectorAll('input[name="contactGroups"]').forEach(cb => cb.checked = false);

    if (contactId) {
        const contact = appData.contacts.find(c => c.contact_id === contactId);
        if (!contact) return;

        title.innerText = `Edit Contact #${contact.contact_id}`;
        formId.value = contact.contact_id;
        firstName.value = contact.first_name || '';
        lastName.value = contact.last_name || '';
        jobTitle.value = contact.job_title || '';
        orgSelect.value = contact.organization_id !== null ? String(contact.organization_id) : '';
        dob.value = contact.date_of_birth || '';
        gender.value = contact.gender || 'Other';

        const pPhone = (contact.phones || []).find(p => p.is_primary) || (contact.phones || [])[0];
        phone.value = pPhone ? pPhone.phone_number : '';

        const pEmail = (contact.emails || []).find(e => e.is_primary) || (contact.emails || [])[0];
        email.value = pEmail ? pEmail.email_address : '';

        const pAddr = (contact.addresses || [])[0];
        city.value = pAddr ? pAddr.city : '';
        state.value = pAddr ? pAddr.state : '';

        if (contact.group_ids) {
            contact.group_ids.forEach(gid => {
                const cb = document.querySelector(`input[name="contactGroups"][value="${gid}"]`);
                if (cb) cb.checked = true;
            });
        }
    } else {
        title.innerText = 'Create New Contact';
        formId.value = '';
        firstName.value = '';
        lastName.value = '';
        jobTitle.value = '';
        orgSelect.value = '';
        dob.value = '';
        gender.value = 'Other';
        phone.value = '';
        email.value = '';
        city.value = '';
        state.value = '';
    }

    openModal('contactFormModal');
}

function handleSaveContact(e) {
    e.preventDefault();

    const formId = document.getElementById('formContactId').value;
    const firstName = document.getElementById('formFirstName').value.trim();
    const lastName = document.getElementById('formLastName').value.trim();
    const jobTitle = document.getElementById('formJobTitle').value.trim();
    const orgVal = document.getElementById('formOrg').value;
    const dob = document.getElementById('formDob').value;
    const gender = document.getElementById('formGender').value;
    const phoneVal = document.getElementById('formPhone').value.trim();
    const emailVal = document.getElementById('formEmail').value.trim();
    const cityVal = document.getElementById('formCity').value.trim();
    const stateVal = document.getElementById('formState').value.trim();

    const selectedGroups = Array.from(document.querySelectorAll('input[name="contactGroups"]:checked'))
        .map(cb => parseInt(cb.value, 10));

    const orgId = orgVal ? parseInt(orgVal, 10) : null;

    if (formId) {
        // Edit existing
        const contact = appData.contacts.find(c => c.contact_id === parseInt(formId, 10));
        if (contact) {
            contact.first_name = firstName;
            contact.last_name = lastName;
            contact.job_title = jobTitle;
            contact.organization_id = orgId;
            contact.date_of_birth = dob || null;
            contact.gender = gender;
            contact.group_ids = selectedGroups;

            // Update Phone
            if (phoneVal) {
                if (!contact.phones) contact.phones = [];
                const primary = contact.phones.find(p => p.is_primary) || contact.phones[0];
                if (primary) {
                    primary.phone_number = phoneVal;
                } else {
                    contact.phones.push({ phone_id: Date.now(), phone_number: phoneVal, phone_type: 'Work', is_primary: true });
                }
            }

            // Update Email
            if (emailVal) {
                if (!contact.emails) contact.emails = [];
                const primary = contact.emails.find(e => e.is_primary) || contact.emails[0];
                if (primary) {
                    primary.email_address = emailVal;
                } else {
                    contact.emails.push({ email_id: Date.now(), email_address: emailVal, email_type: 'Work', is_primary: true });
                }
            }

            // Update Address
            if (cityVal || stateVal) {
                if (!contact.addresses) contact.addresses = [];
                if (contact.addresses.length > 0) {
                    contact.addresses[0].city = cityVal || 'San Francisco';
                    contact.addresses[0].state = stateVal || 'California';
                } else {
                    contact.addresses.push({ address_id: Date.now(), address_type: 'Home', city: cityVal || 'San Francisco', state: stateVal || 'California', country: 'USA' });
                }
            }

            saveData();
            showToast(`Contact ${firstName} ${lastName} updated successfully.`, 'success');
        }
    } else {
        // Create new
        const newId = appData.contacts.length > 0 ? Math.max(...appData.contacts.map(c => c.contact_id)) + 1 : 1;
        const newContact = {
            contact_id: newId,
            first_name: firstName,
            last_name: lastName,
            job_title: jobTitle,
            organization_id: orgId,
            date_of_birth: dob || null,
            gender: gender,
            group_ids: selectedGroups,
            phones: phoneVal ? [{ phone_id: Date.now(), phone_number: phoneVal, phone_type: 'Work', is_primary: true }] : [],
            emails: emailVal ? [{ email_id: Date.now(), email_address: emailVal, email_type: 'Work', is_primary: true }] : [],
            addresses: (cityVal || stateVal) ? [{ address_id: Date.now(), address_type: 'Home', city: cityVal || 'San Francisco', state: stateVal || 'California', country: 'USA' }] : [],
            notes: [],
            interactions: []
        };

        appData.contacts.unshift(newContact);
        saveData();
        showToast(`New contact ${firstName} ${lastName} created successfully.`, 'success');
    }

    closeModal('contactFormModal');
    populateFilterDropdowns();
    renderAll();
}

function deleteContact(contactId) {
    const contact = appData.contacts.find(c => c.contact_id === contactId);
    if (!contact) return;

    if (confirm(`Are you sure you want to delete ${contact.first_name} ${contact.last_name}? This CASCADE deletes associated phones, emails, notes, and interactions.`)) {
        appData.contacts = appData.contacts.filter(c => c.contact_id !== contactId);
        saveData();
        renderAll();
        showToast(`Contact #${contactId} deleted from database.`, 'info');
        if (activeDossierId === contactId) {
            closeModal('dossierModal');
        }
    }
}

// -----------------------------------------------------------------------------
// Log Interaction & Note Handlers
// -----------------------------------------------------------------------------

function handleSaveInteraction(e) {
    e.preventDefault();
    const contactId = parseInt(document.getElementById('interactionContactId').value, 10);
    const type = document.getElementById('interactionType').value;
    const dateVal = document.getElementById('interactionDate').value;
    const desc = document.getElementById('interactionDesc').value.trim();

    const contact = appData.contacts.find(c => c.contact_id === contactId);
    if (!contact) return;

    if (!contact.interactions) contact.interactions = [];
    contact.interactions.unshift({
        interaction_id: Date.now(),
        interaction_type: type,
        interaction_date: dateVal.replace('T', ' '),
        description: desc
    });

    saveData();
    closeModal('interactionModal');
    openDossier(contactId);
    renderStats();
    showToast(`Logged ${type} interaction for ${contact.first_name}.`, 'success');
}

function handleSaveNote(e) {
    e.preventDefault();
    const contactId = parseInt(document.getElementById('noteContactId').value, 10);
    const noteText = document.getElementById('noteText').value.trim();

    const contact = appData.contacts.find(c => c.contact_id === contactId);
    if (!contact) return;

    if (!contact.notes) contact.notes = [];
    const today = new Date().toISOString().slice(0, 10);
    contact.notes.unshift({
        note_id: Date.now(),
        note_text: noteText,
        created_at: today
    });

    saveData();
    closeModal('noteModal');
    openDossier(contactId);
    showToast(`Note added to dossier of ${contact.first_name}.`, 'success');
}

// -----------------------------------------------------------------------------
// Organizations & Groups Views
// -----------------------------------------------------------------------------

function renderOrganizations() {
    const grid = document.getElementById('organizationsGrid');
    grid.innerHTML = appData.organizations.map(org => {
        const affiliatedContacts = appData.contacts.filter(c => c.organization_id === org.organization_id);
        const contactPills = affiliatedContacts.slice(0, 4).map(c => `
            <span class="chip" onclick="openDossier(${c.contact_id})" style="cursor:pointer;" title="View Dossier">
                ${escapeHtml(c.first_name + ' ' + c.last_name)}
            </span>
        `).join('');

        return `
            <div class="org-card">
                <div style="display:flex; justify-content:space-between; align-items:flex-start;">
                    <div>
                        <h3 class="org-card-title">${escapeHtml(org.organization_name)}</h3>
                        <div class="org-meta">
                            <span class="badge-industry">${escapeHtml(org.industry)}</span>
                            <span>${escapeHtml(org.city)}, ${escapeHtml(org.state)}</span>
                        </div>
                    </div>
                    <span class="badge-dbms">ID: #${org.organization_id}</span>
                </div>

                <div style="margin-top:1rem; padding-top:0.75rem; border-top:1px solid var(--border-subtle);">
                    <div style="font-size:0.78rem; color:var(--text-muted); margin-bottom:0.5rem;">
                        <strong>${affiliatedContacts.length}</strong> Affiliated Contacts
                    </div>
                    <div class="chips-container">${contactPills || '<span class="text-muted" style="font-size:0.75rem;">No contacts linked</span>'}</div>
                </div>
            </div>
        `;
    }).join('');
}

function renderGroups() {
    const grid = document.getElementById('groupsGrid');
    grid.innerHTML = appData.contact_groups.map(group => {
        const members = appData.contacts.filter(c => c.group_ids && c.group_ids.includes(group.group_id));
        const memberChips = members.slice(0, 5).map(c => `
            <span class="chip" onclick="openDossier(${c.contact_id})" style="cursor:pointer;" title="View Dossier">
                ${escapeHtml(c.first_name + ' ' + c.last_name)}
            </span>
        `).join('');

        return `
            <div class="group-card">
                <div style="display:flex; justify-content:space-between; align-items:flex-start;">
                    <div>
                        <h3 class="group-card-title">${escapeHtml(group.group_name)}</h3>
                        <p style="font-size:0.82rem; color:var(--text-muted); margin-bottom:0.75rem;">${escapeHtml(group.description)}</p>
                    </div>
                    <span class="badge-dbms">ID: #${group.group_id}</span>
                </div>

                <div style="padding-top:0.75rem; border-top:1px solid var(--border-subtle);">
                    <div style="font-size:0.78rem; color:var(--text-muted); margin-bottom:0.5rem;">
                        <strong>${members.length}</strong> Enrolled Members
                    </div>
                    <div class="chips-container">${memberChips || '<span class="text-muted" style="font-size:0.75rem;">No members enrolled</span>'}</div>
                </div>
            </div>
        `;
    }).join('');
}

// -----------------------------------------------------------------------------
// Analytics
// -----------------------------------------------------------------------------

function renderAnalytics() {
    // 1. Industry Breakdown
    const indCounts = {};
    appData.contacts.forEach(c => {
        if (c.organization_id) {
            const org = appData.organizations.find(o => o.organization_id === c.organization_id);
            if (org) {
                indCounts[org.industry] = (indCounts[org.industry] || 0) + 1;
            }
        } else {
            indCounts['Independent'] = (indCounts['Independent'] || 0) + 1;
        }
    });

    const maxInd = Math.max(...Object.values(indCounts), 1);
    document.getElementById('chartIndustry').innerHTML = Object.entries(indCounts).map(([ind, count]) => {
        const pct = Math.round((count / maxInd) * 100);
        return `
            <div class="chart-bar-row">
                <div class="chart-bar-header">
                    <span>${escapeHtml(ind)}</span>
                    <span><strong>${count}</strong> contacts</span>
                </div>
                <div class="chart-bar-bg">
                    <div class="chart-bar-fill" style="width: ${pct}%"></div>
                </div>
            </div>
        `;
    }).join('');

    // 2. Interactions by Type
    const intCounts = { 'Call': 0, 'Meeting': 0, 'Email': 0, 'Video Conference': 0, 'Message': 0 };
    appData.contacts.forEach(c => {
        (c.interactions || []).forEach(i => {
            intCounts[i.interaction_type] = (intCounts[i.interaction_type] || 0) + 1;
        });
    });

    const maxInt = Math.max(...Object.values(intCounts), 1);
    document.getElementById('chartInteractions').innerHTML = Object.entries(intCounts).map(([type, count]) => {
        const pct = Math.round((count / maxInt) * 100);
        return `
            <div class="chart-bar-row">
                <div class="chart-bar-header">
                    <span>${escapeHtml(type)}</span>
                    <span><strong>${count}</strong> logged</span>
                </div>
                <div class="chart-bar-bg">
                    <div class="chart-bar-fill" style="width: ${pct}%; background: linear-gradient(90deg, #f59e0b, #ef4444);"></div>
                </div>
            </div>
        `;
    }).join('');

    // 3. Geographic Distribution
    const cityCounts = {};
    appData.contacts.forEach(c => {
        (c.addresses || []).forEach(a => {
            if (a.city) cityCounts[a.city] = (cityCounts[a.city] || 0) + 1;
        });
    });

    const maxCity = Math.max(...Object.values(cityCounts), 1);
    document.getElementById('chartCities').innerHTML = Object.entries(cityCounts).map(([city, count]) => {
        const pct = Math.round((count / maxCity) * 100);
        return `
            <div class="chart-bar-row">
                <div class="chart-bar-header">
                    <span>${escapeHtml(city)}</span>
                    <span><strong>${count}</strong> residents</span>
                </div>
                <div class="chart-bar-bg">
                    <div class="chart-bar-fill" style="width: ${pct}%; background: linear-gradient(90deg, #10b981, #06b6d4);"></div>
                </div>
            </div>
        `;
    }).join('');

    // 4. Gender Representation
    let mCount = 0, fCount = 0, oCount = 0;
    appData.contacts.forEach(c => {
        if (c.gender === 'M') mCount++;
        else if (c.gender === 'F') fCount++;
        else oCount++;
    });

    const total = appData.contacts.length || 1;
    const mPct = Math.round((mCount / total) * 100);
    const fPct = Math.round((fCount / total) * 100);
    const oPct = 100 - mPct - fPct;

    document.getElementById('chartGender').innerHTML = `
        <div class="distribution-pill-row">
            <div style="width:${mPct}%; background:#3b82f6;" title="Male ${mPct}%"></div>
            <div style="width:${fPct}%; background:#ec4899;" title="Female ${fPct}%"></div>
            <div style="width:${oPct}%; background:#8b5cf6;" title="Other ${oPct}%"></div>
        </div>
        <div style="display:flex; justify-content:space-around; font-size:0.85rem; margin-top:0.5rem;">
            <span style="color:#60a5fa;"><strong>${mCount}</strong> Male (${mPct}%)</span>
            <span style="color:#f472b6;"><strong>${fCount}</strong> Female (${fPct}%)</span>
            <span style="color:#c084fc;"><strong>${oCount}</strong> Other (${oPct}%)</span>
        </div>
    `;
}

// -----------------------------------------------------------------------------
// SQL Export Generation
// -----------------------------------------------------------------------------

function openSqlExportModal() {
    let sql = `-- =============================================================================\n`;
    sql += `-- ContactHub SQL Sync Export\n`;
    sql += `-- Generated on: ${new Date().toISOString()}\n`;
    sql += `-- Target DBMS: MySQL 8.x\n`;
    sql += `-- =============================================================================\n\n`;
    sql += `USE contact_management_system;\n\n`;

    // Contacts
    sql += `-- 1. Insert Contacts\n`;
    appData.contacts.forEach(c => {
        const orgVal = c.organization_id !== null ? c.organization_id : 'NULL';
        const dobVal = c.date_of_birth ? `'${c.date_of_birth}'` : 'NULL';
        const jobVal = c.job_title ? `'${escapeSql(c.job_title)}'` : 'NULL';
        sql += `INSERT INTO contacts (contact_id, first_name, last_name, date_of_birth, gender, job_title, organization_id) VALUES (${c.contact_id}, '${escapeSql(c.first_name)}', '${escapeSql(c.last_name)}', ${dobVal}, '${c.gender || 'Other'}', ${jobVal}, ${orgVal}) ON DUPLICATE KEY UPDATE first_name=VALUES(first_name), last_name=VALUES(last_name), job_title=VALUES(job_title);\n`;
    });

    sql += `\n-- 2. Insert Phones\n`;
    appData.contacts.forEach(c => {
        (c.phones || []).forEach(p => {
            sql += `INSERT INTO phones (contact_id, phone_number, phone_type, is_primary) VALUES (${c.contact_id}, '${escapeSql(p.phone_number)}', '${p.phone_type}', ${p.is_primary ? 'TRUE' : 'FALSE'});\n`;
        });
    });

    sql += `\n-- 3. Insert Emails\n`;
    appData.contacts.forEach(c => {
        (c.emails || []).forEach(e => {
            sql += `INSERT INTO emails (contact_id, email_address, email_type, is_primary) VALUES (${c.contact_id}, '${escapeSql(e.email_address)}', '${e.email_type}', ${e.is_primary ? 'TRUE' : 'FALSE'});\n`;
        });
    });

    document.getElementById('sqlExportContent').value = sql;
    openModal('sqlModal');
}

function copySqlExport() {
    const text = document.getElementById('sqlExportContent').value;
    navigator.clipboard.writeText(text).then(() => {
        showToast('SQL statements copied to clipboard!', 'success');
    });
}

function copySampleQuery() {
    const query = `SELECT * FROM v_contact_directory;`;
    navigator.clipboard.writeText(query).then(() => {
        showToast('Query copied to clipboard!', 'info');
    });
}

// -----------------------------------------------------------------------------
// UI Helpers & Utilities
// -----------------------------------------------------------------------------

function openModal(modalId) {
    const m = document.getElementById(modalId);
    if (m) m.classList.add('open');
}

function closeModal(modalId) {
    const m = document.getElementById(modalId);
    if (m) m.classList.remove('open');
}

function showToast(message, type = 'info') {
    const container = document.getElementById('toastContainer');
    const toast = document.createElement('div');
    toast.className = `toast toast-${type}`;
    toast.innerText = message;
    container.appendChild(toast);

    setTimeout(() => {
        toast.style.opacity = '0';
        toast.style.transition = 'opacity 0.3s ease';
        setTimeout(() => toast.remove(), 300);
    }, 3000);
}

function escapeHtml(str) {
    if (!str) return '';
    return String(str)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&#039;');
}

function escapeSql(str) {
    if (!str) return '';
    return String(str).replace(/'/g, "''");
}

// Start application when DOM is ready
document.addEventListener('DOMContentLoaded', initApp);
