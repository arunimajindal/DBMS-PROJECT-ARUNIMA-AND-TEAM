/* ========== SIMULATED DATABASE (mirrors PL/SQL sample data) ========== */

const DB = {
    departments: [
        { dept_id: 1, dept_name: 'Cardiology' },
        { dept_id: 2, dept_name: 'Neurology' },
        { dept_id: 3, dept_name: 'Orthopedics' },
        { dept_id: 4, dept_name: 'Pediatrics' },
        { dept_id: 5, dept_name: 'General Surgery' }
    ],
    doctors: [
        { doc_id: 1, name: 'Dr. Anil Sharma', specialization: 'Cardiologist', dept_id: 1 },
        { doc_id: 2, name: 'Dr. Priya Verma', specialization: 'Neurologist', dept_id: 2 },
        { doc_id: 3, name: 'Dr. Rajesh Kumar', specialization: 'Orthopedic Surgeon', dept_id: 3 },
        { doc_id: 4, name: 'Dr. Sneha Reddy', specialization: 'Pediatrician', dept_id: 4 },
        { doc_id: 5, name: 'Dr. Vikram Singh', specialization: 'General Surgeon', dept_id: 5 }
    ],
    patients: [
        { pat_id: 1, name: 'Ravi Patel', dob: '1985-03-15', blood_group: 'A+', gender: 'M' },
        { pat_id: 2, name: 'Meena Iyer', dob: '1990-07-22', blood_group: 'B+', gender: 'F' },
        { pat_id: 3, name: 'Arjun Nair', dob: '1978-11-05', blood_group: 'O-', gender: 'M' },
        { pat_id: 4, name: 'Divya Menon', dob: '2000-01-30', blood_group: 'AB+', gender: 'F' },
        { pat_id: 5, name: 'Suresh Gupta', dob: '1965-09-12', blood_group: 'O+', gender: 'M' }
    ],
    rooms: [
        { room_id: 1, room_type: 'ICU', is_available: 'N' },
        { room_id: 2, room_type: 'General Ward', is_available: 'N' },
        { room_id: 3, room_type: 'Private Suite', is_available: 'N' },
        { room_id: 4, room_type: 'Operation Theatre', is_available: 'N' },
        { room_id: 5, room_type: 'Emergency Bay', is_available: 'N' }
    ],
    ambulances: [
        { amb_id: 1, vehicle_no: 'KA-01-AB-1234', status: 'Dispatched' },
        { amb_id: 2, vehicle_no: 'KA-01-CD-5678', status: 'Dispatched' },
        { amb_id: 3, vehicle_no: 'KA-02-EF-9012', status: 'Dispatched' },
        { amb_id: 4, vehicle_no: 'KA-02-GH-3456', status: 'Dispatched' },
        { amb_id: 5, vehicle_no: 'KA-03-IJ-7890', status: 'Dispatched' }
    ],
    emergencies: [
        { case_id: 1, pat_id: 1, amb_id: 1, case_time: '2026-05-03T09:15:00', severity: 'Critical', status: 'Open' },
        { case_id: 2, pat_id: 2, amb_id: 2, case_time: '2026-05-03T10:30:00', severity: 'High', status: 'Open' },
        { case_id: 3, pat_id: 3, amb_id: 3, case_time: '2026-05-03T11:45:00', severity: 'Medium', status: 'Open' },
        { case_id: 4, pat_id: 4, amb_id: 4, case_time: '2026-05-03T12:00:00', severity: 'Low', status: 'Open' },
        { case_id: 5, pat_id: 5, amb_id: 5, case_time: '2026-05-03T13:20:00', severity: 'Critical', status: 'Open' }
    ],
    treatments: [
        { treat_id: 1, pat_id: 1, doc_id: 1, room_id: 1, diagnosis: 'Acute Myocardial Infarction', treat_date: '2026-05-03' },
        { treat_id: 2, pat_id: 2, doc_id: 2, room_id: 2, diagnosis: 'Migraine with Aura', treat_date: '2026-05-03' },
        { treat_id: 3, pat_id: 3, doc_id: 3, room_id: 3, diagnosis: 'Fractured Femur', treat_date: '2026-05-03' },
        { treat_id: 4, pat_id: 4, doc_id: 4, room_id: 4, diagnosis: 'Acute Bronchitis', treat_date: '2026-05-03' },
        { treat_id: 5, pat_id: 5, doc_id: 5, room_id: 5, diagnosis: 'Appendicitis', treat_date: '2026-05-03' }
    ],
    emergency_log: [
        { log_id: 1, case_id: 1, log_time: '2026-05-03T09:15:01', update_note: 'Emergency case opened. Ambulance dispatched. Severity: Critical' },
        { log_id: 2, case_id: 2, log_time: '2026-05-03T10:30:01', update_note: 'Emergency case opened. Ambulance dispatched. Severity: High' },
        { log_id: 3, case_id: 3, log_time: '2026-05-03T11:45:01', update_note: 'Emergency case opened. Ambulance dispatched. Severity: Medium' },
        { log_id: 4, case_id: 4, log_time: '2026-05-03T12:00:01', update_note: 'Emergency case opened. Ambulance dispatched. Severity: Low' },
        { log_id: 5, case_id: 5, log_time: '2026-05-03T13:20:01', update_note: 'Emergency case opened. Ambulance dispatched. Severity: Critical' }
    ]
};

