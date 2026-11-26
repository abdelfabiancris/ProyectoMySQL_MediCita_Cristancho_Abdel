DROP DATABASE IF EXISTS medicita_ips;
-- ============================================================
-- MediCita IPS | 01_ddl.sql | MySQL 8.0+
-- Ejecutar sobre una instancia de pruebas. Elimina medicita_ips.
-- ============================================================
CREATE DATABASE medicita_ips;
USE medicita_ips;

CREATE TABLE patients (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    document_type ENUM('CEDULA','TARJETA_IDENTIDAD','CEDULA_EXTRANJERIA','PASAPORTE','PPT') NOT NULL,
    document_number VARCHAR(30) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    birth_date DATE NOT NULL,
    sex ENUM('FEMENINO','MASCULINO','OTRO','NO_INFORMA') NOT NULL,
    address VARCHAR(255),
    city VARCHAR(100),
    email VARCHAR(150),
    UNIQUE (document_type, document_number)
) ENGINE=InnoDB;

CREATE TABLE patient_phones (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id BIGINT NOT NULL,
    phone_number VARCHAR(30) NOT NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    primary_patient_id BIGINT GENERATED ALWAYS AS (CASE WHEN is_primary = TRUE THEN patient_id ELSE NULL END) STORED,
    UNIQUE (primary_patient_id),
    FOREIGN KEY (patient_id) REFERENCES patients(id)
) ENGINE=InnoDB;

CREATE TABLE emergency_contacts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id BIGINT NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    relationship VARCHAR(80),
    phone_number VARCHAR(30) NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients(id)
) ENGINE=InnoDB;

CREATE TABLE medical_staff (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medical_record_number VARCHAR(50) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    institutional_email VARCHAR(150) NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE specialties (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE medical_specialties (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medical_staff_id BIGINT NOT NULL,
    specialty_id BIGINT NOT NULL,
    UNIQUE (medical_staff_id, specialty_id),
    FOREIGN KEY (medical_staff_id) REFERENCES medical_staff(id),
    FOREIGN KEY (specialty_id) REFERENCES specialties(id)
) ENGINE=InnoDB;

CREATE TABLE sites (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL UNIQUE,
    city VARCHAR(100) NOT NULL,
    address VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE medical_sites (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medical_staff_id BIGINT NOT NULL,
    site_id BIGINT NOT NULL,
    UNIQUE (medical_staff_id, site_id),
    FOREIGN KEY (medical_staff_id) REFERENCES medical_staff(id),
    FOREIGN KEY (site_id) REFERENCES sites(id)
) ENGINE=InnoDB;

CREATE TABLE consulting_rooms (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    site_id BIGINT NOT NULL,
    room_number VARCHAR(30) NOT NULL,
    description VARCHAR(255),
    UNIQUE (site_id, room_number),
    UNIQUE (id, site_id),
    FOREIGN KEY (site_id) REFERENCES sites(id)
) ENGINE=InnoDB;

CREATE TABLE medical_schedules (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medical_staff_id BIGINT NOT NULL,
    site_id BIGINT NOT NULL,
    consulting_room_id BIGINT NOT NULL,
    day_of_week ENUM('LUNES','MARTES','MIERCOLES','JUEVES','VIERNES','SABADO','DOMINGO') NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    CHECK (end_time > start_time),
    FOREIGN KEY (medical_staff_id, site_id) REFERENCES medical_sites(medical_staff_id, site_id),
    FOREIGN KEY (consulting_room_id, site_id) REFERENCES consulting_rooms(id, site_id)
) ENGINE=InnoDB;

CREATE TABLE medical_leaves (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medical_staff_id BIGINT NOT NULL,
    leave_type ENUM('VACACIONES','INCAPACIDAD','CAPACITACION','OTRA') NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    description VARCHAR(255),
    CHECK (end_date >= start_date),
    FOREIGN KEY (medical_staff_id) REFERENCES medical_staff(id)
) ENGINE=InnoDB;

CREATE TABLE appointment_types (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    duration_minutes SMALLINT UNSIGNED NOT NULL,
    CHECK (duration_minutes > 0)
) ENGINE=InnoDB;

CREATE TABLE cancellation_reasons (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE system_users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(80) NOT NULL UNIQUE,
    full_name VARCHAR(150) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE appointments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id BIGINT NOT NULL,
    medical_staff_id BIGINT NOT NULL,
    specialty_id BIGINT NOT NULL,
    site_id BIGINT NOT NULL,
    consulting_room_id BIGINT NOT NULL,
    appointment_type_id BIGINT NOT NULL,
    start_datetime DATETIME NOT NULL,
    end_datetime DATETIME NOT NULL,
    responsible_user_id BIGINT NOT NULL DEFAULT 1,
    cancellation_reason_id BIGINT,
    status_changed_at DATETIME,
    status ENUM('PROGRAMADA','CONFIRMADA','ATENDIDA','CANCELADA','NO_ASISTIO') NOT NULL DEFAULT 'PROGRAMADA',
    CHECK (end_datetime > start_datetime),
    FOREIGN KEY (patient_id) REFERENCES patients(id),
    FOREIGN KEY (responsible_user_id) REFERENCES system_users(id),
    FOREIGN KEY (cancellation_reason_id) REFERENCES cancellation_reasons(id),
    FOREIGN KEY (medical_staff_id, specialty_id) REFERENCES medical_specialties(medical_staff_id, specialty_id),
    FOREIGN KEY (medical_staff_id, site_id) REFERENCES medical_sites(medical_staff_id, site_id),
    FOREIGN KEY (consulting_room_id, site_id) REFERENCES consulting_rooms(id, site_id),
    FOREIGN KEY (appointment_type_id) REFERENCES appointment_types(id)
) ENGINE=InnoDB;

CREATE TABLE appointment_status_history (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    appointment_id BIGINT NOT NULL,
    previous_status ENUM('PROGRAMADA','CONFIRMADA','ATENDIDA','CANCELADA','NO_ASISTIO'),
    new_status ENUM('PROGRAMADA','CONFIRMADA','ATENDIDA','CANCELADA','NO_ASISTIO') NOT NULL,
    changed_at DATETIME NOT NULL,
    responsible_user_id BIGINT NOT NULL,
    cancellation_reason_id BIGINT,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id),
    FOREIGN KEY (responsible_user_id) REFERENCES system_users(id),
    FOREIGN KEY (cancellation_reason_id) REFERENCES cancellation_reasons(id)
) ENGINE=InnoDB;

CREATE TABLE appointment_reminders (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    appointment_id BIGINT NOT NULL,
    channel ENUM('SMS','EMAIL','WHATSAPP') NOT NULL,
    status ENUM('PENDIENTE','ENVIADO','FALLIDO') NOT NULL DEFAULT 'PENDIENTE',
    scheduled_at DATETIME NOT NULL,
    sent_at DATETIME,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
) ENGINE=InnoDB;

CREATE TABLE satisfaction_surveys (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    appointment_id BIGINT NOT NULL UNIQUE,
    rating TINYINT UNSIGNED NOT NULL,
    comment VARCHAR(1000),
    submitted_at DATETIME NOT NULL,
    CHECK (rating BETWEEN 1 AND 5),
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
) ENGINE=InnoDB;

CREATE TABLE medical_attentions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    appointment_id BIGINT NOT NULL UNIQUE,
    attention_date DATETIME NOT NULL,
    observations TEXT,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id)
) ENGINE=InnoDB;

