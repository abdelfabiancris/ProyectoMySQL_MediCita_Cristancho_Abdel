
USE medicita_ips;


-- Agregar estado de actividad del paciente
ALTER TABLE patients
ADD COLUMN is_active BOOLEAN NOT NULL DEFAULT TRUE;



-- ============================================================
-- 09_EXAMEN_CRONICOS.SQL
-- PROGRAMA DE PACIENTES CRONICOS
-- PARTE 1. DDL: CREACION DE 5 TABLAS
-- ============================================================

-- Eliminar primero las tablas hijas y luego las madres.
DROP TABLE IF EXISTS program_alerts;
DROP TABLE IF EXISTS control_measurements;
DROP TABLE IF EXISTS program_controls;
DROP TABLE IF EXISTS program_enrollments;
DROP TABLE IF EXISTS program_goals;

-- 1. METAS POR PROGRAMA E INDICADOR
CREATE TABLE program_goals (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    program ENUM('HIPERTENSION','DIABETES') NOT NULL,
    indicator ENUM(
        'PRESION_SISTOLICA',
        'PRESION_DIASTOLICA',
        'IMC',
        'COLESTEROL_LDL',
        'GLUCOSA_AYUNAS',
        'HBA1C'
    ) NOT NULL,
    minimum_value DECIMAL(10,2),
    maximum_value DECIMAL(10,2),
    unit VARCHAR(20) NOT NULL,
    CHECK (
        minimum_value IS NOT NULL
        OR maximum_value IS NOT NULL
    ),
    CHECK (
        minimum_value IS NULL
        OR maximum_value IS NULL
        OR maximum_value > minimum_value
    ),
    UNIQUE (program, indicator)
) ENGINE=InnoDB;

-- 2. INSCRIPCIONES DE PACIENTES
CREATE TABLE program_enrollments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id BIGINT NOT NULL,
    treating_physician_id BIGINT NOT NULL,
    program ENUM('HIPERTENSION','DIABETES') NOT NULL,
    enrollment_date DATE NOT NULL,
    interval_days SMALLINT NOT NULL,
    status ENUM('ACTIVA','EGRESADA') NOT NULL DEFAULT 'ACTIVA',
    exit_date DATE,
    exit_reason VARCHAR(250),
    CHECK (interval_days IN (30,60,90)),
    CHECK (
        (status = 'ACTIVA' AND exit_date IS NULL AND exit_reason IS NULL)
        OR
        (status = 'EGRESADA'
            AND exit_date IS NOT NULL
            AND exit_reason IS NOT NULL
            AND TRIM(exit_reason) <> ''
            AND exit_date >= enrollment_date)
    ),
    UNIQUE (patient_id, program),
    FOREIGN KEY (patient_id) REFERENCES patients(id),
    FOREIGN KEY (treating_physician_id) REFERENCES medical_staff(id)
) ENGINE=InnoDB;

-- 3. CONTROLES DEL PROGRAMA
CREATE TABLE program_controls (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id BIGINT NOT NULL,
    medical_attention_id BIGINT UNIQUE,
    scheduled_at DATETIME NOT NULL,
    control_type ENUM('ENFERMERIA','MEDICINA') NOT NULL,
    status ENUM(
        'PROGRAMADO',
        'REALIZADO',
        'INCUMPLIDO',
        'CANCELADO'
    ) NOT NULL DEFAULT 'PROGRAMADO',
    performed_at DATETIME,
    note VARCHAR(500),
    CHECK (
        (status = 'REALIZADO' AND performed_at IS NOT NULL)
        OR
        (status <> 'REALIZADO' AND performed_at IS NULL)
    ),
    UNIQUE (enrollment_id, scheduled_at),
    FOREIGN KEY (enrollment_id) REFERENCES program_enrollments(id),
    FOREIGN KEY (medical_attention_id) REFERENCES medical_attentions(id)
) ENGINE=InnoDB;

-- 4. MEDICIONES DE LOS CONTROLES
CREATE TABLE control_measurements (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    control_id BIGINT NOT NULL,
    indicator ENUM(
        'PRESION_SISTOLICA',
        'PRESION_DIASTOLICA',
        'IMC',
        'COLESTEROL_LDL',
        'GLUCOSA_AYUNAS',
        'HBA1C'
    ) NOT NULL,
    measured_value DECIMAL(10,2) NOT NULL,
    CHECK (measured_value > 0),
    UNIQUE (control_id, indicator),
    FOREIGN KEY (control_id) REFERENCES program_controls(id)
) ENGINE=InnoDB;

