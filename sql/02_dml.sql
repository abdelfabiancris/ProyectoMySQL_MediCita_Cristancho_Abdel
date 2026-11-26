-- ============================================================
-- 02_dml.sql | Datos de demostración MediCita IPS
-- Ejecutar después de 01_ddl.sql en una base recién creada.
-- Se omiten los id para respetar AUTO_INCREMENT.
-- Las referencias numéricas corresponden al orden de inserción limpio.
-- ============================================================
USE medicita_ips;

INSERT INTO patients (document_type, document_number, first_name, last_name, birth_date, sex, address, city, email) VALUES
('CEDULA', '100100001', 'Laura', 'Gomez', '1955-03-12', 'FEMENINO', 'Cra 20 # 30-10', 'Bucaramanga', 'laura.gomez@mail.com'),
('CEDULA', '100100002', 'Carlos', 'Rojas', '1988-07-21', 'MASCULINO', 'Calle 45 # 10-20', 'Floridablanca', 'carlos.rojas@mail.com'),
('TARJETA_IDENTIDAD', '100100003', 'Sofia', 'Mendez', '2008-02-02', 'FEMENINO', 'Cra 8 # 15-20', 'Girón', NULL),
('CEDULA', '100100004', 'Andres', 'Perez', '1975-11-09', 'MASCULINO', 'Calle 12 # 4-30', 'Piedecuesta', 'andres.perez@mail.com'),
('CEDULA', '100100005', 'Maria', 'Torres', '1962-05-19', 'FEMENINO', 'Cra 9 # 22-10', 'Bucaramanga', 'maria.torres@mail.com'),
('PASAPORTE', 'P100006', 'John', 'Smith', '1990-09-15', 'MASCULINO', 'Calle 3 # 4-5', 'Bucaramanga', 'john.smith@mail.com'),
('CEDULA', '100100007', 'Diana', 'Rincon', '1958-01-30', 'FEMENINO', 'Cra 5 # 6-7', 'Floridablanca', NULL),
('CEDULA', '100100008', 'Pedro', 'Vargas', '1982-12-11', 'MASCULINO', 'Calle 9 # 10-11', 'Girón', 'pedro.vargas@mail.com'),
('CEDULA', '100100009', 'Camila', 'Diaz', '1995-04-17', 'FEMENINO', 'Cra 7 # 8-9', 'Piedecuesta', 'camila.diaz@mail.com'),
('PPT', '100100010', 'Luis', 'Castro', '1970-06-22', 'MASCULINO', 'Calle 10 # 11-12', 'Bucaramanga', 'luis.castro@mail.com');

INSERT INTO patient_phones (patient_id, phone_number, is_primary) VALUES
(1, '3005550001', 1),
(2, '3005550002', 1),
(3, '3005550003', 1),
(4, '3005550004', 1),
(5, '3005550005', 1),
(6, '3005550006', 1),
(7, '3005550007', 1),
(8, '3005550008', 1),
(9, '3005550009', 1),
(10, '3005550010', 1),
(1, '3155550011', 0);

INSERT INTO emergency_contacts (patient_id, full_name, relationship, phone_number) VALUES
(1, 'Contacto emergencia 1', 'Familiar', '3104440001'),
(2, 'Contacto emergencia 2', 'Familiar', '3104440002'),
(3, 'Contacto emergencia 3', 'Familiar', '3104440003'),
(4, 'Contacto emergencia 4', 'Familiar', '3104440004'),
(5, 'Contacto emergencia 5', 'Familiar', '3104440005'),
(6, 'Contacto emergencia 6', 'Familiar', '3104440006'),
(7, 'Contacto emergencia 7', 'Familiar', '3104440007'),
(8, 'Contacto emergencia 8', 'Familiar', '3104440008'),
(9, 'Contacto emergencia 9', 'Familiar', '3104440009'),
(10, 'Contacto emergencia 10', 'Familiar', '3104440010'),
(1, 'Contacto adicional', 'Amigo', '3104440011'),
(1, 'Contacto adicional 2', 'Amigo', '3104440012');

INSERT INTO medical_staff (medical_record_number, first_name, last_name, institutional_email, is_active) VALUES
('RM-0001', 'Ana', 'Salazar', 'ana.salazar@medicita.com', 1),
('RM-0002', 'Luis', 'Pabon', 'luis.pabon@medicita.com', 1),
('RM-0003', 'Marta', 'Rios', 'marta.rios@medicita.com', 1),
('RM-0004', 'Jorge', 'Leon', 'jorge.leon@medicita.com', 1),
('RM-0005', 'Paula', 'Vega', 'paula.vega@medicita.com', 1),
('RM-0006', 'Mario', 'Cruz', 'mario.cruz@medicita.com', 1),
('RM-0007', 'Elena', 'Gil', 'elena.gil@medicita.com', 1),
('RM-0008', 'Diego', 'Ruiz', 'diego.ruiz@medicita.com', 1),
('RM-0009', 'Sara', 'Mora', 'sara.mora@medicita.com', 1),
('RM-0010', 'Felipe', 'Ortiz', 'felipe.ortiz@medicita.com', 0);

INSERT INTO specialties (name, description) VALUES
('Medicina interna', 'Especialidad médica'),
('Cardiologia', 'Especialidad médica'),
('Pediatria', 'Especialidad médica'),
('Dermatologia', 'Especialidad médica'),
('Ginecologia', 'Especialidad médica'),
('Medicina general', 'Especialidad médica'),
('Psicologia', 'Especialidad médica'),
('Neurologia', 'Especialidad médica'),
('Ortopedia', 'Especialidad médica'),
('Oftalmologia', 'Especialidad médica');