CREATE TABLE vital_signs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medical_attention_id BIGINT NOT NULL UNIQUE,
    systolic_pressure SMALLINT UNSIGNED NOT NULL,
    diastolic_pressure SMALLINT UNSIGNED NOT NULL,
    heart_rate SMALLINT UNSIGNED NOT NULL,
    temperature DECIMAL(4,1) NOT NULL,
    weight_kg DECIMAL(6,2) NOT NULL,
    height_cm DECIMAL(6,2) NOT NULL,
    CHECK (systolic_pressure BETWEEN 60 AND 260),
    CHECK (diastolic_pressure BETWEEN 30 AND 160),
    CHECK (diastolic_pressure < systolic_pressure),
    CHECK (heart_rate BETWEEN 20 AND 250),
    CHECK (temperature BETWEEN 30 AND 45),
    CHECK (weight_kg > 0),
    CHECK (height_cm > 0),
    FOREIGN KEY (medical_attention_id) REFERENCES medical_attentions(id)
) ENGINE=InnoDB;

CREATE TABLE diagnoses (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    cie10_code VARCHAR(10) NOT NULL UNIQUE,
    name VARCHAR(180) NOT NULL,
    description VARCHAR(500)
) ENGINE=InnoDB;

CREATE TABLE attention_diagnoses (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medical_attention_id BIGINT NOT NULL,
    diagnosis_id BIGINT NOT NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    primary_attention_id BIGINT GENERATED ALWAYS AS (CASE WHEN is_primary = TRUE THEN medical_attention_id ELSE NULL END) STORED,
    UNIQUE (primary_attention_id),
    UNIQUE (medical_attention_id, diagnosis_id),
    FOREIGN KEY (medical_attention_id) REFERENCES medical_attentions(id),
    FOREIGN KEY (diagnosis_id) REFERENCES diagnoses(id)
) ENGINE=InnoDB;

