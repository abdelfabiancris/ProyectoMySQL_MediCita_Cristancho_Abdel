-- ============================================================
-- 03_dql.sql | 30 consultas solicitadas
-- Corte de información: 2026-11-30
-- Ejecutar después de 01_ddl.sql y 02_dml.sql.
-- ============================================================
USE medicita_ips;

-- 1. Pacientes nacidos antes de 1960. Técnica: WHERE + ORDER BY.
SELECT CONCAT(document_type, ' ', document_number) AS documento,
       CONCAT(first_name, ' ', last_name) AS nombre_completo, birth_date
FROM patients WHERE birth_date < '1960-01-01' ORDER BY birth_date ASC;

-- 2. Médicos activos con registro y correo. Técnica: filtro y ordenamiento.
SELECT medical_record_number, CONCAT(first_name, ' ', last_name) AS medico,
       institutional_email
FROM medical_staff WHERE is_active = TRUE ORDER BY last_name, first_name;

-- 3. Citas iniciadas entre el 1 y el 7 de diciembre inclusive. Técnica: rango semiabierto.
SELECT id, start_datetime, end_datetime, status
FROM appointments
WHERE start_datetime >= '2026-12-01 00:00:00'
  AND start_datetime < '2026-12-08 00:00:00'
ORDER BY start_datetime;

-- 4. Exámenes de laboratorio en mg/dL. Técnica: filtro por unidad.
SELECT name, unit, reference_min, reference_max
FROM lab_tests WHERE unit = 'mg/dL' ORDER BY name;

-- 5. Cantidad de citas por estado. Técnica: GROUP BY.
SELECT status, COUNT(*) AS total_citas
FROM appointments GROUP BY status ORDER BY total_citas DESC, status;

-- 6. Facturas de noviembre mayores a 150.000. Técnica: filtro por fechas y monto.
SELECT id, issue_date, total_amount, status
FROM invoices
WHERE issue_date >= '2026-11-01' AND issue_date < '2026-12-01'
  AND total_amount > 150000
ORDER BY total_amount DESC;

-- 7. Pacientes sin correo. Técnica: IS NULL.
SELECT id, document_type, document_number, first_name, last_name
FROM patients WHERE email IS NULL ORDER BY last_name;

-- 8. Cinco servicios con tarifa vigente más alta para PARTICULAR al corte.
SELECT s.cups_code, s.name, st.price
FROM services s JOIN service_tariffs st ON st.service_id = s.id
JOIN plans p ON p.id = st.plan_id
WHERE p.plan_type = 'PARTICULAR'
  AND st.start_date <= '2026-11-30' AND st.end_date >= '2026-11-30'
ORDER BY st.price DESC LIMIT 5;

-- 9. Agenda del martes 1 de diciembre. Técnica: JOIN de seis tablas.
SELECT TIME(a.start_datetime) AS hora,
       CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       CONCAT(m.first_name, ' ', m.last_name) AS medico,
       sp.name AS especialidad, cr.room_number AS consultorio, si.name AS sede
FROM appointments a
JOIN patients p ON p.id = a.patient_id
JOIN medical_staff m ON m.id = a.medical_staff_id
JOIN specialties sp ON sp.id = a.specialty_id
JOIN consulting_rooms cr ON cr.id = a.consulting_room_id
JOIN sites si ON si.id = a.site_id
WHERE a.start_datetime >= '2026-12-01 00:00:00'
  AND a.start_datetime < '2026-12-02 00:00:00'
ORDER BY a.start_datetime;

-- 10. Afiliación vigente al corte. Técnica: JOIN y condición de vigencia.
SELECT p.id AS patient_id, CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       ic.name AS aseguradora, pl.name AS plan, pa.start_date, pa.end_date
FROM patients p
JOIN patient_affiliations pa ON pa.patient_id = p.id
JOIN plans pl ON pl.id = pa.plan_id
LEFT JOIN insurance_companies ic ON ic.id = pa.insurance_company_id
WHERE pa.start_date <= '2026-11-30'
  AND (pa.end_date IS NULL OR pa.end_date >= '2026-11-30')
  AND pa.is_active = TRUE AND pl.plan_type <> 'PARTICULAR'
