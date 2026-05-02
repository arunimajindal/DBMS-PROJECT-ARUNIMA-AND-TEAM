# 🏥 Smart Hospital & Emergency Management System

A comprehensive **Oracle PL/SQL** database system for managing hospital operations, emergency cases, ambulance dispatch, patient treatments, and room allocation — with a sleek web-based dashboard frontend.

---

## 📁 Project Structure

```
Smart-Hospital-DBMS/
├── database/
│   └── hospital_db.sql          # Complete PL/SQL script (tables, triggers, procedures, packages)
├── frontend/
│   ├── index.html               # Dashboard UI
│   ├── css/
│   │   └── styles.css           # Stylesheet
│   └── js/
│       └── app.js               # Frontend logic & simulated data
├── docs/
│   └── er_diagram.md            # ER Diagram & schema documentation
└── README.md
```

---

## 🗄️ Database Schema

| Table | Description |
|-------|-------------|
| `Department` | Hospital departments (Cardiology, Neurology, etc.) |
| `Doctor` | Doctors with specializations, linked to departments |
| `Patient` | Patient demographics (name, DOB, blood group, gender) |
| `Room` | Hospital rooms with availability tracking |
| `Ambulance` | Ambulance fleet with dispatch status |
| `Emergency_Case` | Emergency incidents linked to patients & ambulances |
| `Treatment` | Treatment records linking patients, doctors, and rooms |
| `Emergency_Log` | Audit trail for emergency case lifecycle events |

---

## ⚙️ PL/SQL Components

### Triggers
- **Auto-increment PKs** — Sequences + `BEFORE INSERT` triggers on all 8 tables
- **Room Occupancy** — Automatically marks rooms occupied/available on treatment insert/delete
- **Ambulance Dispatch** — Auto-dispatches ambulance and logs entry on emergency case creation

### Procedures
- `register_patient` — Register new patient with `OUT` parameter for generated ID
- `assign_treatment` — Assign treatment with room availability validation
- `close_emergency` — Close case with `SAVEPOINT`/`ROLLBACK` for ACID compliance

### Functions
- `get_available_rooms` — Returns `SYS_REFCURSOR` of available rooms
- `doctor_patient_count` — Returns treatment count for a given doctor

### Package
- `hospital_pkg` — Encapsulates all procedures and functions

---

## 🖥️ Frontend Dashboard

A static HTML/CSS/JS dashboard that visualizes the hospital data model with:
- Real-time-style statistics cards
- Patient, doctor, and emergency case tables
- Room availability grid
- Ambulance fleet status
- Treatment history viewer

> **Note:** The frontend uses simulated data mirroring the PL/SQL sample inserts. In production, it would connect via an API layer (e.g., Oracle REST Data Services).

---

## 🚀 How to Run

### Database
1. Open **SQL\*Plus**, **SQL Developer**, or **Oracle Live SQL**
2. Run the script:
   ```sql
   @database/hospital_db.sql
   ```
3. All tables, triggers, procedures, functions, package, and sample data will be created.

### Frontend
1. Open `frontend/index.html` in any modern browser
2. No build tools or server required

---

## 🛠️ Technologies

- **Database:** Oracle PL/SQL
- **Frontend:** HTML5, CSS3, JavaScript (Vanilla)
- **Design:** CSS Grid, Flexbox, CSS Custom Properties, Glassmorphism

---

## 📊 Sample Queries Included

1. All open emergency cases with patient name, ambulance, and severity
2. Doctor-wise treatment count (descending)
3. Available rooms list
4. Full patient treatment history with doctor and room details
5. Emergency log audit trail for a given case

---

## 👤 Author

**Arunima** — Database Management Systems Project

---

## 📄 License

This project is for academic/educational purposes.