CREATE TABLE services (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    cups_code VARCHAR(30) NOT NULL UNIQUE,
    name VARCHAR(180) NOT NULL,
    description VARCHAR(500)
) ENGINE=InnoDB;

CREATE TABLE attention_services (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medical_attention_id BIGINT NOT NULL,
    service_id BIGINT NOT NULL,
    quantity DECIMAL(10,2) NOT NULL DEFAULT 1,
    CHECK (quantity > 0),
    FOREIGN KEY (medical_attention_id) REFERENCES medical_attentions(id),
    FOREIGN KEY (service_id) REFERENCES services(id)
) ENGINE=InnoDB;

CREATE TABLE active_ingredients (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    description VARCHAR(500)
) ENGINE=InnoDB;

CREATE TABLE medications (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(180) NOT NULL,
    presentation VARCHAR(150),
    UNIQUE (name, presentation)
) ENGINE=InnoDB;

CREATE TABLE medication_active_ingredients (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medication_id BIGINT NOT NULL,
    active_ingredient_id BIGINT NOT NULL,
    UNIQUE (medication_id, active_ingredient_id),
    FOREIGN KEY (medication_id) REFERENCES medications(id),
    FOREIGN KEY (active_ingredient_id) REFERENCES active_ingredients(id)
) ENGINE=InnoDB;

CREATE TABLE patient_allergies (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id BIGINT NOT NULL,
    active_ingredient_id BIGINT NOT NULL,
    reaction VARCHAR(255),
    registered_at DATETIME NOT NULL,
    UNIQUE (patient_id, active_ingredient_id),
    FOREIGN KEY (patient_id) REFERENCES patients(id),
    FOREIGN KEY (active_ingredient_id) REFERENCES active_ingredients(id)
) ENGINE=InnoDB;

CREATE TABLE prescriptions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medical_attention_id BIGINT NOT NULL,
    prescription_date DATETIME NOT NULL,
    observations TEXT,
    FOREIGN KEY (medical_attention_id) REFERENCES medical_attentions(id)
) ENGINE=InnoDB;

CREATE TABLE prescription_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    prescription_id BIGINT NOT NULL,
    medication_id BIGINT NOT NULL,
    dose VARCHAR(120) NOT NULL,
    frequency VARCHAR(120) NOT NULL,
    duration_days SMALLINT UNSIGNED NOT NULL,
    CHECK (duration_days > 0),
    FOREIGN KEY (prescription_id) REFERENCES prescriptions(id),
    FOREIGN KEY (medication_id) REFERENCES medications(id)
) ENGINE=InnoDB;

CREATE TABLE lab_tests (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    unit VARCHAR(50) NOT NULL,
    reference_min DECIMAL(12,4) NOT NULL,
    reference_max DECIMAL(12,4) NOT NULL,
    CHECK (reference_max >= reference_min)
) ENGINE=InnoDB;

CREATE TABLE lab_orders (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medical_attention_id BIGINT NOT NULL,
    order_date DATETIME NOT NULL,
    observations TEXT,
    FOREIGN KEY (medical_attention_id) REFERENCES medical_attentions(id)
) ENGINE=InnoDB;

CREATE TABLE lab_order_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    lab_order_id BIGINT NOT NULL,
    lab_test_id BIGINT NOT NULL,
    UNIQUE (lab_order_id, lab_test_id),
    FOREIGN KEY (lab_order_id) REFERENCES lab_orders(id),
    FOREIGN KEY (lab_test_id) REFERENCES lab_tests(id)
) ENGINE=InnoDB;

CREATE TABLE lab_results (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    lab_order_item_id BIGINT NOT NULL UNIQUE,
    result_value DECIMAL(12,4) NOT NULL,
    result_date DATETIME NOT NULL,
    is_out_of_range BOOLEAN NOT NULL,
    observations VARCHAR(500),
    FOREIGN KEY (lab_order_item_id) REFERENCES lab_order_items(id)
) ENGINE=InnoDB;

CREATE TABLE insurance_companies (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(180) NOT NULL,
    tax_id VARCHAR(30) NOT NULL UNIQUE,
    address VARCHAR(255),
    phone VARCHAR(30)
) ENGINE=InnoDB;