ORDER BY paciente;

-- 11. Cada médico con especialidades y sedes, una fila por combinación.
SELECT CONCAT(m.first_name, ' ', m.last_name) AS medico,
       sp.name AS especialidad, si.name AS sede
FROM medical_staff m
JOIN medical_specialties ms ON ms.medical_staff_id = m.id
JOIN specialties sp ON sp.id = ms.specialty_id
JOIN medical_sites mx ON mx.medical_staff_id = m.id
JOIN sites si ON si.id = mx.site_id
ORDER BY medico, especialidad, sede;

-- 12. Diagnósticos principales de atenciones de noviembre.
SELECT ma.attention_date, CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       CONCAT(m.first_name, ' ', m.last_name) AS medico,
       d.cie10_code, d.name AS diagnostico
FROM medical_attentions ma
JOIN appointments a ON a.id = ma.appointment_id
JOIN patients p ON p.id = a.patient_id
JOIN medical_staff m ON m.id = a.medical_staff_id
JOIN attention_diagnoses ad ON ad.medical_attention_id = ma.id AND ad.is_primary = TRUE
JOIN diagnoses d ON d.id = ad.diagnosis_id
WHERE ma.attention_date >= '2026-11-01' AND ma.attention_date < '2026-12-01'
ORDER BY ma.attention_date;

-- 13. Fórmulas emitidas con medicamento y principio activo.
SELECT pr.prescription_date, CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       CONCAT(med.first_name, ' ', med.last_name) AS medico,
       md.name AS medicamento, ai.name AS principio_activo,
       pi.dose, pi.frequency, pi.duration_days AS dias
FROM prescriptions pr
JOIN medical_attentions ma ON ma.id = pr.medical_attention_id
JOIN appointments a ON a.id = ma.appointment_id
JOIN patients p ON p.id = a.patient_id
JOIN medical_staff med ON med.id = a.medical_staff_id
JOIN prescription_items pi ON pi.prescription_id = pr.id
JOIN medications md ON md.id = pi.medication_id
JOIN medication_active_ingredients mai ON mai.medication_id = md.id
JOIN active_ingredients ai ON ai.id = mai.active_ingredient_id
ORDER BY pr.prescription_date;

-- 14. Resultados de laboratorio fuera de rango.
SELECT p.id AS patient_id, CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       lt.name AS examen, lr.result_value AS valor, lt.unit AS unidad,
       lt.reference_min AS minimo, lt.reference_max AS maximo
FROM lab_results lr
JOIN lab_order_items loi ON loi.id = lr.lab_order_item_id
JOIN lab_tests lt ON lt.id = loi.lab_test_id
JOIN lab_orders lo ON lo.id = loi.lab_order_id
JOIN medical_attentions ma ON ma.id = lo.medical_attention_id
JOIN appointments a ON a.id = ma.appointment_id
JOIN patients p ON p.id = a.patient_id
WHERE lr.result_value < lt.reference_min OR lr.result_value > lt.reference_max
ORDER BY paciente, examen;

-- 15. Citas canceladas, motivo, responsable y fecha desde el historial.
SELECT a.id AS cita_id, CONCAT(p.first_name, ' ', p.last_name) AS paciente,
       cr.name AS motivo, su.full_name AS responsable, h.changed_at AS fecha_cancelacion
FROM appointment_status_history h
JOIN appointments a ON a.id = h.appointment_id
JOIN patients p ON p.id = a.patient_id
JOIN system_users su ON su.id = h.responsible_user_id
JOIN cancellation_reasons cr ON cr.id = h.cancellation_reason_id
WHERE h.new_status = 'CANCELADA' ORDER BY h.changed_at;

-- 16. Atenciones por especialidad y mes, con al menos tres. Técnica: GROUP BY + HAVING.
SELECT sp.name AS especialidad, DATE_FORMAT(ma.attention_date, '%Y-%m') AS periodo,
       COUNT(*) AS total_atenciones
