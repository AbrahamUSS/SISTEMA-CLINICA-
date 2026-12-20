-- =====================================================
-- SCRIPT UNIFICADO DE PROCEDIMIENTOS ALMACENADOS
-- Base de datos: sistema_clinica
-- Incluye: Médicos, Seguridad/JWT, Clínicas, Sucursales,
-- Especialidades, Asignaciones, Horarios, Programación,
-- Bloqueos, Pacientes, Citas Médicas y Usuarios.
-- =====================================================

USE sistema_clinica;

DROP PROCEDURE IF EXISTS sp_listar_medicos;
DROP PROCEDURE IF EXISTS sp_obtener_medico;
DROP PROCEDURE IF EXISTS sp_insertar_medico;
DROP PROCEDURE IF EXISTS sp_actualizar_medico;
DROP PROCEDURE IF EXISTS sp_eliminar_medico;

DROP PROCEDURE IF EXISTS sp_usuario_login;
DROP PROCEDURE IF EXISTS sp_usuario_registrar_acceso;
DROP PROCEDURE IF EXISTS sp_tokensesion_registrar;
DROP PROCEDURE IF EXISTS sp_tokensesion_activo;
DROP PROCEDURE IF EXISTS sp_tokensesion_revocar;
DROP PROCEDURE IF EXISTS sp_tokensesion_revocar_usuario;
DROP PROCEDURE IF EXISTS sp_tokensesion_limpiar;

DROP PROCEDURE IF EXISTS sp_listar_clinicas;
DROP PROCEDURE IF EXISTS sp_obtener_clinica;
DROP PROCEDURE IF EXISTS sp_insertar_clinica;
DROP PROCEDURE IF EXISTS sp_actualizar_clinica;
DROP PROCEDURE IF EXISTS sp_eliminar_clinica;

DROP PROCEDURE IF EXISTS sp_listar_sucursales;
DROP PROCEDURE IF EXISTS sp_obtener_sucursal;
DROP PROCEDURE IF EXISTS sp_insertar_sucursal;
DROP PROCEDURE IF EXISTS sp_actualizar_sucursal;
DROP PROCEDURE IF EXISTS sp_eliminar_sucursal;
DROP PROCEDURE IF EXISTS sp_sucursal_agregar_especialidad;
DROP PROCEDURE IF EXISTS sp_sucursal_quitar_especialidad;

DROP PROCEDURE IF EXISTS sp_listar_especialidades;
DROP PROCEDURE IF EXISTS sp_obtener_especialidad;
DROP PROCEDURE IF EXISTS sp_insertar_especialidad;
DROP PROCEDURE IF EXISTS sp_actualizar_especialidad;
DROP PROCEDURE IF EXISTS sp_eliminar_especialidad;

DROP PROCEDURE IF EXISTS sp_listar_asignaciones;
DROP PROCEDURE IF EXISTS sp_insertar_asignacion;
DROP PROCEDURE IF EXISTS sp_eliminar_asignacion;

DROP PROCEDURE IF EXISTS sp_listar_horarios;
DROP PROCEDURE IF EXISTS sp_insertar_horario;
DROP PROCEDURE IF EXISTS sp_eliminar_horario;

DROP PROCEDURE IF EXISTS sp_listar_programaciones;
DROP PROCEDURE IF EXISTS sp_insertar_programacion;
DROP PROCEDURE IF EXISTS sp_eliminar_programacion;
DROP PROCEDURE IF EXISTS sp_listar_bloqueos;
DROP PROCEDURE IF EXISTS sp_insertar_bloqueo;
DROP PROCEDURE IF EXISTS sp_eliminar_bloqueo;

DROP PROCEDURE IF EXISTS sp_listar_pacientes;
DROP PROCEDURE IF EXISTS sp_obtener_paciente;
DROP PROCEDURE IF EXISTS sp_insertar_paciente;
DROP PROCEDURE IF EXISTS sp_actualizar_paciente;
DROP PROCEDURE IF EXISTS sp_eliminar_paciente;

DROP PROCEDURE IF EXISTS sp_listar_citas;
DROP PROCEDURE IF EXISTS sp_reservar_cita;
DROP PROCEDURE IF EXISTS sp_cambiar_estado_cita;

DROP PROCEDURE IF EXISTS sp_listar_usuarios;
DROP PROCEDURE IF EXISTS sp_usuario_cambiar_estado;
DROP PROCEDURE IF EXISTS sp_usuario_cambiar_clave;

