-- ============================================================
-- 08_dcl.sql | Roles, usuarios, permisos y pruebas
-- Ejecutar como administrador MySQL 8.0.
-- Contraseñas de práctica: cambiarlas antes de cualquier uso real.
-- ============================================================
USE medicita_ips;

-- Procedimiento controlado para anular facturas. Facturas con abonos no se anulan.
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_anular_factura$$
CREATE PROCEDURE sp_anular_factura(IN p_factura BIGINT, IN p_fecha DATETIME, IN p_motivo VARCHAR(500))
SQL SECURITY DEFINER
BEGIN
    DECLARE v_estado VARCHAR(20);
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_abonos DECIMAL(12,2) DEFAULT 0;
    SELECT COUNT(*) INTO v_existe FROM invoices WHERE id=p_factura;
    IF v_existe=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La factura indicada no existe.'; END IF;
    SELECT status INTO v_estado FROM invoices WHERE id=p_factura;
    IF v_estado='ANULADA' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La factura ya se encuentra anulada.'; END IF;
    IF p_fecha IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Debe indicar la fecha de anulación.'; END IF;
    IF p_motivo IS NULL OR TRIM(p_motivo)='' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Debe indicar el motivo de anulación.'; END IF;
    SELECT COALESCE(SUM(amount),0) INTO v_abonos FROM payments WHERE invoice_id=p_factura;
    IF v_abonos>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No se puede anular una factura que tiene abonos registrados.'; END IF;
    UPDATE invoices SET status='ANULADA', cancellation_date=p_fecha, cancellation_reason=p_motivo
    WHERE id=p_factura;
END$$
DELIMITER ;

-- Crear roles.
CREATE ROLE IF NOT EXISTS 'rol_recepcion';
CREATE ROLE IF NOT EXISTS 'rol_medico';
CREATE ROLE IF NOT EXISTS 'rol_facturacion';
CREATE ROLE IF NOT EXISTS 'rol_auditor';
CREATE ROLE IF NOT EXISTS 'rol_admin_bd';

-- RECEPCIÓN: datos administrativos y agenda; sin acceso clínico ni financiero.
GRANT SELECT ON medicita_ips.patients TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.patient_phones TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.emergency_contacts TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.medical_staff TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.specialties TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.medical_specialties TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.sites TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.medical_sites TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.consulting_rooms TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.medical_schedules TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.appointment_types TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.cancellation_reasons TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.appointments TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.appointment_status_history TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.appointment_reminders TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.patient_affiliations TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.plans TO 'rol_recepcion';
GRANT SELECT ON medicita_ips.insurance_companies TO 'rol_recepcion';
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_registrar_paciente TO 'rol_recepcion';
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_agendar_cita TO 'rol_recepcion';
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_cancelar_cita TO 'rol_recepcion';

-- MÉDICO: consulta de pacientes/agenda y registro clínico; sin facturación.
GRANT SELECT ON medicita_ips.patients TO 'rol_medico';
GRANT SELECT ON medicita_ips.patient_phones TO 'rol_medico';
GRANT SELECT ON medicita_ips.medical_staff TO 'rol_medico';
GRANT SELECT ON medicita_ips.specialties TO 'rol_medico';
GRANT SELECT ON medicita_ips.sites TO 'rol_medico';
GRANT SELECT ON medicita_ips.consulting_rooms TO 'rol_medico';
GRANT SELECT ON medicita_ips.appointments TO 'rol_medico';
GRANT SELECT ON medicita_ips.appointment_types TO 'rol_medico';
GRANT SELECT ON medicita_ips.medical_schedules TO 'rol_medico';
GRANT SELECT ON medicita_ips.medical_attentions TO 'rol_medico';
GRANT SELECT ON medicita_ips.diagnoses TO 'rol_medico';
GRANT SELECT ON medicita_ips.services TO 'rol_medico';
GRANT SELECT ON medicita_ips.active_ingredients TO 'rol_medico';
GRANT SELECT ON medicita_ips.medications TO 'rol_medico';
GRANT SELECT ON medicita_ips.lab_tests TO 'rol_medico';
GRANT SELECT ON medicita_ips.patient_allergies TO 'rol_medico';
GRANT INSERT ON medicita_ips.medical_attentions TO 'rol_medico';
GRANT INSERT ON medicita_ips.vital_signs TO 'rol_medico';
GRANT INSERT ON medicita_ips.attention_diagnoses TO 'rol_medico';
GRANT INSERT ON medicita_ips.attention_services TO 'rol_medico';
GRANT INSERT ON medicita_ips.prescriptions TO 'rol_medico';
GRANT INSERT ON medicita_ips.prescription_items TO 'rol_medico';
GRANT INSERT ON medicita_ips.lab_orders TO 'rol_medico';
GRANT INSERT ON medicita_ips.lab_order_items TO 'rol_medico';
GRANT INSERT ON medicita_ips.lab_results TO 'rol_medico';

