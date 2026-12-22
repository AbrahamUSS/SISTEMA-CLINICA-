package com.sandovalpurisaca.sistemaclinica.dao;

import com.sandovalpurisaca.sistemaclinica.config.Conexion;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

public class ConsultorioDAO {

    public List<Map<String, Object>> listar() throws SQLException {
        String sql = "SELECT c.id_consultorio, c.nombre, s.id_sucursal, s.nombre AS sucursal FROM Consultorio c "
                + "JOIN Sucursal s ON s.id_sucursal = c.id_sucursal ORDER BY s.nombre, c.nombre";
        List<Map<String, Object>> consultorios = new ArrayList<>();
        try (Connection con = Conexion.getConexion(); PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                consultorios.add(Map.of("id", rs.getLong("id_consultorio"), "nombre", rs.getString("nombre"), "idSucursal", rs.getLong("id_sucursal"),
                        "sucursal", rs.getString("sucursal")));
            }
        }
        return consultorios;
    }

    public void crear(long idSucursal, String nombre) throws SQLException {
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement("INSERT INTO Consultorio (id_sucursal, nombre) VALUES (?, ?)")) {
            ps.setLong(1, idSucursal);
            ps.setString(2, nombre);
            ps.executeUpdate();
        }
    }

    public boolean asignar(long idProgramacion, Long idConsultorio) throws SQLException {
        try (Connection con = Conexion.getConexion()) {
            con.setAutoCommit(false);
            try {
                boolean asignado;
                if (idConsultorio == null) {
                    try (PreparedStatement ps = con.prepareStatement("DELETE FROM ConsultorioTurno WHERE id_programacion = ?")) {
                        ps.setLong(1, idProgramacion);
                        ps.executeUpdate();
                        asignado = true;
                    }
                } else {
                    asignado = asignar(con, idProgramacion, idConsultorio);
                }
                con.commit();
                return asignado;
            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        }
    }

    private boolean asignar(Connection con, long idProgramacion, long idConsultorio) throws SQLException {
        String destino = "SELECT 1 FROM ProgramacionMedica pm "
                + "JOIN MedicoAsignacion ma ON ma.id_asignacion = pm.id_asignacion "
                + "JOIN SucursalEspecialidad se ON se.id_sucursal_especialidad = ma.id_sucursal_especialidad "
                + "JOIN Consultorio c ON c.id_sucursal = se.id_sucursal "
                + "WHERE pm.id_programacion = ? AND c.id_consultorio = ? FOR UPDATE";
        try (PreparedStatement ps = con.prepareStatement(destino)) {
            ps.setLong(1, idProgramacion);
            ps.setLong(2, idConsultorio);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return false;
                }
            }
        }

        String conflicto = "SELECT 1 FROM ConsultorioTurno ct "
                + "JOIN ProgramacionMedica ocupado ON ocupado.id_programacion = ct.id_programacion "
                + "JOIN ProgramacionMedica destino ON destino.id_programacion = ? AND destino.fecha = ocupado.fecha "
                + "WHERE ct.id_consultorio = ? AND ct.id_programacion <> destino.id_programacion "
                + "AND ocupado.hora_inicio < destino.hora_fin AND ocupado.hora_fin > destino.hora_inicio LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(conflicto)) {
            ps.setLong(1, idProgramacion);
            ps.setLong(2, idConsultorio);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return false;
                }
            }
        }

        String sql = "INSERT INTO ConsultorioTurno (id_programacion, id_consultorio) VALUES (?, ?) "
                + "ON DUPLICATE KEY UPDATE id_consultorio = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idProgramacion);
            ps.setLong(2, idConsultorio);
            ps.setLong(3, idConsultorio);
            ps.executeUpdate();
            return true;
        }
    }
}