DELIMITER $$

-- -----------------------------------------------------
-- MÉDICOS
-- -----------------------------------------------------
CREATE PROCEDURE sp_listar_medicos()
BEGIN
    SELECT
        m.id_medico,
        m.id_persona,
        p.tipo_documento,
        p.numero_documento,
        p.nombres,
        p.apellido_paterno,
        p.apellido_materno,
        m.numero_colegiatura,
        m.telefonos,
        m.correos
    FROM Medico m
    INNER JOIN Persona p ON p.id_persona = m.id_persona
    ORDER BY p.apellido_paterno, p.apellido_materno, p.nombres;
END $$

CREATE PROCEDURE sp_obtener_medico(IN p_id_medico INT UNSIGNED)
BEGIN
    SELECT
        m.id_medico,
        m.id_persona,
        p.tipo_documento,
        p.numero_documento,
        p.nombres,
        p.apellido_paterno,
        p.apellido_materno,
        m.numero_colegiatura,
        m.telefonos,
        m.correos
    FROM Medico m
    INNER JOIN Persona p ON p.id_persona = m.id_persona
    WHERE m.id_medico = p_id_medico;
END $$

CREATE PROCEDURE sp_insertar_medico(
    IN p_tipo_documento VARCHAR(15),
    IN p_numero_documento VARCHAR(30),
    IN p_nombres VARCHAR(100),
    IN p_apellido_paterno VARCHAR(80),
    IN p_apellido_materno VARCHAR(80),
    IN p_numero_colegiatura VARCHAR(40),
    IN p_telefonos LONGTEXT,
    IN p_correos LONGTEXT
)
BEGIN
    DECLARE v_id_persona INT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO Persona (
        tipo_documento, numero_documento, nombres,
        apellido_paterno, apellido_materno
    ) VALUES (
        p_tipo_documento, p_numero_documento, p_nombres,
        p_apellido_paterno, NULLIF(p_apellido_materno, '')
    );

    SET v_id_persona = LAST_INSERT_ID();

    INSERT INTO Medico (
        id_persona, numero_colegiatura, telefonos, correos
    ) VALUES (
        v_id_persona, p_numero_colegiatura,
        NULLIF(p_telefonos, ''),
        NULLIF(p_correos, '')
    );

    COMMIT;
END $$

CREATE PROCEDURE sp_actualizar_medico(
    IN p_id_medico INT UNSIGNED,
    IN p_tipo_documento VARCHAR(15),
    IN p_numero_documento VARCHAR(30),
    IN p_nombres VARCHAR(100),
    IN p_apellido_paterno VARCHAR(80),
    IN p_apellido_materno VARCHAR(80),
    IN p_numero_colegiatura VARCHAR(40),
    IN p_telefonos LONGTEXT,
    IN p_correos LONGTEXT
)
BEGIN
    DECLARE v_id_persona INT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT id_persona INTO v_id_persona
    FROM Medico
    WHERE id_medico = p_id_medico
    FOR UPDATE;

    UPDATE Persona
    SET tipo_documento = p_tipo_documento,
        numero_documento = p_numero_documento,
        nombres = p_nombres,
        apellido_paterno = p_apellido_paterno,
        apellido_materno = NULLIF(p_apellido_materno, '')
    WHERE id_persona = v_id_persona;

    UPDATE Medico
    SET numero_colegiatura = p_numero_colegiatura,
        telefonos = NULLIF(p_telefonos, ''),
        correos = NULLIF(p_correos, '')
    WHERE id_medico = p_id_medico;

    COMMIT;
END $$

CREATE PROCEDURE sp_eliminar_medico(IN p_id_medico INT UNSIGNED)
BEGIN
    DECLARE v_id_persona INT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT id_persona INTO v_id_persona
    FROM Medico
    WHERE id_medico = p_id_medico
    FOR UPDATE;

    DELETE FROM Medico WHERE id_medico = p_id_medico;
    DELETE FROM Persona WHERE id_persona = v_id_persona;

    COMMIT;
END $$

