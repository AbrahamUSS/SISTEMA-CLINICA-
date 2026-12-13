-- =====================================================
-- VISTA DE MÉDICOS
-- Une persona + medico con las mismas columnas que
-- devuelve sp_listar_medicos. La entidad JPA Medico
-- se mapea (solo lectura) sobre esta vista.
-- Ejecutar una vez sobre la base de datos sistema_clinica.
-- =====================================================

CREATE OR REPLACE VIEW vista_medicos AS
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
FROM medico m
INNER JOIN persona p ON p.id_persona = m.id_persona;
