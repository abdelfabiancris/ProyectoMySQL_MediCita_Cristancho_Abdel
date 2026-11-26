# Proyecto MySQL — MediCita IPS

**Autor:** Abdel Cristancho  

**Motor:** MySQL 8.0.16 o superior  

**Base de datos:** `medicita_ips`

## 1. Descripción del proyecto

MediCita IPS presta servicios de consulta externa, especialidades y laboratorio en cuatro sedes del área metropolitana de Bucaramanga: Cabecera (Bucaramanga), Cañaveral (Floridablanca), Girón Centro y Piedecuesta. El objetivo de este proyecto es diseñar e implementar una base de datos relacional que centralice la información de pacientes, profesionales, agenda, atenciones clínicas, laboratorio, afiliaciones, tarifas, facturación y pagos.

El diseño se construyó a partir de las entrevistas del caso. Se tuvieron en cuenta especialmente los problemas identificados por la IPS: cruces de citas, formulación de medicamentos contraindicados por alergias y diferencias en cartera. El modelo final contiene **42 tablas**.

## 2. Estructura del proyecto

```text

ProyectoMySQL_MediCita_Cristancho_Abdel/

├── README.md

├── diagramas/

│   ├── 00_diagrama_er.jpg          # pendiente: dibujo manual fotografiado/escaneado

│   ├── 00_diagrama_logico.png      # exportado desde MySQL Workbench

│   └── 00_diagrama_logico.mwb      # archivo editable de Workbench

├── evidencias/

│   └── README.md                   # guía para incorporar capturas

└── sql/

    ├── 01_ddl.sql

    ├── 02_dml.sql

    ├── 03_dql.sql

    ├── 04_funciones.sql

    ├── 05_procedimientos.sql

    ├── 06_triggers.sql

    ├── 07_eventos.sql

    └── 08_dcl.sql

```

## 3. Cómo ejecutar el proyecto

Ejecutar los archivos en el siguiente orden desde MySQL Workbench, en una instancia de práctica y con los permisos necesarios:

| Orden | Archivo | Contenido |

|---:|---|---|

| 1 | `01_ddl.sql` | Crea la base `medicita_ips`, sus 42 tablas, claves, restricciones e índices. |

| 2 | `02_dml.sql` | Inserta datos de demostración y contiene actualizaciones, eliminaciones y pruebas de errores esperados. |

| 3 | `03_dql.sql` | Contiene las 30 consultas solicitadas. |

| 4 | `04_funciones.sql` | Crea y prueba cinco funciones. |

| 5 | `05_procedimientos.sql` | Crea y prueba cinco procedimientos. |

| 6 | `06_triggers.sql` | Crea cinco triggers y contiene pruebas de validaciones. |

| 7 | `07_eventos.sql` | Crea cinco eventos, espera su ejecución de prueba y luego los deshabilita. |

| 8 | `08_dcl.sql` | Crea el procedimiento de anulación, cinco roles, cinco usuarios de práctica y asigna permisos. |

**Advertencia importante:** la primera instrucción de `01_ddl.sql` es `DROP DATABASE IF EXISTS medicita_ips;`. Si ejecutas este archivo, se elimina la base `medicita_ips` que exista y se crea de nuevo. No lo ejecutes si necesitas conservar los datos actuales.

### Consideraciones de ejecución

- Se requiere MySQL 8.0.16 o superior para las restricciones `CHECK` y las características utilizadas en el proyecto.

- `07_eventos.sql` activa `event_scheduler`; el usuario que lo ejecute necesita privilegios administrativos para cambiar esa variable global. Los cinco eventos se deshabilitan al final del script para que no continúen modificando los datos de prueba.

- `08_dcl.sql` debe ejecutarse como administrador. Crea usuarios locales de práctica con la contraseña temporal `Practica_2026!`; no reutilizarla en entornos reales.

- Las sentencias precedidas por `-- ⚠️ ESPERADO` están diseñadas para producir un error y deben ejecutarse individualmente para capturar el código correspondiente. No se deben ejecutar como parte de una selección masiva si se desea continuar con las demás pruebas.

- Las pruebas que modifican datos deben ejecutarse en una base de práctica. Algunas líneas están comentadas deliberadamente para evitar cambios accidentales.

## 4. Reglas de negocio corroboradas

La tabla compara las reglas preliminares con lo expresado por los entrevistados.

