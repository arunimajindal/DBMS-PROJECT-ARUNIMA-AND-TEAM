-- ============================================================
-- DROP EXISTING OBJECTS (safe re-run)
-- ============================================================

BEGIN EXECUTE IMMEDIATE 'DROP TABLE Emergency_Log CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE Treatment CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE Emergency_Case CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE Ambulance CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE Room CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE Patient CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE Doctor CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE Department CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE dept_seq'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE doc_seq'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE pat_seq'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE room_seq'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE amb_seq'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE case_seq'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE treat_seq'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE log_seq'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

BEGIN EXECUTE IMMEDIATE 'DROP PACKAGE hospital_pkg'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- ============================================================
-- SCHEMA: 8 TABLES
-- ============================================================

CREATE TABLE Department(
    dept_id    NUMBER PRIMARY KEY,
    dept_name  VARCHAR2(50) NOT NULL
);

CREATE TABLE Doctor(
    doc_id         NUMBER PRIMARY KEY,
    name           VARCHAR2(100),
    specialization VARCHAR2(50),
    dept_id        NUMBER REFERENCES Department
);

CREATE TABLE Patient(
    pat_id      NUMBER PRIMARY KEY,
    name        VARCHAR2(100),
    dob         DATE,
    blood_group VARCHAR2(5),
    gender      CHAR(1)
);

CREATE TABLE Room(
    room_id      NUMBER PRIMARY KEY,
    room_type    VARCHAR2(30),
    is_available CHAR(1) DEFAULT 'Y'
);

CREATE TABLE Ambulance(
    amb_id     NUMBER PRIMARY KEY,
    vehicle_no VARCHAR2(20),
    status     VARCHAR2(20) DEFAULT 'Available'
);

CREATE TABLE Emergency_Case(
    case_id   NUMBER PRIMARY KEY,
    pat_id    NUMBER REFERENCES Patient,
    amb_id    NUMBER REFERENCES Ambulance,
    case_time TIMESTAMP DEFAULT SYSTIMESTAMP,
    severity  VARCHAR2(20),
    status    VARCHAR2(20) DEFAULT 'Open'
);

CREATE TABLE Treatment(
    treat_id   NUMBER PRIMARY KEY,
    pat_id     NUMBER REFERENCES Patient,
    doc_id     NUMBER REFERENCES Doctor,
    room_id    NUMBER REFERENCES Room,
    diagnosis  VARCHAR2(200),
    treat_date DATE DEFAULT SYSDATE
);

CREATE TABLE Emergency_Log(
    log_id      NUMBER PRIMARY KEY,
    case_id     NUMBER REFERENCES Emergency_Case,
    log_time    TIMESTAMP DEFAULT SYSTIMESTAMP,
    update_note VARCHAR2(200)
);

-- ============================================================
-- 1. SEQUENCES
-- ============================================================

CREATE SEQUENCE dept_seq  START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE doc_seq   START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE pat_seq   START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE room_seq  START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE amb_seq   START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE case_seq  START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE treat_seq START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE log_seq   START WITH 1 INCREMENT BY 1 NOCACHE;

-- ============================================================
-- 1. AUTO-INCREMENT TRIGGERS
-- ============================================================

CREATE OR REPLACE TRIGGER trg_dept_pk
BEFORE INSERT ON Department
FOR EACH ROW
BEGIN
    IF :NEW.dept_id IS NULL THEN
        :NEW.dept_id := dept_seq.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_doc_pk
BEFORE INSERT ON Doctor
FOR EACH ROW
BEGIN
    IF :NEW.doc_id IS NULL THEN
        :NEW.doc_id := doc_seq.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_pat_pk
BEFORE INSERT ON Patient
FOR EACH ROW
BEGIN
    IF :NEW.pat_id IS NULL THEN
        :NEW.pat_id := pat_seq.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_room_pk
