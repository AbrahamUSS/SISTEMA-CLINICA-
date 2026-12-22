-- =====================================================
-- SISTEMA CLINICA - INSTALACION COMPLETA INICIAL
-- Proyecto: demo (Java / JSP / JPA / Hibernate)
-- Contiene 18 tablas, 56 procedimientos, 2 triggers y datos de prueba.
-- Modelo de ejemplo: una clinica, tres sucursales y cinco especialidades.
-- Uso: ejecutar el archivo completo UNA VEZ sobre una instancia nueva,
-- con un usuario autorizado para crear el esquema y sus objetos.
-- No es una migracion de una base existente. No elimina ninguna base.
-- Las cuentas y datos precargados son exclusivamente para demostracion.
-- =====================================================
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS sistema_clinica
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sistema_clinica;

-- =====================================================
-- TABLAS BASE / SEGURIDAD (JWT)
CREATE TABLE TipoUsuario (
 id_tipo_usuario INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(50) NOT NULL UNIQUE,
 descripcion VARCHAR(150)
) ENGINE=InnoDB;

CREATE TABLE Persona (
 id_persona INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 tipo_documento VARCHAR(15) NOT NULL,
 numero_documento VARCHAR(30) NOT NULL,
 nombres VARCHAR(100) NOT NULL,
 apellido_paterno VARCHAR(80) NOT NULL,
 apellido_materno VARCHAR(80),
 telefono VARCHAR(20),
 correo VARCHAR(150),
 CONSTRAINT uq_persona_documento UNIQUE (tipo_documento, numero_documento)
) ENGINE=InnoDB;

