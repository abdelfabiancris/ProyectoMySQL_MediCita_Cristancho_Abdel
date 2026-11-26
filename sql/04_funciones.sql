-- ============================================================
-- 04_funciones.sql | Cinco funciones y pruebas
-- MySQL 8.0. Ejecutar después de 01_ddl.sql y 02_dml.sql.
-- ============================================================
USE medicita_ips;
DELIMITER $$

DROP FUNCTION IF EXISTS fn_edad$$
CREATE FUNCTION fn_edad(p_fecha_nacimiento DATE, p_fecha_ref DATE)
RETURNS INT DETERMINISTIC NO SQL
BEGIN
    IF p_fecha_nacimiento IS NULL OR p_fecha_ref IS NULL OR p_fecha_nacimiento > p_fecha_ref THEN
        RETURN NULL;
    END IF;
    RETURN TIMESTAMPDIFF(YEAR, p_fecha_nacimiento, p_fecha_ref);
END$$

DROP FUNCTION IF EXISTS fn_imc$$
CREATE FUNCTION fn_imc(p_peso_kg DECIMAL(8,2), p_talla_cm DECIMAL(8,2))
RETURNS DECIMAL(6,2) DETERMINISTIC NO SQL
BEGIN
    IF p_peso_kg IS NULL OR p_talla_cm IS NULL OR p_talla_cm = 0 THEN
        RETURN NULL;
    END IF;
    RETURN ROUND(p_peso_kg / POW(p_talla_cm / 100, 2), 2);
END$$

DROP FUNCTION IF EXISTS fn_tarifa_vigente$$
CREATE FUNCTION fn_tarifa_vigente(p_servicio BIGINT, p_plan BIGINT, p_fecha DATE)
RETURNS DECIMAL(12,2) NOT DETERMINISTIC READS SQL DATA
BEGIN
    DECLARE v_precio DECIMAL(12,2) DEFAULT NULL;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_precio=NULL;
    SELECT price INTO v_precio
    FROM service_tariffs
    WHERE service_id = p_servicio AND plan_id = p_plan
      AND start_date <= p_fecha AND end_date >= p_fecha
    ORDER BY start_date DESC LIMIT 1;
    IF v_precio IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No existe una tarifa vigente para el servicio y plan indicados.';
    END IF;
    RETURN v_precio;
END$$

DROP FUNCTION IF EXISTS fn_saldo_factura$$
CREATE FUNCTION fn_saldo_factura(p_factura BIGINT)
RETURNS DECIMAL(12,2) NOT DETERMINISTIC READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2) DEFAULT NULL;
    DECLARE v_estado VARCHAR(20);
    DECLARE v_abonos DECIMAL(12,2) DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_total=NULL;
    SELECT total_amount, status INTO v_total, v_estado FROM invoices WHERE id = p_factura;
    IF v_total IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La factura indicada no existe.';
    END IF;
    IF v_estado = 'ANULADA' THEN RETURN 0; END IF;
    SELECT COALESCE(SUM(amount),0) INTO v_abonos FROM payments WHERE invoice_id = p_factura;
    RETURN GREATEST(v_total - v_abonos, 0);
END$$

DROP FUNCTION IF EXISTS fn_medico_disponible$$
CREATE FUNCTION fn_medico_disponible(p_medico BIGINT, p_inicio DATETIME, p_duracion_min INT)
RETURNS TINYINT NOT DETERMINISTIC READS SQL DATA
BEGIN
    DECLARE v_fin DATETIME;
    DECLARE v_dia VARCHAR(15);
    DECLARE v_hora TIME;
    DECLARE v_hora_fin TIME;
    DECLARE v_en_horario INT DEFAULT 0;
    DECLARE v_novedad INT DEFAULT 0;
    DECLARE v_cruce INT DEFAULT 0;
    IF p_medico IS NULL OR p_inicio IS NULL OR p_duracion_min IS NULL OR p_duracion_min <= 0 THEN
        RETURN 0;
    END IF;
    SET v_fin = DATE_ADD(p_inicio, INTERVAL p_duracion_min MINUTE);
    SET v_hora = TIME(p_inicio);
    SET v_hora_fin = TIME(v_fin);
    SET v_dia = CASE DAYOFWEEK(p_inicio)
        WHEN 1 THEN 'DOMINGO' WHEN 2 THEN 'LUNES' WHEN 3 THEN 'MARTES'
        WHEN 4 THEN 'MIERCOLES' WHEN 5 THEN 'JUEVES' WHEN 6 THEN 'VIERNES'
        WHEN 7 THEN 'SABADO' END;
    SELECT COUNT(*) INTO v_en_horario
    FROM medical_schedules
    WHERE medical_staff_id = p_medico AND day_of_week = v_dia
      AND start_time <= v_hora AND end_time >= v_hora_fin;
    SELECT COUNT(*) INTO v_novedad FROM medical_leaves
    WHERE medical_staff_id = p_medico
      AND DATE(p_inicio) <= end_date AND DATE(v_fin) >= start_date;
    SELECT COUNT(*) INTO v_cruce FROM appointments
    WHERE medical_staff_id = p_medico AND status <> 'CANCELADA'
      AND start_datetime < v_fin AND end_datetime > p_inicio;
    RETURN IF(v_en_horario > 0 AND v_novedad = 0 AND v_cruce = 0, 1, 0);
END$$
DELIMITER ;

-- Pruebas de funciones: casos normales y límites.
SELECT fn_edad('1990-05-10','2026-11-30') AS edad_esperada_36;
SELECT fn_imc(70,175) AS imc_aproximado_22_86;
SELECT fn_imc(70,0) AS imc_nulo_por_talla_cero;
SELECT fn_tarifa_vigente(1,4,'2026-11-30') AS tarifa_particular_vigente;
SELECT fn_saldo_factura(1) AS saldo_factura_1;
SELECT fn_medico_disponible(1,'2026-12-01 08:00:00',30) AS disponibilidad_medico_1;
-- ⚠️ ESPERADO: ERROR SQLSTATE 45000 por tarifa inexistente (descomentar para probar).
-- SELECT fn_tarifa_vigente(999,999,'2026-11-30');