-- -----------------------------------------------------
-- SEGURIDAD / JWT
-- -----------------------------------------------------
CREATE PROCEDURE sp_usuario_login(IN p_username VARCHAR(60))
BEGIN
    SELECT
        u.id_usuario,
        u.username,
        u.password_hash,
        u.estado,
        t.id_tipo_usuario,
        t.nombre AS tipo_usuario,
        p.id_persona,
        p.nombres,
        CONCAT(p.apellido_paterno, IF(p.apellido_materno IS NULL OR p.apellido_materno = '', '', CONCAT(' ', p.apellido_materno))) AS apellidos,
        p.correo
    FROM Usuario u
    INNER JOIN TipoUsuario t ON t.id_tipo_usuario = u.id_tipo_usuario
    INNER JOIN Persona p ON p.id_persona = u.id_persona
    WHERE u.username = p_username;
END $$

CREATE PROCEDURE sp_usuario_registrar_acceso(IN p_id_usuario INT UNSIGNED)
BEGIN
    UPDATE Usuario SET ultimo_acceso = NOW() WHERE id_usuario = p_id_usuario;
END $$

CREATE PROCEDURE sp_tokensesion_registrar(
    IN p_id_usuario INT UNSIGNED,
    IN p_jti CHAR(36),
    IN p_emision DATETIME,
    IN p_expiracion DATETIME,
    IN p_ip VARCHAR(45),
    IN p_agente VARCHAR(255)
)
BEGIN
    INSERT INTO TokenSesion (id_usuario, jti, fecha_emision, fecha_expiracion, ip, agente_usuario, revocado)
    VALUES (p_id_usuario, p_jti, p_emision, p_expiracion, p_ip, LEFT(p_agente, 255), b'0');
END $$

CREATE PROCEDURE sp_tokensesion_activo(IN p_jti CHAR(36))
BEGIN
    SELECT COUNT(*) AS activo
      FROM TokenSesion s
      INNER JOIN Usuario u ON u.id_usuario = s.id_usuario
     WHERE s.jti = p_jti
       AND s.revocado = b'0'
       AND u.estado = b'1';
END $$

CREATE PROCEDURE sp_tokensesion_revocar(IN p_jti CHAR(36))
BEGIN
    UPDATE TokenSesion
       SET revocado = b'1', fecha_revocacion = NOW()
     WHERE jti = p_jti AND revocado = b'0';
END $$

CREATE PROCEDURE sp_tokensesion_revocar_usuario(IN p_id_usuario INT UNSIGNED)
BEGIN
    UPDATE TokenSesion
       SET revocado = b'1', fecha_revocacion = NOW()
     WHERE id_usuario = p_id_usuario AND revocado = b'0';
END $$

CREATE PROCEDURE sp_tokensesion_limpiar()
BEGIN
    DELETE FROM TokenSesion
     WHERE fecha_expiracion < DATE_SUB(NOW(), INTERVAL 7 DAY);
END $$

-- -----------------------------------------------------
-- CLÍNICAS
-- -----------------------------------------------------
CREATE PROCEDURE sp_listar_clinicas()
BEGIN
    SELECT id_clinica, nombre, razon_social, ruc, direccion_fiscal, telefono, correo
    FROM Clinica ORDER BY nombre;
END $$

CREATE PROCEDURE sp_obtener_clinica(IN p_id_clinica INT UNSIGNED)
BEGIN
    SELECT id_clinica, nombre, razon_social, ruc, direccion_fiscal, telefono, correo
    FROM Clinica WHERE id_clinica = p_id_clinica;
END $$

CREATE PROCEDURE sp_insertar_clinica(
    IN p_nombre VARCHAR(150),
    IN p_razon_social VARCHAR(180),
    IN p_ruc CHAR(11),
    IN p_direccion_fiscal VARCHAR(200),
    IN p_telefono VARCHAR(20),
    IN p_correo VARCHAR(150)
)
BEGIN
    INSERT INTO Clinica (nombre, razon_social, ruc, direccion_fiscal, telefono, correo)
    VALUES (p_nombre, NULLIF(p_razon_social, ''), p_ruc, NULLIF(p_direccion_fiscal, ''), NULLIF(p_telefono, ''), NULLIF(p_correo, ''));
END $$

CREATE PROCEDURE sp_actualizar_clinica(
    IN p_id_clinica INT UNSIGNED,
    IN p_nombre VARCHAR(150),
    IN p_razon_social VARCHAR(180),
    IN p_ruc CHAR(11),
    IN p_direccion_fiscal VARCHAR(200),
    IN p_telefono VARCHAR(20),
    IN p_correo VARCHAR(150)
)
BEGIN
    UPDATE Clinica
    SET nombre = p_nombre,
        razon_social = NULLIF(p_razon_social, ''),
        ruc = p_ruc,
        direccion_fiscal = NULLIF(p_direccion_fiscal, ''),
        telefono = NULLIF(p_telefono, ''),
        correo = NULLIF(p_correo, '')
    WHERE id_clinica = p_id_clinica;