FROM medical_attentions ma
JOIN appointments a ON a.id = ma.appointment_id
JOIN specialties sp ON sp.id = a.specialty_id
GROUP BY sp.id, sp.name, DATE_FORMAT(ma.attention_date, '%Y-%m')
HAVING COUNT(*) >= 3 ORDER BY periodo, especialidad;

-- 17. Médicos activos sin citas en diciembre. Técnica: LEFT JOIN anti-join.
SELECT m.id, m.medical_record_number, CONCAT(m.first_name, ' ', m.last_name) AS medico
FROM medical_staff m
LEFT JOIN appointments a ON a.medical_staff_id = m.id
 AND a.start_datetime >= '2026-12-01' AND a.start_datetime < '2027-01-01'
WHERE m.is_active = TRUE AND a.id IS NULL ORDER BY medico;

-- 18. Porcentaje de inasistencia por sede antes del corte, incluyendo canceladas en denominador.
SELECT si.name AS sede,
       ROUND(100.0 * SUM(a.status = 'NO_ASISTIO') / NULLIF(COUNT(*),0), 2) AS porcentaje_inasistencia
FROM appointments a JOIN sites si ON si.id = a.site_id
WHERE a.start_datetime < '2026-12-01 00:00:00'
GROUP BY si.id, si.name ORDER BY porcentaje_inasistencia DESC;

-- 19. Facturado, abonado y saldo por aseguradora. Agregaciones separadas para evitar duplicar montos.
SELECT ic.name AS aseguradora, COALESCE(f.total_facturado,0) AS total_facturado,
       COALESCE(pg.total_abonado,0) AS total_abonado,
       COALESCE(f.total_facturado,0)-COALESCE(pg.total_abonado,0) AS saldo
FROM insurance_companies ic
LEFT JOIN (
  SELECT pa.insurance_company_id, SUM(i.total_amount) AS total_facturado
  FROM invoices i JOIN patient_affiliations pa ON pa.id = i.patient_affiliation_id
  WHERE i.status <> 'ANULADA' GROUP BY pa.insurance_company_id
) f ON f.insurance_company_id = ic.id
LEFT JOIN (
  SELECT pa.insurance_company_id, SUM(p.amount) AS total_abonado
  FROM payments p JOIN invoices i ON i.id = p.invoice_id
  JOIN patient_affiliations pa ON pa.id = i.patient_affiliation_id
  WHERE i.status <> 'ANULADA' GROUP BY pa.insurance_company_id
) pg ON pg.insurance_company_id = ic.id
ORDER BY aseguradora;

-- 20. Promedio de satisfacción por médico, mínimo dos encuestas.
SELECT CONCAT(m.first_name, ' ', m.last_name) AS medico,
       ROUND(AVG(ss.rating),2) AS promedio_satisfaccion, COUNT(*) AS numero_encuestas
FROM satisfaction_surveys ss
JOIN appointments a ON a.id = ss.appointment_id
JOIN medical_staff m ON m.id = a.medical_staff_id
GROUP BY m.id, m.first_name, m.last_name
HAVING COUNT(*) >= 2 ORDER BY promedio_satisfaccion DESC;

-- -- 21. Pacientes cuyo número de citas supera el promedio por paciente.
-- Técnica: subconsulta en FROM y LEFT JOIN.

SELECT p.id, CONCAT(p.first_name, ' ', p.last_name) AS paciente, COUNT(a.id) AS total_citas
FROM patients p
LEFT JOIN appointments a ON a.patient_id = p.id
GROUP BY p.id, p.first_name, p.last_name
HAVING COUNT(a.id) > (
    SELECT AVG(x.total_citas)
    FROM (
        SELECT p2.id, COUNT(a2.id) AS total_citas
        FROM patients p2
        LEFT JOIN appointments a2 ON a2.patient_id = p2.id
        GROUP BY p2.id
    ) x
)
ORDER BY total_citas DESC, paciente;