-- 5. ALERTAS DEL PROGRAMA
CREATE TABLE program_alerts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id BIGINT NOT NULL,
    measurement_id BIGINT,
    alert_type ENUM('FUERA_DE_META','SIN_CONTROL') NOT NULL,
    status ENUM('ABIERTA','GESTIONADA') NOT NULL DEFAULT 'ABIERTA',
    alert_date DATETIME NOT NULL,
    detail VARCHAR(500) NOT NULL,
    managed_at DATETIME,
    management_note VARCHAR(500),
    CHECK (
        (alert_type = 'FUERA_DE_META' AND measurement_id IS NOT NULL)
        OR
        (alert_type = 'SIN_CONTROL' AND measurement_id IS NULL)
    ),
    CHECK (
        (status = 'ABIERTA' AND managed_at IS NULL)
        OR
        (status = 'GESTIONADA' AND managed_at IS NOT NULL)
    ),
    FOREIGN KEY (enrollment_id) REFERENCES program_enrollments(id),
    FOREIGN KEY (measurement_id) REFERENCES control_measurements(id)
) ENGINE=InnoDB;

-- VERIFICACION DE LAS CINCO TABLAS
SHOW TABLES LIKE 'program_%';
SHOW TABLES LIKE 'control_%';



-- ============================================================
-- PARTE 2. DML: METAS DE LOS PROGRAMAS
-- ============================================================

INSERT INTO program_goals
(program, indicator, minimum_value, maximum_value, unit)
VALUES
('HIPERTENSION','PRESION_SISTOLICA',NULL,139,'mmHg'),
('HIPERTENSION','PRESION_DIASTOLICA',NULL,89,'mmHg'),
('HIPERTENSION','IMC',18.5,24.9,'kg/m2'),
('HIPERTENSION','COLESTEROL_LDL',NULL,129,'mg/dL'),
('DIABETES','GLUCOSA_AYUNAS',80,130,'mg/dL'),
('DIABETES','HBA1C',NULL,6.9,'%'),
('DIABETES','PRESION_SISTOLICA',NULL,139,'mmHg'),
('DIABETES','PRESION_DIASTOLICA',NULL,89,'mmHg'),
('DIABETES','IMC',18.5,24.9,'kg/m2'),
('DIABETES','COLESTEROL_LDL',NULL,99,'mg/dL');

-- Verificar las diez metas
SELECT * FROM program_goals
ORDER BY program, indicator;




-- Diagnosticos secundarios para la busqueda activa
-- No se modifica ningun diagnostico principal.

INSERT INTO attention_diagnoses
(medical_attention_id, diagnosis_id, is_primary)
SELECT x.medical_attention_id, x.diagnosis_id, 0
FROM (
    SELECT 3 AS medical_attention_id, 1 AS diagnosis_id
    UNION ALL SELECT 4, 1
    UNION ALL SELECT 5, 1
    UNION ALL SELECT 7, 1
    UNION ALL SELECT 8, 2
    UNION ALL SELECT 9, 2
    UNION ALL SELECT 10, 2
) AS x
WHERE NOT EXISTS (
    SELECT 1
    FROM attention_diagnoses ad
    WHERE ad.medical_attention_id = x.medical_attention_id
      AND ad.diagnosis_id = x.diagnosis_id
);



-- Diagnostico secundario E11 para Sofia
INSERT INTO attention_diagnoses
(medical_attention_id, diagnosis_id, is_primary)
SELECT 3, 2, 0
WHERE NOT EXISTS (
    SELECT 1
    FROM attention_diagnoses
    WHERE medical_attention_id = 3
        AND diagnosis_id = 2
    );

    -- Diagnostico secundario I10 para John Smith

INSERT INTO attention_diagnoses
(medical_attention_id, diagnosis_id, is_primary)
SELECT 6, 1, 0
WHERE NOT EXISTS (
    SELECT 1
    FROM attention_diagnoses
    WHERE medical_attention_id = 6
        AND diagnosis_id = 1
);


-- Verificar los diagnosticos cronicos
SELECT
    a.patient_id,
    p.first_name,
    p.last_name,
    d.cie10_code,
    d.name,
    ma.attention_date,
    ad.is_primary
FROM medical_attentions ma
JOIN appointments a ON a.id = ma.appointment_id
JOIN patients p ON p.id = a.patient_id
JOIN attention_diagnoses ad ON ad.medical_attention_id = ma.id
JOIN diagnoses d ON d.id = ad.diagnosis_id
WHERE d.cie10_code IN ('I10', 'E11')
ORDER BY a.patient_id, ma.attention_date;