BEFORE INSERT ON Room
FOR EACH ROW
BEGIN
    IF :NEW.room_id IS NULL THEN
        :NEW.room_id := room_seq.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_amb_pk
BEFORE INSERT ON Ambulance
FOR EACH ROW
BEGIN
    IF :NEW.amb_id IS NULL THEN
        :NEW.amb_id := amb_seq.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_case_pk
BEFORE INSERT ON Emergency_Case
FOR EACH ROW
BEGIN
    IF :NEW.case_id IS NULL THEN
        :NEW.case_id := case_seq.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_treat_pk
BEFORE INSERT ON Treatment
FOR EACH ROW
BEGIN
    IF :NEW.treat_id IS NULL THEN
        :NEW.treat_id := treat_seq.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_log_pk
BEFORE INSERT ON Emergency_Log
FOR EACH ROW
BEGIN
    IF :NEW.log_id IS NULL THEN
        :NEW.log_id := log_seq.NEXTVAL;
    END IF;
END;
/

-- ============================================================
-- 2. TRIGGER: After INSERT on Treatment → Room unavailable
-- ============================================================

CREATE OR REPLACE TRIGGER trg_treatment_room_occupy
AFTER INSERT ON Treatment
FOR EACH ROW
BEGIN
    UPDATE Room SET is_available = 'N' WHERE room_id = :NEW.room_id;
END;
/

-- ============================================================
-- 3. TRIGGER: After DELETE on Treatment → Room available
-- ============================================================

CREATE OR REPLACE TRIGGER trg_treatment_room_free
AFTER DELETE ON Treatment
FOR EACH ROW
BEGIN
    UPDATE Room SET is_available = 'Y' WHERE room_id = :OLD.room_id;
END;
/

-- ============================================================
-- 4. TRIGGER: After INSERT on Emergency_Case → Dispatch ambulance + log
-- ============================================================

CREATE OR REPLACE TRIGGER trg_emergency_dispatch
AFTER INSERT ON Emergency_Case
FOR EACH ROW
BEGIN
    UPDATE Ambulance SET status = 'Dispatched' WHERE amb_id = :NEW.amb_id;

    INSERT INTO Emergency_Log(log_id, case_id, log_time, update_note)
    VALUES(log_seq.NEXTVAL, :NEW.case_id, SYSTIMESTAMP,
           'Emergency case opened. Ambulance dispatched. Severity: ' || :NEW.severity);
END;
/

-- ============================================================
-- 5. PROCEDURE: register_patient
-- ============================================================

CREATE OR REPLACE PROCEDURE register_patient(
    p_name        IN  VARCHAR2,
    p_dob         IN  DATE,
    p_blood_group IN  VARCHAR2,
    p_gender      IN  CHAR,
    p_pat_id      OUT NUMBER
) AS
BEGIN
    INSERT INTO Patient(pat_id, name, dob, blood_group, gender)
    VALUES(pat_seq.NEXTVAL, p_name, p_dob, p_blood_group, p_gender)
    RETURNING pat_id INTO p_pat_id;

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20001, 'Error registering patient: ' || SQLERRM);
END;
/

-- ============================================================
-- 6. PROCEDURE: assign_treatment
-- ============================================================

CREATE OR REPLACE PROCEDURE assign_treatment(
    p_pat_id    IN NUMBER,
    p_doc_id    IN NUMBER,
    p_room_id   IN NUMBER,
    p_diagnosis IN VARCHAR2
) AS
    v_avail CHAR(1);
BEGIN
    SELECT is_available INTO v_avail FROM Room WHERE room_id = p_room_id;

    IF v_avail = 'N' THEN
        RAISE_APPLICATION_ERROR(-20002, 'Room ' || p_room_id || ' is currently occupied.');
    END IF;

    INSERT INTO Treatment(treat_id, pat_id, doc_id, room_id, diagnosis, treat_date)
    VALUES(treat_seq.NEXTVAL, p_pat_id, p_doc_id, p_room_id, p_diagnosis, SYSDATE);

    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20003, 'Room ' || p_room_id || ' does not exist.');
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20004, 'Error assigning treatment: ' || SQLERRM);
END;
/