-- 22. Médicos que atendieron al paciente con más atenciones. Subconsultas y empate.
SELECT DISTINCT m.id, CONCAT(m.first_name, ' ', m.last_name) AS medico
FROM medical_attentions ma
JOIN appointments a ON a.id = ma.appointment_id
JOIN medical_staff m ON m.id = a.medical_staff_id
WHERE a.patient_id IN (
  SELECT z.patient_id FROM (
    SELECT a2.patient_id, COUNT(*) AS n
    FROM medical_attentions ma2 JOIN appointments a2 ON a2.id = ma2.appointment_id
    GROUP BY a2.patient_id
  ) z WHERE z.n = (SELECT MAX(y.n) FROM (
    SELECT COUNT(*) AS n FROM medical_attentions ma3
    JOIN appointments a3 ON a3.id = ma3.appointment_id GROUP BY a3.patient_id
  ) y)
) ORDER BY medico;

-- 23. Consultorios que nunca han tenido citas. Técnica: NOT EXISTS.
SELECT cr.id, si.name AS sede, cr.room_number
FROM consulting_rooms cr JOIN sites si ON si.id = cr.site_id
WHERE NOT EXISTS (SELECT 1 FROM appointments a WHERE a.consulting_room_id = cr.id);

-- 24. Pacientes con alergias y fórmulas; marca si existe choque de principio activo.
SELECT DISTINCT p.id, CONCAT(p.first_name, ' ', p.last_name) AS paciente,
        CASE WHEN EXISTS (
          SELECT 1 FROM prescriptions pr
          JOIN medical_attentions ma ON ma.id = pr.medical_attention_id
          JOIN appointments a ON a.id = ma.appointment_id
          JOIN prescription_items pi ON pi.prescription_id = pr.id
          JOIN medication_active_ingredients mai ON mai.medication_id = pi.medication_id
          JOIN patient_allergies pa ON pa.patient_id = p.id AND pa.active_ingredient_id = mai.active_ingredient_id
          WHERE a.patient_id = p.id
        ) THEN 'REVISAR COINCIDENCIA' ELSE 'SIN COINCIDENCIA' END AS revision_alergias
FROM patients p
WHERE EXISTS (SELECT 1 FROM patient_allergies al WHERE al.patient_id = p.id)
  AND EXISTS (SELECT 1 FROM prescriptions pr JOIN medical_attentions ma ON ma.id = pr.medical_attention_id
              JOIN appointments a ON a.id = ma.appointment_id WHERE a.patient_id = p.id);

-- 25. Médico(s) con más atenciones por especialidad. Subconsulta y empates.
SELECT d.especialidad, d.medical_staff_id,
        d.medico, d.atenciones
FROM (
    SELECT sp.id AS specialty_id, sp.name AS especialidad,
            m.id AS medical_staff_id,
            CONCAT(m.first_name, ' ', m.last_name) AS medico,
            COUNT(*) AS atenciones
    FROM medical_attentions ma
    JOIN appointments a ON a.id = ma.appointment_id
    JOIN medical_staff m ON m.id = a.medical_staff_id
    JOIN specialties sp ON sp.id = a.specialty_id
    GROUP BY sp.id, sp.name, m.id, m.first_name, m.last_name
) d
JOIN (
    SELECT resultados.specialty_id,
            MAX(resultados.atenciones) AS max_atenciones
    FROM (
        SELECT a.specialty_id, a.medical_staff_id,
                COUNT(*) AS atenciones
        FROM medical_attentions ma
        JOIN appointments a ON a.id = ma.appointment_id
        GROUP BY a.specialty_id, a.medical_staff_id
    ) resultados
    GROUP BY resultados.specialty_id
) maximos
    ON maximos.specialty_id = d.specialty_id
    AND maximos.max_atenciones = d.atenciones
ORDER BY d.especialidad, d.medico;

-- 26. Facturas superiores al promedio de su misma aseguradora. Subconsulta correlacionada.
SELECT i.id, i.total_amount, ic.name AS aseguradora
FROM invoices i
JOIN patient_affiliations pa ON pa.id = i.patient_affiliation_id
JOIN insurance_companies ic ON ic.id = pa.insurance_company_id
WHERE i.status <> 'ANULADA'
  AND i.total_amount > (SELECT AVG(i2.total_amount)
    FROM invoices i2 JOIN patient_affiliations pa2 ON pa2.id = i2.patient_affiliation_id
    WHERE pa2.insurance_company_id = pa.insurance_company_id AND i2.status <> 'ANULADA')