-- ============================================================
-- INSCRIPCIONES AL PROGRAMA DE PACIENTES CRONICOS
-- 5 de hipertension y 5 de diabetes
-- ============================================================

INSERT INTO program_enrollments
(patient_id, treating_physician_id, program,
    enrollment_date, interval_days, status, exit_date, exit_reason)
VALUES
(1, 1, 'HIPERTENSION', '2026-11-03', 30, 'ACTIVA', NULL, NULL),
(3, 1, 'HIPERTENSION', '2026-11-10', 30, 'ACTIVA', NULL, NULL),
(4, 2, 'HIPERTENSION', '2026-11-06', 60, 'ACTIVA', NULL, NULL),
(5, 1, 'HIPERTENSION', '2026-11-02', 90, 'EGRESADA', '2026-12-01', 'Metas de control alcanzadas'),
(7, 2, 'HIPERTENSION', '2026-11-09', 30, 'ACTIVA', NULL, NULL),

(1, 2, 'DIABETES', '2026-11-03', 30, 'ACTIVA', NULL, NULL),
(6, 1, 'DIABETES', '2026-11-13', 30, 'ACTIVA', NULL, NULL),
(8, 2, 'DIABETES', '2026-11-05', 60, 'ACTIVA', NULL, NULL),
(9, 1, 'DIABETES', '2026-11-06', 90, 'EGRESADA', '2026-12-01', 'Metas de control alcanzadas'),
(10, 2, 'DIABETES', '2026-11-07', 30, 'ACTIVA', NULL, NULL);



-- Inscripcion adicional de Sofia en diabetes
INSERT INTO program_enrollments
(patient_id, treating_physician_id, program,
    enrollment_date, interval_days, status, exit_date, exit_reason)
VALUES
(3, 2, 'DIABETES', '2026-11-20', 30, 'ACTIVA', NULL, NULL);



-- Verificar las inscripciones
SELECT
    pe.id,
    p.first_name,
    p.last_name,
    pe.program,
    ms.first_name AS medico,
    pe.status
FROM program_enrollments pe
JOIN patients p ON p.id = pe.patient_id
JOIN medical_staff ms ON ms.id = pe.treating_physician_id
ORDER BY pe.program, pe.id;



-- ============================================================
-- CONTROLES DE PACIENTES CRONICOS
-- ============================================================

INSERT INTO program_controls
(enrollment_id, medical_attention_id, scheduled_at,
    control_type, status, performed_at, note)
VALUES
(1, 1,  '2026-11-03 09:00:00', 'ENFERMERIA', 'REALIZADO',
    '2026-11-03 09:00:00', 'Control de hipertension realizado'),

(2, 3,  '2026-11-10 09:00:00', 'ENFERMERIA', 'REALIZADO',
    '2026-11-10 09:00:00', 'Control de hipertension realizado'),

(3, 4,  '2026-11-06 09:00:00', 'ENFERMERIA', 'REALIZADO',
    '2026-11-06 09:00:00', 'Control de hipertension realizado'),

(4, 5,  '2026-11-02 09:00:00', 'ENFERMERIA', 'REALIZADO',
    '2026-11-02 09:00:00', 'Control de hipertension realizado'),

(5, 7,  '2026-11-09 09:00:00', 'ENFERMERIA', 'REALIZADO',
    '2026-11-09 09:00:00', 'Control de hipertension realizado'),

(6, 2,  '2026-11-04 09:00:00', 'ENFERMERIA', 'REALIZADO',
    '2026-11-04 09:00:00', 'Control de diabetes realizado'),

(7, 6,  '2026-11-13 09:00:00', 'ENFERMERIA', 'REALIZADO',
    '2026-11-13 09:00:00', 'Control de diabetes realizado'),

(8, 8,  '2026-11-05 09:00:00', 'ENFERMERIA', 'REALIZADO',
    '2026-11-05 09:00:00', 'Control de diabetes realizado'),

(9, 9,  '2026-11-06 09:00:00', 'ENFERMERIA', 'REALIZADO',
    '2026-11-06 09:00:00', 'Control de diabetes realizado'),

(10, 10, '2026-11-07 09:00:00', 'ENFERMERIA', 'REALIZADO',
    '2026-11-07 09:00:00', 'Control de diabetes realizado');

-- Verificar los controles
SELECT * FROM program_controls
ORDER BY enrollment_id;


-- Control de medicina enlazado con una atencion existente
INSERT INTO program_controls
(enrollment_id, medical_attention_id, scheduled_at,
    control_type, status, performed_at, note)