-- ============================================================
-- 7. PROCEDURE: close_emergency (SAVEPOINT + ROLLBACK)
-- ============================================================

CREATE OR REPLACE PROCEDURE close_emergency(
    p_case_id IN NUMBER
) AS
    v_amb_id NUMBER;
BEGIN
    SAVEPOINT sp_close;

    SELECT amb_id INTO v_amb_id
    FROM Emergency_Case
    WHERE case_id = p_case_id;

    UPDATE Emergency_Case
    SET status = 'Closed'
    WHERE case_id = p_case_id;

    UPDATE Ambulance
    SET status = 'Available'
    WHERE amb_id = v_amb_id;

    INSERT INTO Emergency_Log(log_id, case_id, log_time, update_note)
    VALUES(log_seq.NEXTVAL, p_case_id, SYSTIMESTAMP,
           'Emergency case closed. Ambulance released.');

    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_close;
        RAISE_APPLICATION_ERROR(-20005, 'Emergency case ' || p_case_id || ' not found.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_close;
        RAISE_APPLICATION_ERROR(-20006, 'Error closing emergency: ' || SQLERRM);
END;
/

-- ============================================================
-- 8. FUNCTION: get_available_rooms
-- ============================================================

CREATE OR REPLACE FUNCTION get_available_rooms
RETURN SYS_REFCURSOR
AS
    v_cursor SYS_REFCURSOR;
BEGIN
    OPEN v_cursor FOR
        SELECT room_id, room_type, is_available
        FROM Room
        WHERE is_available = 'Y';
    RETURN v_cursor;
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20007, 'Error fetching available rooms: ' || SQLERRM);
END;
/

-- ============================================================
-- 9. FUNCTION: doctor_patient_count
-- ============================================================

CREATE OR REPLACE FUNCTION doctor_patient_count(
    p_doc_id IN NUMBER
) RETURN NUMBER
AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM Treatment
    WHERE doc_id = p_doc_id;

    RETURN v_count;
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20008, 'Error counting treatments for doctor: ' || SQLERRM);
END;
/

-- ============================================================
-- 10. PACKAGE: hospital_pkg
-- ============================================================

CREATE OR REPLACE PACKAGE hospital_pkg AS

    PROCEDURE register_patient(
        p_name        IN  VARCHAR2,
        p_dob         IN  DATE,
        p_blood_group IN  VARCHAR2,
        p_gender      IN  CHAR,
        p_pat_id      OUT NUMBER
    );

    PROCEDURE assign_treatment(
        p_pat_id    IN NUMBER,
        p_doc_id    IN NUMBER,
        p_room_id   IN NUMBER,
        p_diagnosis IN VARCHAR2
    );

    PROCEDURE close_emergency(
        p_case_id IN NUMBER
    );

    FUNCTION get_available_rooms RETURN SYS_REFCURSOR;

    FUNCTION doctor_patient_count(p_doc_id IN NUMBER) RETURN NUMBER;

END hospital_pkg;
/

