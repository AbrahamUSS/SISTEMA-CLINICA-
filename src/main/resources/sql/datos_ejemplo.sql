-- =====================================================
-- DATOS DE EJEMPLO ACTUALIZADOS - SISTEMA CLÍNICA
-- Ejecutar sobre la base de datos sistema_clinica.
-- Es idempotente: se puede ejecutar varias veces sin
-- duplicar clínicas, personas, médicos, horarios ni citas.
-- Usa fechas relativas a CURDATE() para que siempre haya
-- turnos disponibles y citas activas en el sistema.
-- =====================================================

USE sistema_clinica;

-- -----------------------------------------------------
-- 1. Clínica y sucursales
-- -----------------------------------------------------
INSERT INTO Clinica (nombre, razon_social, ruc, direccion_fiscal, telefono, correo)
VALUES ('Clínica San Rafael', 'Clínica San Rafael S.A.C.', '20512345678',
        'Av. Arequipa 1234, Lima', '01-4567890', 'contacto@clinicasanrafael.pe')
ON DUPLICATE KEY UPDATE nombre = VALUES(nombre),
                        razon_social = VALUES(razon_social),
                        direccion_fiscal = VALUES(direccion_fiscal),
                        telefono = VALUES(telefono),
                        correo = VALUES(correo);

SET @id_clinica := (SELECT id_clinica FROM Clinica WHERE ruc = '20512345678');

INSERT INTO Sucursal (id_clinica, nombre, direccion, distrito, provincia, departamento, telefono, correo)
VALUES
    (@id_clinica, 'Sede Lima Centro', 'Av. Arequipa 1234', 'Lima', 'Lima', 'Lima',
     '01-4567890', 'limacentro@clinicasanrafael.pe'),
    (@id_clinica, 'Sede Surco', 'Av. Caminos del Inca 850', 'Santiago de Surco', 'Lima', 'Lima',
     '01-7654321', 'surco@clinicasanrafael.pe'),
    (@id_clinica, 'Sede Miraflores', 'Av. Pardo 420', 'Miraflores', 'Lima', 'Lima',
     '01-6123456', 'miraflores@clinicasanrafael.pe')
ON DUPLICATE KEY UPDATE direccion = VALUES(direccion),
                        distrito = VALUES(distrito),
                        telefono = VALUES(telefono),
                        correo = VALUES(correo);

SET @id_suc_centro     := (SELECT id_sucursal FROM Sucursal WHERE id_clinica = @id_clinica AND nombre = 'Sede Lima Centro');
SET @id_suc_surco      := (SELECT id_sucursal FROM Sucursal WHERE id_clinica = @id_clinica AND nombre = 'Sede Surco');
SET @id_suc_miraflores := (SELECT id_sucursal FROM Sucursal WHERE id_clinica = @id_clinica AND nombre = 'Sede Miraflores');

-- -----------------------------------------------------
-- 2. Especialidades y oferta por sucursal
-- -----------------------------------------------------
INSERT INTO Especialidad (nombre, descripcion)
VALUES
    ('Medicina General', 'Atención médica integral para adultos'),
    ('Cardiología', 'Diagnóstico y tratamiento de enfermedades del corazón'),
    ('Pediatría', 'Atención médica de niños y adolescentes'),
    ('Dermatología', 'Diagnóstico y tratamiento de enfermedades de la piel'),
    ('Ginecología', 'Salud integral de la mujer')
ON DUPLICATE KEY UPDATE descripcion = VALUES(descripcion);

SET @esp_general    := (SELECT id_especialidad FROM Especialidad WHERE nombre = 'Medicina General');
SET @esp_cardio     := (SELECT id_especialidad FROM Especialidad WHERE nombre = 'Cardiología');
SET @esp_pediatria  := (SELECT id_especialidad FROM Especialidad WHERE nombre = 'Pediatría');
SET @esp_derma      := (SELECT id_especialidad FROM Especialidad WHERE nombre = 'Dermatología');
SET @esp_gine       := (SELECT id_especialidad FROM Especialidad WHERE nombre = 'Ginecología');

