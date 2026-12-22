-- ==========================================================
-- SISTEMA CLINICA - DATOS ADICIONALES DE PRUEBA
-- Ejecutar DESPUES del script de instalacion principal.
-- Agrega 10 pacientes y 6 medicos ficticios.
-- No crea usuarios, asignaciones, horarios ni citas.
-- Al volver a ejecutarlo no duplica registros ni modifica
-- los datos de personas, pacientes o medicos existentes.
-- Los DNI y CMP son identificadores de demostracion.
-- ==========================================================

USE sistema_clinica;
SET NAMES utf8mb4;

DROP TEMPORARY TABLE IF EXISTS tmp_clinica_personas_demo_extra;

CREATE TEMPORARY TABLE tmp_clinica_personas_demo_extra (
    numero_documento VARCHAR(30) NOT NULL PRIMARY KEY,
    nombres VARCHAR(100) NOT NULL,
    apellido_paterno VARCHAR(80) NOT NULL,
    apellido_materno VARCHAR(80) NOT NULL,
    correo VARCHAR(150) NOT NULL,
    tipo VARCHAR(10) NOT NULL,
    numero_colegiatura VARCHAR(40) NULL
) ENGINE=InnoDB;

INSERT INTO tmp_clinica_personas_demo_extra
    (numero_documento, nombres, apellido_paterno, apellido_materno,
     correo, tipo, numero_colegiatura)
VALUES
    -- Pacientes de prueba
    ('00000101', 'Camila', 'Vargas', 'Mendoza', 'paciente101@example.com', 'PACIENTE', NULL),
    ('00000102', 'Mateo', 'Rojas', 'Salas', 'paciente102@example.com', 'PACIENTE', NULL),
    ('00000103', 'Sofía', 'Herrera', 'Vega', 'paciente103@example.com', 'PACIENTE', NULL),
    ('00000104', 'Daniel', 'Torres', 'Ruiz', 'paciente104@example.com', 'PACIENTE', NULL),
    ('00000105', 'Isabella', 'Flores', 'Paredes', 'paciente105@example.com', 'PACIENTE', NULL),
    ('00000106', 'Gabriel', 'Silva', 'Castillo', 'paciente106@example.com', 'PACIENTE', NULL),
    ('00000107', 'Adriana', 'Morales', 'Quispe', 'paciente107@example.com', 'PACIENTE', NULL),
    ('00000108', 'Nicolás', 'Medina', 'Aguilar', 'paciente108@example.com', 'PACIENTE', NULL),
    ('00000109', 'Renata', 'Cruz', 'Reyes', 'paciente109@example.com', 'PACIENTE', NULL),
    ('00000110', 'Sebastián', 'Navarro', 'Romero', 'paciente110@example.com', 'PACIENTE', NULL),
    -- Medicos de prueba, sin asignacion de sucursal ni especialidad
    ('00000201', 'Andrea', 'Salazar', 'Ríos', 'medico201@example.com', 'MEDICO', 'CMP: 990201'),
    ('00000202', 'Javier', 'Cárdenas', 'León', 'medico202@example.com', 'MEDICO', 'CMP: 990202'),
    ('00000203', 'Mariana', 'Espinoza', 'López', 'medico203@example.com', 'MEDICO', 'CMP: 990203'),
    ('00000204', 'Fernando', 'Delgado', 'Núñez', 'medico204@example.com', 'MEDICO', 'CMP: 990204'),
    ('00000205', 'Paola', 'Sánchez', 'Mora', 'medico205@example.com', 'MEDICO', 'CMP: 990205'),
    ('00000206', 'Ricardo', 'Campos', 'Paz', 'medico206@example.com', 'MEDICO', 'CMP: 990206');

START TRANSACTION;

-- 1. Datos personales. No reemplazar registros preexistentes.
INSERT INTO Persona
    (tipo_documento, numero_documento, nombres, apellido_paterno,
     apellido_materno, telefono, correo)
SELECT 'DNI', d.numero_documento, d.nombres, d.apellido_paterno,
       d.apellido_materno, NULL, d.correo
FROM tmp_clinica_personas_demo_extra d
LEFT JOIN Persona p
    ON p.tipo_documento = 'DNI'
   AND p.numero_documento = d.numero_documento