VALUES
(1, 11, '2026-12-01 09:30:00',
    'MEDICINA', 'REALIZADO',
    '2026-12-01 09:30:00',
    'Control medico de seguimiento de hipertension');

-- Insertar dos controles incumplidos para probar las alertas

INSERT INTO program_controls
(enrollment_id, scheduled_at, control_type, status, note)
VALUES
(1, '2026-12-15 09:00:00', 'ENFERMERIA',
    'INCUMPLIDO', 'Paciente no asistio al control'),

(2, '2026-12-16 09:00:00', 'ENFERMERIA',
    'INCUMPLIDO', 'Paciente no asistio al control');

-- Verificar los controles incumplidos

SELECT id, enrollment_id, scheduled_at, status, performed_at
FROM program_controls
WHERE status = 'INCUMPLIDO'
ORDER BY id;


-- Controles programados y cancelados para pruebas

INSERT INTO program_controls
(enrollment_id, scheduled_at, control_type, status, note)
VALUES
(3, '2026-11-25 10:00:00', 'ENFERMERIA',
    'PROGRAMADO', 'Control vencido pendiente de realizar'),

(4, '2026-12-10 09:00:00', 'ENFERMERIA',
    'PROGRAMADO', 'Control programado para diciembre'),

(5, '2026-12-12 11:00:00', 'MEDICINA',
    'CANCELADO', 'Control cancelado por el paciente');

-- ============================================================
-- MEDICIONES DE LOS CONTROLES CRONICOS
-- ============================================================

INSERT INTO control_measurements
(control_id, indicator, measured_value)
VALUES
(1, 'PRESION_SISTOLICA', 135),
(1, 'PRESION_DIASTOLICA', 85),
(2, 'PRESION_SISTOLICA', 145),
(2, 'PRESION_DIASTOLICA', 95),
(3, 'PRESION_SISTOLICA', 130),
(3, 'PRESION_DIASTOLICA', 82),
(4, 'PRESION_SISTOLICA', 125),
(4, 'PRESION_DIASTOLICA', 80),
(5, 'PRESION_SISTOLICA', 150),
(5, 'PRESION_DIASTOLICA', 92),
(6, 'GLUCOSA_AYUNAS', 125),
(6, 'HBA1C', 6.5),
(7, 'GLUCOSA_AYUNAS', 155),
(7, 'HBA1C', 7.8),
(8, 'GLUCOSA_AYUNAS', 110),
(8, 'HBA1C', 6.2),
(9, 'GLUCOSA_AYUNAS', 140),
(9, 'HBA1C', 7.2),
(10, 'GLUCOSA_AYUNAS', 118),
(10, 'HBA1C', 6.4);

-- Verificar mediciones
SELECT
    cm.id,
    cm.control_id,
    cm.indicator,
    cm.measured_value,
    pg.unit
FROM control_measurements cm
JOIN program_controls pc ON pc.id = cm.control_id
JOIN program_enrollments pe ON pe.id = pc.enrollment_id
JOIN program_goals pg
    ON pg.program = pe.program
    AND pg.indicator = cm.indicator
ORDER BY cm.control_id, cm.indicator;




-- ============================================================
-- ALERTAS POR MEDICIONES FUERA DE META
-- ============================================================

INSERT INTO program_alerts
(enrollment_id, measurement_id, alert_type,
    status, alert_date, detail)
SELECT
    pc.enrollment_id,
    cm.id,
    'FUERA_DE_META',
    'ABIERTA',
    pc.performed_at,
    CONCAT(
        cm.indicator,
        ': valor registrado ',
        cm.measured_value,
        ' ',
        pg.unit,
        '. Meta: ',
        COALESCE(CAST(pg.minimum_value AS CHAR), 'sin minimo'),
        ' - ',
        COALESCE(CAST(pg.maximum_value AS CHAR), 'sin maximo')
    )
FROM control_measurements cm
JOIN program_controls pc ON pc.id = cm.control_id
JOIN program_enrollments pe ON pe.id = pc.enrollment_id
JOIN program_goals pg
    ON pg.program = pe.program
    AND pg.indicator = cm.indicator
WHERE
    (pg.minimum_value IS NOT NULL
    AND cm.measured_value < pg.minimum_value)
    OR
    (pg.maximum_value IS NOT NULL
    AND cm.measured_value > pg.maximum_value);

-- Verificar alertas
SELECT
    id,
    enrollment_id,
    measurement_id,
    alert_type,
    status,
    detail
FROM program_alerts
ORDER BY id;


-- ALERTAS POR CONTROLES INCUMPLIDOS