INSERT INTO SucursalEspecialidad (id_sucursal, id_especialidad)
VALUES
    (@id_suc_centro, @esp_general),
    (@id_suc_centro, @esp_cardio),
    (@id_suc_centro, @esp_pediatria),
    (@id_suc_centro, @esp_derma),
    (@id_suc_surco, @esp_general),
    (@id_suc_surco, @esp_pediatria),
    (@id_suc_surco, @esp_derma),
    (@id_suc_miraflores, @esp_general),
    (@id_suc_miraflores, @esp_cardio),
    (@id_suc_miraflores, @esp_gine)
ON DUPLICATE KEY UPDATE id_especialidad = VALUES(id_especialidad);

SET @se_general_centro   := (SELECT id_sucursal_especialidad FROM SucursalEspecialidad
                             WHERE id_sucursal = @id_suc_centro AND id_especialidad = @esp_general);
SET @se_cardio_centro    := (SELECT id_sucursal_especialidad FROM SucursalEspecialidad
                             WHERE id_sucursal = @id_suc_centro AND id_especialidad = @esp_cardio);
SET @se_pediatria_surco  := (SELECT id_sucursal_especialidad FROM SucursalEspecialidad
                             WHERE id_sucursal = @id_suc_surco AND id_especialidad = @esp_pediatria);
SET @se_derma_surco      := (SELECT id_sucursal_especialidad FROM SucursalEspecialidad
                             WHERE id_sucursal = @id_suc_surco AND id_especialidad = @esp_derma);
SET @se_gine_miraflores  := (SELECT id_sucursal_especialidad FROM SucursalEspecialidad
                             WHERE id_sucursal = @id_suc_miraflores AND id_especialidad = @esp_gine);

-- -----------------------------------------------------
-- 3. Personas (médicos y pacientes)
-- -----------------------------------------------------
INSERT INTO Persona (tipo_documento, numero_documento, nombres, apellido_paterno, apellido_materno, telefono, correo)
VALUES
    ('DNI', '77023330', 'Abraham', 'Sandoval', 'Purisaca', '997140431', 'lmartinsandoval@hotmail.com'),
    ('DNI', '45872133', 'Lucía', 'Ramírez', 'Torres', '987654321', 'lucia.ramirez@example.com'),
    ('DNI', '40981234', 'Carlos', 'Mendoza', 'Ríos', '956123789', 'carlos.mendoza@example.com'),
    ('DNI', '41234567', 'Valeria', 'Castro', 'Lozano', '941223344', 'valeria.castro@example.com'),
    ('DNI', '72145678', 'María', 'Gómez', 'Salazar', '998877665', 'maria.gomez@example.com'),
    ('DNI', '09456123', 'José', 'Paredes', 'Quispe', '955443322', 'jose.paredes@example.com'),
    ('DNI', '76543210', 'Ana', 'Rojas', 'Vega', '944332211', 'ana.rojas@example.com'),
    ('DNI', '70112233', 'Diego', 'Fernández', 'Huamán', '933221100', 'diego.fernandez@example.com')
ON DUPLICATE KEY UPDATE telefono = VALUES(telefono), correo = VALUES(correo);

SET @p_abraham := (SELECT id_persona FROM Persona WHERE tipo_documento = 'DNI' AND numero_documento = '77023330');
SET @p_lucia   := (SELECT id_persona FROM Persona WHERE tipo_documento = 'DNI' AND numero_documento = '45872133');
SET @p_carlos  := (SELECT id_persona FROM Persona WHERE tipo_documento = 'DNI' AND numero_documento = '40981234');
SET @p_valeria := (SELECT id_persona FROM Persona WHERE tipo_documento = 'DNI' AND numero_documento = '41234567');
SET @p_maria   := (SELECT id_persona FROM Persona WHERE tipo_documento = 'DNI' AND numero_documento = '72145678');
SET @p_jose    := (SELECT id_persona FROM Persona WHERE tipo_documento = 'DNI' AND numero_documento = '09456123');
SET @p_ana     := (SELECT id_persona FROM Persona WHERE tipo_documento = 'DNI' AND numero_documento = '76543210');
SET @p_diego   := (SELECT id_persona FROM Persona WHERE tipo_documento = 'DNI' AND numero_documento = '70112233');

