-- ============================================================
-- 05_procedimientos.sql | Cinco procedimientos y pruebas
-- ============================================================
USE medicita_ips;
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_registrar_paciente$$
CREATE PROCEDURE sp_registrar_paciente(
    IN p_tipo_documento VARCHAR(30), IN p_numero_documento VARCHAR(30),
    IN p_nombre VARCHAR(100), IN p_apellido VARCHAR(100), IN p_fecha_nacimiento DATE,
    IN p_sexo VARCHAR(20), IN p_direccion VARCHAR(255), IN p_ciudad VARCHAR(100),
    IN p_correo VARCHAR(150), IN p_telefono VARCHAR(30), OUT p_paciente_id BIGINT
)
BEGIN
    IF EXISTS (SELECT 1 FROM patients WHERE document_type = p_tipo_documento AND document_number = p_numero_documento) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe un paciente con ese tipo y número de documento.';
    END IF;
    INSERT INTO patients (document_type,document_number,first_name,last_name,birth_date,sex,address,city,email)
    VALUES (p_tipo_documento,p_numero_documento,p_nombre,p_apellido,p_fecha_nacimiento,p_sexo,p_direccion,p_ciudad,p_correo);
    SET p_paciente_id = LAST_INSERT_ID();
    INSERT INTO patient_phones (patient_id,phone_number,is_primary) VALUES (p_paciente_id,p_telefono,TRUE);
END$$

DROP PROCEDURE IF EXISTS sp_cancelar_cita$$
CREATE PROCEDURE sp_cancelar_cita(
    IN p_cita BIGINT, IN p_motivo BIGINT, IN p_responsable BIGINT, IN p_fecha DATETIME
)
BEGIN
    DECLARE v_estado VARCHAR(20);
    DECLARE v_existe INT DEFAULT 0;
    IF p_fecha IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Debe indicar la fecha de cancelación.'; END IF;
    IF p_motivo IS NULL OR NOT EXISTS (SELECT 1 FROM cancellation_reasons WHERE id=p_motivo AND is_active=TRUE) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Debe indicar un motivo de cancelación válido y activo.';
    END IF;
    SELECT COUNT(*) INTO v_existe FROM appointments WHERE id=p_cita;
    IF v_existe=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cita indicada no existe.'; END IF;
    SELECT status INTO v_estado FROM appointments WHERE id=p_cita;
    IF v_estado NOT IN ('PROGRAMADA','CONFIRMADA') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se pueden cancelar citas PROGRAMADAS o CONFIRMADAS.';
    END IF;
    UPDATE appointments SET status='CANCELADA', cancellation_reason_id=p_motivo,
           responsible_user_id=p_responsable, status_changed_at=p_fecha WHERE id=p_cita;
END$$