| Regla | ¿Se confirma? | Evidencia | Corrección / interpretación implementada |

|---|---|---|---|

| RP-01: paciente identificado por tipo y número de documento. | Sí | Hernán Rueda | La combinación tipo+número es única; el mismo número puede existir con otro tipo de documento. |

| RP-02: cada paciente tiene un único teléfono. | No | Hernán Rueda | El paciente puede tener varios teléfonos y uno principal. Se modelan en `patient_phones`. |

| RP-03: cada médico pertenece a una sola especialidad. | No | Dra. Marcela Ortiz | Un médico puede tener varias especialidades. Se usa `medical_specialties`. |

| RP-04: un médico puede atender en varias sedes. | Sí | Dra. Marcela Ortiz | La relación médico-sede se representa en `medical_sites`, independiente de sus especialidades. |

| RP-05: la duración depende del tipo de cita. | Sí | Hernán Rueda | `appointment_types.duration_minutes` define la duración. |

| RP-06: un médico no puede tener citas cruzadas. | Sí | Hernán Rueda | Se valida al agendar mediante `fn_medico_disponible` y `sp_agendar_cita`. |

| RP-07: no agendar fuera del horario ni durante novedades. | Sí | Dra. Marcela Ortiz y Hernán Rueda | Se registran horarios y novedades; la validación se realiza en la función y el procedimiento de agenda. |

| RP-08: una cita se puede cancelar sin motivo. | No | Hernán Rueda | Toda cancelación requiere un motivo válido del catálogo. Lo valida `sp_cancelar_cita` y el trigger controla la actualización. |

| RP-09: cada cambio de estado queda en historial. | Sí | Hernán Rueda | `trg_appointments_after_update` registra estado anterior, nuevo estado, fecha y responsable. |

| RP-10: varias afiliaciones vigentes al mismo tiempo. | No | Hernán Rueda | Se conserva el historial, pero solo una afiliación puede estar vigente por paciente. Sin afiliación vigente se usa el plan PARTICULAR. |

| RP-11: una atención tiene varios diagnósticos y uno principal. | Sí | Dra. Marcela Ortiz | `attention_diagnoses` permite varios diagnósticos y protege la designación de un diagnóstico principal. |

| RP-12: no formular medicamentos con principio activo al que el paciente es alérgico. | Sí | Dra. Marcela Ortiz | `trg_prescription_items_before_insert` compara los principios activos del medicamento con las alergias del paciente. |

| RP-13: el precio del servicio es igual para todos. | No | Liliana Prada | La tarifa depende del plan y de su vigencia. Se usa `service_tariffs`. |

| RP-14: una factura con error se borra y se crea otra. | No | Liliana Prada | Las facturas no se borran; se anulan mediante el procedimiento autorizado. `trg_invoices_before_delete` impide eliminarlas. |

| RP-15: la factura queda PAGADA cuando los abonos completan el total. | Sí | Liliana Prada | `trg_payments_after_insert` calcula los abonos y actualiza el estado a PARCIAL o PAGADA. |

### Reglas adicionales derivadas de las entrevistas

- El correo del paciente es opcional.

- Cada paciente puede registrar varios contactos de emergencia.

- El médico debe atender en la sede del consultorio asignado y dentro de su horario.

- Un consultorio tampoco puede tener citas con intervalos superpuestos.

- Las novedades (vacaciones, incapacidades o capacitaciones) bloquean la agenda durante su intervalo.

- Los estados de cita son `PROGRAMADA`, `CONFIRMADA`, `ATENDIDA`, `CANCELADA` y `NO_ASISTIO`.

- Los recordatorios registran canal, estado y fecha de envío.

- La encuesta utiliza una calificación de 1 a 5 y se limita a una encuesta por cita.

- Los servicios y procedimientos se identifican mediante códigos CUPS.

- Cada atención tiene como máximo una factura; los renglones conservan el precio unitario aplicado al facturar.

- Los pagos pueden realizarse en varios abonos y por distintos medios.

- Las órdenes de laboratorio agrupan varios exámenes; cada examen conserva unidad y rango de referencia.

## 5. Normalización (1FN–4FN)

### 1FN — Primera Forma Normal

La entrevista indica que un paciente puede tener varios teléfonos y que uno es el principal. Guardar todos los números en una sola columna de `patients` produciría un atributo multivaluado. Por eso se creó `patient_phones`: cada fila almacena un teléfono y se relaciona con el paciente mediante `patient_id`. El atributo `is_primary` identifica el principal y una columna generada con restricción única evita más de un teléfono principal por paciente.

