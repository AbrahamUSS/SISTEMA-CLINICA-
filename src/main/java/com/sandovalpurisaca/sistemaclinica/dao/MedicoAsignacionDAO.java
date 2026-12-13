package com.sandovalpurisaca.sistemaclinica.dao;

import com.sandovalpurisaca.sistemaclinica.config.Conexion;
import com.sandovalpurisaca.sistemaclinica.modelo.MedicoAsignacion;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class MedicoAsignacionDAO {

    public List<MedicoAsignacion> listar(Long idSucursal, Long idMedico) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT ma.id_asignacion, ma.id_medico, ma.id_sucursal_especialidad, "
                + "se.id_sucursal, se.id_especialidad, "
                + "CONCAT(p.nombres, ' ', p.apellido_paterno, COALESCE(CONCAT(' ', p.apellido_materno), '')) AS nombre_medico, "
                + "m.numero_colegiatura, s.nombre AS nombre_sucursal, e.nombre AS nombre_especialidad "
                + "FROM MedicoAsignacion ma "
                + "INNER JOIN Medico m ON m.id_medico = ma.id_medico "
                + "INNER JOIN Persona p ON p.id_persona = m.id_persona "
                + "INNER JOIN SucursalEspecialidad se ON se.id_sucursal_especialidad = ma.id_sucursal_especialidad "
                + "INNER JOIN Sucursal s ON s.id_sucursal = se.id_sucursal "
                + "INNER JOIN Especialidad e ON e.id_especialidad = se.id_especialidad "
                + "WHERE 1=1 ");
        List<Object> params = new ArrayList<>();
        if (idSucursal != null && idSucursal > 0) {
            sql.append("AND se.id_sucursal = ? ");
            params.add(idSucursal);
        }
        if (idMedico != null && idMedico > 0) {
            sql.append("AND ma.id_medico = ? ");
            params.add(idMedico);
        }
        sql.append("ORDER BY s.nombre, e.nombre, p.apellido_paterno, p.nombres");

        List<MedicoAsignacion> lista = new ArrayList<>();
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        }
        return lista;
    }

    public void insertar(long idMedico, long idSucursalEspecialidad) throws SQLException {
        String sql = "INSERT INTO MedicoAsignacion (id_medico, id_sucursal_especialidad) VALUES (?, ?)";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idMedico);
            ps.setLong(2, idSucursalEspecialidad);
            ps.executeUpdate();
        }
    }

    public void eliminar(long idAsignacion) throws SQLException {
        String sql = "DELETE FROM MedicoAsignacion WHERE id_asignacion = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idAsignacion);
            ps.executeUpdate();
        }
    }

    private MedicoAsignacion mapear(ResultSet rs) throws SQLException {
        MedicoAsignacion ma = new MedicoAsignacion();
        ma.setIdAsignacion(rs.getLong("id_asignacion"));
        ma.setIdMedico(rs.getLong("id_medico"));
        ma.setIdSucursalEspecialidad(rs.getLong("id_sucursal_especialidad"));
        ma.setIdSucursal(rs.getLong("id_sucursal"));
        ma.setIdEspecialidad(rs.getLong("id_especialidad"));
        ma.setNombreMedico(rs.getString("nombre_medico"));
        ma.setNumeroColegiatura(rs.getString("numero_colegiatura"));
        ma.setNombreSucursal(rs.getString("nombre_sucursal"));
        ma.setNombreEspecialidad(rs.getString("nombre_especialidad"));
        return ma;
    }
}