-- -----------------------------------------------------
-- 4. Médicos
-- -----------------------------------------------------
INSERT INTO Medico (id_persona, numero_colegiatura, telefonos, correos)
VALUES
    (@p_abraham, 'CMP: 084521', '["997140431"]', '["lmartinsandoval@hotmail.com"]'),
    (@p_lucia,   'CMP: 076543', '["987654321","01-4567890"]', '["lucia.ramirez@example.com"]'),
    (@p_carlos,  'CMP: 091234', '["956123789"]', '["carlos.mendoza@example.com"]'),
    (@p_valeria, 'CMP: 065432', '["941223344"]', '["valeria.castro@example.com"]')
ON DUPLICATE KEY UPDATE numero_colegiatura = VALUES(numero_colegiatura),
                        telefonos = VALUES(telefonos),
                        correos = VALUES(correos);

SET @m_abraham := (SELECT id_medico FROM Medico WHERE numero_colegiatura = 'CMP: 084521');
SET @m_lucia   := (SELECT id_medico FROM Medico WHERE numero_colegiatura = 'CMP: 076543');
SET @m_carlos  := (SELECT id_medico FROM Medico WHERE numero_colegiatura = 'CMP: 091234');
SET @m_valeria := (SELECT id_medico FROM Medico WHERE numero_colegiatura = 'CMP: 065432');

-- -----------------------------------------------------
-- 5. Pacientes
-- -----------------------------------------------------
INSERT INTO Paciente (id_persona)
VALUES (@p_maria), (@p_jose), (@p_ana), (@p_diego)
ON DUPLICATE KEY UPDATE id_persona = VALUES(id_persona);

SET @pac_maria := (SELECT id_paciente FROM Paciente WHERE id_persona = @p_maria);
SET @pac_jose  := (SELECT id_paciente FROM Paciente WHERE id_persona = @p_jose);
SET @pac_ana   := (SELECT id_paciente FROM Paciente WHERE id_persona = @p_ana);
SET @pac_diego := (SELECT id_paciente FROM Paciente WHERE id_persona = @p_diego);

-- -----------------------------------------------------
-- 6. Usuarios de ejemplo por rol
--    admin     / admin123       (ADMINISTRADOR - ya creado en script base)
--    recepcion / vendedor123    (RECEPCIONISTA - ya creado en script base)
--    medico1   / Medico123!     (MEDICO)
--    paciente1 / Paciente123!   (PACIENTE)
-- -----------------------------------------------------
SET @rol_medico   := (SELECT id_tipo_usuario FROM TipoUsuario WHERE nombre = 'MEDICO');
SET @rol_paciente := (SELECT id_tipo_usuario FROM TipoUsuario WHERE nombre = 'PACIENTE');

INSERT INTO Usuario (id_persona, id_tipo_usuario, username, password_hash, estado)
VALUES
    (@p_lucia, @rol_medico, 'medico1', '$2a$10$.rx5ntAT2sQcsxOrmUnG6OxkmC0mpH8nNRFAX.K538H4L3xOnEj9q', b'1'),
    (@p_maria, @rol_paciente, 'paciente1', '$2a$10$3ER3cKFhafqZOpZBsVd5SebVIBaZUAtOuRP46f43ndxQ1XOj0Rx/K', b'1')
ON DUPLICATE KEY UPDATE id_tipo_usuario = VALUES(id_tipo_usuario),
                        password_hash = VALUES(password_hash),
                        estado = VALUES(estado);