INSERT INTO program_alerts
(enrollment_id, measurement_id, alert_type,
    status, alert_date, detail)
SELECT
    enrollment_id,
    NULL,
    'SIN_CONTROL',
    'ABIERTA',
    scheduled_at,
    CONCAT('Control incumplido. Fecha programada: ',
        DATE_FORMAT(scheduled_at, '%Y-%m-%d %H:%i'))
FROM program_controls
WHERE status = 'INCUMPLIDO'
    AND id IN (11, 12);

-- Verificar alertas
SELECT *
FROM program_alerts
ORDER BY id;

-- Gestionar alertas de prueba

UPDATE program_alerts
SET status = 'GESTIONADA',
    managed_at = NOW(),
    management_note = 'Se reviso la medicion y se contacto al paciente'
WHERE alert_type = 'FUERA_DE_META'
    AND measurement_id = 3
    AND status = 'ABIERTA';

UPDATE program_alerts
SET status = 'GESTIONADA',
    managed_at = NOW(),
    management_note = 'Se contacto al paciente para reprogramar el control'
WHERE alert_type = 'SIN_CONTROL'
    AND enrollment_id = 1
    AND status = 'ABIERTA';

-- Verificar las alertas gestionadas

SELECT
    id,
    enrollment_id,
    alert_type,
    status,
    alert_date,
    managed_at,
    management_note
FROM program_alerts
ORDER BY id;

-- ============================================================
-- PARTE 3. DQL: CONSULTAS DEL PROGRAMA
-- ============================================================

-- CONSULTA 1: ¿A quién hay que llamar en diciembre?
-- Negocio: controles de diciembre que siguen PROGRAMADOS.
-- Técnica: JOIN y LEFT JOIN para conservar pacientes sin teléfono.


SELECT
    DATE(pc.scheduled_at) AS fecha_control,
    CONCAT(p.first_name, ' ', p.last_name) AS paciente,
    pp.phone_number AS telefono_principal,
    pe.program AS programa,
    pc.control_type AS tipo_control,
    CONCAT(ms.first_name, ' ', ms.last_name) AS medico_tratante
FROM program_controls pc
JOIN program_enrollments pe
    ON pe.id = pc.enrollment_id
JOIN patients p
    ON p.id = pe.patient_id
JOIN medical_staff ms
    ON ms.id = pe.treating_physician_id
LEFT JOIN patient_phones pp
    ON pp.patient_id = p.id
    AND pp.is_primary = TRUE
WHERE pc.status = 'PROGRAMADO'
    AND pc.scheduled_at >= '2026-12-01'
    AND pc.scheduled_at < '2027-01-01'
ORDER BY fecha_control, paciente;



-- CONSULTA 2: ¿Qué mediciones de noviembre se salieron de la meta?
-- Negocio: revisar mediciones fuera de meta de controles realizados en noviembre.
-- Técnica: JOIN entre controles, inscripciones, mediciones y metas.

SELECT
    DATE(pc.performed_at) AS fecha,
    CONCAT(p.first_name, ' ', p.last_name) AS paciente,
    pe.program AS programa,
    cm.indicator AS indicador,
    cm.measured_value AS valor,
    pg.minimum_value AS meta_minima,
    pg.maximum_value AS meta_maxima
FROM control_measurements cm
JOIN program_controls pc
    ON pc.id = cm.control_id
JOIN program_enrollments pe
    ON pe.id = pc.enrollment_id
JOIN patients p
    ON p.id = pe.patient_id
JOIN program_goals pg
    ON pg.program = pe.program
    AND pg.indicator = cm.indicator
WHERE pc.status = 'REALIZADO'
    AND pc.performed_at >= '2026-11-01'
    AND pc.performed_at < '2026-12-01'
    AND (
        (pg.minimum_value IS NOT NULL
            AND cm.measured_value < pg.minimum_value)
        OR
        (pg.maximum_value IS NOT NULL
            AND cm.measured_value > pg.maximum_value)
    )
ORDER BY fecha, paciente, indicador;


-- CONSULTA 3: ¿Qué médicos tratantes tienen pacientes que no cumplen?
-- Negocio: medir el cumplimiento de los controles que ya debían realizarse.
-- Técnica: LEFT JOIN, agregaciones y SUM con CASE.