INSERT INTO medical_specialties (medical_staff_id, specialty_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5),
(6, 6),
(7, 7),
(8, 8),
(9, 9),
(10, 10),
(1, 2),
(2, 1),
(3, 1);

INSERT INTO sites (name, city, address) VALUES
('Cabecera', 'Bucaramanga', 'Cra 35 # 48-20'),
('Cañaveral', 'Floridablanca', 'Cra 26 # 30-15'),
('Girón Centro', 'Girón', 'Calle 30 # 25-10'),
('Piedecuesta', 'Piedecuesta', 'Cra 8 # 10-20');

INSERT INTO medical_sites (medical_staff_id, site_id) VALUES
(1, 1),
(1, 2),
(2, 1),
(2, 3),
(3, 2),
(4, 3),
(5, 4),
(6, 1),
(7, 2),
(8, 3),
(9, 4),
(10, 1);

INSERT INTO consulting_rooms (site_id, room_number, description) VALUES
(1, '101', 'Consultorio general'),
(1, '102', 'Consultorio especialista'),
(1, '103', 'Consultorio sin uso'),
(2, '201', 'Consultorio general'),
(2, '202', 'Consultorio especialista'),
(3, '301', 'Consultorio general'),
(3, '302', 'Consultorio especialista'),
(4, '401', 'Consultorio general'),
(4, '402', 'Consultorio especialista'),
(4, '403', 'Consultorio sin uso');

INSERT INTO medical_schedules (medical_staff_id, site_id, consulting_room_id, day_of_week, start_time, end_time) VALUES
(1, 1, 1, 'MARTES', '07:00', '12:00'),
(1, 2, 4, 'MIERCOLES', '08:00', '13:00'),
(2, 1, 2, 'MARTES', '07:00', '12:00'),
(2, 3, 6, 'JUEVES', '08:00', '12:00'),
(3, 2, 5, 'LUNES', '07:00', '12:00'),
(4, 3, 7, 'VIERNES', '08:00', '12:00'),
(5, 4, 8, 'LUNES', '07:00', '12:00'),
(6, 1, 1, 'JUEVES', '13:00', '17:00'),
(7, 2, 5, 'VIERNES', '13:00', '17:00'),
(8, 3, 6, 'SABADO', '08:00', '12:00');

INSERT INTO medical_leaves (medical_staff_id, leave_type, start_date, end_date, description) VALUES
(1, 'VACACIONES', '2026-12-10', '2026-12-15', 'Vacaciones programadas'),
(2, 'CAPACITACION', '2026-12-05', '2026-12-05', 'Capacitación'),
(3, 'INCAPACIDAD', '2026-11-10', '2026-11-12', 'Incapacidad médica'),
(4, 'VACACIONES', '2026-12-20', '2026-12-22', 'Vacaciones'),
(5, 'CAPACITACION', '2026-10-15', '2026-10-15', 'Capacitación'),
(6, 'OTRA', '2026-09-10', '2026-09-10', 'Novedad'),
(7, 'VACACIONES', '2026-11-01', '2026-11-03', 'Vacaciones'),
(8, 'INCAPACIDAD', '2026-10-01', '2026-10-02', 'Incapacidad'),
(9, 'CAPACITACION', '2026-09-20', '2026-09-20', 'Capacitación'),
(10, 'VACACIONES', '2026-12-01', '2026-12-03', 'Vacaciones');

INSERT INTO appointment_types (name, duration_minutes) VALUES
('Primera vez', 30),
('Control', 20),
('Procedimiento menor', 40),
('Toma de muestras', 20),
('Consulta general', 30),
('Consulta especializada', 40),
('Control pediatrico', 20),
('Valoracion', 30),
('Seguimiento', 20),
('Teleorientacion', 20);

INSERT INTO cancellation_reasons (name, is_active) VALUES
('Enfermedad', 1),
('Viaje', 1),
('Olvido', 1),
('Cambio de EPS', 1),
('Solicitud del medico', 1),
('Dificultad de transporte', 1),
('Cambio de horario', 1),
('Duplicidad', 1),
('Fuerza mayor', 1),
('Otro', 1);

INSERT INTO system_users (username, full_name, is_active) VALUES
('usuario1', 'Usuario Sistema 1', 1),
('usuario2', 'Usuario Sistema 2', 1),
('usuario3', 'Usuario Sistema 3', 1),
('usuario4', 'Usuario Sistema 4', 1),
('usuario5', 'Usuario Sistema 5', 1),
('usuario6', 'Usuario Sistema 6', 1),
('usuario7', 'Usuario Sistema 7', 1),
('usuario8', 'Usuario Sistema 8', 1),
('usuario9', 'Usuario Sistema 9', 1),
('usuario10', 'Usuario Sistema 10', 1);