END $$

CREATE PROCEDURE sp_eliminar_clinica(IN p_id_clinica INT UNSIGNED)
BEGIN
    DELETE FROM Clinica WHERE id_clinica = p_id_clinica;
END $$

-- -----------------------------------------------------
-- SUCURSALES Y ESPECIALIDADES POR SUCURSAL
-- -----------------------------------------------------
CREATE PROCEDURE sp_listar_sucursales()
BEGIN
    SELECT s.id_sucursal, s.id_clinica, c.nombre AS nombre_clinica, s.nombre,
           s.direccion, s.distrito, s.provincia, s.departamento, s.telefono, s.correo
    FROM Sucursal s
    INNER JOIN Clinica c ON c.id_clinica = s.id_clinica
    ORDER BY c.nombre, s.nombre;
END $$

CREATE PROCEDURE sp_obtener_sucursal(IN p_id_sucursal INT UNSIGNED)
BEGIN
    SELECT s.id_sucursal, s.id_clinica, c.nombre AS nombre_clinica, s.nombre,
           s.direccion, s.distrito, s.provincia, s.departamento, s.telefono, s.correo
    FROM Sucursal s
    INNER JOIN Clinica c ON c.id_clinica = s.id_clinica
    WHERE s.id_sucursal = p_id_sucursal;
END $$

CREATE PROCEDURE sp_insertar_sucursal(
    IN p_id_clinica INT UNSIGNED,
    IN p_nombre VARCHAR(120),
    IN p_direccion VARCHAR(200),
    IN p_distrito VARCHAR(100),
    IN p_provincia VARCHAR(100),
    IN p_departamento VARCHAR(100),
    IN p_telefono VARCHAR(20),
    IN p_correo VARCHAR(150)
)
BEGIN
    INSERT INTO Sucursal (id_clinica, nombre, direccion, distrito, provincia, departamento, telefono, correo)
    VALUES (p_id_clinica, p_nombre, p_direccion, NULLIF(p_distrito, ''), NULLIF(p_provincia, ''),
            NULLIF(p_departamento, ''), NULLIF(p_telefono, ''), NULLIF(p_correo, ''));
END $$

CREATE PROCEDURE sp_actualizar_sucursal(
    IN p_id_sucursal INT UNSIGNED,
    IN p_id_clinica INT UNSIGNED,
    IN p_nombre VARCHAR(120),
    IN p_direccion VARCHAR(200),
    IN p_distrito VARCHAR(100),
    IN p_provincia VARCHAR(100),
    IN p_departamento VARCHAR(100),
    IN p_telefono VARCHAR(20),
    IN p_correo VARCHAR(150)
)
BEGIN
    UPDATE Sucursal
    SET id_clinica = p_id_clinica,
        nombre = p_nombre,
        direccion = p_direccion,
        distrito = NULLIF(p_distrito, ''),
        provincia = NULLIF(p_provincia, ''),
        departamento = NULLIF(p_departamento, ''),
        telefono = NULLIF(p_telefono, ''),
        correo = NULLIF(p_correo, '')
    WHERE id_sucursal = p_id_sucursal;
END $$

CREATE PROCEDURE sp_eliminar_sucursal(IN p_id_sucursal INT UNSIGNED)
BEGIN
    DELETE FROM Sucursal WHERE id_sucursal = p_id_sucursal;
END $$

CREATE PROCEDURE sp_sucursal_agregar_especialidad(
    IN p_id_sucursal INT UNSIGNED,
    IN p_id_especialidad INT UNSIGNED
)
BEGIN
    INSERT INTO SucursalEspecialidad (id_sucursal, id_especialidad)
    VALUES (p_id_sucursal, p_id_especialidad);
END $$

CREATE PROCEDURE sp_sucursal_quitar_especialidad(IN p_id_sucursal_especialidad INT UNSIGNED)
BEGIN
    DELETE FROM SucursalEspecialidad WHERE id_sucursal_especialidad = p_id_sucursal_especialidad;
END $$

-- -----------------------------------------------------
-- ESPECIALIDADES
-- -----------------------------------------------------
CREATE PROCEDURE sp_listar_especialidades()
BEGIN
    SELECT id_especialidad, nombre, descripcion FROM Especialidad ORDER BY nombre;