SELECT
    CONCAT(ms.first_name, ' ', ms.last_name) AS medico_tratante,
    COUNT(pc.id) AS controles_debidos,
    SUM(CASE
        WHEN pc.status = 'REALIZADO' THEN 1
        ELSE 0
    END) AS realizados,
    SUM(CASE
        WHEN pc.status <> 'REALIZADO' THEN 1
        ELSE 0
    END) AS no_realizados,
    ROUND(
        100 * SUM(CASE
            WHEN pc.status = 'REALIZADO' THEN 1
            ELSE 0
        END) / NULLIF(COUNT(pc.id), 0),
        2
    ) AS porcentaje_cumplimiento
FROM program_enrollments pe
JOIN medical_staff ms
    ON ms.id = pe.treating_physician_id
LEFT JOIN program_controls pc
    ON pc.enrollment_id = pe.id
    AND pc.scheduled_at < '2026-12-02'
    AND pc.status <> 'CANCELADO'
GROUP BY ms.id, ms.first_name, ms.last_name
HAVING COUNT(pc.id) > 0
ORDER BY porcentaje_cumplimiento, medico_tratante;



-- CONSULTA 4: ¿A quién falta inscribir?
-- Negocio: pacientes con diagnóstico confirmado que nunca se inscribieron.
-- Técnica: NOT EXISTS y MAX para obtener la atención más reciente.

SELECT
    p.document_number AS documento,
    CONCAT(p.first_name, ' ', p.last_name) AS paciente,
    CASE
        WHEN d.cie10_code = 'I10' THEN 'HIPERTENSION'
        WHEN d.cie10_code = 'E11' THEN 'DIABETES'
    END AS programa_sugerido,
    MAX(ma.attention_date) AS ultimo_diagnostico
FROM patients p
JOIN appointments a
    ON a.patient_id = p.id
JOIN medical_attentions ma
    ON ma.appointment_id = a.id
JOIN attention_diagnoses ad
    ON ad.medical_attention_id = ma.id
JOIN diagnoses d
    ON d.id = ad.diagnosis_id
WHERE d.cie10_code IN ('I10', 'E11')
AND NOT EXISTS (
    SELECT 1
    FROM program_enrollments pe
    WHERE pe.patient_id = p.id
        AND pe.program = CASE
            WHEN d.cie10_code = 'I10' THEN 'HIPERTENSION'
            WHEN d.cie10_code = 'E11' THEN 'DIABETES'
        END
)
GROUP BY
    p.id,
    p.document_number,
    p.first_name,
    p.last_name,
    d.cie10_code
ORDER BY paciente;



-- CONSULTA 5: ¿Quién está atrasado?
-- Negocio: identificar inscripciones activas que superaron su intervalo.
-- Técnica: subconsulta correlacionada para obtener el último control realizado.

SELECT
    CONCAT(p.first_name, ' ', p.last_name) AS paciente,
    pe.program AS programa,
    pe.interval_days AS intervalo_dias,
    ult.ultimo_control,
    DATEDIFF(
        '2027-01-01',
        COALESCE(ult.ultimo_control, pe.enrollment_date)
    ) AS dias_sin_control,
    DATEDIFF(
        '2027-01-01',
        COALESCE(ult.ultimo_control, pe.enrollment_date)
    ) - pe.interval_days AS dias_de_atraso
FROM program_enrollments pe
JOIN patients p
    ON p.id = pe.patient_id
LEFT JOIN (
    SELECT
        pc.enrollment_id,
        MAX(DATE(pc.performed_at)) AS ultimo_control
    FROM program_controls pc
    WHERE pc.status = 'REALIZADO'
        AND pc.performed_at < '2026-12-02'
    GROUP BY pc.enrollment_id
) ult
    ON ult.enrollment_id = pe.id
WHERE pe.status = 'ACTIVA'
    AND DATEDIFF(
        '2027-01-01',
        COALESCE(ult.ultimo_control, pe.enrollment_date)
        ) > pe.interval_days
ORDER BY dias_de_atraso DESC, paciente;



-- ============================================================
-- CONSULTA 6 (BONIFICACION +5): ULTIMA PRESION DE CADA HIPERTENSO
-- Negocio: obtener la presion sistolica mas reciente de cada
-- inscrito activo en hipertension, venga de programa o consulta.
-- Tecnica: UNION ALL y ROW_NUMBER() para elegir la toma reciente.
-- ============================================================