let nextIds = { pat: 6, doc: 6, case: 6, treat: 6, log: 6 };

/* ========== HELPERS ========== */

function getPatientName(id) { const p = DB.patients.find(p => p.pat_id === id); return p ? p.name : 'Unknown'; }
function getDoctorName(id) { const d = DB.doctors.find(d => d.doc_id === id); return d ? d.name : 'Unknown'; }
function getRoomType(id) { const r = DB.rooms.find(r => r.room_id === id); return r ? r.room_type : 'Unknown'; }
function getAmbulanceNo(id) { const a = DB.ambulances.find(a => a.amb_id === id); return a ? a.vehicle_no : 'Unknown'; }
function getDeptName(id) { const d = DB.departments.find(d => d.dept_id === id); return d ? d.dept_name : 'Unknown'; }

function formatDate(d) { return new Date(d).toLocaleDateString('en-IN', { day: '2-digit', month: 'short', year: 'numeric' }); }
function formatTime(t) { return new Date(t).toLocaleString('en-IN', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' }); }

function severityClass(s) { return 'severity-' + s.toLowerCase(); }

function showToast(msg, type = 'success') {
    const container = document.getElementById('toast-container');
    const toast = document.createElement('div');
    toast.className = 'toast ' + type;
    toast.textContent = msg;
    container.appendChild(toast);
    setTimeout(() => { toast.style.opacity = '0'; setTimeout(() => toast.remove(), 300); }, 3000);
}

/* ========== NAVIGATION ========== */

const navItems = document.querySelectorAll('.nav-item');
const sections = document.querySelectorAll('.section');
const pageTitle = document.getElementById('page-title');

navItems.forEach(item => {
    item.addEventListener('click', e => {
        e.preventDefault();
        const target = item.dataset.section;
        navItems.forEach(n => n.classList.remove('active'));
        item.classList.add('active');
        sections.forEach(s => { s.classList.remove('active'); });
        document.getElementById('section-' + target).classList.add('active');
        pageTitle.textContent = item.querySelector('.nav-label').textContent;
        document.getElementById('sidebar').classList.remove('open');
        refreshSection(target);
    });
});

document.getElementById('menu-toggle').addEventListener('click', () => {
    document.getElementById('sidebar').classList.toggle('open');
});

function refreshSection(name) {
    switch (name) {
        case 'dashboard': renderDashboard(); break;
        case 'patients': renderPatients(); break;
        case 'doctors': renderDoctors(); break;
        case 'rooms': renderRooms(); break;
        case 'ambulances': renderAmbulances(); break;
        case 'emergencies': renderEmergencies(); break;
        case 'treatments': renderTreatments(); break;
    }
}

/* ========== DASHBOARD ========== */

function renderDashboard() {
    document.getElementById('total-patients').textContent = DB.patients.length;
    document.getElementById('total-doctors').textContent = DB.doctors.length;
    document.getElementById('available-rooms').textContent = DB.rooms.filter(r => r.is_available === 'Y').length;
    document.getElementById('open-emergencies').textContent = DB.emergencies.filter(e => e.status === 'Open').length;

    const tbody = document.querySelector('#table-recent-emergencies tbody');
    tbody.innerHTML = DB.emergencies.map(ec => `
        <tr>
            <td>#${ec.case_id}</td>
            <td>${getPatientName(ec.pat_id)}</td>
            <td>${getAmbulanceNo(ec.amb_id)}</td>
            <td><span class="${severityClass(ec.severity)}">${ec.severity}</span></td>
            <td><span class="badge ${ec.status === 'Open' ? 'badge-red' : 'badge-green'}">${ec.status}</span></td>
            <td>${formatTime(ec.case_time)}</td>
        </tr>
    `).join('');

    const roomGrid = document.getElementById('room-grid');
    roomGrid.innerHTML = DB.rooms.map(r => `
        <div class="room-tile ${r.is_available === 'Y' ? 'available' : 'occupied'}">
            <span class="room-number">${r.room_id}</span>
            <span class="room-type">${r.room_type}</span>
            <span class="room-status-label">${r.is_available === 'Y' ? 'Free' : 'In Use'}</span>
        </div>
    `).join('');

    const ambList = document.getElementById('ambulance-list');
    ambList.innerHTML = DB.ambulances.map(a => `
        <div class="ambulance-item">
            <span class="amb-icon">🚑</span>
            <div class="amb-info">
                <div class="amb-vehicle">${a.vehicle_no}</div>
                <div class="amb-status"><span class="badge ${a.status === 'Available' ? 'badge-green' : 'badge-yellow'}">${a.status}</span></div>
            </div>
        </div>
    `).join('');
}

/* ========== PATIENTS ========== */

function renderPatients() {
    const tbody = document.querySelector('#table-patients tbody');
    tbody.innerHTML = DB.patients.map(p => `
        <tr>
            <td>${p.pat_id}</td>
            <td>${p.name}</td>
            <td>${formatDate(p.dob)}</td>
            <td><span class="badge badge-blue">${p.blood_group}</span></td>
            <td>${p.gender === 'M' ? '♂ Male' : '♀ Female'}</td>
            <td><button class="btn btn-ghost btn-sm" onclick="viewPatientHistory(${p.pat_id})">📋 History</button></td>
        </tr>
    `).join('');
}

function viewPatientHistory(patId) {
    const treats = DB.treatments.filter(t => t.pat_id === patId);
    const patName = getPatientName(patId);
    openModal('Treatment History — ' + patName, treats.length === 0
        ? '<p style="color:var(--text-muted)">No treatments found.</p>'
        : '<table class="data-table"><thead><tr><th>Doctor</th><th>Room</th><th>Diagnosis</th><th>Date</th></tr></thead><tbody>'
          + treats.map(t => `<tr><td>${getDoctorName(t.doc_id)}</td><td>${getRoomType(t.room_id)}</td><td>${t.diagnosis}</td><td>${formatDate(t.treat_date)}</td></tr>`).join('')
          + '</tbody></table>', true);
}

/* ========== DOCTORS ========== */

const avatarColors = ['#6366f1','#22c55e','#ef4444','#eab308','#3b82f6'];

function renderDoctors() {
    const container = document.getElementById('doctor-cards');
    container.innerHTML = DB.doctors.map((d, i) => {
        const count = DB.treatments.filter(t => t.doc_id === d.doc_id).length;
        const initial = d.name.replace('Dr. ', '').charAt(0);
        return `
        <div class="doctor-card">
            <div class="doctor-card-top">
                <div class="doctor-avatar" style="background:${avatarColors[i % 5]}">${initial}</div>
                <div>
                    <h3>${d.name}</h3>
                    <p>${d.specialization}</p>
                </div>
            </div>
            <div class="doctor-meta">
                <div class="doctor-meta-item"><span class="meta-value">${count}</span><span class="meta-label">Treatments</span></div>
                <div class="doctor-meta-item"><span class="meta-value">${getDeptName(d.dept_id)}</span><span class="meta-label">Department</span></div>
            </div>
        </div>`;
    }).join('');
}

/* ========== ROOMS ========== */

const roomIcons = { 'ICU': '🫀', 'General Ward': '🏥', 'Private Suite': '🛋️', 'Operation Theatre': '⚕️', 'Emergency Bay': '🚨' };

function renderRooms() {
    const grid = document.getElementById('room-management-grid');
    grid.innerHTML = DB.rooms.map(r => `
        <div class="room-mgmt-card">
            <div class="room-icon">${roomIcons[r.room_type] || '🛏️'}</div>
            <div class="room-name">Room #${r.room_id}</div>
            <div class="room-type-label">${r.room_type}</div>
            <div class="room-status-tag">
                <span class="badge ${r.is_available === 'Y' ? 'badge-green' : 'badge-red'}">${r.is_available === 'Y' ? 'Available' : 'Occupied'}</span>
            </div>
        </div>
    `).join('');
}

/* ========== AMBULANCES ========== */

function renderAmbulances() {
    const grid = document.getElementById('ambulance-fleet-grid');
    grid.innerHTML = DB.ambulances.map(a => `
        <div class="amb-fleet-card">
            <div class="amb-big-icon">🚑</div>
            <div class="amb-details">
                <h3>${a.vehicle_no}</h3>
                <p>Ambulance #${a.amb_id}</p>
            </div>
            <span class="badge ${a.status === 'Available' ? 'badge-green' : 'badge-yellow'}">${a.status}</span>
        </div>
    `).join('');
}

/* ========== EMERGENCIES ========== */

function renderEmergencies() {
    const tbody = document.querySelector('#table-emergencies tbody');
    tbody.innerHTML = DB.emergencies.map(ec => `
        <tr>
            <td>#${ec.case_id}</td>
            <td>${getPatientName(ec.pat_id)}</td>
            <td>${getAmbulanceNo(ec.amb_id)}</td>
            <td><span class="${severityClass(ec.severity)}">${ec.severity}</span></td>
            <td><span class="badge ${ec.status === 'Open' ? 'badge-red' : 'badge-green'}">${ec.status}</span></td>
            <td>${formatTime(ec.case_time)}</td>
            <td>${ec.status === 'Open' ? `<button class="btn btn-sm btn-danger" onclick="closeEmergencyCase(${ec.case_id})">Close</button>` : '—'}</td>
        </tr>
    `).join('');

    const logTbody = document.querySelector('#table-emergency-log tbody');
    logTbody.innerHTML = DB.emergency_log.map(l => `
        <tr>
            <td>${l.log_id}</td>
            <td>#${l.case_id}</td>
            <td>${formatTime(l.log_time)}</td>
            <td>${l.update_note}</td>
        </tr>
    `).join('');
}

function closeEmergencyCase(caseId) {
    const ec = DB.emergencies.find(e => e.case_id === caseId);
    if (!ec) return;
    ec.status = 'Closed';
    const amb = DB.ambulances.find(a => a.amb_id === ec.amb_id);
    if (amb) amb.status = 'Available';
    DB.emergency_log.push({
        log_id: nextIds.log++,
        case_id: caseId,
        log_time: new Date().toISOString(),
        update_note: 'Emergency case closed. Ambulance released.'
    });
    showToast('Emergency case #' + caseId + ' closed successfully.');
    renderEmergencies();
    renderDashboard();
}

/* ========== TREATMENTS ========== */

function renderTreatments() {
    const tbody = document.querySelector('#table-treatments tbody');
    tbody.innerHTML = DB.treatments.map(t => `
        <tr>
            <td>${t.treat_id}</td>
            <td>${getPatientName(t.pat_id)}</td>
            <td>${getDoctorName(t.doc_id)}</td>
            <td>${getRoomType(t.room_id)}</td>
            <td>${t.diagnosis}</td>
            <td>${formatDate(t.treat_date)}</td>
        </tr>
    `).join('');
}

/* ========== MODAL ========== */

const modalOverlay = document.getElementById('modal-overlay');
const modalTitle = document.getElementById('modal-title');
const modalBody = document.getElementById('modal-body');
const modalSubmit = document.getElementById('modal-submit');
let currentModalAction = null;

function openModal(title, bodyHTML, readOnly = false) {
    modalTitle.textContent = title;
    modalBody.innerHTML = bodyHTML;
    modalSubmit.style.display = readOnly ? 'none' : '';
    modalOverlay.classList.add('active');
}

function closeModal() { modalOverlay.classList.remove('active'); currentModalAction = null; }

document.getElementById('modal-close').addEventListener('click', closeModal);
document.getElementById('modal-cancel').addEventListener('click', closeModal);
modalOverlay.addEventListener('click', e => { if (e.target === modalOverlay) closeModal(); });

modalSubmit.addEventListener('click', () => { if (currentModalAction) currentModalAction(); });

/* ========== ADD PATIENT MODAL ========== */

document.getElementById('btn-add-patient').addEventListener('click', () => {
    openModal('Register New Patient', `
        <div class="form-group"><label>Full Name</label><input type="text" id="inp-pat-name" placeholder="Enter name"></div>
        <div class="form-group"><label>Date of Birth</label><input type="date" id="inp-pat-dob"></div>
        <div class="form-group"><label>Blood Group</label>
            <select id="inp-pat-blood"><option value="A+">A+</option><option value="A-">A-</option><option value="B+">B+</option><option value="B-">B-</option><option value="O+">O+</option><option value="O-">O-</option><option value="AB+">AB+</option><option value="AB-">AB-</option></select>
        </div>
        <div class="form-group"><label>Gender</label>
            <select id="inp-pat-gender"><option value="M">Male</option><option value="F">Female</option></select>
        </div>
    `);
    currentModalAction = () => {
        const name = document.getElementById('inp-pat-name').value.trim();
        const dob = document.getElementById('inp-pat-dob').value;
        if (!name || !dob) { showToast('Please fill all fields.', 'error'); return; }
        DB.patients.push({ pat_id: nextIds.pat++, name, dob, blood_group: document.getElementById('inp-pat-blood').value, gender: document.getElementById('inp-pat-gender').value });
        showToast('Patient "' + name + '" registered successfully.');
        closeModal();
        renderPatients();
        renderDashboard();
    };
});

/* ========== ASSIGN TREATMENT MODAL ========== */

document.getElementById('btn-assign-treatment').addEventListener('click', () => {
    const availRooms = DB.rooms.filter(r => r.is_available === 'Y');
    if (availRooms.length === 0) { showToast('No available rooms. Cannot assign treatment.', 'error'); return; }
    openModal('Assign Treatment', `
        <div class="form-group"><label>Patient</label>
            <select id="inp-tr-pat">${DB.patients.map(p => `<option value="${p.pat_id}">${p.name}</option>`).join('')}</select>
        </div>
        <div class="form-group"><label>Doctor</label>
            <select id="inp-tr-doc">${DB.doctors.map(d => `<option value="${d.doc_id}">${d.name}</option>`).join('')}</select>
        </div>
        <div class="form-group"><label>Room</label>
            <select id="inp-tr-room">${availRooms.map(r => `<option value="${r.room_id}">Room #${r.room_id} — ${r.room_type}</option>`).join('')}</select>
        </div>
        <div class="form-group"><label>Diagnosis</label><input type="text" id="inp-tr-diag" placeholder="Enter diagnosis"></div>
    `);
    currentModalAction = () => {
        const diag = document.getElementById('inp-tr-diag').value.trim();
        if (!diag) { showToast('Please enter a diagnosis.', 'error'); return; }
        const roomId = parseInt(document.getElementById('inp-tr-room').value);
        DB.treatments.push({ treat_id: nextIds.treat++, pat_id: parseInt(document.getElementById('inp-tr-pat').value), doc_id: parseInt(document.getElementById('inp-tr-doc').value), room_id: roomId, diagnosis: diag, treat_date: new Date().toISOString().slice(0, 10) });
        const room = DB.rooms.find(r => r.room_id === roomId);
        if (room) room.is_available = 'N';
        showToast('Treatment assigned successfully.');
        closeModal();
        renderTreatments();
        renderDashboard();
    };
});

/* ========== NEW EMERGENCY MODAL ========== */

document.getElementById('btn-new-emergency').addEventListener('click', () => {
    const availAmbs = DB.ambulances.filter(a => a.status === 'Available');
    if (availAmbs.length === 0) { showToast('No ambulances available.', 'error'); return; }
    openModal('🚨 New Emergency Case', `
        <div class="form-group"><label>Patient</label>
            <select id="inp-em-pat">${DB.patients.map(p => `<option value="${p.pat_id}">${p.name}</option>`).join('')}</select>
        </div>
        <div class="form-group"><label>Ambulance</label>
            <select id="inp-em-amb">${availAmbs.map(a => `<option value="${a.amb_id}">${a.vehicle_no}</option>`).join('')}</select>
        </div>
        <div class="form-group"><label>Severity</label>
            <select id="inp-em-sev"><option value="Critical">Critical</option><option value="High">High</option><option value="Medium">Medium</option><option value="Low">Low</option></select>
        </div>
    `);
    currentModalAction = () => {
        const ambId = parseInt(document.getElementById('inp-em-amb').value);
        const severity = document.getElementById('inp-em-sev').value;
        const caseId = nextIds.case++;
        DB.emergencies.push({ case_id: caseId, pat_id: parseInt(document.getElementById('inp-em-pat').value), amb_id: ambId, case_time: new Date().toISOString(), severity, status: 'Open' });
        const amb = DB.ambulances.find(a => a.amb_id === ambId);
        if (amb) amb.status = 'Dispatched';
        DB.emergency_log.push({ log_id: nextIds.log++, case_id: caseId, log_time: new Date().toISOString(), update_note: 'Emergency case opened. Ambulance dispatched. Severity: ' + severity });
        showToast('Emergency case #' + caseId + ' created!', 'info');
        closeModal();
        renderEmergencies();
        renderDashboard();
    };
});

/* ========== GLOBAL SEARCH ========== */

document.getElementById('global-search').addEventListener('input', function () {
    const q = this.value.toLowerCase();
    document.querySelectorAll('.data-table tbody tr').forEach(row => {
        row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
    });
});

/* ========== INIT ========== */

renderDashboard();
