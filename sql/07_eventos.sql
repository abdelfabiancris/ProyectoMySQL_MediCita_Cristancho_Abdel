-- ============================================================
-- 07_eventos.sql | Cinco eventos programados
-- Para pruebas académicas se usa corte fijo 2026-11-30.
-- ============================================================
USE medicita_ips;
SET GLOBAL event_scheduler = ON;
DELIMITER $$

DROP EVENT IF EXISTS evt_marcar_inasistencias_diario$$
CREATE EVENT evt_marcar_inasistencias_diario
ON SCHEDULE EVERY 1 DAY STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND
ON COMPLETION PRESERVE ENABLE
DO
BEGIN
  UPDATE appointments
  SET status='NO_ASISTIO', responsible_user_id=1
  WHERE status IN ('PROGRAMADA','CONFIRMADA')
    AND start_datetime < '2026-11-30 23:59:59';
END$$

DROP EVENT IF EXISTS evt_generar_recordatorios_diario$$
CREATE EVENT evt_generar_recordatorios_diario
ON SCHEDULE EVERY 1 DAY STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND
ON COMPLETION PRESERVE ENABLE
DO
BEGIN
  INSERT INTO appointment_reminders (appointment_id,channel,status,scheduled_at)
  SELECT a.id, CASE WHEN p.email IS NOT NULL THEN 'EMAIL' ELSE 'SMS' END,
         'PENDIENTE', DATE_SUB(a.start_datetime, INTERVAL 1 DAY)
  FROM appointments a JOIN patients p ON p.id=a.patient_id
  WHERE DATE(a.start_datetime)='2026-12-01'
    AND a.status IN ('PROGRAMADA','CONFIRMADA')
    AND NOT EXISTS (SELECT 1 FROM appointment_reminders r WHERE r.appointment_id=a.id);
END$$

DROP EVENT IF EXISTS evt_vencer_afiliaciones_diario$$
CREATE EVENT evt_vencer_afiliaciones_diario
ON SCHEDULE EVERY 1 DAY STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND
ON COMPLETION PRESERVE ENABLE
DO
BEGIN
  UPDATE patient_affiliations
  SET is_active=FALSE
  WHERE end_date IS NOT NULL AND end_date < '2026-11-30';
END$$

DROP EVENT IF EXISTS evt_marcar_facturas_vencidas_diario$$
CREATE EVENT evt_marcar_facturas_vencidas_diario
ON SCHEDULE EVERY 1 DAY STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND
ON COMPLETION PRESERVE ENABLE
DO
BEGIN
  UPDATE invoices
  SET status='VENCIDA'
  WHERE status IN ('PENDIENTE','PARCIAL')
    AND DATEDIFF('2026-11-30',issue_date) > 30;
END$$

DROP EVENT IF EXISTS evt_resumen_produccion_mensual$$
CREATE EVENT evt_resumen_produccion_mensual
ON SCHEDULE EVERY 1 MONTH STARTS CURRENT_TIMESTAMP + INTERVAL 2 SECOND
ON COMPLETION PRESERVE ENABLE
DO
BEGIN
  INSERT INTO monthly_production_summaries (medical_staff_id,month_start,attention_count,invoiced_amount)
  SELECT m.id,'2026-11-01',COUNT(DISTINCT ma.id),COALESCE(SUM(i.total_amount),0)
  FROM medical_staff m
  LEFT JOIN appointments a ON a.medical_staff_id=m.id
  LEFT JOIN medical_attentions ma ON ma.appointment_id=a.id
       AND ma.attention_date >= '2026-11-01' AND ma.attention_date < '2026-12-01'
  LEFT JOIN invoices i ON i.medical_attention_id=ma.id AND i.status<>'ANULADA'
  WHERE m.is_active=TRUE
  GROUP BY m.id
  ON DUPLICATE KEY UPDATE attention_count=VALUES(attention_count),invoiced_amount=VALUES(invoiced_amount);
END$$
DELIMITER ;

-- Prueba: esperar a que se dispare la primera ejecución (aprox. 4 segundos).
SELECT SLEEP(4);
SHOW EVENTS FROM medicita_ips;
-- Evidencia: consultar cambios generados por E-1 y los recordatorios creados por E-2.
SELECT * FROM appointment_status_history ORDER BY changed_at DESC LIMIT 20;
SELECT * FROM appointment_reminders ORDER BY id DESC LIMIT 20;
-- E-5: el resumen de noviembre se consulta aquí.
SELECT * FROM monthly_production_summaries WHERE month_start='2026-11-01';

-- Limpieza: deshabilitar eventos de prueba para que no sigan modificando los datos.
ALTER EVENT evt_marcar_inasistencias_diario DISABLE;
ALTER EVENT evt_generar_recordatorios_diario DISABLE;
ALTER EVENT evt_vencer_afiliaciones_diario DISABLE;
ALTER EVENT evt_marcar_facturas_vencidas_diario DISABLE;
ALTER EVENT evt_resumen_produccion_mensual DISABLE;
