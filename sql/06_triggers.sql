-- ============================================================
-- 06_triggers.sql | Cinco triggers y pruebas
-- ============================================================
USE medicita_ips;
DELIMITER $$

DROP TRIGGER IF EXISTS trg_vital_signs_before_insert$$
CREATE TRIGGER trg_vital_signs_before_insert
BEFORE INSERT ON vital_signs FOR EACH ROW
BEGIN
    IF NEW.systolic_pressure NOT BETWEEN 60 AND 260
       OR NEW.diastolic_pressure NOT BETWEEN 30 AND 160
       OR NEW.diastolic_pressure >= NEW.systolic_pressure
       OR NEW.temperature NOT BETWEEN 30 AND 45
       OR NEW.heart_rate NOT BETWEEN 20 AND 250 THEN
       SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Signos vitales fuera de los rangos permitidos.';
    END IF;
END$$

DROP TRIGGER IF EXISTS trg_invoices_before_delete$$
CREATE TRIGGER trg_invoices_before_delete
BEFORE DELETE ON invoices FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Las facturas no se eliminan; deben anularse mediante el procedimiento autorizado.';
END$$

DROP TRIGGER IF EXISTS trg_appointments_after_update$$
CREATE TRIGGER trg_appointments_after_update
AFTER UPDATE ON appointments FOR EACH ROW
BEGIN
    IF NEW.status='CANCELADA' AND NEW.cancellation_reason_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Toda cancelación debe registrar un motivo.';
    END IF;
    IF NOT (OLD.status <=> NEW.status) THEN
        INSERT INTO appointment_status_history
          (appointment_id,previous_status,new_status,changed_at,responsible_user_id,cancellation_reason_id)
        VALUES
          (NEW.id,OLD.status,NEW.status,COALESCE(NULLIF(NEW.status_changed_at,OLD.status_changed_at),NOW()),NEW.responsible_user_id,NEW.cancellation_reason_id);
    END IF;
END$$

DROP TRIGGER IF EXISTS trg_payments_after_insert$$
CREATE TRIGGER trg_payments_after_insert
AFTER INSERT ON payments FOR EACH ROW
BEGIN
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_abonos DECIMAL(12,2);
    DECLARE v_estado VARCHAR(20);
    SELECT total_amount,status INTO v_total,v_estado FROM invoices WHERE id=NEW.invoice_id;
    IF v_estado <> 'ANULADA' THEN
        SELECT COALESCE(SUM(amount),0) INTO v_abonos FROM payments WHERE invoice_id=NEW.invoice_id;
        UPDATE invoices
        SET status=CASE WHEN v_abonos >= v_total THEN 'PAGADA' ELSE 'PARCIAL' END
        WHERE id=NEW.invoice_id;
    END IF;
END$$

DROP TRIGGER IF EXISTS trg_prescription_items_before_insert$$
CREATE TRIGGER trg_prescription_items_before_insert
BEFORE INSERT ON prescription_items FOR EACH ROW
BEGIN
    DECLARE v_paciente BIGINT;
    SELECT a.patient_id INTO v_paciente
    FROM prescriptions pr
    JOIN medical_attentions ma ON ma.id=pr.medical_attention_id
    JOIN appointments a ON a.id=ma.appointment_id
    WHERE pr.id=NEW.prescription_id;
    IF EXISTS (
      SELECT 1 FROM medication_active_ingredients mai
      JOIN patient_allergies pa ON pa.active_ingredient_id=mai.active_ingredient_id
      WHERE mai.medication_id=NEW.medication_id AND pa.patient_id=v_paciente
    ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No se puede formular: el paciente presenta alergia a un principio activo del medicamento.';
    END IF;
END$$
DELIMITER ;

-- Prueba permitida: signos vitales dentro de rango para una atención sin registro previo.
-- Si se ejecuta nuevamente, la FK y/o la unicidad pueden impedir repetirla.
-- Prueba permitida reversible: se reemplaza temporalmente la toma existente y se revierte.
-- START TRANSACTION;
-- DELETE FROM vital_signs WHERE medical_attention_id=11;
-- INSERT INTO vital_signs (medical_attention_id,systolic_pressure,diastolic_pressure,heart_rate,temperature,weight_kg,height_cm)
-- VALUES (11,118,78,72,36.6,68,172);
-- ROLLBACK;
-- ⚠️ ESPERADO: ERROR SQLSTATE 45000 por sistólica imposible (el trigger se ejecuta antes de la restricción UNIQUE).
-- INSERT INTO vital_signs (medical_attention_id,systolic_pressure,diastolic_pressure,heart_rate,temperature,weight_kg,height_cm)
-- VALUES (11,1200,80,72,36.6,68,172);
-- ⚠️ ESPERADO: ERROR SQLSTATE 45000 al intentar borrar factura.
-- DELETE FROM invoices WHERE id=1;
-- Prueba de T-3: cambiar estado de una cita de prueba y consultar historial.
-- UPDATE appointments SET status='CONFIRMADA', responsible_user_id=1 WHERE id=20;
-- SELECT * FROM appointment_status_history WHERE appointment_id=20 ORDER BY changed_at DESC;
-- Prueba del procedimiento de cancelación con motivo obligatorio y auditoría T-3.
-- CALL sp_cancelar_cita(16,1,1,NOW());
-- SELECT * FROM appointment_status_history WHERE appointment_id=16 ORDER BY changed_at DESC;
-- Prueba de T-4: insertar abono parcial y verificar estado automático.
-- INSERT INTO payments (invoice_id,payment_date,amount,payment_method,reference) VALUES (1,NOW(),1000,'EFECTIVO','PRUEBA-T4');
-- SELECT status FROM invoices WHERE id=1;
-- ⚠️ ESPERADO: ERROR SQLSTATE 45000 si el medicamento contiene un principio activo al que el paciente es alérgico.
-- INSERT INTO prescription_items (prescription_id,medication_id,dose,frequency,duration_days) VALUES (1,1,'1 tableta','Cada 8 horas',3);
