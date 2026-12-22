package com.sandovalpurisaca.sistemaclinica.dao;

import com.sandovalpurisaca.sistemaclinica.config.Conexion;
import com.sandovalpurisaca.sistemaclinica.modelo.Paciente;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class PacienteDAO {

    public List<Paciente> listar(String busqueda) throws SQLException {
        return listar(busqueda, null);
    }

    public List<Paciente> listarPorMedico(String busqueda, long idMedico) throws SQLException {
        return listar(busqueda, idMedico);
    }

    private List<Paciente> listar(String busqueda, Long idMedico) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT pac.id_paciente, p.id_persona, p.tipo_documento, p.numero_documento, "
                + "p.nombres, p.apellido_paterno, p.apellido_materno, p.telefono, p.correo "
                + "FROM Paciente pac INNER JOIN Persona p ON p.id_persona = pac.id_persona WHERE 1=1 ");
        boolean conFiltro = busqueda != null && !busqueda.isBlank();
        if (conFiltro) {
            sql.append("AND (p.numero_documento LIKE ? OR p.nombres LIKE ? "
                    + "OR p.apellido_paterno LIKE ? OR p.apellido_materno LIKE ?) ");
        }
        if (idMedico != null) {
            sql.append("AND EXISTS (SELECT 1 FROM CitaMedica cm "
                    + "INNER JOIN ProgramacionMedica pm ON pm.id_programacion = cm.id_programacion "
                    + "INNER JOIN MedicoAsignacion ma ON ma.id_asignacion = pm.id_asignacion "
                    + "WHERE cm.id_paciente = pac.id_paciente AND ma.id_medico = ?) ");
        }
        sql.append("ORDER BY p.apellido_paterno, p.apellido_materno, p.nombres");

        List<Paciente> lista = new ArrayList<>();
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int parametro = 1;
            if (conFiltro) {
                String patron = "%" + busqueda.trim() + "%";
                for (int i = 1; i <= 4; i++) {
                    ps.setString(parametro++, patron);
                }
            }
            if (idMedico != null) {
                ps.setLong(parametro, idMedico);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        }
        return lista;
    }

    public Paciente obtenerPorId(long idPaciente) throws SQLException {
        String sql = "SELECT pac.id_paciente, p.id_persona, p.tipo_documento, p.numero_documento, "
                + "p.nombres, p.apellido_paterno, p.apellido_materno, p.telefono, p.correo "
                + "FROM Paciente pac INNER JOIN Persona p ON p.id_persona = pac.id_persona "
                + "WHERE pac.id_paciente = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idPaciente);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    /**
     * Inserta un paciente. Si ya existe la Persona con el mismo documento,
     * actualiza sus datos de contacto y la vincula como Paciente.
     */
    public void insertar(Paciente pac) throws SQLException {
        try (Connection con = Conexion.getConexion()) {
            con.setAutoCommit(false);
            try {
                Long idPersona = buscarIdPersona(con, pac.getTipoDocumento(), pac.getNumeroDocumento());
                if (idPersona == null) {
                    String sqlPersona = "INSERT INTO Persona (tipo_documento, numero_documento, nombres, "
                            + "apellido_paterno, apellido_materno, telefono, correo) "
                            + "VALUES (?, ?, ?, ?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''))";
                    try (PreparedStatement ps = con.prepareStatement(sqlPersona, Statement.RETURN_GENERATED_KEYS)) {
                        ps.setString(1, pac.getTipoDocumento());
                        ps.setString(2, pac.getNumeroDocumento());
                        ps.setString(3, pac.getNombres());
                        ps.setString(4, pac.getApellidoPaterno());
                        ps.setString(5, pac.getApellidoMaterno());
                        ps.setString(6, pac.getTelefono());
                        ps.setString(7, pac.getCorreo());
                        ps.executeUpdate();
                        try (ResultSet keys = ps.getGeneratedKeys()) {
                            if (keys.next()) {
                                idPersona = keys.getLong(1);
                            }
                        }
                    }
                } else {
                    String sqlUpd = "UPDATE Persona SET nombres = ?, apellido_paterno = ?, "
                            + "apellido_materno = NULLIF(?, ''), telefono = NULLIF(?, ''), correo = NULLIF(?, '') "
                            + "WHERE id_persona = ?";
                    try (PreparedStatement ps = con.prepareStatement(sqlUpd)) {
                        ps.setString(1, pac.getNombres());
                        ps.setString(2, pac.getApellidoPaterno());
                        ps.setString(3, pac.getApellidoMaterno());
                        ps.setString(4, pac.getTelefono());
                        ps.setString(5, pac.getCorreo());
                        ps.setLong(6, idPersona);
                        ps.executeUpdate();
                    }
                }

                String sqlPac = "INSERT INTO Paciente (id_persona) VALUES (?)";
                try (PreparedStatement ps = con.prepareStatement(sqlPac)) {
                    ps.setLong(1, idPersona);
                    ps.executeUpdate();
                }
                con.commit();
            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        }
    }

    public void actualizar(Paciente pac) throws SQLException {
        String sql = "UPDATE Persona p INNER JOIN Paciente pac ON pac.id_persona = p.id_persona "
                + "SET p.tipo_documento = ?, p.numero_documento = ?, p.nombres = ?, "
                + "p.apellido_paterno = ?, p.apellido_materno = NULLIF(?, ''), "
                + "p.telefono = NULLIF(?, ''), p.correo = NULLIF(?, '') "
                + "WHERE pac.id_paciente = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, pac.getTipoDocumento());
            ps.setString(2, pac.getNumeroDocumento());
            ps.setString(3, pac.getNombres());
            ps.setString(4, pac.getApellidoPaterno());
            ps.setString(5, pac.getApellidoMaterno());
            ps.setString(6, pac.getTelefono());
            ps.setString(7, pac.getCorreo());
            ps.setLong(8, pac.getIdPaciente());
            ps.executeUpdate();
        }
    }

    public void eliminar(long idPaciente) throws SQLException {
        String sql = "DELETE FROM Paciente WHERE id_paciente = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idPaciente);
            ps.executeUpdate();
        }
    }

    private Long buscarIdPersona(Connection con, String tipoDoc, String numDoc) throws SQLException {
        String sql = "SELECT id_persona FROM Persona WHERE tipo_documento = ? AND numero_documento = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, tipoDoc);
            ps.setString(2, numDoc);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getLong(1) : null;
            }
        }
    }

    private Paciente mapear(ResultSet rs) throws SQLException {
        Paciente pac = new Paciente();
        pac.setIdPaciente(rs.getLong("id_paciente"));
        pac.setIdPersona(rs.getLong("id_persona"));
        pac.setTipoDocumento(rs.getString("tipo_documento"));
        pac.setNumeroDocumento(rs.getString("numero_documento"));
        pac.setNombres(rs.getString("nombres"));
        pac.setApellidoPaterno(rs.getString("apellido_paterno"));
        pac.setApellidoMaterno(rs.getString("apellido_materno"));
        pac.setTelefono(rs.getString("telefono"));
        pac.setCorreo(rs.getString("correo"));
        return pac;
    }
}