-- -----------------------------------------------------
-- 7. Asignaciones médico - sucursal/especialidad
-- -----------------------------------------------------
INSERT INTO MedicoAsignacion (id_medico, id_sucursal_especialidad)
VALUES
    (@m_abraham, @se_general_centro),
    (@m_lucia,   @se_cardio_centro),
    (@m_carlos,  @se_pediatria_surco),
    (@m_valeria, @se_gine_miraflores),
    (@m_valeria, @se_derma_surco)
ON DUPLICATE KEY UPDATE id_medico = VALUES(id_medico);

SET @a_abraham := (SELECT id_asignacion FROM MedicoAsignacion
                   WHERE id_medico = @m_abraham AND id_sucursal_especialidad = @se_general_centro);
SET @a_lucia   := (SELECT id_asignacion FROM MedicoAsignacion
                   WHERE id_medico = @m_lucia AND id_sucursal_especialidad = @se_cardio_centro);
SET @a_carlos  := (SELECT id_asignacion FROM MedicoAsignacion
                   WHERE id_medico = @m_carlos AND id_sucursal_especialidad = @se_pediatria_surco);
SET @a_valeria := (SELECT id_asignacion FROM MedicoAsignacion
                   WHERE id_medico = @m_valeria AND id_sucursal_especialidad = @se_gine_miraflores);

-- -----------------------------------------------------
-- 8. Horarios semanales (1=Lunes ... 7=Domingo)
-- -----------------------------------------------------
INSERT INTO HorarioMedico (id_asignacion, dia_semana, hora_inicio, hora_fin, vigente_desde, vigente_hasta)
VALUES
    (@a_abraham, 1, '09:00:00', '13:00:00', '2026-01-01', NULL),
    (@a_abraham, 3, '09:00:00', '13:00:00', '2026-01-01', NULL),
    (@a_abraham, 5, '09:00:00', '13:00:00', '2026-01-01', NULL),
    (@a_lucia,   2, '15:00:00', '19:00:00', '2026-01-01', NULL),
    (@a_lucia,   4, '15:00:00', '19:00:00', '2026-01-01', NULL),
    (@a_carlos,  1, '10:00:00', '13:00:00', '2026-01-01', NULL),
    (@a_carlos,  3, '10:00:00', '13:00:00', '2026-01-01', NULL),
    (@a_valeria, 6, '09:00:00', '13:00:00', '2026-01-01', NULL)
ON DUPLICATE KEY UPDATE hora_fin = VALUES(hora_fin), vigente_hasta = VALUES(vigente_hasta);

SET @h_abraham_lun := (SELECT id_horario FROM HorarioMedico
                       WHERE id_asignacion = @a_abraham AND dia_semana = 1 AND hora_inicio = '09:00:00' AND vigente_desde = '2026-01-01');
SET @h_lucia_mar   := (SELECT id_horario FROM HorarioMedico
                       WHERE id_asignacion = @a_lucia AND dia_semana = 2 AND hora_inicio = '15:00:00' AND vigente_desde = '2026-01-01');
SET @h_carlos_mie  := (SELECT id_horario FROM HorarioMedico
                       WHERE id_asignacion = @a_carlos AND dia_semana = 3 AND hora_inicio = '10:00:00' AND vigente_desde = '2026-01-01');

-- -----------------------------------------------------
-- 9. Programación médica (hoy y próximos días)
-- -----------------------------------------------------
SET @fecha_hoy   := CURDATE();
SET @fecha_man   := DATE_ADD(CURDATE(), INTERVAL 1 DAY);
SET @fecha_pas   := DATE_ADD(CURDATE(), INTERVAL 2 DAY);
SET @fecha_sem   := DATE_ADD(CURDATE(), INTERVAL 4 DAY);

INSERT INTO ProgramacionMedica (id_asignacion, id_horario, fecha, hora_inicio, hora_fin, duracion_cita_minutos)
VALUES
    (@a_abraham, NULL, @fecha_hoy, '09:00:00', '13:00:00', 20),
    (@a_lucia,   NULL, @fecha_hoy, '15:00:00', '19:00:00', 30),
    (@a_abraham, NULL, @fecha_man, '09:00:00', '13:00:00', 20),
    (@a_carlos,  NULL, @fecha_pas, '10:00:00', '13:00:00', 20),
    (@a_valeria, NULL, @fecha_sem, '09:00:00', '13:00:00', 30)