CREATE TABLE Usuario (
 id_usuario INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_persona INT UNSIGNED NOT NULL,
 id_tipo_usuario INT UNSIGNED NOT NULL,
 username VARCHAR(60) NOT NULL UNIQUE,
 password_hash VARCHAR(60) NOT NULL,
 estado BIT(1) NOT NULL DEFAULT b'1',
 fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 ultimo_acceso DATETIME NULL,
 CONSTRAINT uq_usuario_persona UNIQUE (id_persona),
 CONSTRAINT fk_usuario_persona FOREIGN KEY (id_persona)
   REFERENCES Persona(id_persona) ON DELETE RESTRICT,
 CONSTRAINT fk_usuario_tipo FOREIGN KEY (id_tipo_usuario)
   REFERENCES TipoUsuario(id_tipo_usuario) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Tabla de sesiones/tokens JWT (solo se guarda jti, no el token completo)
CREATE TABLE TokenSesion (
 id_tokensesion INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_usuario INT UNSIGNED NOT NULL,
 jti CHAR(36) NOT NULL,
 fecha_emision DATETIME NOT NULL,
 fecha_expiracion DATETIME NOT NULL,
 ip VARCHAR(45) NULL,
 agente_usuario VARCHAR(255) NULL,
 revocado BIT(1) NOT NULL DEFAULT b'0',
 fecha_revocacion DATETIME NULL,
 CONSTRAINT uq_tokensesion_jti UNIQUE (jti),
 INDEX idx_tokensesion_usuario (id_usuario),
 CONSTRAINT fk_tokensesion_usuario FOREIGN KEY (id_usuario)
   REFERENCES Usuario(id_usuario) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- =====================================================
-- TABLAS DEL DOMINIO CLÍNICO
CREATE TABLE Clinica (
 id_clinica INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(150) NOT NULL,
 razon_social VARCHAR(180),
 ruc CHAR(11) NOT NULL UNIQUE,
 direccion_fiscal VARCHAR(200),
 telefono VARCHAR(20),
 correo VARCHAR(150),
 CONSTRAINT ck_clinica_ruc CHECK (ruc REGEXP '^[0-9]{11}$')
) ENGINE=InnoDB;

CREATE TABLE Sucursal (
 id_sucursal INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_clinica INT UNSIGNED NOT NULL,
 nombre VARCHAR(120) NOT NULL,
 direccion VARCHAR(200) NOT NULL,
 distrito VARCHAR(100),
 provincia VARCHAR(100),
 departamento VARCHAR(100),
 telefono VARCHAR(20),
 correo VARCHAR(150),
 CONSTRAINT uq_sucursal_clinica_nombre UNIQUE (id_clinica,nombre),
 CONSTRAINT fk_sucursal_clinica FOREIGN KEY (id_clinica)
   REFERENCES Clinica(id_clinica) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Especialidad (
 id_especialidad INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(120) NOT NULL UNIQUE,
 descripcion VARCHAR(250)
) ENGINE=InnoDB;

CREATE TABLE SucursalEspecialidad (
 id_sucursal_especialidad INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_sucursal INT UNSIGNED NOT NULL,
 id_especialidad INT UNSIGNED NOT NULL,
 CONSTRAINT uq_sucursal_especialidad UNIQUE (id_sucursal,id_especialidad),
 CONSTRAINT fk_se_sucursal FOREIGN KEY (id_sucursal)
   REFERENCES Sucursal(id_sucursal) ON DELETE RESTRICT,
 CONSTRAINT fk_se_especialidad FOREIGN KEY (id_especialidad)
   REFERENCES Especialidad(id_especialidad) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Medico (
 id_medico INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_persona INT UNSIGNED NOT NULL,
 numero_colegiatura VARCHAR(40) NOT NULL UNIQUE,
 telefonos JSON,
 correos JSON,
 CONSTRAINT uq_medico_persona UNIQUE (id_persona),
 CONSTRAINT fk_medico_persona FOREIGN KEY (id_persona)
   REFERENCES Persona(id_persona) ON DELETE RESTRICT,
 CONSTRAINT ck_medico_telefonos CHECK (telefonos IS NULL OR JSON_TYPE(telefonos)='ARRAY'),
 CONSTRAINT ck_medico_correos CHECK (correos IS NULL OR JSON_TYPE(correos)='ARRAY')
) ENGINE=InnoDB;

CREATE TABLE MedicoAsignacion (
 id_asignacion INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_medico INT UNSIGNED NOT NULL,
 id_sucursal_especialidad INT UNSIGNED NOT NULL,
 CONSTRAINT uq_medico_asignacion UNIQUE (id_medico,id_sucursal_especialidad),
 CONSTRAINT fk_ma_medico FOREIGN KEY (id_medico)
   REFERENCES Medico(id_medico) ON DELETE RESTRICT,
 CONSTRAINT fk_ma_se FOREIGN KEY (id_sucursal_especialidad)
   REFERENCES SucursalEspecialidad(id_sucursal_especialidad) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE HorarioMedico (
 id_horario INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_asignacion INT UNSIGNED NOT NULL,
 dia_semana TINYINT UNSIGNED NOT NULL COMMENT '1=Lunes, 7=Domingo',
 hora_inicio TIME NOT NULL,
 hora_fin TIME NOT NULL,
 vigente_desde DATE NOT NULL,
 vigente_hasta DATE,
 CONSTRAINT uq_horario_asignacion UNIQUE (id_horario,id_asignacion),
 CONSTRAINT uq_horario_inicio UNIQUE (id_asignacion,dia_semana,hora_inicio,vigente_desde),
 CONSTRAINT ck_horario_dia CHECK (dia_semana BETWEEN 1 AND 7),
 CONSTRAINT ck_horario_horas CHECK (hora_inicio < hora_fin),
 CONSTRAINT ck_horario_vigencia CHECK (vigente_hasta IS NULL OR vigente_hasta >= vigente_desde),
 CONSTRAINT fk_hm_asignacion FOREIGN KEY (id_asignacion)
   REFERENCES MedicoAsignacion(id_asignacion) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE ProgramacionMedica (
 id_programacion INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_asignacion INT UNSIGNED NOT NULL,
 id_horario INT UNSIGNED NULL COMMENT 'Nulo si es jornada extraordinaria',
 fecha DATE NOT NULL,
 hora_inicio TIME NOT NULL,
 hora_fin TIME NOT NULL,
 duracion_cita_minutos SMALLINT UNSIGNED NOT NULL,
 CONSTRAINT uq_programacion_inicio UNIQUE (id_asignacion,fecha,hora_inicio),
 CONSTRAINT ck_prog_horas CHECK (hora_inicio < hora_fin),
 CONSTRAINT ck_prog_duracion CHECK (duracion_cita_minutos BETWEEN 5 AND 480),
 CONSTRAINT fk_pm_asignacion FOREIGN KEY (id_asignacion)
   REFERENCES MedicoAsignacion(id_asignacion) ON DELETE RESTRICT,
 CONSTRAINT fk_pm_horario_asignacion FOREIGN KEY (id_horario,id_asignacion)
   REFERENCES HorarioMedico(id_horario,id_asignacion) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Paciente (
 id_paciente INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_persona INT UNSIGNED NOT NULL,
 CONSTRAINT uq_paciente_persona UNIQUE (id_persona),
 CONSTRAINT fk_paciente_persona FOREIGN KEY (id_persona)
   REFERENCES Persona(id_persona) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE BloqueoHorario (
 id_bloqueo INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_programacion INT UNSIGNED NOT NULL,
 hora_inicio TIME NOT NULL,
 hora_fin TIME NOT NULL,
 motivo VARCHAR(250) NOT NULL,
 CONSTRAINT ck_bloqueo_horas CHECK (hora_inicio < hora_fin),
 CONSTRAINT fk_bh_programacion FOREIGN KEY (id_programacion)
   REFERENCES ProgramacionMedica(id_programacion) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE CitaMedica (
 id_cita BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_paciente INT UNSIGNED NOT NULL,
 id_programacion INT UNSIGNED NOT NULL,
 hora_inicio TIME NOT NULL,
 hora_fin TIME NOT NULL,
 estado ENUM('PROGRAMADA','CONFIRMADA','CANCELADA','EN_ESPERA','ATENDIDA','NO_ASISTIO') NOT NULL DEFAULT 'PROGRAMADA',
 motivo_cita VARCHAR(250),
 fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT ck_cita_horas CHECK (hora_inicio < hora_fin),
 INDEX idx_cita_programacion_intervalo (id_programacion,hora_inicio,hora_fin),
 INDEX idx_cita_paciente (id_paciente),
 CONSTRAINT fk_cita_paciente FOREIGN KEY (id_paciente)
   REFERENCES Paciente(id_paciente) ON DELETE RESTRICT,
 CONSTRAINT fk_cita_programacion FOREIGN KEY (id_programacion)
   REFERENCES ProgramacionMedica(id_programacion) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- =====================================================
-- CONSULTORIOS E HISTORIAL DE CITAS
CREATE TABLE IF NOT EXISTS Consultorio (
    id_consultorio INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_sucursal INT UNSIGNED NOT NULL,
    nombre VARCHAR(80) NOT NULL,
    UNIQUE (id_sucursal, nombre),
    FOREIGN KEY (id_sucursal) REFERENCES Sucursal(id_sucursal) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ConsultorioTurno (
    id_programacion INT UNSIGNED PRIMARY KEY,
    id_consultorio INT UNSIGNED NOT NULL,
    FOREIGN KEY (id_programacion) REFERENCES ProgramacionMedica(id_programacion) ON DELETE CASCADE,
    FOREIGN KEY (id_consultorio) REFERENCES Consultorio(id_consultorio) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS HistorialCita (
    id_evento BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_cita BIGINT UNSIGNED NOT NULL,
    id_usuario INT UNSIGNED NULL,
    accion ENUM('REGISTRO_PREVIO','RESERVA','CAMBIO_ESTADO','REPROGRAMACION') NOT NULL,
    estado_anterior VARCHAR(20) NULL,
    estado_nuevo VARCHAR(20) NOT NULL,
    inicio_anterior DATETIME NULL,
    inicio_nuevo DATETIME NULL,
    fecha_evento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_historial_cita (id_cita, id_evento),
    FOREIGN KEY (id_cita) REFERENCES CitaMedica(id_cita) ON DELETE RESTRICT,
    FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario) ON DELETE SET NULL
) ENGINE=InnoDB;

DROP TRIGGER IF EXISTS cita_historial_insert;
DROP TRIGGER IF EXISTS cita_historial_update;

DELIMITER $$
CREATE TRIGGER cita_historial_insert AFTER INSERT ON CitaMedica
FOR EACH ROW
BEGIN
    INSERT INTO HistorialCita (id_cita, id_usuario, accion, estado_nuevo, inicio_nuevo)
    SELECT NEW.id_cita, @clinica_id_usuario, 'RESERVA', NEW.estado, TIMESTAMP(pm.fecha, NEW.hora_inicio)
    FROM ProgramacionMedica pm WHERE pm.id_programacion = NEW.id_programacion;
END $$

CREATE TRIGGER cita_historial_update AFTER UPDATE ON CitaMedica
FOR EACH ROW
BEGIN
    IF OLD.id_programacion <> NEW.id_programacion OR OLD.hora_inicio <> NEW.hora_inicio
       OR OLD.hora_fin <> NEW.hora_fin THEN
        INSERT INTO HistorialCita (id_cita, id_usuario, accion, estado_anterior, estado_nuevo, inicio_anterior, inicio_nuevo)
        SELECT NEW.id_cita, @clinica_id_usuario, 'REPROGRAMACION', OLD.estado, NEW.estado,
               TIMESTAMP(anterior.fecha, OLD.hora_inicio), TIMESTAMP(nueva.fecha, NEW.hora_inicio)
        FROM ProgramacionMedica anterior JOIN ProgramacionMedica nueva
        WHERE anterior.id_programacion = OLD.id_programacion AND nueva.id_programacion = NEW.id_programacion;
    ELSEIF OLD.estado <> NEW.estado THEN
        INSERT INTO HistorialCita (id_cita, id_usuario, accion, estado_anterior, estado_nuevo)
        VALUES (NEW.id_cita, @clinica_id_usuario, 'CAMBIO_ESTADO', OLD.estado, NEW.estado);
    END IF;
END $$
DELIMITER ;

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
        OR (p_estado = 'CANCELADA' AND estado IN ('PROGRAMADA','CONFIRMADA')));

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cita no existe o el cambio de estado no está permitido.';
    END IF;
END $$

-- -----------------------------------------------------
-- USUARIOS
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

-- Compatibilidad con los nombres utilizados por los módulos JPA anteriores.
-- Se mantienen también los procedimientos originales sp_listar_*.
DELIMITER $$
CREATE PROCEDURE sp_clinicas_listar()
BEGIN
    SELECT id_clinica, nombre, razon_social, ruc, direccion_fiscal, telefono, correo
    FROM Clinica ORDER BY id_clinica;
END $$
CREATE PROCEDURE sp_clinicas_contar(OUT p_total INT)
BEGIN
    SELECT COUNT(*) INTO p_total FROM Clinica;
END $$
CREATE PROCEDURE sp_sucursales_listar()
BEGIN
    SELECT id_sucursal, id_clinica, nombre, direccion, distrito, provincia, departamento, telefono, correo
    FROM Sucursal ORDER BY id_sucursal;
END $$
CREATE PROCEDURE sp_sucursales_contar(OUT p_total INT)
BEGIN
    SELECT COUNT(*) INTO p_total FROM Sucursal;
END $$
DELIMITER ;

-- =====================================================
-- DATOS INICIALES Y DE DEMOSTRACION
-- Se cargan despues de crear todas las tablas, rutinas y triggers.
-- Las programaciones se generan con la fecha de instalacion.
-- Las inserciones de citas producen automaticamente sus historiales.
-- =====================================================
START TRANSACTION;
SET @clinica_id_usuario := NULL;

-- Datos iniciales para roles
INSERT INTO TipoUsuario (nombre, descripcion)
SELECT 'ADMINISTRADOR', 'Administrador del sistema' FROM DUAL
 WHERE NOT EXISTS (SELECT 1 FROM TipoUsuario WHERE nombre = 'ADMINISTRADOR');

INSERT INTO TipoUsuario (nombre, descripcion)
SELECT 'MEDICO', 'Médico de la clínica' FROM DUAL
 WHERE NOT EXISTS (SELECT 1 FROM TipoUsuario WHERE nombre = 'MEDICO');

INSERT INTO TipoUsuario (nombre, descripcion)
SELECT 'RECEPCIONISTA', 'Personal de recepción' FROM DUAL
 WHERE NOT EXISTS (SELECT 1 FROM TipoUsuario WHERE nombre = 'RECEPCIONISTA');

INSERT INTO TipoUsuario (nombre, descripcion)
SELECT 'PACIENTE', 'Paciente registrado' FROM DUAL
 WHERE NOT EXISTS (SELECT 1 FROM TipoUsuario WHERE nombre = 'PACIENTE');

-- Usuarios de prueba (contraseñas BCrypt)
-- admin / admin123
INSERT INTO Persona (tipo_documento, numero_documento, nombres, apellido_paterno, apellido_materno, correo)
SELECT 'DNI', '00000001', 'Admin', 'Sistema', NULL, 'admin@sistemaclinica.pe' FROM DUAL
 WHERE NOT EXISTS (SELECT 1 FROM Persona WHERE tipo_documento='DNI' AND numero_documento='00000001');

INSERT INTO Usuario (id_persona, id_tipo_usuario, username, password_hash, estado)
SELECT p.id_persona, t.id_tipo_usuario, 'admin',
       '$2a$10$OvB0lhR1YkOumt7NWwmUxeBR3S/cKG1jUHumQpi5o5APhaL3njaGW', b'1'
  FROM Persona p, TipoUsuario t
 WHERE p.tipo_documento='DNI' AND p.numero_documento='00000001'
   AND t.nombre='ADMINISTRADOR'
   AND NOT EXISTS (SELECT 1 FROM Usuario WHERE username='admin');

-- recepcion / vendedor123 (hash reutilizado de la guía; cámbialo con GenerarHash si deseas otra contraseña)
INSERT INTO Persona (tipo_documento, numero_documento, nombres, apellido_paterno, apellido_materno, correo)
SELECT 'DNI', '00000002', 'Recepcion', 'Clinica', NULL, 'recepcion@sistemaclinica.pe' FROM DUAL
 WHERE NOT EXISTS (SELECT 1 FROM Persona WHERE tipo_documento='DNI' AND numero_documento='00000002');

INSERT INTO Usuario (id_persona, id_tipo_usuario, username, password_hash, estado)
SELECT p.id_persona, t.id_tipo_usuario, 'recepcion',
       '$2a$10$hws.Zn89NHAxYO05gQ458.U.l..s1DhC3tKuEaJ4mO.1WCvHX/bCm', b'1'
  FROM Persona p, TipoUsuario t
 WHERE p.tipo_documento='DNI' AND p.numero_documento='00000002'
   AND t.nombre='RECEPCIONISTA'
   AND NOT EXISTS (SELECT 1 FROM Usuario WHERE username='recepcion');

-- -----------------------------------------------------
-- 1. Clínica y sucursales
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
INSERT INTO BloqueoHorario (id_programacion, hora_inicio, hora_fin, motivo)
SELECT @prog_abraham_hoy, '11:00:00', '12:00:00', 'Capacitación interna'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM BloqueoHorario WHERE id_programacion = @prog_abraham_hoy AND hora_inicio = '11:00:00');

INSERT INTO BloqueoHorario (id_programacion, hora_inicio, hora_fin, motivo)
SELECT @prog_lucia_hoy, '17:00:00', '18:00:00', 'Cirugía de emergencia'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM BloqueoHorario WHERE id_programacion = @prog_lucia_hoy AND hora_inicio = '17:00:00');

-- -----------------------------------------------------
-- 12. Consultorios de ejemplo y turnos
-- Cada consultorio pertenece a la misma sucursal que la
-- programación médica a la que se asigna.
-- -----------------------------------------------------
INSERT INTO Consultorio (id_sucursal, nombre)
VALUES
    (@id_suc_centro, 'Consultorio 101'),
    (@id_suc_centro, 'Consultorio 102'),
    (@id_suc_surco, 'Consultorio 201'),
    (@id_suc_miraflores, 'Consultorio 301')
ON DUPLICATE KEY UPDATE nombre = VALUES(nombre);

SET @consultorio_centro_general := (SELECT id_consultorio FROM Consultorio
    WHERE id_sucursal = @id_suc_centro AND nombre = 'Consultorio 101');
SET @consultorio_centro_cardio := (SELECT id_consultorio FROM Consultorio
    WHERE id_sucursal = @id_suc_centro AND nombre = 'Consultorio 102');
SET @consultorio_surco := (SELECT id_consultorio FROM Consultorio
    WHERE id_sucursal = @id_suc_surco AND nombre = 'Consultorio 201');
SET @consultorio_miraflores := (SELECT id_consultorio FROM Consultorio
    WHERE id_sucursal = @id_suc_miraflores AND nombre = 'Consultorio 301');
SET @prog_valeria_sem := (SELECT id_programacion FROM ProgramacionMedica
    WHERE id_asignacion = @a_valeria AND fecha = @fecha_sem AND hora_inicio = '09:00:00');

INSERT INTO ConsultorioTurno (id_programacion, id_consultorio)
VALUES
    (@prog_abraham_hoy, @consultorio_centro_general),
    (@prog_lucia_hoy, @consultorio_centro_cardio),
    (@prog_abraham_man, @consultorio_centro_general),
    (@prog_carlos_pas, @consultorio_surco),
    (@prog_valeria_sem, @consultorio_miraflores)
ON DUPLICATE KEY UPDATE id_consultorio = VALUES(id_consultorio);
COMMIT;