WHERE p.id_persona IS NULL;

-- 2. Pacientes. Vincular por DNI y datos de demostracion,
-- evitando asociar por error una persona preexistente distinta.
INSERT INTO Paciente (id_persona)
SELECT p.id_persona
FROM tmp_clinica_personas_demo_extra d
JOIN Persona p
    ON p.tipo_documento = 'DNI'
   AND p.numero_documento = d.numero_documento
   AND p.correo = d.correo
   AND p.nombres = d.nombres
   AND p.apellido_paterno = d.apellido_paterno
   AND p.apellido_materno = d.apellido_materno
LEFT JOIN Paciente pac ON pac.id_persona = p.id_persona
WHERE d.tipo = 'PACIENTE'
  AND pac.id_paciente IS NULL;

-- 3. Medicos. No se asignan sucursales, especialidades ni turnos.
INSERT INTO Medico (id_persona, numero_colegiatura, telefonos, correos)
SELECT p.id_persona, d.numero_colegiatura, NULL, JSON_ARRAY(d.correo)
FROM tmp_clinica_personas_demo_extra d
JOIN Persona p
    ON p.tipo_documento = 'DNI'
   AND p.numero_documento = d.numero_documento
   AND p.correo = d.correo
   AND p.nombres = d.nombres
   AND p.apellido_paterno = d.apellido_paterno
   AND p.apellido_materno = d.apellido_materno
LEFT JOIN Medico m_persona ON m_persona.id_persona = p.id_persona
LEFT JOIN Medico m_cmp ON m_cmp.numero_colegiatura = d.numero_colegiatura
WHERE d.tipo = 'MEDICO'
  AND m_persona.id_medico IS NULL
  AND m_cmp.id_medico IS NULL;

COMMIT;

-- 4. Verificacion de las filas del lote (10 y 6 esperadas).
-- Una diferencia indica que debe revisarse una posible coincidencia
-- con un DNI/CMP preexistente o datos modificados posteriormente.
SELECT d.tipo,
       COUNT(*) AS esperados,
       SUM(CASE WHEN d.tipo = 'PACIENTE' AND pac.id_paciente IS NOT NULL THEN 1
                WHEN d.tipo = 'MEDICO' AND m.id_medico IS NOT NULL THEN 1
                ELSE 0 END) AS encontrados
FROM tmp_clinica_personas_demo_extra d
LEFT JOIN Persona p
    ON p.tipo_documento = 'DNI'
   AND p.numero_documento = d.numero_documento
   AND p.correo = d.correo
LEFT JOIN Paciente pac ON pac.id_persona = p.id_persona
LEFT JOIN Medico m ON m.id_persona = p.id_persona
                 AND m.numero_colegiatura = d.numero_colegiatura
GROUP BY d.tipo
ORDER BY d.tipo;

-- Medicos de este lote y sus asignaciones actuales:
-- 0 para cada medico al ejecutar por primera vez sin coincidencias.
SELECT m.id_medico, p.numero_documento,
       CONCAT(p.nombres, ' ', p.apellido_paterno, ' ', p.apellido_materno) AS medico,
       m.numero_colegiatura,
       COUNT(ma.id_asignacion) AS total_asignaciones
FROM tmp_clinica_personas_demo_extra d
JOIN Persona p ON p.tipo_documento = 'DNI'
              AND p.numero_documento = d.numero_documento
              AND p.correo = d.correo
JOIN Medico m ON m.id_persona = p.id_persona
             AND m.numero_colegiatura = d.numero_colegiatura
LEFT JOIN MedicoAsignacion ma ON ma.id_medico = m.id_medico
WHERE d.tipo = 'MEDICO'
GROUP BY m.id_medico, p.numero_documento, p.nombres,
         p.apellido_paterno, p.apellido_materno, m.numero_colegiatura
ORDER BY m.id_medico;

SELECT (SELECT COUNT(*) FROM Paciente) AS total_pacientes,
       (SELECT COUNT(*) FROM Medico) AS total_medicos;

DROP TEMPORARY TABLE IF EXISTS tmp_clinica_personas_demo_extra;