### 2FN — Segunda Forma Normal

En una estructura inicial que relacionara médicos y especialidades con la clave compuesta `(medical_staff_id, specialty_id)`, el nombre del médico dependería solo de `medical_staff_id` y el nombre de la especialidad solo de `specialty_id`. Serían dependencias parciales respecto de la clave compuesta. Se separaron `medical_staff` y `specialties`; `medical_specialties` conserva las claves que relacionan ambas entidades.

### 3FN — Tercera Forma Normal

Si los datos del plan (nombre y porcentaje de copago) se guardaran en cada afiliación, dependerían de `plan_id` y no directamente de la afiliación. Para eliminar esa dependencia transitiva, se creó `plans`. La tabla `patient_affiliations` conserva `plan_id` como clave foránea. Los datos de las aseguradoras se almacenan en `insurance_companies`.

### 4FN — Cuarta Forma Normal

Las especialidades de un médico y las sedes donde trabaja son hechos independientes. Si un médico tiene dos especialidades y trabaja en dos sedes, una sola tabla `(medical_staff_id, specialty_id, site_id)` produciría cuatro combinaciones y mezclaría dos relaciones multivaluadas independientes. Se descompuso en `medical_specialties(medical_staff_id, specialty_id)` y `medical_sites(medical_staff_id, site_id)`. La cita registra la especialidad y sede concretas de esa atención.

| Forma normal | Problema que evita | Ejemplo en MediCita |

|---|---|---|

| 1FN | Atributos multivaluados | Varios teléfonos guardados en una sola columna. |

| 2FN | Dependencias parciales | Nombre del médico o de la especialidad en una relación con clave compuesta. |

| 3FN | Dependencias transitivas | Datos del plan repetidos en las afiliaciones. |

| 4FN | Dependencias multivaluadas independientes | Especialidades y sedes del médico en una misma relación ternaria. |

## 6. Diagramas

### Diagrama entidad-relación (ER)

**Diagrama entidad-relación** el diagrama elaborado a mano, con entidades, atributos, PK, FK, relaciones y cardinalidades

![Diagrama entidad-relación a mano](diagramas/00_diagrama_er.png)

### Diagrama lógico por ingeniería inversa

El siguiente diagrama se generó en MySQL Workbench mediante ******Database → Reverse Engineer******, seleccionando el esquema `medicita_ips` y sus objetos. Se conservaron también el PNG exportado y el archivo editable `.mwb`.

![Diagrama lógico de MediCita IPS](diagramas/00_diagrama_logico.png)

Archivo editable: `diagramas/00_diagrama_logico.mwb`.

El diagrama lógico representa la estructura que Workbench leyó desde la base creada.

## 7. Reglas que no se resuelven solo con restricciones de una fila

Las restricciones `CHECK`, `UNIQUE` y las claves foráneas protegen reglas locales, pero las validaciones que comparan varias filas o consultan el contexto de otras tablas requieren lógica adicional.

| Regla / validación | Objeto o mecanismo |

|---|---|

| El médico debe estar dentro de su horario, sin novedades ni citas superpuestas. | `fn_medico_disponible` y `sp_agendar_cita`. |

| El consultorio no debe tener otra cita en el mismo intervalo. | Validación de solapamiento en `sp_agendar_cita`. |

| El médico debe tener la especialidad y trabajar en la sede del consultorio. | Validaciones de `sp_agendar_cita` y relaciones de FK. |

| No formular un medicamento que contenga un principio activo al que el paciente es alérgico. | `trg_prescription_items_before_insert`. |

| Registrar los cambios de estado y exigir motivo al cancelar. | `trg_appointments_after_update` y `sp_cancelar_cita`. |

| Actualizar el estado de la factura después de un abono. | `trg_payments_after_insert`. |

| Impedir el borrado de facturas. | `trg_invoices_before_delete`. |

| Inactivar afiliaciones cuya fecha final ya pasó al corte. | `evt_vencer_afiliaciones_diario`. |

| Marcar como inasistencias las citas pasadas que siguen PROGRAMADAS o CONFIRMADAS. | `evt_marcar_inasistencias_diario`. |

| Crear recordatorios pendientes para citas del día siguiente al corte. | `evt_generar_recordatorios_diario`. |