CREATE OR REPLACE PACKAGE BODY hospital_pkg AS

    PROCEDURE register_patient(
        p_name        IN  VARCHAR2,
        p_dob         IN  DATE,
        p_blood_group IN  VARCHAR2,
        p_gender      IN  CHAR,
        p_pat_id      OUT NUMBER
    ) AS
    BEGIN
        INSERT INTO Patient(pat_id, name, dob, blood_group, gender)
        VALUES(pat_seq.NEXTVAL, p_name, p_dob, p_blood_group, p_gender)
        RETURNING pat_id INTO p_pat_id;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20011, 'PKG: Error registering patient: ' || SQLERRM);
    END register_patient;

    PROCEDURE assign_treatment(
        p_pat_id    IN NUMBER,
        p_doc_id    IN NUMBER,
        p_room_id   IN NUMBER,
        p_diagnosis IN VARCHAR2
    ) AS
        v_avail CHAR(1);
    BEGIN
        SELECT is_available INTO v_avail FROM Room WHERE room_id = p_room_id;

        IF v_avail = 'N' THEN
            RAISE_APPLICATION_ERROR(-20012, 'PKG: Room ' || p_room_id || ' is currently occupied.');
        END IF;

        INSERT INTO Treatment(treat_id, pat_id, doc_id, room_id, diagnosis, treat_date)
        VALUES(treat_seq.NEXTVAL, p_pat_id, p_doc_id, p_room_id, p_diagnosis, SYSDATE);

        COMMIT;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20013, 'PKG: Room ' || p_room_id || ' does not exist.');
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20014, 'PKG: Error assigning treatment: ' || SQLERRM);
    END assign_treatment;

    PROCEDURE close_emergency(
        p_case_id IN NUMBER
    ) AS
        v_amb_id NUMBER;
    BEGIN
        SAVEPOINT sp_pkg_close;

        SELECT amb_id INTO v_amb_id
        FROM Emergency_Case
        WHERE case_id = p_case_id;

        UPDATE Emergency_Case
        SET status = 'Closed'
        WHERE case_id = p_case_id;

        UPDATE Ambulance
        SET status = 'Available'
        WHERE amb_id = v_amb_id;

        INSERT INTO Emergency_Log(log_id, case_id, log_time, update_note)
        VALUES(log_seq.NEXTVAL, p_case_id, SYSTIMESTAMP,
               'PKG: Emergency case closed. Ambulance released.');

        COMMIT;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            ROLLBACK TO sp_pkg_close;
            RAISE_APPLICATION_ERROR(-20015, 'PKG: Emergency case ' || p_case_id || ' not found.');
        WHEN OTHERS THEN
            ROLLBACK TO sp_pkg_close;
            RAISE_APPLICATION_ERROR(-20016, 'PKG: Error closing emergency: ' || SQLERRM);
    END close_emergency;

    FUNCTION get_available_rooms
    RETURN SYS_REFCURSOR
    AS
        v_cursor SYS_REFCURSOR;
    BEGIN
        OPEN v_cursor FOR
            SELECT room_id, room_type, is_available
            FROM Room
            WHERE is_available = 'Y';
        RETURN v_cursor;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20017, 'PKG: Error fetching available rooms: ' || SQLERRM);
    END get_available_rooms;

    FUNCTION doctor_patient_count(
        p_doc_id IN NUMBER
    ) RETURN NUMBER
    AS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count
        FROM Treatment
        WHERE doc_id = p_doc_id;

        RETURN v_count;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20018, 'PKG: Error counting treatments: ' || SQLERRM);
    END doctor_patient_count;

END hospital_pkg;
/

-- ============================================================
-- 11. SAMPLE DATA (5+ rows per table)
-- ============================================================

INSERT INTO Department(dept_id, dept_name) VALUES(dept_seq.NEXTVAL, 'Cardiology');
INSERT INTO Department(dept_id, dept_name) VALUES(dept_seq.NEXTVAL, 'Neurology');
INSERT INTO Department(dept_id, dept_name) VALUES(dept_seq.NEXTVAL, 'Orthopedics');
INSERT INTO Department(dept_id, dept_name) VALUES(dept_seq.NEXTVAL, 'Pediatrics');
INSERT INTO Department(dept_id, dept_name) VALUES(dept_seq.NEXTVAL, 'General Surgery');