END $$

CREATE PROCEDURE sp_obtener_especialidad(IN p_id_especialidad INT UNSIGNED)
BEGIN
    SELECT id_especialidad, nombre, descripcion FROM Especialidad WHERE id_especialidad = p_id_especialidad;
END $$

CREATE PROCEDURE sp_insertar_especialidad(IN p_nombre VARCHAR(120), IN p_descripcion VARCHAR(250))
BEGIN
    INSERT INTO Especialidad (nombre, descripcion) VALUES (p_nombre, NULLIF(p_descripcion, ''));
END $$

CREATE PROCEDURE sp_actualizar_especialidad(
    IN p_id_especialidad INT UNSIGNED,
    IN p_nombre VARCHAR(120),
    IN p_descripcion VARCHAR(250)
)
BEGIN
    UPDATE Especialidad SET nombre = p_nombre, descripcion = NULLIF(p_descripcion, '')
    WHERE id_especialidad = p_id_especialidad;
END $$

CREATE PROCEDURE sp_eliminar_especialidad(IN p_id_especialidad INT UNSIGNED)
BEGIN
    DELETE FROM Especialidad WHERE id_especialidad = p_id_especialidad;
END $$

-- -----------------------------------------------------
-- ASIGNACIONES DE MÉDICOS
-- -----------------------------------------------------
CREATE PROCEDURE sp_listar_asignaciones()
BEGIN
    SELECT ma.id_asignacion, ma.id_medico, ma.id_sucursal_especialidad,
           se.id_sucursal, se.id_especialidad,
           CONCAT(p.nombres, ' ', p.apellido_paterno, COALESCE(CONCAT(' ', p.apellido_materno), '')) AS nombre_medico,
           m.numero_colegiatura, s.nombre AS nombre_sucursal, e.nombre AS nombre_especialidad
    FROM MedicoAsignacion ma
    INNER JOIN Medico m ON m.id_medico = ma.id_medico
    INNER JOIN Persona p ON p.id_persona = m.id_persona
    INNER JOIN SucursalEspecialidad se ON se.id_sucursal_especialidad = ma.id_sucursal_especialidad
    INNER JOIN Sucursal s ON s.id_sucursal = se.id_sucursal
    INNER JOIN Especialidad e ON e.id_especialidad = se.id_especialidad
    ORDER BY s.nombre, e.nombre, p.apellido_paterno;
END $$

CREATE PROCEDURE sp_insertar_asignacion(IN p_id_medico INT UNSIGNED, IN p_id_sucursal_especialidad INT UNSIGNED)
BEGIN
    INSERT INTO MedicoAsignacion (id_medico, id_sucursal_especialidad)
    VALUES (p_id_medico, p_id_sucursal_especialidad);
END $$

CREATE PROCEDURE sp_eliminar_asignacion(IN p_id_asignacion INT UNSIGNED)
BEGIN
    DELETE FROM MedicoAsignacion WHERE id_asignacion = p_id_asignacion;
END $$

-- -----------------------------------------------------
-- HORARIOS MÉDICOS
-- -----------------------------------------------------
CREATE PROCEDURE sp_listar_horarios()
BEGIN
    SELECT hm.id_horario, hm.id_asignacion, hm.dia_semana, hm.hora_inicio, hm.hora_fin,
           hm.vigente_desde, hm.vigente_hasta,
           CONCAT(p.nombres, ' ', p.apellido_paterno, COALESCE(CONCAT(' ', p.apellido_materno), '')) AS nombre_medico,
           s.nombre AS nombre_sucursal, e.nombre AS nombre_especialidad
    FROM HorarioMedico hm
    INNER JOIN MedicoAsignacion ma ON ma.id_asignacion = hm.id_asignacion
    INNER JOIN Medico m ON m.id_medico = ma.id_medico
    INNER JOIN Persona p ON p.id_persona = m.id_persona
    INNER JOIN SucursalEspecialidad se ON se.id_sucursal_especialidad = ma.id_sucursal_especialidad
    INNER JOIN Sucursal s ON s.id_sucursal = se.id_sucursal
    INNER JOIN Especialidad e ON e.id_especialidad = se.id_especialidad
    ORDER BY p.apellido_paterno, hm.dia_semana, hm.hora_inicio;
END $$