INSERT INTO appointments (patient_id, medical_staff_id, specialty_id, site_id, consulting_room_id, appointment_type_id, start_datetime, end_datetime, responsible_user_id, cancellation_reason_id, status) VALUES
(1, 1, 1, 1, 1, 1, '2026-11-03 07:00:00', '2026-11-03 07:30:00', 1, NULL, 'ATENDIDA'),
(1, 1, 2, 2, 4, 2, '2026-11-04 08:00:00', '2026-11-04 08:20:00', 1, NULL, 'ATENDIDA'),
(3, 2, 1, 1, 2, 3, '2026-11-10 07:00:00', '2026-11-10 07:40:00', 1, NULL, 'ATENDIDA'),
(4, 4, 4, 3, 7, 4, '2026-11-06 08:00:00', '2026-11-06 08:20:00', 1, NULL, 'ATENDIDA'),
(5, 3, 1, 2, 5, 5, '2026-11-02 07:00:00', '2026-11-02 07:30:00', 1, NULL, 'ATENDIDA'),
(6, 4, 4, 3, 7, 6, '2026-11-13 09:00:00', '2026-11-13 09:40:00', 1, NULL, 'ATENDIDA'),
(7, 5, 5, 4, 8, 7, '2026-11-09 07:00:00', '2026-11-09 07:20:00', 1, NULL, 'ATENDIDA'),
(8, 6, 6, 1, 1, 8, '2026-11-05 13:00:00', '2026-11-05 13:30:00', 1, NULL, 'ATENDIDA'),
(9, 7, 7, 2, 5, 9, '2026-11-06 13:00:00', '2026-11-06 13:20:00', 1, NULL, 'ATENDIDA'),
(10, 8, 8, 3, 6, 10, '2026-11-07 08:00:00', '2026-11-07 08:20:00', 1, NULL, 'ATENDIDA'),
(1, 1, 1, 1, 1, 1, '2026-12-01 09:00:00', '2026-12-01 09:30:00', 1, NULL, 'ATENDIDA'),
(2, 1, 2, 2, 4, 2, '2026-12-02 10:00:00', '2026-12-02 10:20:00', 1, NULL, 'CONFIRMADA'),
(3, 2, 1, 1, 2, 3, '2026-12-08 07:00:00', '2026-12-08 07:40:00', 1, NULL, 'CONFIRMADA'),
(4, 4, 4, 3, 7, 4, '2026-12-04 08:00:00', '2026-12-04 08:20:00', 1, NULL, 'CONFIRMADA'),
(5, 3, 1, 2, 5, 5, '2026-11-30 09:00:00', '2026-11-30 09:30:00', 1, NULL, 'CONFIRMADA'),
(6, 4, 4, 3, 7, 6, '2026-12-11 09:00:00', '2026-12-11 09:40:00', 1, NULL, 'PROGRAMADA'),
(7, 5, 5, 4, 8, 7, '2026-12-14 07:00:00', '2026-12-14 07:20:00', 1, NULL, 'PROGRAMADA'),
(8, 6, 6, 1, 1, 8, '2026-12-03 13:00:00', '2026-12-03 13:30:00', 1, NULL, 'PROGRAMADA'),
(9, 7, 7, 2, 5, 9, '2026-12-04 13:00:00', '2026-12-04 13:20:00', 1, NULL, 'PROGRAMADA'),
(10, 8, 8, 3, 6, 10, '2026-12-05 08:00:00', '2026-12-05 08:20:00', 1, NULL, 'PROGRAMADA'),
(1, 1, 1, 1, 1, 1, '2026-09-01 07:00:00', '2026-09-01 07:30:00', 1, 1, 'CANCELADA'),
(2, 1, 2, 2, 4, 2, '2026-09-02 08:00:00', '2026-09-02 08:20:00', 1, 1, 'CANCELADA'),
(3, 2, 1, 1, 2, 3, '2026-09-03 09:00:00', '2026-09-03 09:40:00', 1, 1, 'CANCELADA'),
(4, 4, 4, 3, 7, 4, '2026-09-04 10:00:00', '2026-09-04 10:20:00', 1, 1, 'CANCELADA'),
(5, 3, 1, 2, 5, 5, '2026-09-05 07:00:00', '2026-09-05 07:30:00', 1, 1, 'CANCELADA'),
(6, 4, 4, 3, 7, 6, '2026-09-06 08:00:00', '2026-09-06 08:40:00', 1, NULL, 'NO_ASISTIO'),
(7, 5, 5, 4, 8, 7, '2026-09-07 09:00:00', '2026-09-07 09:20:00', 1, NULL, 'NO_ASISTIO'),
(8, 6, 6, 1, 1, 8, '2026-09-08 10:00:00', '2026-09-08 10:30:00', 1, NULL, 'NO_ASISTIO'),
(9, 7, 7, 2, 5, 9, '2026-09-09 07:00:00', '2026-09-09 07:20:00', 1, NULL, 'NO_ASISTIO'),
(6, 8, 8, 3, 6, 10, '2026-09-10 08:00:00', '2026-09-10 08:20:00', 1, NULL, 'NO_ASISTIO');