WITH presiones AS (

    -- Presiones tomadas en controles del programa
    SELECT
        pe.id AS enrollment_id,
        pc.performed_at AS ultima_toma,
        'PROGRAMA' AS origen,
        cm.measured_value AS sistolica
    FROM program_enrollments pe
    JOIN program_controls pc
        ON pc.enrollment_id = pe.id
    JOIN control_measurements cm
        ON cm.control_id = pc.id
    WHERE pe.program = 'HIPERTENSION'
        AND pe.status = 'ACTIVA'
        AND pc.status = 'REALIZADO'
        AND cm.indicator = 'PRESION_SISTOLICA'
        AND pc.performed_at < '2027-01-02'

    UNION ALL

    -- Presiones tomadas en consultas medicas
    SELECT
        pe.id AS enrollment_id,
        ma.attention_date AS ultima_toma,
        'CONSULTA' AS origen,
        vs.systolic_pressure AS sistolica
    FROM program_enrollments pe
    JOIN appointments a
        ON a.patient_id = pe.patient_id
    JOIN medical_attentions ma
        ON ma.appointment_id = a.id
    JOIN vital_signs vs
        ON vs.medical_attention_id = ma.id
    WHERE pe.program = 'HIPERTENSION'
        AND pe.status = 'ACTIVA'
        AND ma.attention_date < '2027-01-02'
),

presiones_ordenadas AS (
    SELECT
        enrollment_id,
        ultima_toma,
        origen,
        sistolica,
        ROW_NUMBER() OVER (
            PARTITION BY enrollment_id
            ORDER BY ultima_toma DESC
        ) AS posicion
    FROM presiones
)

SELECT
    CONCAT(p.first_name, ' ', p.last_name) AS paciente,
    po.ultima_toma,
    po.origen,
    po.sistolica,
    pg.maximum_value AS meta_maxima,
    CASE
        WHEN po.sistolica <= pg.maximum_value
            THEN 'EN_META'
        ELSE 'FUERA_DE_META'
    END AS estado
FROM presiones_ordenadas po
JOIN program_enrollments pe
    ON pe.id = po.enrollment_id
JOIN patients p
    ON p.id = pe.patient_id
JOIN program_goals pg
    ON pg.program = pe.program
    AND pg.indicator = 'PRESION_SISTOLICA'
WHERE po.posicion = 1
ORDER BY
    CASE
        WHEN po.sistolica > pg.maximum_value THEN 0
        ELSE 1
    END,
    po.sistolica DESC,
    paciente;



    -- ============================================================
-- PARTE 4. DQL AVANZADO
-- 4.1 FUNCION: fn_dias_sin_control
-- ============================================================

DROP FUNCTION IF EXISTS fn_dias_sin_control;

DELIMITER $$

CREATE FUNCTION fn_dias_sin_control(
    p_inscripcion BIGINT,
    p_fecha DATE
)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_fecha_inicio DATE;

    SELECT
        COALESCE(
            MAX(DATE(pc.performed_at)),
            pe.enrollment_date
        )
    INTO v_fecha_inicio
    FROM program_enrollments pe
    LEFT JOIN program_controls pc
        ON pc.enrollment_id = pe.id
        AND pc.status = 'REALIZADO'
        AND DATE(pc.performed_at) <= p_fecha
    WHERE pe.id = p_inscripcion
    GROUP BY pe.enrollment_date;

    IF v_fecha_inicio IS NULL THEN
        RETURN NULL;
    END IF;

    RETURN DATEDIFF(p_fecha, v_fecha_inicio);
END$$

DELIMITER ;

-- PRUEBAS DE fn_dias_sin_control

-- 1. Inscrito atrasado
SELECT fn_dias_sin_control(1, '2027-01-01')
AS dias_inscrito_atrasado;

-- 2. Inscrito sin controles realizados
SELECT fn_dias_sin_control(11, '2027-01-01')
AS dias_sin_controles;

-- 3. Inscrito al día
SELECT fn_dias_sin_control(3, '2026-12-01')
AS dias_inscrito_al_dia;

-- 4. Fecha anterior al último control
SELECT fn_dias_sin_control(1, '2026-11-02')
AS dias_fecha_anterior;

-- 5. Inscripción inexistente
SELECT fn_dias_sin_control(999, '2027-01-01')
AS dias_inscripcion_inexistente;



-- ============================================================
-- 4.2 PROCEDIMIENTO: sp_inscribir_paciente_cronico
-- ============================================================

DROP PROCEDURE IF EXISTS sp_inscribir_paciente_cronico;

DELIMITER $$