-- FACTURACIÓN: consulta de servicios/tarifas/atenciones y operaciones mediante objetos.
GRANT SELECT ON medicita_ips.medical_attentions TO 'rol_facturacion';
GRANT SELECT ON medicita_ips.appointments TO 'rol_facturacion';
GRANT SELECT ON medicita_ips.services TO 'rol_facturacion';
GRANT SELECT ON medicita_ips.attention_services TO 'rol_facturacion';
GRANT SELECT ON medicita_ips.service_tariffs TO 'rol_facturacion';
GRANT SELECT ON medicita_ips.plans TO 'rol_facturacion';
GRANT SELECT ON medicita_ips.patient_affiliations TO 'rol_facturacion';
GRANT SELECT ON medicita_ips.insurance_companies TO 'rol_facturacion';
GRANT SELECT ON medicita_ips.invoices TO 'rol_facturacion';
GRANT SELECT ON medicita_ips.invoice_items TO 'rol_facturacion';
GRANT SELECT ON medicita_ips.payments TO 'rol_facturacion';
GRANT INSERT ON medicita_ips.payments TO 'rol_facturacion';
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_facturar_atencion TO 'rol_facturacion';
GRANT EXECUTE ON PROCEDURE medicita_ips.sp_anular_factura TO 'rol_facturacion';

-- AUDITOR: lectura global excepto documento y datos de contacto del paciente.
GRANT SELECT (id,first_name,last_name,birth_date,sex) ON medicita_ips.patients TO 'rol_auditor';
GRANT SELECT ON medicita_ips.medical_staff TO 'rol_auditor';
GRANT SELECT ON medicita_ips.specialties TO 'rol_auditor';
GRANT SELECT ON medicita_ips.medical_specialties TO 'rol_auditor';
GRANT SELECT ON medicita_ips.sites TO 'rol_auditor';
GRANT SELECT ON medicita_ips.medical_sites TO 'rol_auditor';
GRANT SELECT ON medicita_ips.consulting_rooms TO 'rol_auditor';
GRANT SELECT ON medicita_ips.medical_schedules TO 'rol_auditor';
GRANT SELECT ON medicita_ips.medical_leaves TO 'rol_auditor';
GRANT SELECT ON medicita_ips.appointment_types TO 'rol_auditor';
GRANT SELECT ON medicita_ips.cancellation_reasons TO 'rol_auditor';
GRANT SELECT ON medicita_ips.system_users TO 'rol_auditor';
GRANT SELECT ON medicita_ips.appointments TO 'rol_auditor';
GRANT SELECT ON medicita_ips.appointment_status_history TO 'rol_auditor';
GRANT SELECT ON medicita_ips.appointment_reminders TO 'rol_auditor';
GRANT SELECT ON medicita_ips.satisfaction_surveys TO 'rol_auditor';
GRANT SELECT ON medicita_ips.medical_attentions TO 'rol_auditor';
GRANT SELECT ON medicita_ips.vital_signs TO 'rol_auditor';
GRANT SELECT ON medicita_ips.diagnoses TO 'rol_auditor';
GRANT SELECT ON medicita_ips.attention_diagnoses TO 'rol_auditor';
GRANT SELECT ON medicita_ips.services TO 'rol_auditor';
GRANT SELECT ON medicita_ips.attention_services TO 'rol_auditor';
GRANT SELECT ON medicita_ips.active_ingredients TO 'rol_auditor';
GRANT SELECT ON medicita_ips.medications TO 'rol_auditor';
GRANT SELECT ON medicita_ips.medication_active_ingredients TO 'rol_auditor';
GRANT SELECT ON medicita_ips.patient_allergies TO 'rol_auditor';
GRANT SELECT ON medicita_ips.prescriptions TO 'rol_auditor';
GRANT SELECT ON medicita_ips.prescription_items TO 'rol_auditor';
GRANT SELECT ON medicita_ips.lab_tests TO 'rol_auditor';
GRANT SELECT ON medicita_ips.lab_orders TO 'rol_auditor';
GRANT SELECT ON medicita_ips.lab_order_items TO 'rol_auditor';
GRANT SELECT ON medicita_ips.lab_results TO 'rol_auditor';
GRANT SELECT ON medicita_ips.insurance_companies TO 'rol_auditor';
GRANT SELECT ON medicita_ips.plans TO 'rol_auditor';
GRANT SELECT ON medicita_ips.patient_affiliations TO 'rol_auditor';
GRANT SELECT ON medicita_ips.service_tariffs TO 'rol_auditor';
GRANT SELECT ON medicita_ips.invoices TO 'rol_auditor';
GRANT SELECT ON medicita_ips.invoice_items TO 'rol_auditor';
GRANT SELECT ON medicita_ips.payments TO 'rol_auditor';
GRANT SELECT ON medicita_ips.monthly_production_summaries TO 'rol_auditor';

-- ADMINISTRADOR: privilegio total limitado a esta base.
GRANT ALL PRIVILEGES ON medicita_ips.* TO 'rol_admin_bd';