ORDER BY ic.name, i.total_amount DESC;

-- 27. Producción por sede en noviembre y participación sobre el total IPS. Subconsulta en FROM.
SELECT x.sede, x.total_facturado,
       ROUND(100 * x.total_facturado / NULLIF(t.total_ips,0),2) AS participacion_porcentual
FROM (
  SELECT si.id AS site_id, si.name AS sede, COALESCE(SUM(i.total_amount),0) AS total_facturado
  FROM sites si LEFT JOIN appointments a ON a.site_id = si.id
  LEFT JOIN medical_attentions ma ON ma.appointment_id = a.id
  LEFT JOIN invoices i ON i.medical_attention_id = ma.id AND i.status <> 'ANULADA'
    AND i.issue_date >= '2026-11-01' AND i.issue_date < '2026-12-01'
  GROUP BY si.id, si.name
) x CROSS JOIN (
  SELECT COALESCE(SUM(total_amount),0) AS total_ips FROM invoices
  WHERE status <> 'ANULADA' AND issue_date >= '2026-11-01' AND issue_date < '2026-12-01'
) t ORDER BY x.total_facturado DESC;

-- 28. Última cita de cada paciente al corte y días transcurridos. Subconsulta correlacionada.
SELECT p.id, CONCAT(p.first_name, ' ', p.last_name) AS paciente,
        a.start_datetime AS ultima_cita,
        DATEDIFF('2026-11-30', DATE(a.start_datetime)) AS dias_desde_ultima_cita
FROM patients p JOIN appointments a ON a.patient_id = p.id
WHERE a.start_datetime = (SELECT MAX(a2.start_datetime) FROM appointments a2
  WHERE a2.patient_id = p.id AND a2.start_datetime < '2026-12-01 00:00:00')
ORDER BY paciente;

-- 29. Hipertensos cuya última presión sistólica registrada es >= 140.
SELECT p.id, CONCAT(p.first_name, ' ', p.last_name) AS paciente,
        vs.systolic_pressure AS ultima_sistolica, ma.attention_date
FROM patients p
JOIN appointments a ON a.patient_id = p.id
JOIN medical_attentions ma ON ma.appointment_id = a.id
JOIN vital_signs vs ON vs.medical_attention_id = ma.id
WHERE EXISTS (
  SELECT 1 FROM medical_attentions ma2 JOIN appointments a2 ON a2.id = ma2.appointment_id
  JOIN attention_diagnoses ad ON ad.medical_attention_id = ma2.id
  JOIN diagnoses d ON d.id = ad.diagnosis_id
  WHERE a2.patient_id = p.id AND d.cie10_code = 'I10'
)
AND ma.attention_date = (SELECT MAX(ma3.attention_date) FROM medical_attentions ma3
  JOIN appointments a3 ON a3.id = ma3.appointment_id WHERE a3.patient_id = p.id)
AND vs.systolic_pressure >= 140;

-- 30. Tres diagnósticos más frecuentes por sede; empate por código CIE-10.
SELECT sede, cie10_code, diagnostico, frecuencia, posicion
FROM (
  SELECT si.name AS sede, d.cie10_code, d.name AS diagnostico, COUNT(*) AS frecuencia,
          ROW_NUMBER() OVER (PARTITION BY si.id ORDER BY COUNT(*) DESC, d.cie10_code ASC) AS posicion
  FROM appointments a JOIN sites si ON si.id = a.site_id
  JOIN medical_attentions ma ON ma.appointment_id = a.id
  JOIN attention_diagnoses ad ON ad.medical_attention_id = ma.id
  JOIN diagnoses d ON d.id = ad.diagnosis_id
  GROUP BY si.id, si.name, d.id, d.cie10_code, d.name
) ranked WHERE posicion <= 3 ORDER BY sede, posicion;
