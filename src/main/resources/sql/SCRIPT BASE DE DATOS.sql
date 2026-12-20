CREATE DATABASE IF NOT EXISTS sistema_clinica
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sistema_clinica;

-- =====================================================
-- TABLAS BASE / SEGURIDAD (JWT)
-- =====================================================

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

-- =====================================================
-- TABLAS DEL DOMINIO CLÍNICO
-- =====================================================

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
 estado ENUM('PROGRAMADA','CONFIRMADA','CANCELADA') NOT NULL DEFAULT 'PROGRAMADA',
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