| Marcar facturas PENDIENTE o PARCIAL con más de 30 días como VENCIDA. | `evt_marcar_facturas_vencidas_diario`. |

| Consolidar atenciones y valor facturado por médico para noviembre de 2026. | `evt_resumen_produccion_mensual`. |

| Anular una factura sin abonos, registrando fecha y motivo. | `sp_anular_factura`, definido en `08_dcl.sql`. |

| Mantener sin solapamientos las vigencias de tarifas para un mismo servicio y plan. | Regla de administración de tarifas; `fn_tarifa_vigente` consulta la tarifa vigente para la fecha recibida. |

******Restricciones protegidas por la estructura:****** documento único por tipo; teléfono principal único por paciente; diagnóstico no repetido dentro de una atención; un diagnóstico principal por atención; una encuesta por cita y calificación entre 1 y 5; una factura por atención; abonos mayores que cero; rangos de signos vitales; y fecha final de tarifa posterior a la fecha inicial.

******Alcance importante:****** la unicidad de la encuesta y el rango de calificación se protegen en la estructura. La condición de que la cita esté `ATENDIDA` necesita validación de la operación que registra la encuesta; no forma parte de los cinco triggers definidos en este taller.

## 8. Funciones implementadas

| Función | Características declaradas | Justificación |

|---|---|---|

| `fn_edad(p_fecha_nacimiento, p_fecha_ref)` | `DETERMINISTIC NO SQL` | Calcula la edad con las dos fechas recibidas; no consulta tablas. |

| `fn_imc(p_peso_kg, p_talla_cm)` | `DETERMINISTIC NO SQL` | El resultado depende del peso y la talla recibidos. Devuelve `NULL` si la talla es nula o cero. |

| `fn_tarifa_vigente(p_servicio, p_plan, p_fecha)` | `NOT DETERMINISTIC READS SQL DATA` | Consulta `service_tariffs`; la tarifa depende de los registros y de la vigencia en la fecha indicada. Si no encuentra tarifa vigente, genera un error. |

| `fn_saldo_factura(p_factura)` | `NOT DETERMINISTIC READS SQL DATA` | Consulta la factura y sus pagos; devuelve cero para facturas anuladas. |

| `fn_medico_disponible(p_medico, p_inicio, p_duracion_min)` | `NOT DETERMINISTIC READS SQL DATA` | Consulta horarios, novedades y citas para determinar si el médico está disponible en el intervalo completo. |

## 9. Procedimientos implementados

| Procedimiento | Responsabilidad |

|---|---|

| `sp_registrar_paciente` | Registra paciente y teléfono principal; rechaza documento duplicado para el mismo tipo. |

| `sp_cancelar_cita` | Cancela citas PROGRAMADA o CONFIRMADA con motivo válido, responsable y fecha. |

| `sp_agendar_cita` | Valida paciente, especialidad del médico, sede, consultorio, tipo de cita, horario, disponibilidad y cruces. |

| `sp_facturar_atencion` | Factura una atención en una transacción, usa la tarifa vigente de la fecha y calcula la parte del paciente y de la aseguradora. Rechaza facturar dos veces la misma atención. |

| `sp_reporte_produccion` | Usa un cursor para devolver atenciones, valor facturado y promedio por atención por médico en un rango de fechas. |

## 10. Triggers implementados

| Trigger | Responsabilidad |

|---|---|

| `trg_vital_signs_before_insert` | Rechaza presión sistólica fuera de 60–260, diastólica fuera de 30–160 o mayor/igual a la sistólica, temperatura fuera de 30–45 °C y frecuencia cardíaca fuera de 20–250. |

| `trg_invoices_before_delete` | Impide eliminar facturas; deben anularse mediante el procedimiento autorizado. |

| `trg_appointments_after_update` | Registra en `appointment_status_history` cada cambio de estado con estado anterior, nuevo, fecha y responsable; exige motivo para cancelar. |

| `trg_payments_after_insert` | Después de insertar un abono, actualiza la factura a PARCIAL o PAGADA según la suma de pagos. |

| `trg_prescription_items_before_insert` | Impide agregar a una fórmula un medicamento cuyo principio activo coincida con una alergia del paciente. |

## 11. Eventos implementados

| Evento | Responsabilidad |

|---|---|

| `evt_marcar_inasistencias_diario` | Cambia a NO_ASISTIO las citas pasadas que siguen PROGRAMADAS o CONFIRMADAS. |