CREATE PROCEDURE sp_insertar_horario(
    IN p_id_asignacion INT UNSIGNED,
    IN p_dia_semana TINYINT UNSIGNED,
    IN p_hora_inicio TIME,
    IN p_hora_fin TIME,
    IN p_vigente_desde DATE,
    IN p_vigente_hasta DATE
)
BEGIN
    INSERT INTO HorarioMedico (id_asignacion, dia_semana, hora_inicio, hora_fin, vigente_desde, vigente_hasta)
    VALUES (p_id_asignacion, p_dia_semana, p_hora_inicio, p_hora_fin, p_vigente_desde, p_vigente_hasta);
END $$

CREATE PROCEDURE sp_eliminar_horario(IN p_id_horario INT UNSIGNED)
BEGIN
    DELETE FROM HorarioMedico WHERE id_horario = p_id_horario;
END $$

-- -----------------------------------------------------
-- PROGRAMACIÓN MÉDICA Y BLOQUEOS
-- -----------------------------------------------------
CREATE PROCEDURE sp_listar_programaciones(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    SELECT pm.id_programacion, pm.id_asignacion, pm.id_horario, pm.fecha, pm.hora_inicio, pm.hora_fin,
           pm.duracion_cita_minutos, m.id_medico,
           CONCAT(p.nombres, ' ', p.apellido_paterno, COALESCE(CONCAT(' ', p.apellido_materno), '')) AS nombre_medico,
           s.id_sucursal, s.nombre AS nombre_sucursal, e.id_especialidad, e.nombre AS nombre_especialidad
    FROM ProgramacionMedica pm
    INNER JOIN MedicoAsignacion ma ON ma.id_asignacion = pm.id_asignacion
    INNER JOIN Medico m ON m.id_medico = ma.id_medico
    INNER JOIN Persona p ON p.id_persona = m.id_persona
    INNER JOIN SucursalEspecialidad se ON se.id_sucursal_especialidad = ma.id_sucursal_especialidad
    INNER JOIN Sucursal s ON s.id_sucursal = se.id_sucursal
    INNER JOIN Especialidad e ON e.id_especialidad = se.id_especialidad
    WHERE pm.fecha BETWEEN p_desde AND p_hasta
    ORDER BY pm.fecha, pm.hora_inicio;
END $$

CREATE PROCEDURE sp_insertar_programacion(
    IN p_id_asignacion INT UNSIGNED,
    IN p_id_horario INT UNSIGNED,
    IN p_fecha DATE,
    IN p_hora_inicio TIME,
    IN p_hora_fin TIME,
    IN p_duracion SMALLINT UNSIGNED
)
BEGIN
    INSERT INTO ProgramacionMedica (id_asignacion, id_horario, fecha, hora_inicio, hora_fin, duracion_cita_minutos)
    VALUES (p_id_asignacion, p_id_horario, p_fecha, p_hora_inicio, p_hora_fin, p_duracion);
END $$

CREATE PROCEDURE sp_eliminar_programacion(IN p_id_programacion INT UNSIGNED)
BEGIN
    DELETE FROM ProgramacionMedica WHERE id_programacion = p_id_programacion;
END $$

CREATE PROCEDURE sp_listar_bloqueos(IN p_id_programacion INT UNSIGNED)
BEGIN
    SELECT id_bloqueo, id_programacion, hora_inicio, hora_fin, motivo
    FROM BloqueoHorario WHERE id_programacion = p_id_programacion ORDER BY hora_inicio;
END $$

CREATE PROCEDURE sp_insertar_bloqueo(
    IN p_id_programacion INT UNSIGNED,
    IN p_hora_inicio TIME,
    IN p_hora_fin TIME,
    IN p_motivo VARCHAR(250)
)
BEGIN
    INSERT INTO BloqueoHorario (id_programacion, hora_inicio, hora_fin, motivo)
    VALUES (p_id_programacion, p_hora_inicio, p_hora_fin, p_motivo);
END $$

CREATE PROCEDURE sp_eliminar_bloqueo(IN p_id_bloqueo INT UNSIGNED)
BEGIN
    DELETE FROM BloqueoHorario WHERE id_bloqueo = p_id_bloqueo;
END $$

-- -----------------------------------------------------
-- PACIENTES
-- -----------------------------------------------------
CREATE PROCEDURE sp_listar_pacientes()
BEGIN
    SELECT pac.id_paciente, p.id_persona, p.tipo_documento, p.numero_documento,
           p.nombres, p.apellido_paterno, p.apellido_materno, p.telefono, p.correo
    FROM Paciente pac
    INNER JOIN Persona p ON p.id_persona = pac.id_persona
    ORDER BY p.apellido_paterno, p.apellido_materno, p.nombres;
END $$

CREATE PROCEDURE sp_obtener_paciente(IN p_id_paciente INT UNSIGNED)
BEGIN
    SELECT pac.id_paciente, p.id_persona, p.tipo_documento, p.numero_documento,
           p.nombres, p.apellido_paterno, p.apellido_materno, p.telefono, p.correo
    FROM Paciente pac
    INNER JOIN Persona p ON p.id_persona = pac.id_persona
    WHERE pac.id_paciente = p_id_paciente;
END $$

CREATE PROCEDURE sp_insertar_paciente(
    IN p_tipo_documento VARCHAR(15),
    IN p_numero_documento VARCHAR(30),
    IN p_nombres VARCHAR(100),
    IN p_apellido_paterno VARCHAR(80),
    IN p_apellido_materno VARCHAR(80),
    IN p_telefono VARCHAR(20),
    IN p_correo VARCHAR(150)
)
BEGIN
    DECLARE v_id_persona INT UNSIGNED;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT id_persona INTO v_id_persona
    FROM Persona
    WHERE tipo_documento = p_tipo_documento AND numero_documento = p_numero_documento
    LIMIT 1;

    IF v_id_persona IS NULL THEN
        INSERT INTO Persona (tipo_documento, numero_documento, nombres, apellido_paterno, apellido_materno, telefono, correo)
        VALUES (p_tipo_documento, p_numero_documento, p_nombres, p_apellido_paterno, NULLIF(p_apellido_materno, ''),
                NULLIF(p_telefono, ''), NULLIF(p_correo, ''));
        SET v_id_persona = LAST_INSERT_ID();
    END IF;

    INSERT INTO Paciente (id_persona) VALUES (v_id_persona);
    COMMIT;
END $$

CREATE PROCEDURE sp_actualizar_paciente(
    IN p_id_paciente INT UNSIGNED,
    IN p_tipo_documento VARCHAR(15),
    IN p_numero_documento VARCHAR(30),
    IN p_nombres VARCHAR(100),
    IN p_apellido_paterno VARCHAR(80),
    IN p_apellido_materno VARCHAR(80),
    IN p_telefono VARCHAR(20),
    IN p_correo VARCHAR(150)
)
BEGIN
    UPDATE Persona p
    INNER JOIN Paciente pac ON pac.id_persona = p.id_persona
    SET p.tipo_documento = p_tipo_documento,
        p.numero_documento = p_numero_documento,
        p.nombres = p_nombres,
        p.apellido_paterno = p_apellido_paterno,
        p.apellido_materno = NULLIF(p_apellido_materno, ''),
        p.telefono = NULLIF(p_telefono, ''),
        p.correo = NULLIF(p_correo, '')
    WHERE pac.id_paciente = p_id_paciente;
END $$

CREATE PROCEDURE sp_eliminar_paciente(IN p_id_paciente INT UNSIGNED)
BEGIN
    DELETE FROM Paciente WHERE id_paciente = p_id_paciente;
END $$

-- -----------------------------------------------------
-- CITAS MÉDICAS
-- -----------------------------------------------------
CREATE PROCEDURE sp_listar_citas(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    SELECT cm.id_cita, cm.id_paciente, cm.id_programacion, cm.hora_inicio, cm.hora_fin,
           cm.estado, cm.motivo_cita, cm.fecha_registro,
           CONCAT(pp.nombres, ' ', pp.apellido_paterno, COALESCE(CONCAT(' ', pp.apellido_materno), '')) AS nombre_paciente,
           CONCAT(pp.tipo_documento, ' ', pp.numero_documento) AS documento_paciente,
           pm.fecha,
           CONCAT(pm_per.nombres, ' ', pm_per.apellido_paterno, COALESCE(CONCAT(' ', pm_per.apellido_materno), '')) AS nombre_medico,
           e.nombre AS nombre_especialidad, s.nombre AS nombre_sucursal
    FROM CitaMedica cm
    INNER JOIN Paciente pac ON pac.id_paciente = cm.id_paciente
    INNER JOIN Persona pp ON pp.id_persona = pac.id_persona
    INNER JOIN ProgramacionMedica pm ON pm.id_programacion = cm.id_programacion
    INNER JOIN MedicoAsignacion ma ON ma.id_asignacion = pm.id_asignacion
    INNER JOIN Medico m ON m.id_medico = ma.id_medico
    INNER JOIN Persona pm_per ON pm_per.id_persona = m.id_persona
    INNER JOIN SucursalEspecialidad se ON se.id_sucursal_especialidad = ma.id_sucursal_especialidad
    INNER JOIN Sucursal s ON s.id_sucursal = se.id_sucursal
    INNER JOIN Especialidad e ON e.id_especialidad = se.id_especialidad
    WHERE pm.fecha BETWEEN p_desde AND p_hasta
    ORDER BY pm.fecha DESC, cm.hora_inicio ASC;
END $$

CREATE PROCEDURE sp_reservar_cita(
    IN p_id_paciente INT UNSIGNED,
    IN p_id_programacion INT UNSIGNED,
    IN p_hora_inicio TIME,
    IN p_hora_fin TIME,
    IN p_motivo VARCHAR(250)
)
BEGIN
    DECLARE v_prog_ini TIME;
    DECLARE v_prog_fin TIME;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT hora_inicio, hora_fin INTO v_prog_ini, v_prog_fin
    FROM ProgramacionMedica WHERE id_programacion = p_id_programacion FOR UPDATE;

    IF v_prog_ini IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La programación médica no existe.';
    END IF;

    IF p_hora_inicio < v_prog_ini OR p_hora_fin > v_prog_fin OR p_hora_inicio >= p_hora_fin THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Horario fuera del turno médico.';
    END IF;

    IF EXISTS (
        SELECT 1 FROM BloqueoHorario
        WHERE id_programacion = p_id_programacion
          AND hora_inicio < p_hora_fin AND hora_fin > p_hora_inicio
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El horario está bloqueado.';
    END IF;

    IF EXISTS (
        SELECT 1 FROM CitaMedica
        WHERE id_programacion = p_id_programacion
          AND estado <> 'CANCELADA'
          AND hora_inicio < p_hora_fin AND hora_fin > p_hora_inicio
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El horario ya está reservado.';
    END IF;

    INSERT INTO CitaMedica (id_paciente, id_programacion, hora_inicio, hora_fin, estado, motivo_cita)
    VALUES (p_id_paciente, p_id_programacion, p_hora_inicio, p_hora_fin, 'PROGRAMADA', NULLIF(p_motivo, ''));
    COMMIT;
END $$

CREATE PROCEDURE sp_cambiar_estado_cita(
    IN p_id_cita BIGINT UNSIGNED,
    IN p_estado VARCHAR(20)
)
BEGIN
    UPDATE CitaMedica
    SET estado = p_estado
    WHERE id_cita = p_id_cita
      AND ((p_estado = 'CONFIRMADA' AND estado = 'PROGRAMADA')
        OR (p_estado = 'CANCELADA' AND estado <> 'CANCELADA'));

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cita no existe o el cambio de estado no está permitido.';
    END IF;
END $$

-- -----------------------------------------------------
-- USUARIOS
-- -----------------------------------------------------
CREATE PROCEDURE sp_listar_usuarios()
BEGIN
    SELECT u.id_usuario, u.username, u.estado, u.fecha_creacion, u.ultimo_acceso,
           t.id_tipo_usuario, t.nombre AS tipo_nombre,
           p.id_persona, p.tipo_documento, p.numero_documento, p.nombres,
           p.apellido_paterno, p.apellido_materno, p.telefono, p.correo
    FROM Usuario u
    INNER JOIN TipoUsuario t ON t.id_tipo_usuario = u.id_tipo_usuario
    INNER JOIN Persona p ON p.id_persona = u.id_persona
    ORDER BY u.id_usuario;
END $$

CREATE PROCEDURE sp_usuario_cambiar_estado(IN p_id_usuario INT UNSIGNED, IN p_activo BIT(1))
BEGIN
    UPDATE Usuario SET estado = p_activo WHERE id_usuario = p_id_usuario;
END $$

CREATE PROCEDURE sp_usuario_cambiar_clave(IN p_id_usuario INT UNSIGNED, IN p_password_hash VARCHAR(60))
BEGIN
    UPDATE Usuario SET password_hash = p_password_hash WHERE id_usuario = p_id_usuario;
END $$

DELIMITER ;