ON DUPLICATE KEY UPDATE hora_fin = VALUES(hora_fin),
                        duracion_cita_minutos = VALUES(duracion_cita_minutos);

SET @prog_abraham_hoy := (SELECT id_programacion FROM ProgramacionMedica
                          WHERE id_asignacion = @a_abraham AND fecha = @fecha_hoy AND hora_inicio = '09:00:00');
SET @prog_lucia_hoy   := (SELECT id_programacion FROM ProgramacionMedica
                          WHERE id_asignacion = @a_lucia AND fecha = @fecha_hoy AND hora_inicio = '15:00:00');
SET @prog_abraham_man := (SELECT id_programacion FROM ProgramacionMedica
                          WHERE id_asignacion = @a_abraham AND fecha = @fecha_man AND hora_inicio = '09:00:00');
SET @prog_carlos_pas  := (SELECT id_programacion FROM ProgramacionMedica
                          WHERE id_asignacion = @a_carlos AND fecha = @fecha_pas AND hora_inicio = '10:00:00');

-- -----------------------------------------------------
-- 10. Citas médicas de ejemplo
-- -----------------------------------------------------
INSERT INTO CitaMedica (id_paciente, id_programacion, hora_inicio, hora_fin, estado, motivo_cita)
SELECT @pac_maria, @prog_abraham_hoy, '09:00:00', '09:20:00', 'CONFIRMADA', 'Control de presión arterial'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM CitaMedica WHERE id_programacion = @prog_abraham_hoy AND hora_inicio = '09:00:00');

INSERT INTO CitaMedica (id_paciente, id_programacion, hora_inicio, hora_fin, estado, motivo_cita)
SELECT @pac_jose, @prog_abraham_hoy, '09:20:00', '09:40:00', 'PROGRAMADA', 'Chequeo general'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM CitaMedica WHERE id_programacion = @prog_abraham_hoy AND hora_inicio = '09:20:00');

INSERT INTO CitaMedica (id_paciente, id_programacion, hora_inicio, hora_fin, estado, motivo_cita)
SELECT @pac_ana, @prog_lucia_hoy, '15:00:00', '15:30:00', 'CONFIRMADA', 'Evaluación cardiológica'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM CitaMedica WHERE id_programacion = @prog_lucia_hoy AND hora_inicio = '15:00:00');

INSERT INTO CitaMedica (id_paciente, id_programacion, hora_inicio, hora_fin, estado, motivo_cita)
SELECT @pac_diego, @prog_abraham_man, '09:00:00', '09:20:00', 'PROGRAMADA', 'Consulta de seguimiento'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM CitaMedica WHERE id_programacion = @prog_abraham_man AND hora_inicio = '09:00:00');

INSERT INTO CitaMedica (id_paciente, id_programacion, hora_inicio, hora_fin, estado, motivo_cita)
SELECT @pac_maria, @prog_carlos_pas, '10:00:00', '10:20:00', 'CANCELADA', 'Control pediátrico'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM CitaMedica WHERE id_programacion = @prog_carlos_pas AND hora_inicio = '10:00:00');

-- -----------------------------------------------------
-- 11. Bloqueos de horario
-- -----------------------------------------------------
INSERT INTO BloqueoHorario (id_programacion, hora_inicio, hora_fin, motivo)
SELECT @prog_abraham_hoy, '11:00:00', '12:00:00', 'Capacitación interna'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM BloqueoHorario WHERE id_programacion = @prog_abraham_hoy AND hora_inicio = '11:00:00');

INSERT INTO BloqueoHorario (id_programacion, hora_inicio, hora_fin, motivo)
SELECT @prog_lucia_hoy, '17:00:00', '18:00:00', 'Cirugía de emergencia'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM BloqueoHorario WHERE id_programacion = @prog_lucia_hoy AND hora_inicio = '17:00:00');
