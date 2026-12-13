package com.sandovalpurisaca.sistemaclinica.dao;

import com.sandovalpurisaca.sistemaclinica.config.Conexion;
import com.sandovalpurisaca.sistemaclinica.config.Conversor;
import com.sandovalpurisaca.sistemaclinica.modelo.Persona;
import com.sandovalpurisaca.sistemaclinica.modelo.TipoUsuario;
import com.sandovalpurisaca.sistemaclinica.modelo.Usuario;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class UsuarioDAO {

    /**
     * Orden columnas sp_usuario_login:
     * 1 id_usuario, 2 username, 3 password_hash, 4 estado, 5 id_tipo_usuario,
     * 6 tipo_usuario, 7 id_persona, 8 nombres, 9 apellidos, 10 correo
     */
    public Usuario buscarParaLogin(String username) throws SQLException {
        String sql = "{CALL sp_usuario_login(?)}";
        try (Connection con = Conexion.getConexion();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setString(1, username);
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    public void registrarAcceso(int idUsuario) throws SQLException {
        String sql = "{CALL sp_usuario_registrar_acceso(?)}";
        try (Connection con = Conexion.getConexion();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setInt(1, idUsuario);
            cs.execute();
        }
    }

    public List<Usuario> listar() throws SQLException {
        String sql = "SELECT u.id_usuario, u.username, u.estado, u.fecha_creacion, u.ultimo_acceso, "
                + "t.id_tipo_usuario, t.nombre AS tipo_nombre, "
                + "p.id_persona, p.tipo_documento, p.numero_documento, p.nombres, p.apellido_paterno, p.apellido_materno, "
                + "p.telefono, p.correo "
                + "FROM Usuario u "
                + "INNER JOIN TipoUsuario t ON t.id_tipo_usuario = u.id_tipo_usuario "
                + "INNER JOIN Persona p ON p.id_persona = u.id_persona "
                + "ORDER BY u.id_usuario";
        List<Usuario> lista = new ArrayList<>();
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                TipoUsuario tipo = new TipoUsuario();
                tipo.setIdTipoUsuario(rs.getInt("id_tipo_usuario"));
                tipo.setNombre(rs.getString("tipo_nombre"));

                Persona p = new Persona();
                p.setIdPersona(rs.getLong("id_persona"));
                p.setTipoDocumento(rs.getString("tipo_documento"));
                p.setNumeroDocumento(rs.getString("numero_documento"));
                p.setNombres(rs.getString("nombres"));
                p.setApellidoPaterno(rs.getString("apellido_paterno"));
                p.setApellidoMaterno(rs.getString("apellido_materno"));
                p.setTelefono(rs.getString("telefono"));
                p.setCorreo(rs.getString("correo"));

                Usuario u = new Usuario();
                u.setIdUsuario(rs.getInt("id_usuario"));
                u.setUsername(rs.getString("username"));
                u.setEstado(rs.getBoolean("estado"));
                Timestamp fc = rs.getTimestamp("fecha_creacion");
                u.setFechaCreacion(fc != null ? fc.toLocalDateTime() : null);
                Timestamp ua = rs.getTimestamp("ultimo_acceso");
                u.setUltimoAcceso(ua != null ? ua.toLocalDateTime() : null);
                u.setTipoUsuario(tipo);
                u.setPersona(p);
                lista.add(u);
            }
        }
        return lista;
    }

    public List<TipoUsuario> listarTipos() throws SQLException {
        String sql = "SELECT id_tipo_usuario, nombre, descripcion FROM TipoUsuario ORDER BY id_tipo_usuario";
        List<TipoUsuario> tipos = new ArrayList<>();
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                TipoUsuario t = new TipoUsuario();
                t.setIdTipoUsuario(rs.getInt("id_tipo_usuario"));
                t.setNombre(rs.getString("nombre"));
                t.setDescripcion(rs.getString("descripcion"));
                tipos.add(t);
            }
        }
        return tipos;
    }

    public void crear(Persona persona, int idTipoUsuario, String username, String passwordHash) throws SQLException {
        try (Connection con = Conexion.getConexion()) {
            con.setAutoCommit(false);
            try {
                Long idPersona = null;
                String buscarSql = "SELECT id_persona FROM Persona WHERE tipo_documento = ? AND numero_documento = ?";
                try (PreparedStatement ps = con.prepareStatement(buscarSql)) {
                    ps.setString(1, persona.getTipoDocumento());
                    ps.setString(2, persona.getNumeroDocumento());
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            idPersona = rs.getLong(1);
                        }
                    }
                }
                if (idPersona == null) {
                    String insPer = "INSERT INTO Persona (tipo_documento, numero_documento, nombres, "
                            + "apellido_paterno, apellido_materno, telefono, correo) "
                            + "VALUES (?, ?, ?, ?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''))";
                    try (PreparedStatement ps = con.prepareStatement(insPer, Statement.RETURN_GENERATED_KEYS)) {
                        ps.setString(1, persona.getTipoDocumento());
                        ps.setString(2, persona.getNumeroDocumento());
                        ps.setString(3, persona.getNombres());
                        ps.setString(4, persona.getApellidoPaterno());
                        ps.setString(5, persona.getApellidoMaterno());
                        ps.setString(6, persona.getTelefono());
                        ps.setString(7, persona.getCorreo());
                        ps.executeUpdate();
                        try (ResultSet keys = ps.getGeneratedKeys()) {
                            if (keys.next()) {
                                idPersona = keys.getLong(1);
                            }
                        }
                    }
                }

                String insUsu = "INSERT INTO Usuario (id_persona, id_tipo_usuario, username, password_hash, estado) "
                        + "VALUES (?, ?, ?, ?, b'1')";
                try (PreparedStatement ps = con.prepareStatement(insUsu)) {
                    ps.setLong(1, idPersona);
                    ps.setInt(2, idTipoUsuario);
                    ps.setString(3, username);
                    ps.setString(4, passwordHash);
                    ps.executeUpdate();
                }
                con.commit();
            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        }
    }

    public void cambiarEstado(int idUsuario, boolean activo) throws SQLException {
        String sql = "UPDATE Usuario SET estado = ? WHERE id_usuario = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setBoolean(1, activo);
            ps.setInt(2, idUsuario);
            ps.executeUpdate();
        }
    }

    public void actualizarPassword(int idUsuario, String passwordHash) throws SQLException {
        String sql = "UPDATE Usuario SET password_hash = ? WHERE id_usuario = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, passwordHash);
            ps.setInt(2, idUsuario);
            ps.executeUpdate();
        }
    }

    private Usuario mapear(ResultSet rs) throws SQLException {
        TipoUsuario tipo = new TipoUsuario();
        tipo.setIdTipoUsuario(Conversor.entero(rs.getObject(5)));
        tipo.setNombre(Conversor.texto(rs.getObject(6)));

        Persona persona = new Persona();
        persona.setIdPersona(Conversor.largo(rs.getObject(7)));
        persona.setNombres(Conversor.texto(rs.getObject(8)));
        persona.setApellidoPaterno(Conversor.texto(rs.getObject(9))); // apellidos concatenados
        persona.setCorreo(Conversor.texto(rs.getObject(10)));

        Usuario u = new Usuario();
        u.setIdUsuario(Conversor.entero(rs.getObject(1)));
        u.setUsername(Conversor.texto(rs.getObject(2)));
        u.setPasswordHash(Conversor.texto(rs.getObject(3)));
        u.setEstado(Conversor.logico(rs.getObject(4)));
        u.setTipoUsuario(tipo);
        u.setPersona(persona);
        return u;
    }
}