CREATE TABLE plans (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    plan_type ENUM('CONTRIBUTIVO','SUBSIDIADO','PREPAGADA','PARTICULAR') NOT NULL UNIQUE,
    copay_percentage DECIMAL(5,2) NOT NULL,
    CHECK (copay_percentage BETWEEN 0 AND 100),
    CHECK (plan_type <> 'PARTICULAR' OR copay_percentage = 100)
) ENGINE=InnoDB;

CREATE TABLE patient_affiliations (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id BIGINT NOT NULL,
    insurance_company_id BIGINT NULL,
    plan_id BIGINT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    current_patient_id BIGINT GENERATED ALWAYS AS (CASE WHEN is_active = TRUE THEN patient_id ELSE NULL END) STORED,
    UNIQUE (current_patient_id),
    CHECK (end_date IS NULL OR end_date >= start_date),
    FOREIGN KEY (patient_id) REFERENCES patients(id),
    FOREIGN KEY (insurance_company_id) REFERENCES insurance_companies(id),
    FOREIGN KEY (plan_id) REFERENCES plans(id)
) ENGINE=InnoDB;

CREATE TABLE service_tariffs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    service_id BIGINT NOT NULL,
    plan_id BIGINT NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    CHECK (price >= 0),
    CHECK (end_date > start_date),
    UNIQUE (service_id, plan_id, start_date),
    FOREIGN KEY (service_id) REFERENCES services(id),
    FOREIGN KEY (plan_id) REFERENCES plans(id)
) ENGINE=InnoDB;

CREATE TABLE invoices (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medical_attention_id BIGINT NOT NULL UNIQUE,
    patient_affiliation_id BIGINT,
    plan_id BIGINT NOT NULL,
    issue_date DATE NOT NULL,
    total_amount DECIMAL(12,2) NOT NULL,
    patient_amount DECIMAL(12,2) NOT NULL,
    insurer_amount DECIMAL(12,2) NOT NULL,
    status ENUM('PENDIENTE','PARCIAL','PAGADA','VENCIDA','ANULADA') NOT NULL DEFAULT 'PENDIENTE',
    cancellation_date DATETIME,
    cancellation_reason VARCHAR(500),
    cancelled_by_user_id BIGINT,
    CHECK (total_amount >= 0),
    CHECK (patient_amount >= 0),
    CHECK (insurer_amount >= 0),
    FOREIGN KEY (medical_attention_id) REFERENCES medical_attentions(id),
    FOREIGN KEY (patient_affiliation_id) REFERENCES patient_affiliations(id),
    FOREIGN KEY (plan_id) REFERENCES plans(id),
    FOREIGN KEY (cancelled_by_user_id) REFERENCES system_users(id)
) ENGINE=InnoDB;

CREATE TABLE invoice_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    invoice_id BIGINT NOT NULL,
    service_id BIGINT NOT NULL,
    quantity DECIMAL(10,2) NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    CHECK (quantity > 0),
    CHECK (unit_price >= 0),
    CHECK (subtotal >= 0),
    FOREIGN KEY (invoice_id) REFERENCES invoices(id),
    FOREIGN KEY (service_id) REFERENCES services(id)
) ENGINE=InnoDB;

CREATE TABLE payments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    invoice_id BIGINT NOT NULL,
    payment_date DATETIME NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    payment_method ENUM('EFECTIVO','TARJETA','TRANSFERENCIA','PSE') NOT NULL,
    reference VARCHAR(120),
    CHECK (amount > 0),
    FOREIGN KEY (invoice_id) REFERENCES invoices(id)
) ENGINE=InnoDB;

CREATE TABLE monthly_production_summaries (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    medical_staff_id BIGINT NOT NULL,
    month_start DATE NOT NULL,
    attention_count INT UNSIGNED NOT NULL DEFAULT 0,
    invoiced_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    UNIQUE (medical_staff_id, month_start),
    FOREIGN KEY (medical_staff_id) REFERENCES medical_staff(id)
) ENGINE=InnoDB;

-- Índices auxiliares para búsquedas frecuentes y reglas de negocio.
CREATE INDEX idx_appointments_start ON appointments(start_datetime);
CREATE INDEX idx_appointments_doctor_time ON appointments(medical_staff_id, start_datetime, end_datetime);
CREATE INDEX idx_appointments_room_time ON appointments(consulting_room_id, start_datetime, end_datetime);
CREATE INDEX idx_affiliations_patient_dates ON patient_affiliations(patient_id, start_date, end_date);
CREATE INDEX idx_tariffs_lookup ON service_tariffs(service_id, plan_id, start_date, end_date);
CREATE INDEX idx_invoices_issue_status ON invoices(issue_date, status);