INSERT INTO Doctor(doc_id, name, specialization, dept_id) VALUES(doc_seq.NEXTVAL, 'Dr. Anil Sharma', 'Cardiologist', 1);
INSERT INTO Doctor(doc_id, name, specialization, dept_id) VALUES(doc_seq.NEXTVAL, 'Dr. Priya Verma', 'Neurologist', 2);
INSERT INTO Doctor(doc_id, name, specialization, dept_id) VALUES(doc_seq.NEXTVAL, 'Dr. Rajesh Kumar', 'Orthopedic Surgeon', 3);
INSERT INTO Doctor(doc_id, name, specialization, dept_id) VALUES(doc_seq.NEXTVAL, 'Dr. Sneha Reddy', 'Pediatrician', 4);
INSERT INTO Doctor(doc_id, name, specialization, dept_id) VALUES(doc_seq.NEXTVAL, 'Dr. Vikram Singh', 'General Surgeon', 5);

INSERT INTO Patient(pat_id, name, dob, blood_group, gender) VALUES(pat_seq.NEXTVAL, 'Ravi Patel', TO_DATE('1985-03-15','YYYY-MM-DD'), 'A+', 'M');
INSERT INTO Patient(pat_id, name, dob, blood_group, gender) VALUES(pat_seq.NEXTVAL, 'Meena Iyer', TO_DATE('1990-07-22','YYYY-MM-DD'), 'B+', 'F');
INSERT INTO Patient(pat_id, name, dob, blood_group, gender) VALUES(pat_seq.NEXTVAL, 'Arjun Nair', TO_DATE('1978-11-05','YYYY-MM-DD'), 'O-', 'M');
INSERT INTO Patient(pat_id, name, dob, blood_group, gender) VALUES(pat_seq.NEXTVAL, 'Divya Menon', TO_DATE('2000-01-30','YYYY-MM-DD'), 'AB+', 'F');
INSERT INTO Patient(pat_id, name, dob, blood_group, gender) VALUES(pat_seq.NEXTVAL, 'Suresh Gupta', TO_DATE('1965-09-12','YYYY-MM-DD'), 'O+', 'M');

INSERT INTO Room(room_id, room_type, is_available) VALUES(room_seq.NEXTVAL, 'ICU', 'Y');
INSERT INTO Room(room_id, room_type, is_available) VALUES(room_seq.NEXTVAL, 'General Ward', 'Y');
INSERT INTO Room(room_id, room_type, is_available) VALUES(room_seq.NEXTVAL, 'Private Suite', 'Y');
INSERT INTO Room(room_id, room_type, is_available) VALUES(room_seq.NEXTVAL, 'Operation Theatre', 'Y');
INSERT INTO Room(room_id, room_type, is_available) VALUES(room_seq.NEXTVAL, 'Emergency Bay', 'Y');

INSERT INTO Ambulance(amb_id, vehicle_no, status) VALUES(amb_seq.NEXTVAL, 'KA-01-AB-1234', 'Available');
INSERT INTO Ambulance(amb_id, vehicle_no, status) VALUES(amb_seq.NEXTVAL, 'KA-01-CD-5678', 'Available');
INSERT INTO Ambulance(amb_id, vehicle_no, status) VALUES(amb_seq.NEXTVAL, 'KA-02-EF-9012', 'Available');
INSERT INTO Ambulance(amb_id, vehicle_no, status) VALUES(amb_seq.NEXTVAL, 'KA-02-GH-3456', 'Available');
INSERT INTO Ambulance(amb_id, vehicle_no, status) VALUES(amb_seq.NEXTVAL, 'KA-03-IJ-7890', 'Available');