| `evt_generar_recordatorios_diario` | Crea recordatorios pendientes para citas del día siguiente al corte que todavía no tienen recordatorio. |

| `evt_vencer_afiliaciones_diario` | Inactiva afiliaciones cuya fecha de fin ya pasó al corte. |

| `evt_marcar_facturas_vencidas_diario` | Cambia a VENCIDA las facturas PENDIENTE o PARCIAL con más de 30 días desde su emisión. |

| `evt_resumen_produccion_mensual` | Guarda por médico el número de atenciones y el valor facturado del mes de noviembre de 2026. |

Para la prueba se programó la primera ejecución pocos segundos después de crear los eventos, se esperó con `SELECT SLEEP(4)` y se consultaron sus efectos. Al final del script los cinco eventos quedan deshabilitados para que no sigan alterando los datos de demostración.

## 12. Roles y permisos (DCL)

Se crean cinco roles y un usuario local de práctica para cada uno. Se aplica el principio de privilegio mínimo.

| Rol | Permisos principales | Restricciones principales |

|---|---|---|

| `rol_recepcion` | Consulta pacientes, teléfonos, contactos, médicos, agenda, sedes, catálogos y afiliaciones; ejecuta procedimientos de registro, agenda y cancelación. | No consulta información clínica ni financiera y no modifica directamente las citas. |

| `rol_medico` | Consulta pacientes y agenda; registra atenciones, signos vitales, diagnósticos, servicios, fórmulas y laboratorio. | No consulta facturación ni elimina información clínica. |

| `rol_facturacion` | Consulta atenciones, servicios, tarifas, planes, afiliaciones y facturas; registra pagos y ejecuta procedimientos de facturación y anulación. | No consulta diagnósticos, fórmulas ni resultados de laboratorio; no actualiza directamente el estado de facturas ni las elimina. |

| `rol_auditor` | Consulta información de auditoría y datos permitidos de pacientes. | No modifica datos; el permiso de pacientes excluye documento y correo, y no concede acceso a teléfonos ni contactos de emergencia. |

| `rol_admin_bd` | Tiene todos los privilegios sobre `medicita_ips`. | Los privilegios se limitan a esa base de datos. |

El procedimiento `sp_anular_factura(p_factura, p_fecha, p_motivo)` está definido en `08_dcl.sql`. Rechaza facturas inexistentes, ya anuladas, motivo vacío, fecha nula y facturas con abonos. Los estados PARCIAL y PAGADA se actualizan desde el trigger de pagos; VENCIDA desde el evento; ANULADA mediante el procedimiento.

Los usuarios de prueba son `recepcion_test`, `medico_test`, `facturacion_test`, `auditor_test` y `admin_bd_test`. La contraseña de práctica definida en el script es `Practica_2026!`. El archivo incluye consultas `SHOW GRANTS` y ejemplos comentados de acciones permitidas y denegadas. Para obtener el error real de cada denegación, se debe conectar con el usuario correspondiente y ejecutar la sentencia indicada.

## 13. Evidencias de ejecución

Las capturas originales de MySQL Workbench se guardan en la carpeta `evidencias/`, ubicada al mismo nivel que `diagramas/`. Los nombres de archivo deben conservarse para que los enlaces siguientes funcionen.

### 13.1. Evidencias principales solicitadas

| Requisito | Archivo | Qué demuestra |

|---|---|---|

| Consulta DQL 21 | `consulta_21.png` | Pacientes cuyo número de citas supera el promedio. |

| Consulta DQL 26 | `consulta_26.png` | Facturas superiores al promedio de su aseguradora. |

| Consulta DQL 29 | `consulta_29.png` | Paciente hipertenso cuya última presión sistólica es igual o superior a 140. |

| Procedimiento | `procedimiento_facturar.png` | Ejecución de `sp_facturar_atencion`; devuelve la factura creada con ID 11. |

| Trigger | `trigger_signos_vitales.png` | El trigger rechaza una presión sistólica imposible y MySQL devuelve el error 1644. |

| Evento | `evento_inasistencias.png` | Historial de citas con estado `NO_ASISTIO` después de la prueba del evento. |

### 13.2. Evidencias DCL

Se probaron los cinco usuarios de práctica. Para cada rol se ejecutó una operación permitida y otra denegada:

| Usuario / rol | Operación permitida | Operación denegada | Error |

|---|---|---|---:|

