-- =====================================================
-- PROCEDIMIENTOS ALMACENADOS - SISTEMA CLÍNICA
-- Incluye CRUD de Médico (adaptado a Persona) y
-- procedimientos de seguridad/JWT según guía.
-- =====================================================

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
-- SEGURIDAD / JWT (según guía, adaptado a nombres del proyecto)
-- Orden columnas sp_usuario_login esperado por UsuarioDAO.mapear():
-- 0 id_usuario, 1 username, 2 password_hash, 3 estado, 4 id_tipo_usuario,
-- 5 tipo_usuario, 6 id_persona, 7 nombres, 8 apellidos, 9 correo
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

DELIMITER ;