INSERT INTO appointments (patient_id,medical_staff_id,specialty_id,site_id,consulting_room_id,appointment_type_id,start_datetime,end_datetime,responsible_user_id,status) VALUES (2,2,1,1,2,2,'2026-12-01 08:00:00','2026-12-01 08:20:00',1,'PROGRAMADA');
INSERT INTO appointment_status_history (appointment_id, previous_status, new_status, changed_at, responsible_user_id, cancellation_reason_id) VALUES
(1, 'CONFIRMADA', 'ATENDIDA', '2026-11-01 08:00:00', 1, NULL),
(2, 'CONFIRMADA', 'ATENDIDA', '2026-11-02 08:00:00', 1, NULL),
(3, 'CONFIRMADA', 'ATENDIDA', '2026-11-03 08:00:00', 1, NULL),
(4, 'CONFIRMADA', 'ATENDIDA', '2026-11-04 08:00:00', 1, NULL),
(5, 'CONFIRMADA', 'ATENDIDA', '2026-11-05 08:00:00', 1, NULL),
(6, 'CONFIRMADA', 'ATENDIDA', '2026-11-06 08:00:00', 1, NULL),
(7, 'CONFIRMADA', 'ATENDIDA', '2026-11-07 08:00:00', 1, NULL),
(8, 'CONFIRMADA', 'ATENDIDA', '2026-11-08 08:00:00', 1, NULL),
(9, 'CONFIRMADA', 'ATENDIDA', '2026-11-09 08:00:00', 1, NULL),
(10, 'CONFIRMADA', 'ATENDIDA', '2026-11-10 08:00:00', 1, NULL),
(11, 'PROGRAMADA', 'ATENDIDA', '2026-11-11 08:00:00', 1, NULL),
(12, 'PROGRAMADA', 'CONFIRMADA', '2026-11-12 08:00:00', 1, NULL),
(13, 'PROGRAMADA', 'CONFIRMADA', '2026-11-13 08:00:00', 1, NULL),
(14, 'PROGRAMADA', 'CONFIRMADA', '2026-11-14 08:00:00', 1, NULL),
(15, 'PROGRAMADA', 'CONFIRMADA', '2026-11-15 08:00:00', 1, NULL),
(16, NULL, 'PROGRAMADA', '2026-11-16 08:00:00', 1, NULL),
(17, NULL, 'PROGRAMADA', '2026-11-17 08:00:00', 1, NULL),
(18, NULL, 'PROGRAMADA', '2026-11-18 08:00:00', 1, NULL),
(19, NULL, 'PROGRAMADA', '2026-11-19 08:00:00', 1, NULL),
(20, NULL, 'PROGRAMADA', '2026-11-20 08:00:00', 1, NULL),
(21, 'PROGRAMADA', 'CANCELADA', '2026-11-21 08:00:00', 1, 1),
(22, 'PROGRAMADA', 'CANCELADA', '2026-11-22 08:00:00', 1, 1),
(23, 'PROGRAMADA', 'CANCELADA', '2026-11-23 08:00:00', 1, 1),
(24, 'PROGRAMADA', 'CANCELADA', '2026-11-24 08:00:00', 1, 1),
(25, 'PROGRAMADA', 'CANCELADA', '2026-11-25 08:00:00', 1, 1),
(26, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-26 08:00:00', 1, NULL),
(27, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-27 08:00:00', 1, NULL),
(28, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-28 08:00:00', 1, NULL),
(29, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-28 08:00:00', 1, NULL),
(30, 'CONFIRMADA', 'NO_ASISTIO', '2026-11-28 08:00:00', 1, NULL);

INSERT INTO appointment_status_history (appointment_id,previous_status,new_status,changed_at,responsible_user_id) VALUES (31,NULL,'PROGRAMADA','2026-11-30 08:00:00',1);
INSERT INTO appointment_reminders (appointment_id, channel, status, scheduled_at, sent_at) VALUES
(1, 'EMAIL', 'PENDIENTE', '2026-12-01 08:00:00', NULL),
(2, 'WHATSAPP', 'FALLIDO', '2026-12-02 08:00:00', NULL),
(3, 'SMS', 'ENVIADO', '2026-12-03 08:00:00', '2026-12-03 08:01:00'),
(4, 'EMAIL', 'PENDIENTE', '2026-12-04 08:00:00', NULL),
(5, 'WHATSAPP', 'FALLIDO', '2026-12-05 08:00:00', NULL),
(6, 'SMS', 'ENVIADO', '2026-12-06 08:00:00', '2026-12-06 08:01:00'),
(7, 'EMAIL', 'PENDIENTE', '2026-12-07 08:00:00', NULL),
(8, 'WHATSAPP', 'FALLIDO', '2026-12-08 08:00:00', NULL),
(9, 'SMS', 'ENVIADO', '2026-12-09 08:00:00', '2026-12-09 08:01:00'),
(10, 'EMAIL', 'PENDIENTE', '2026-12-10 08:00:00', NULL),
(11, 'SMS', 'PENDIENTE', '2026-12-01 08:00:00', NULL);

INSERT INTO satisfaction_surveys (appointment_id, rating, comment, submitted_at) VALUES
(1, 2, 'Encuesta de satisfacción 1', '2026-11-01 15:00:00'),
(2, 3, 'Encuesta de satisfacción 2', '2026-11-02 15:00:00'),
(3, 4, 'Encuesta de satisfacción 3', '2026-11-03 15:00:00'),
(4, 5, 'Encuesta de satisfacción 4', '2026-11-04 15:00:00'),
(5, 1, 'Encuesta de satisfacción 5', '2026-11-05 15:00:00'),
(6, 2, 'Encuesta de satisfacción 6', '2026-11-06 15:00:00'),
(7, 3, 'Encuesta de satisfacción 7', '2026-11-07 15:00:00'),
(8, 4, 'Encuesta de satisfacción 8', '2026-11-08 15:00:00'),
(9, 5, 'Encuesta de satisfacción 9', '2026-11-09 15:00:00'),
(10, 1, 'Encuesta de satisfacción 10', '2026-11-10 15:00:00');

INSERT INTO medical_attentions (appointment_id, attention_date, observations) VALUES
(1, '2026-11-03 09:00:00', 'Atención clínica 1'),
(2, '2026-11-04 09:00:00', 'Atención clínica 2'),
(3, '2026-11-10 09:00:00', 'Atención clínica 3'),
(4, '2026-11-06 09:00:00', 'Atención clínica 4'),
(5, '2026-11-02 09:00:00', 'Atención clínica 5'),
(6, '2026-11-13 09:00:00', 'Atención clínica 6'),
(7, '2026-11-09 09:00:00', 'Atención clínica 7'),
(8, '2026-11-05 09:00:00', 'Atención clínica 8'),
(9, '2026-11-06 09:00:00', 'Atención clínica 9'),
(10, '2026-11-07 09:00:00', 'Atención clínica 10'),
(11, '2026-12-01 09:30:00', 'Seguimiento de hipertensión');

INSERT INTO vital_signs (medical_attention_id, systolic_pressure, diastolic_pressure, heart_rate, temperature, weight_kg, height_cm) VALUES
(1, 145, 90, 71, 36.5, 61, 161),
(2, 150, 95, 72, 36.5, 62, 162),
(3, 120, 80, 73, 36.5, 63, 163),
(4, 120, 80, 74, 36.5, 64, 164),
(5, 120, 80, 75, 36.5, 65, 165),
(6, 145, 90, 76, 36.5, 66, 166),
(7, 120, 80, 77, 36.5, 67, 167),
(8, 145, 90, 78, 36.5, 68, 168),
(9, 120, 80, 79, 36.5, 69, 169),
(10, 120, 80, 80, 36.5, 70, 160),
(11, 150, 95, 74, 36.6, 70, 170);

INSERT INTO diagnoses (cie10_code, name, description) VALUES
('I10', 'Hipertension esencial', 'Hipertensión esencial'),
('E11', 'Diabetes mellitus tipo 2', 'Diabetes tipo 2'),
('J06', 'Infeccion respiratoria aguda', 'Infección respiratoria aguda'),
('K29', 'Gastritis', 'Gastritis'),
('M54', 'Dorsalgia', 'Dolor dorsal'),
('F41', 'Ansiedad', 'Trastorno de ansiedad'),
('N39', 'Infeccion urinaria', 'Infección urinaria'),
('J45', 'Asma', 'Asma'),
('E66', 'Obesidad', 'Obesidad'),
('L20', 'Dermatitis atopica', 'Dermatitis atópica');

INSERT INTO attention_diagnoses (medical_attention_id, diagnosis_id, is_primary) VALUES
(1, 1, 1),
(2, 2, 1),
(3, 3, 1),
(4, 4, 1),
(5, 5, 1),
(6, 6, 1),
(7, 7, 1),
(8, 8, 1),
(9, 9, 1),
(10, 10, 1),
(1, 2, 0),
(2, 1, 0),
(6, 2, 0),
(8, 3, 0),
(11, 1, 1);

INSERT INTO services (cups_code, name, description) VALUES
('CUPS-001', 'Consulta medicina general', 'Consulta medicina general'),
('CUPS-002', 'Consulta especializada', 'Consulta especializada'),
('CUPS-003', 'Electrocardiograma', 'Electrocardiograma'),
('CUPS-004', 'Glucometria', 'Glucometria'),
('CUPS-005', 'Curacion', 'Curacion'),
('CUPS-006', 'Toma de muestra', 'Toma de muestra'),
('CUPS-007', 'Consulta pediatria', 'Consulta pediatria'),
('CUPS-008', 'Consulta cardiologia', 'Consulta cardiologia'),
('CUPS-009', 'Control medico', 'Control medico'),
('CUPS-010', 'Procedimiento menor', 'Procedimiento menor');

INSERT INTO attention_services (medical_attention_id, service_id, quantity) VALUES
(1, 1, 1),
(2, 2, 1),
(3, 3, 1),
(4, 4, 1),
(5, 5, 1),
(6, 6, 1),
(7, 7, 1),
(8, 8, 1),
(9, 9, 1),
(10, 10, 1);

INSERT INTO active_ingredients (name, description) VALUES
('Penicilina', 'Penicilina'),
('Ibuprofeno', 'Ibuprofeno'),
('Acetaminofen', 'Acetaminofen'),
('Loratadina', 'Loratadina'),
('Omeprazol', 'Omeprazol'),
('Metformina', 'Metformina'),
('Amoxicilina', 'Amoxicilina'),
('Losartan', 'Losartan'),
('Salbutamol', 'Salbutamol'),
('Diclofenaco', 'Diclofenaco');

INSERT INTO medications (name, presentation) VALUES
('Medicamento 1', 'Tableta 500 mg'),
('Medicamento 2', 'Capsula 20 mg'),
('Medicamento 3', 'Jarabe 5 mg/ml'),
('Medicamento 4', 'Tableta 850 mg'),
('Medicamento 5', 'Tableta 50 mg'),
('Medicamento 6', 'Solucion oral'),
('Medicamento 7', 'Tableta 10 mg'),
('Medicamento 8', 'Inhalador'),
('Medicamento 9', 'Crema 1%'),
('Medicamento 10', 'Tableta 100 mg');

INSERT INTO medication_active_ingredients (medication_id, active_ingredient_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5),
(6, 6),
(7, 7),
(8, 8),
(9, 9),
(10, 10);

INSERT INTO patient_allergies (patient_id, active_ingredient_id, reaction, registered_at) VALUES
(1, 1, 'Reacción alérgica 1', '2026-09-01 08:00:00'),
(2, 2, 'Reacción alérgica 2', '2026-09-01 08:00:00'),
(3, 3, 'Reacción alérgica 3', '2026-09-01 08:00:00'),
(4, 4, 'Reacción alérgica 4', '2026-09-01 08:00:00'),
(5, 5, 'Reacción alérgica 5', '2026-09-01 08:00:00'),
(6, 6, 'Reacción alérgica 6', '2026-09-01 08:00:00'),
(7, 7, 'Reacción alérgica 7', '2026-09-01 08:00:00'),
(8, 8, 'Reacción alérgica 8', '2026-09-01 08:00:00'),
(9, 9, 'Reacción alérgica 9', '2026-09-01 08:00:00'),
(10, 10, 'Reacción alérgica 10', '2026-09-01 08:00:00');

INSERT INTO prescriptions (medical_attention_id, prescription_date, observations) VALUES
(1, '2026-11-01 10:00:00', 'Fórmula 1'),
(2, '2026-11-02 10:00:00', 'Fórmula 2'),
(3, '2026-11-03 10:00:00', 'Fórmula 3'),
(4, '2026-11-04 10:00:00', 'Fórmula 4'),
(5, '2026-11-05 10:00:00', 'Fórmula 5'),
(6, '2026-11-06 10:00:00', 'Fórmula 6'),
(7, '2026-11-07 10:00:00', 'Fórmula 7'),
(8, '2026-11-08 10:00:00', 'Fórmula 8'),
(9, '2026-11-09 10:00:00', 'Fórmula 9'),
(10, '2026-11-10 10:00:00', 'Fórmula 10');

INSERT INTO prescription_items (prescription_id, medication_id, dose, frequency, duration_days) VALUES
(1, 1, '1 tableta', 'Cada 12 horas', 6),
(2, 2, '1 tableta', 'Cada 12 horas', 7),
(3, 3, '1 tableta', 'Cada 12 horas', 8),
(4, 4, '1 tableta', 'Cada 12 horas', 9),
(5, 5, '1 tableta', 'Cada 12 horas', 10),
(6, 6, '1 tableta', 'Cada 12 horas', 11),
(7, 7, '1 tableta', 'Cada 12 horas', 12),
(8, 8, '1 tableta', 'Cada 12 horas', 13),
(9, 9, '1 tableta', 'Cada 12 horas', 14),
(10, 10, '1 tableta', 'Cada 12 horas', 15);

INSERT INTO lab_tests (name, unit, reference_min, reference_max) VALUES
('Glucosa', 'mg/dL', 70, 100),
('Colesterol', 'mg/dL', 0, 200),
('Trigliceridos', 'mg/dL', 0, 150),
('Hemoglobina', 'g/dL', 12, 17),
('Creatinina', 'mg/dL', 0.6, 1.3),
('Urea', 'mg/dL', 10, 50),
('TSH', 'uIU/mL', 0.4, 4),
('Leucocitos', '10^3/uL', 4, 11),
('Plaquetas', '10^3/uL', 150, 450),
('Sodio', 'mmol/L', 135, 145);

INSERT INTO lab_orders (medical_attention_id, order_date, observations) VALUES
(1, '2026-11-01 10:30:00', 'Orden laboratorio 1'),
(2, '2026-11-02 10:30:00', 'Orden laboratorio 2'),
(3, '2026-11-03 10:30:00', 'Orden laboratorio 3'),
(4, '2026-11-04 10:30:00', 'Orden laboratorio 4'),
(5, '2026-11-05 10:30:00', 'Orden laboratorio 5'),
(6, '2026-11-06 10:30:00', 'Orden laboratorio 6'),
(7, '2026-11-07 10:30:00', 'Orden laboratorio 7'),
(8, '2026-11-08 10:30:00', 'Orden laboratorio 8'),
(9, '2026-11-09 10:30:00', 'Orden laboratorio 9'),
(10, '2026-11-10 10:30:00', 'Orden laboratorio 10');

INSERT INTO lab_order_items (lab_order_id, lab_test_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5),
(6, 6),
(7, 7),
(8, 8),
(9, 9),
(10, 10);

INSERT INTO lab_results (lab_order_item_id, result_value, result_date, is_out_of_range, observations) VALUES
(1, 150, '2026-11-01 12:00:00', 1, 'Resultado de prueba'),
(2, 180, '2026-11-02 12:00:00', 0, 'Resultado de prueba'),
(3, 170, '2026-11-03 12:00:00', 1, 'Resultado de prueba'),
(4, 13, '2026-11-04 12:00:00', 0, 'Resultado de prueba'),
(5, 1, '2026-11-05 12:00:00', 0, 'Resultado de prueba'),
(6, 55, '2026-11-06 12:00:00', 1, 'Resultado de prueba'),
(7, 2, '2026-11-07 12:00:00', 0, 'Resultado de prueba'),
(8, 8, '2026-11-08 12:00:00', 0, 'Resultado de prueba'),
(9, 250, '2026-11-09 12:00:00', 0, 'Resultado de prueba'),
(10, 140, '2026-11-10 12:00:00', 0, 'Resultado de prueba');

INSERT INTO insurance_companies (name, tax_id, address, phone) VALUES
('Aseguradora 1', '9000000001', 'Direccion 1', '6076000001'),
('Aseguradora 2', '9000000002', 'Direccion 2', '6076000002'),
('Aseguradora 3', '9000000003', 'Direccion 3', '6076000003'),
('Aseguradora 4', '9000000004', 'Direccion 4', '6076000004'),
('Aseguradora 5', '9000000005', 'Direccion 5', '6076000005'),
('Aseguradora 6', '9000000006', 'Direccion 6', '6076000006'),
('Aseguradora 7', '9000000007', 'Direccion 7', '6076000007'),
('Aseguradora 8', '9000000008', 'Direccion 8', '6076000008'),
('Aseguradora 9', '9000000009', 'Direccion 9', '6076000009'),
('Aseguradora 10', '9000000010', 'Direccion 10', '6076000010');

INSERT INTO plans (name, plan_type, copay_percentage) VALUES
('Contributivo', 'CONTRIBUTIVO', 20),
('Subsidiado', 'SUBSIDIADO', 0),
('Prepagada', 'PREPAGADA', 10),
('Particular', 'PARTICULAR', 100);

INSERT INTO patient_affiliations (patient_id, insurance_company_id, plan_id, start_date, end_date, is_active) VALUES
(1, 1, 1, '2025-01-01', '2026-06-30', 0),
(1, 2, 3, '2026-07-01', NULL, 1),
(2, 2, 2, '2026-01-01', NULL, 1),
(3, NULL, 4, '2026-01-01', NULL, 1),
(4, 3, 1, '2026-01-01', NULL, 1),
(5, 4, 3, '2026-01-01', NULL, 1),
(6, 5, 2, '2026-01-01', NULL, 1),
(7, 6, 1, '2026-01-01', NULL, 1),
(8, 7, 3, '2026-01-01', NULL, 1),
(9, 8, 2, '2026-01-01', NULL, 1),
(10, 9, 1, '2026-01-01', '2026-11-29', 1);

INSERT INTO service_tariffs (service_id, plan_id, price, start_date, end_date) VALUES
(1, 1, 56000, '2026-01-01', '2026-12-31'),
(1, 2, 57000, '2026-01-01', '2026-12-31'),
(1, 3, 58000, '2026-01-01', '2026-12-31'),
(1, 4, 59000, '2026-01-01', '2026-12-31'),
(2, 1, 61000, '2026-01-01', '2026-12-31'),
(2, 2, 62000, '2026-01-01', '2026-12-31'),
(2, 3, 63000, '2026-01-01', '2026-12-31'),
(2, 4, 64000, '2026-01-01', '2026-12-31'),
(3, 1, 66000, '2026-01-01', '2026-12-31'),
(3, 2, 67000, '2026-01-01', '2026-12-31'),
(3, 3, 68000, '2026-01-01', '2026-12-31'),
(3, 4, 69000, '2026-01-01', '2026-12-31'),
(4, 1, 71000, '2026-01-01', '2026-12-31'),
(4, 2, 72000, '2026-01-01', '2026-12-31'),
(4, 3, 73000, '2026-01-01', '2026-12-31'),
(4, 4, 74000, '2026-01-01', '2026-12-31'),
(5, 1, 76000, '2026-01-01', '2026-12-31'),
(5, 2, 77000, '2026-01-01', '2026-12-31'),
(5, 3, 78000, '2026-01-01', '2026-12-31'),
(5, 4, 79000, '2026-01-01', '2026-12-31'),
(6, 1, 81000, '2026-01-01', '2026-12-31'),
(6, 2, 82000, '2026-01-01', '2026-12-31'),
(6, 3, 83000, '2026-01-01', '2026-12-31'),
(6, 4, 84000, '2026-01-01', '2026-12-31'),
(7, 1, 86000, '2026-01-01', '2026-12-31'),
(7, 2, 87000, '2026-01-01', '2026-12-31'),
(7, 3, 88000, '2026-01-01', '2026-12-31'),
(7, 4, 89000, '2026-01-01', '2026-12-31'),
(8, 1, 91000, '2026-01-01', '2026-12-31'),
(8, 2, 92000, '2026-01-01', '2026-12-31'),
(8, 3, 93000, '2026-01-01', '2026-12-31'),
(8, 4, 94000, '2026-01-01', '2026-12-31'),
(9, 1, 96000, '2026-01-01', '2026-12-31'),
(9, 2, 97000, '2026-01-01', '2026-12-31'),
(9, 3, 98000, '2026-01-01', '2026-12-31'),
(9, 4, 99000, '2026-01-01', '2026-12-31'),
(10, 1, 101000, '2026-01-01', '2026-12-31'),
(10, 2, 102000, '2026-01-01', '2026-12-31'),
(10, 3, 103000, '2026-01-01', '2026-12-31'),
(10, 4, 104000, '2026-01-01', '2026-12-31'),
(1, 4, 45000, '2025-01-01', '2025-12-31');

INSERT INTO invoices (medical_attention_id, patient_affiliation_id, plan_id, issue_date, total_amount, patient_amount, insurer_amount, status) VALUES
(1, 2, 3, '2026-11-01', 116000, 11600.0, 104400.0, 'PENDIENTE'),
(2, 3, 2, '2026-11-05', 124000, 0.0, 124000.0, 'PARCIAL'),
(3, 4, 4, '2026-11-08', 138000, 138000.0, 0.0, 'PAGADA'),
(4, 5, 1, '2026-11-12', 142000, 28400.0, 113600.0, 'ANULADA'),
(5, 6, 3, '2026-11-15', 156000, 15600.0, 140400.0, 'PARCIAL'),
(6, 7, 2, '2026-10-01', 164000, 0.0, 164000.0, 'PARCIAL'),
(7, 8, 1, '2026-10-05', 172000, 34400.0, 137600.0, 'PARCIAL'),
(8, 9, 3, '2026-11-20', 186000, 18600.0, 167400.0, 'PAGADA'),
(9, 10, 2, '2026-11-22', 194000, 0.0, 194000.0, 'PARCIAL'),
(10, 11, 1, '2026-11-25', 202000, 40400.0, 161600.0, 'PAGADA');

INSERT INTO invoice_items (invoice_id, service_id, quantity, unit_price, subtotal) VALUES
(1, 1, 2, 58000, 116000),
(2, 2, 2, 62000, 124000),
(3, 3, 2, 69000, 138000),
(4, 4, 2, 71000, 142000),
(5, 5, 2, 78000, 156000),
(6, 6, 2, 82000, 164000),
(7, 7, 2, 86000, 172000),
(8, 8, 2, 93000, 186000),
(9, 9, 2, 97000, 194000),
(10, 10, 2, 101000, 202000);

INSERT INTO payments (invoice_id, payment_date, amount, payment_method, reference) VALUES
(2, '2026-11-10 10:00:00', 30000, 'EFECTIVO', 'ABONO-2'),
(3, '2026-11-11 10:00:00', 138000, 'TARJETA', 'PAGO-3'),
(6, '2026-10-15 10:00:00', 20000, 'TRANSFERENCIA', 'ABONO-6'),
(7, '2026-10-16 10:00:00', 40000, 'PSE', 'ABONO-7'),
(8, '2026-11-22 10:00:00', 186000, 'TARJETA', 'PAGO-8'),
(10, '2026-11-26 10:00:00', 202000, 'EFECTIVO', 'PAGO-10'),
(5, '2026-11-16 10:00:00', 15000, 'PSE', 'ABONO-5'),
(9, '2026-11-23 10:00:00', 25000, 'TRANSFERENCIA', 'ABONO-9'),
(2, '2026-11-12 10:00:00', 10000, 'EFECTIVO', 'ABONO-2B'),
(5, '2026-11-17 10:00:00', 10000, 'EFECTIVO', 'ABONO-5B');

INSERT INTO monthly_production_summaries (medical_staff_id, month_start, attention_count, invoiced_amount) VALUES
(1, '2026-10-01', 2, 150000),
(2, '2026-10-01', 4, 300000),
(3, '2026-10-01', 6, 450000),
(4, '2026-10-01', 8, 600000),
(5, '2026-10-01', 10, 750000),
(6, '2026-10-01', 12, 900000),
(7, '2026-10-01', 14, 1050000),
(8, '2026-10-01', 16, 1200000),
(9, '2026-10-01', 18, 1350000),
(10, '2026-10-01', 20, 1500000);


-- Segunda toma de presión y diagnóstico de hipertensión para el paciente 1.
-- INSERT INTO attention_diagnoses (medical_attention_id,diagnosis_id,is_primary) VALUES (2,1,FALSE);

-- Tres UPDATE con SELECT previo.
SELECT id, email FROM patients WHERE id = 3;
UPDATE patients SET email = 'sofia.mendez@mail.com' WHERE id = 3;
SELECT id, is_active FROM medical_staff WHERE id = 10;
UPDATE medical_staff SET is_active = TRUE WHERE id = 10;
SELECT id, status FROM appointment_reminders WHERE id = 2;
UPDATE appointment_reminders SET status = 'ENVIADO', sent_at = '2026-12-02 08:01:00' WHERE id = 2;
SELECT id, status, cancellation_date FROM invoices WHERE id = 4;
UPDATE invoices SET cancellation_date='2026-11-12 11:00:00', cancellation_reason='Error de digitación', cancelled_by_user_id=1 WHERE id=4;

-- Dos DELETE de registros de prueba, cada uno con SELECT previo.
SELECT id, full_name, relationship, phone_number FROM emergency_contacts WHERE id = 12;
DELETE FROM emergency_contacts WHERE id = 12;
SELECT id, status FROM appointment_reminders WHERE id = 11;
DELETE FROM appointment_reminders WHERE id = 11;

-- Errores intencionales. Descomentar y ejecutar individualmente para evidenciar el error.
-- ⚠️ ESPERADO: ERROR 1062 (UNIQUE): documento duplicado dentro del mismo tipo.
-- INSERT INTO patients (document_type, document_number, first_name, last_name, birth_date, sex) VALUES ('CEDULA','100100001','Duplicado','Prueba','1990-01-01','OTRO');
-- ⚠️ ESPERADO: ERROR 1452 (FK): paciente inexistente.
-- INSERT INTO patient_phones (patient_id, phone_number, is_primary) VALUES (99999,'3000000000',0);
-- ⚠️ ESPERADO: ERROR 3819 (CHECK): rango de signos vitales no permitido.
-- INSERT INTO service_tariffs (service_id,plan_id,price,start_date,end_date) VALUES (1,1,-100,'2026-12-01','2026-11-30');
-- ⚠️ ESPERADO: ERROR 1265/1264 (ENUM): estado no permitido.
-- UPDATE appointments SET status = 'EN_ESPERA' WHERE id = 1;