INSERT INTO Emergency_Case(case_id, pat_id, amb_id, case_time, severity, status) VALUES(case_seq.NEXTVAL, 1, 1, SYSTIMESTAMP, 'Critical', 'Open');
INSERT INTO Emergency_Case(case_id, pat_id, amb_id, case_time, severity, status) VALUES(case_seq.NEXTVAL, 2, 2, SYSTIMESTAMP, 'High', 'Open');
INSERT INTO Emergency_Case(case_id, pat_id, amb_id, case_time, severity, status) VALUES(case_seq.NEXTVAL, 3, 3, SYSTIMESTAMP, 'Medium', 'Open');
INSERT INTO Emergency_Case(case_id, pat_id, amb_id, case_time, severity, status) VALUES(case_seq.NEXTVAL, 4, 4, SYSTIMESTAMP, 'Low', 'Open');
INSERT INTO Emergency_Case(case_id, pat_id, amb_id, case_time, severity, status) VALUES(case_seq.NEXTVAL, 5, 5, SYSTIMESTAMP, 'Critical', 'Open');

INSERT INTO Treatment(treat_id, pat_id, doc_id, room_id, diagnosis, treat_date) VALUES(treat_seq.NEXTVAL, 1, 1, 1, 'Acute Myocardial Infarction', SYSDATE);
INSERT INTO Treatment(treat_id, pat_id, doc_id, room_id, diagnosis, treat_date) VALUES(treat_seq.NEXTVAL, 2, 2, 2, 'Migraine with Aura', SYSDATE);
INSERT INTO Treatment(treat_id, pat_id, doc_id, room_id, diagnosis, treat_date) VALUES(treat_seq.NEXTVAL, 3, 3, 3, 'Fractured Femur', SYSDATE);
INSERT INTO Treatment(treat_id, pat_id, doc_id, room_id, diagnosis, treat_date) VALUES(treat_seq.NEXTVAL, 4, 4, 4, 'Acute Bronchitis', SYSDATE);
INSERT INTO Treatment(treat_id, pat_id, doc_id, room_id, diagnosis, treat_date) VALUES(treat_seq.NEXTVAL, 5, 5, 5, 'Appendicitis', SYSDATE);

COMMIT;

-- ============================================================
-- 12. SQL QUERIES (5 JOINs)
-- ============================================================

-- 12a. All open emergency cases with patient name, ambulance, severity
SELECT
    ec.case_id,
    p.name AS patient_name,
    a.vehicle_no AS ambulance,
    ec.severity,
    ec.case_time,
    ec.status
FROM Emergency_Case ec
JOIN Patient p ON ec.pat_id = p.pat_id
JOIN Ambulance a ON ec.amb_id = a.amb_id
WHERE ec.status = 'Open'
ORDER BY ec.case_time DESC;

-- 12b. Doctor-wise treatment count ordered DESC
SELECT
    d.doc_id,
    d.name AS doctor_name,
    d.specialization,
    COUNT(t.treat_id) AS treatment_count
FROM Doctor d
LEFT JOIN Treatment t ON d.doc_id = t.doc_id
GROUP BY d.doc_id, d.name, d.specialization
ORDER BY treatment_count DESC;

-- 12c. Available rooms list
SELECT
    r.room_id,
    r.room_type,
    r.is_available
FROM Room r
WHERE r.is_available = 'Y'
ORDER BY r.room_id;

-- 12d. Patient full treatment history with doctor and room
SELECT
    p.pat_id,
    p.name AS patient_name,
    d.name AS doctor_name,
    d.specialization,
    r.room_type,
    t.diagnosis,
    t.treat_date
FROM Treatment t
JOIN Patient p ON t.pat_id = p.pat_id
JOIN Doctor d ON t.doc_id = d.doc_id
JOIN Room r ON t.room_id = r.room_id
ORDER BY p.name, t.treat_date DESC;

-- 12e. Emergency log for a given case_id (using case_id = 1)
SELECT
    el.log_id,
    el.case_id,
    ec.severity,
    p.name AS patient_name,
    el.log_time,
    el.update_note
FROM Emergency_Log el
JOIN Emergency_Case ec ON el.case_id = ec.case_id
JOIN Patient p ON ec.pat_id = p.pat_id
WHERE el.case_id = 1
ORDER BY el.log_time;