CREATE PROCEDURE sp_inscribir_paciente_cronico(
    IN p_paciente BIGINT,
    IN p_programa VARCHAR(20),
    IN p_medico BIGINT,
    IN p_fecha DATE,
    IN p_intervalo_dias SMALLINT,
    OUT p_inscripcion_id BIGINT
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_activo INT DEFAULT 0;
    DECLARE v_codigo VARCHAR(5);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_inscripcion_id = NULL;
        RESIGNAL;
    END;

    SET p_inscripcion_id = NULL;

    START TRANSACTION;

    -- 1. Validar que el programa exista
    IF p_programa NOT IN ('HIPERTENSION', 'DIABETES') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: el programa debe ser HIPERTENSION o DIABETES';
    END IF;

    -- 2. Validar intervalo de control
    IF p_intervalo_dias NOT IN (30, 60, 90) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: el intervalo debe ser 30, 60 o 90 dias';
    END IF;

    -- 3. Validar existencia del paciente
    SELECT COUNT(*) INTO v_existe
    FROM patients
    WHERE id = p_paciente;

    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: el paciente no existe';
    END IF;

    -- 4. Validar que el paciente este activo
    SELECT COUNT(*) INTO v_activo
    FROM patients
    WHERE id = p_paciente
      AND is_active = TRUE;

    IF v_activo = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: el paciente esta inactivo';
    END IF;

    -- 5. Validar existencia del medico
    SELECT COUNT(*) INTO v_existe
    FROM medical_staff
    WHERE id = p_medico;

    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: el medico tratante no existe';
    END IF;

    -- 6. Validar que el medico este activo
    SELECT COUNT(*) INTO v_activo
    FROM medical_staff
    WHERE id = p_medico
      AND is_active = TRUE;

    IF v_activo = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: el medico tratante esta inactivo';
    END IF;

    -- 7. Determinar el diagnostico requerido
    SET v_codigo = CASE
        WHEN p_programa = 'HIPERTENSION' THEN 'I10'
        WHEN p_programa = 'DIABETES' THEN 'E11'
    END;

    -- 8. Validar diagnostico confirmado en una atencion
    -- de la fecha de inscripcion o anterior
    SELECT COUNT(*) INTO v_existe
    FROM medical_attentions ma
    JOIN appointments a
        ON a.id = ma.appointment_id
    JOIN attention_diagnoses ad
        ON ad.medical_attention_id = ma.id
    JOIN diagnoses d
        ON d.id = ad.diagnosis_id
    WHERE a.patient_id = p_paciente
      AND d.cie10_code = v_codigo
      AND ma.attention_date <= p_fecha;

    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: el paciente no tiene el diagnostico confirmado antes de la inscripcion';
    END IF;

    -- 9. Validar que no exista otra inscripcion
    SELECT COUNT(*) INTO v_existe
    FROM program_enrollments
    WHERE patient_id = p_paciente
      AND program = p_programa;

    IF v_existe > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: el paciente ya esta inscrito en este programa';
    END IF;

    -- 10. Crear la inscripcion
    INSERT INTO program_enrollments
    (
        patient_id,
        treating_physician_id,
        program,
        enrollment_date,
        interval_days,
        status
    )
    VALUES
    (
        p_paciente,
        p_medico,
        p_programa,
        p_fecha,
        p_intervalo_dias,
        'ACTIVA'
    );

    SET p_inscripcion_id = LAST_INSERT_ID();

    -- 11. Programar el primer control de enfermeria
    INSERT INTO program_controls
    (
        enrollment_id,
        scheduled_at,
        control_type,
        status,
        note
    )
    VALUES
    (
        p_inscripcion_id,
        DATE_ADD(p_fecha, INTERVAL p_intervalo_dias DAY),
        'ENFERMERIA',
        'PROGRAMADO',
        'Primer control generado automaticamente'
    );

    COMMIT;
END$$

DELIMITER ;



-- Crear rol y usuario
CREATE ROLE IF NOT EXISTS 'rol_enfermeria_cronicos';

CREATE USER IF NOT EXISTS 'enfermera_medicita'@'localhost'
IDENTIFIED BY '12345678';

-- Consultar información del programa
GRANT SELECT ON medicita_ips.program_goals
TO 'rol_enfermeria_cronicos';

GRANT SELECT ON medicita_ips.program_enrollments
TO 'rol_enfermeria_cronicos';

GRANT SELECT, INSERT, UPDATE ON medicita_ips.program_controls
TO 'rol_enfermeria_cronicos';

GRANT SELECT, INSERT ON medicita_ips.control_measurements
TO 'rol_enfermeria_cronicos';

GRANT SELECT, UPDATE ON medicita_ips.program_alerts
TO 'rol_enfermeria_cronicos';

-- Asignar el rol al usuario
GRANT 'rol_enfermeria_cronicos'
TO 'enfermera_medicita'@'localhost';

SET DEFAULT ROLE 'rol_enfermeria_cronicos'
TO 'enfermera_medicita'@'localhost';