-- Usuarios de práctica.
CREATE USER IF NOT EXISTS 'recepcion_test'@'localhost' IDENTIFIED BY 'Practica_2026!';
CREATE USER IF NOT EXISTS 'medico_test'@'localhost' IDENTIFIED BY 'Practica_2026!';
CREATE USER IF NOT EXISTS 'facturacion_test'@'localhost' IDENTIFIED BY 'Practica_2026!';
CREATE USER IF NOT EXISTS 'auditor_test'@'localhost' IDENTIFIED BY 'Practica_2026!';
CREATE USER IF NOT EXISTS 'admin_bd_test'@'localhost' IDENTIFIED BY 'Practica_2026!';
GRANT 'rol_recepcion' TO 'recepcion_test'@'localhost';
GRANT 'rol_medico' TO 'medico_test'@'localhost';
GRANT 'rol_facturacion' TO 'facturacion_test'@'localhost';
GRANT 'rol_auditor' TO 'auditor_test'@'localhost';
GRANT 'rol_admin_bd' TO 'admin_bd_test'@'localhost';
SET DEFAULT ROLE ALL TO 'recepcion_test'@'localhost';
SET DEFAULT ROLE ALL TO 'medico_test'@'localhost';
SET DEFAULT ROLE ALL TO 'facturacion_test'@'localhost';
SET DEFAULT ROLE ALL TO 'auditor_test'@'localhost';
SET DEFAULT ROLE ALL TO 'admin_bd_test'@'localhost';

-- Evidencia de permisos.
SHOW GRANTS FOR 'recepcion_test'@'localhost';
SHOW GRANTS FOR 'medico_test'@'localhost';
SHOW GRANTS FOR 'facturacion_test'@'localhost';
SHOW GRANTS FOR 'auditor_test'@'localhost';
SHOW GRANTS FOR 'admin_bd_test'@'localhost';


-- ============================================================
-- PRUEBAS DCL DOCUMENTADAS
-- Las pruebas se ejecutaron individualmente con cada usuario.
-- Se conservan comentadas para evitar errores al ejecutar
-- el script completo.
-- ============================================================

-- 1. RECEPCIÓN
-- Acción permitida:
-- SELECT id, first_name, last_name
-- FROM medicita_ips.patients;
-- Resultado observado: consulta exitosa, 11 registros.

-- Acción denegada:
-- SELECT * FROM medicita_ips.diagnoses;
-- Resultado observado: ERROR 1142 (42000).
-- El usuario recepcion_test no tiene permiso SELECT sobre diagnoses.


-- 2. MÉDICO
-- Acción permitida:
-- SELECT id, status, start_datetime
-- FROM medicita_ips.appointments;
-- Resultado observado: consulta exitosa, 31 registros.

-- Acción denegada:
-- SELECT * FROM medicita_ips.invoices;
-- Resultado observado: ERROR 1142 (42000).
-- El usuario medico_test no tiene permiso SELECT sobre invoices.


-- 3. FACTURACIÓN
-- Acción permitida:
-- SELECT id, total_amount, status
-- FROM medicita_ips.invoices;
-- Resultado observado: consulta exitosa, 11 registros.

-- Acción denegada:
-- SELECT * FROM medicita_ips.diagnoses;
-- Resultado observado: ERROR 1142 (42000).
-- El usuario facturacion_test no tiene permiso SELECT sobre diagnoses.


-- 4. AUDITORÍA
-- Acción permitida:
-- SELECT id, first_name, last_name
-- FROM medicita_ips.patients;
-- Resultado observado: consulta exitosa, 11 registros.

-- Acción denegada:
-- SELECT document_number
-- FROM medicita_ips.patients;
-- Resultado observado: ERROR 1143 (42000).
-- El usuario auditor_test no tiene permiso SELECT sobre document_number.


-- 5. ADMINISTRADOR DE BASE DE DATOS
-- Acción permitida:
-- SHOW TABLES FROM medicita_ips;
-- Resultado observado: consulta exitosa, 42 tablas.

-- Acción denegada:
-- SELECT User, Host FROM mysql.user;
-- Resultado observado: ERROR 1142 (42000).
-- El usuario admin_bd_test tiene privilegios sobre medicita_ips,
-- pero no privilegios globales para consultar mysql.user.


-- ============================================================
-- LIMPIEZA OPCIONAL
-- NO EJECUTAR ANTES DE ENTREGAR LAS EVIDENCIAS.
-- Elimina los usuarios y roles creados para las pruebas.
-- ============================================================

-- Eliminar primero los usuarios de prueba.
-- DROP USER IF EXISTS 'recepcion_test'@'localhost';
-- DROP USER IF EXISTS 'medico_test'@'localhost';
-- DROP USER IF EXISTS 'facturacion_test'@'localhost';
-- DROP USER IF EXISTS 'auditor_test'@'localhost';
-- DROP USER IF EXISTS 'admin_bd_test'@'localhost';

-- Eliminar después los roles.
-- DROP ROLE IF EXISTS 'rol_recepcion';
-- DROP ROLE IF EXISTS 'rol_medico';
-- DROP ROLE IF EXISTS 'rol_facturacion';
-- DROP ROLE IF EXISTS 'rol_auditor';
-- DROP ROLE IF EXISTS 'rol_admin_bd';