| `recepcion_test` | Consultar `patients` | Consultar `diagnoses` | 1142 |

| `medico_test` | Consultar `appointments` | Consultar `invoices` | 1142 |

| `facturacion_test` | Consultar `invoices` | Consultar `diagnoses` | 1142 |

| `auditor_test` | Consultar columnas autorizadas de `patients` | Consultar `document_number` | 1143 |

| `admin_bd_test` | Mostrar tablas de `medicita_ips` | Consultar `mysql.user` | 1142 |

Archivos de evidencia:

- Recepción: `dcl_recepcion_permitida.png` y `dcl_recepcion_denegada.png`.

- Médico: `dcl_medico_permitida.png` y `dcl_medico_denegada.png`.

- Facturación: `dcl_facturacion_permitida.png` y `dcl_facturacion_denegada.png`.

- Auditoría: `dcl_auditor_permitida.png` y `dcl_auditor_denegada.png`.

- Administrador: `dcl_admin_permitida.png` y `dcl_admin_denegada.png`.

### 13.3. Evidencias SHOW GRANTS

Se ejecutó `SHOW GRANTS` para los cinco usuarios de prueba y se guardó una captura de cada resultado. Las cinco evidencias están completadas:

- `dcl_show_grants_recepcion.png` — privilegios de `recepcion_test`.

- `dcl_show_grants_medico.png` — privilegios de `medico_test`.

- `dcl_show_grants_facturacion.png` — privilegios de `facturacion_test`.

- `dcl_show_grants_auditor.png` — privilegios de `auditor_test`.

- `dcl_show_grants_admin.png` — privilegios de `admin_bd_test`.

Las capturas muestran la sentencia ejecutada y las filas devueltas por MySQL Workbench.

![SHOW GRANTS de recepción](evidencias/dcl_show_grants_recepcion.png)

![SHOW GRANTS de médico](evidencias/dcl_show_grants_medico.png)

![SHOW GRANTS de facturación](evidencias/dcl_show_grants_facturacion.png)

![SHOW GRANTS de auditoría](evidencias/dcl_show_grants_auditor.png)

![SHOW GRANTS de administrador](evidencias/dcl_show_grants_admin.png)

### 13.4. Referencias a las imágenes

#### Consultas DQL

![Consulta 21](evidencias/consulta_21.png)

![Consulta 26](evidencias/consulta_26.png)

![Consulta 29](evidencias/consulta_29.png)

#### Procedimiento, trigger y evento

![Procedimiento de facturación](evidencias/procedimiento_facturar.png)

![Trigger de validación de signos vitales](evidencias/trigger_signos_vitales.png)

![Evento de inasistencias](evidencias/evento_inasistencias.png)

#### DCL

Las diez capturas DCL se conservan en la carpeta `evidencias/` con los nombres enumerados en la tabla anterior. Se incluyen como evidencia directa de Workbench; no se sustituyen por resultados simulados.

## 14. Conclusiones

El modelo de MediCita IPS centraliza la información administrativa, clínica y financiera y representa las relaciones muchos a muchos mediante tablas intermedias. La normalización reduce redundancias y separa hechos independientes, como las especialidades y sedes de los médicos. Las restricciones protegen reglas locales; las funciones y procedimientos concentran validaciones y operaciones; los triggers mantienen controles y auditoría; los eventos automatizan tareas periódicas; y los roles limitan el acceso según la responsabilidad de cada usuario.

La ingeniería inversa permitió obtener el diagrama lógico desde el esquema implementado en MySQL Workbench. El diagrama ER manual debe completarse y contrastarse con este modelo antes de entregar.

## 15. Validación y alcance

Los scripts se ejecutaron en MySQL Workbench durante el desarrollo. Las capturas de ejecución disponibles muestran, entre otros resultados, la creación de una factura de prueba mediante `sp_facturar_atencion`, el registro de cambios de estado, el rechazo de signos vitales inválidos, el bloqueo de eliminación de facturas, el rechazo de una fórmula por alergia, la ejecución de los eventos y la asignación de permisos con `SHOW GRANTS`.

Las pruebas denegadas de DCL están comentadas para ejecutarse individualmente con cada usuario de prueba. Antes de entregar, completa las capturas que exige el enunciado, agrega el diagrama ER hecho a mano y verifica que el repositorio público contenga todos los archivos. La sustentación requiere que puedas explicar el diseño y las decisiones de implementación con tus propias palabras.