DROP PROCEDURE IF EXISTS sp_agendar_cita$$
CREATE PROCEDURE sp_agendar_cita(
    IN p_paciente BIGINT, IN p_medico BIGINT, IN p_especialidad BIGINT,
    IN p_consultorio BIGINT, IN p_tipo_cita BIGINT, IN p_inicio DATETIME,
    IN p_responsable BIGINT, OUT p_cita_id BIGINT
)
BEGIN
    DECLARE v_sede BIGINT;
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_duracion INT;
    DECLARE v_fin DATETIME;
    DECLARE v_dia VARCHAR(15);
    IF NOT EXISTS (SELECT 1 FROM patients WHERE id=p_paciente) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El paciente no existe.'; END IF;
    IF NOT EXISTS (SELECT 1 FROM medical_specialties WHERE medical_staff_id=p_medico AND specialty_id=p_especialidad) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El médico no tiene asignada esa especialidad.';
    END IF;
    SELECT COUNT(*) INTO v_existe FROM consulting_rooms WHERE id=p_consultorio;
    IF v_existe=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El consultorio no existe.'; END IF;
    SELECT site_id INTO v_sede FROM consulting_rooms WHERE id=p_consultorio;
    IF NOT EXISTS (SELECT 1 FROM medical_sites WHERE medical_staff_id=p_medico AND site_id=v_sede) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El médico no atiende en la sede del consultorio.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM appointment_types WHERE id=p_tipo_cita) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El tipo de cita no existe.';
    END IF;
    SELECT duration_minutes INTO v_duracion FROM appointment_types WHERE id=p_tipo_cita;
    SET v_fin=DATE_ADD(p_inicio, INTERVAL v_duracion MINUTE);
    SET v_dia=CASE DAYOFWEEK(p_inicio) WHEN 1 THEN 'DOMINGO' WHEN 2 THEN 'LUNES' WHEN 3 THEN 'MARTES' WHEN 4 THEN 'MIERCOLES' WHEN 5 THEN 'JUEVES' WHEN 6 THEN 'VIERNES' ELSE 'SABADO' END;
    IF NOT EXISTS (SELECT 1 FROM medical_schedules WHERE medical_staff_id=p_medico AND site_id=v_sede
                   AND consulting_room_id=p_consultorio AND day_of_week=v_dia
                   AND start_time<=TIME(p_inicio) AND end_time>=TIME(v_fin)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El intervalo no está dentro del horario del médico para ese consultorio.';
    END IF;
    IF fn_medico_disponible(p_medico,p_inicio,v_duracion)=0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El médico no está disponible: cruce de citas o novedad.';
    END IF;
    IF EXISTS (SELECT 1 FROM appointments WHERE consulting_room_id=p_consultorio AND status<>'CANCELADA'
               AND start_datetime<v_fin AND end_datetime>p_inicio) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El consultorio ya tiene una cita en ese intervalo.';
    END IF;
    INSERT INTO appointments (patient_id,medical_staff_id,specialty_id,site_id,consulting_room_id,
        appointment_type_id,start_datetime,end_datetime,responsible_user_id,status)
    VALUES (p_paciente,p_medico,p_especialidad,v_sede,p_consultorio,p_tipo_cita,p_inicio,v_fin,p_responsable,'PROGRAMADA');
    SET p_cita_id=LAST_INSERT_ID();
END$$

DROP PROCEDURE IF EXISTS sp_facturar_atencion$$
CREATE PROCEDURE sp_facturar_atencion(IN p_atencion BIGINT, IN p_fecha DATE, OUT p_factura_id BIGINT)
BEGIN
    DECLARE v_fin INT DEFAULT 0;
    DECLARE v_servicio BIGINT;
    DECLARE v_cantidad DECIMAL(10,2);
    DECLARE v_precio DECIMAL(12,2);
    DECLARE v_subtotal DECIMAL(12,2);
    DECLARE v_total DECIMAL(12,2) DEFAULT 0;
    DECLARE v_plan BIGINT;
    DECLARE v_afiliacion BIGINT DEFAULT NULL;
    DECLARE v_copago DECIMAL(5,2) DEFAULT 100;
    DECLARE v_paciente BIGINT;
    DECLARE cur_servicios CURSOR FOR SELECT service_id,quantity FROM attention_services WHERE medical_attention_id=p_atencion;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin=1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    IF NOT EXISTS (SELECT 1 FROM medical_attentions WHERE id=p_atencion) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La atención indicada no existe.';
    END IF;
    IF EXISTS (SELECT 1 FROM invoices WHERE medical_attention_id=p_atencion) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Esta atención ya tiene factura y no puede facturarse nuevamente.';
    END IF;
    SELECT a.patient_id INTO v_paciente FROM medical_attentions ma JOIN appointments a ON a.id=ma.appointment_id WHERE ma.id=p_atencion;
    SELECT pa.id,pa.plan_id,pl.copay_percentage INTO v_afiliacion,v_plan,v_copago
    FROM patient_affiliations pa JOIN plans pl ON pl.id=pa.plan_id
    WHERE pa.patient_id=v_paciente AND pa.is_active=TRUE AND pa.start_date<=p_fecha
      AND (pa.end_date IS NULL OR pa.end_date>=p_fecha) ORDER BY pa.start_date DESC LIMIT 1;
    SET v_fin=0; -- restablecer el indicador si la búsqueda de afiliación no encontró filas
    IF v_plan IS NULL THEN
        SELECT id,copay_percentage INTO v_plan,v_copago FROM plans WHERE plan_type='PARTICULAR';
        SET v_afiliacion=NULL; SET v_copago=100;
    END IF;
    START TRANSACTION;
    INSERT INTO invoices (medical_attention_id,patient_affiliation_id,plan_id,issue_date,total_amount,patient_amount,insurer_amount,status)
    VALUES (p_atencion,v_afiliacion,v_plan,p_fecha,0,0,0,'PENDIENTE');
    SET p_factura_id=LAST_INSERT_ID();
    OPEN cur_servicios;
    loop_servicios: LOOP
        FETCH cur_servicios INTO v_servicio,v_cantidad;
        IF v_fin=1 THEN LEAVE loop_servicios; END IF;
        SET v_precio=fn_tarifa_vigente(v_servicio,v_plan,p_fecha);
        SET v_subtotal=v_precio*v_cantidad;
        SET v_total=v_total+v_subtotal;
        INSERT INTO invoice_items (invoice_id,service_id,quantity,unit_price,subtotal)
        VALUES (p_factura_id,v_servicio,v_cantidad,v_precio,v_subtotal);
    END LOOP;
    CLOSE cur_servicios;
    UPDATE invoices SET total_amount=v_total,
      patient_amount=ROUND(v_total*v_copago/100,2),
      insurer_amount=v_total-ROUND(v_total*v_copago/100,2)
    WHERE id=p_factura_id;
    COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_reporte_produccion$$
CREATE PROCEDURE sp_reporte_produccion(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    DECLARE v_fin INT DEFAULT 0;
    DECLARE v_medico BIGINT;
    DECLARE v_atenciones INT;
    DECLARE v_facturado DECIMAL(12,2);
    DECLARE cur_medicos CURSOR FOR SELECT id FROM medical_staff WHERE is_active=TRUE ORDER BY id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin=1;
    DROP TEMPORARY TABLE IF EXISTS tmp_reporte_produccion;
    CREATE TEMPORARY TABLE tmp_reporte_produccion (
      medical_staff_id BIGINT, medico VARCHAR(220), atenciones INT,
      valor_facturado DECIMAL(12,2), promedio_por_atencion DECIMAL(12,2)
    );
    OPEN cur_medicos;
    loop_medicos: LOOP
      FETCH cur_medicos INTO v_medico;
      IF v_fin=1 THEN LEAVE loop_medicos; END IF;
      SELECT COUNT(DISTINCT ma.id),COALESCE(SUM(i.total_amount),0)
      INTO v_atenciones,v_facturado
      FROM medical_attentions ma JOIN appointments a ON a.id=ma.appointment_id
      LEFT JOIN invoices i ON i.medical_attention_id=ma.id AND i.status<>'ANULADA'
      WHERE a.medical_staff_id=v_medico AND DATE(ma.attention_date) BETWEEN p_desde AND p_hasta;
      INSERT INTO tmp_reporte_produccion
      SELECT v_medico,CONCAT(first_name,' ',last_name),v_atenciones,v_facturado,
             IF(v_atenciones=0,0,ROUND(v_facturado/v_atenciones,2))
      FROM medical_staff WHERE id=v_medico;
    END LOOP;
    CLOSE cur_medicos;
    SELECT * FROM tmp_reporte_produccion ORDER BY valor_facturado DESC, medico;
    DROP TEMPORARY TABLE tmp_reporte_produccion;
END$$
DELIMITER ;

-- Pruebas exitosas. Ejecutar individualmente.
SET @nuevo_paciente_id = NULL;
CALL sp_registrar_paciente('CEDULA','1099999999','Paciente','Prueba','1999-01-01','OTRO','Calle 1','Bucaramanga','prueba@mail.com','3001112233',@nuevo_paciente_id);
SELECT @nuevo_paciente_id AS paciente_creado;
CALL sp_reporte_produccion('2026-09-01','2026-11-30');
-- Caso de facturación de una atención de prueba aún no facturada.
INSERT INTO attention_services (medical_attention_id,service_id,quantity) VALUES (11,1,1);
SET @factura_nueva=NULL;
CALL sp_facturar_atencion(11,'2026-12-01',@factura_nueva);
SELECT @factura_nueva AS factura_creada;
-- Ejemplo de agendamiento válido según el horario de martes de médico 1, sede Cabecera, consultorio 1.
-- Si la fecha/hora ya está ocupada por datos previos, elegir otro intervalo libre dentro del horario.
-- SET @cita_nueva=NULL; CALL sp_agendar_cita(10,1,1,1,1,'2026-12-01 11:00:00',1,@cita_nueva); SELECT @cita_nueva;
-- ⚠️ ESPERADO: ERROR SQLSTATE 45000 por documento duplicado.
-- SET @id_error=NULL; CALL sp_registrar_paciente('CEDULA','100100001','Duplicado','Paciente','1990-01-01','OTRO',NULL,NULL,NULL,'3000000000',@id_error);
