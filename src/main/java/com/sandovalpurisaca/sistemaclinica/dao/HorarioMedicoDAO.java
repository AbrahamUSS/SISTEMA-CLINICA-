package com.sandovalpurisaca.sistemaclinica.dao;

import com.sandovalpurisaca.sistemaclinica.config.Conexion;
import com.sandovalpurisaca.sistemaclinica.modelo.HorarioMedico;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.sql.Types;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

public class HorarioMedicoDAO {

    public List<HorarioMedico> listar(Long idAsignacion) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT hm.id_horario, hm.id_asignacion, hm.dia_semana, hm.hora_inicio, hm.hora_fin, "
                + "hm.vigente_desde, hm.vigente_hasta, "
                + "CONCAT(p.nombres, ' ', p.apellido_paterno, COALESCE(CONCAT(' ', p.apellido_materno), '')) AS nombre_medico, "
                + "s.nombre AS nombre_sucursal, e.nombre AS nombre_especialidad "
                + "FROM HorarioMedico hm "
                + "INNER JOIN MedicoAsignacion ma ON ma.id_asignacion = hm.id_asignacion "
                + "INNER JOIN Medico m ON m.id_medico = ma.id_medico "
                + "INNER JOIN Persona p ON p.id_persona = m.id_persona "
                + "INNER JOIN SucursalEspecialidad se ON se.id_sucursal_especialidad = ma.id_sucursal_especialidad "
                + "INNER JOIN Sucursal s ON s.id_sucursal = se.id_sucursal "
                + "INNER JOIN Especialidad e ON e.id_especialidad = se.id_especialidad "
                + "WHERE 1=1 ");
        if (idAsignacion != null && idAsignacion > 0) {
            sql.append("AND hm.id_asignacion = ? ");
        }
        sql.append("ORDER BY p.apellido_paterno, p.nombres, hm.dia_semana, hm.hora_inicio");

        List<HorarioMedico> lista = new ArrayList<>();
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            if (idAsignacion != null && idAsignacion > 0) {
                ps.setLong(1, idAsignacion);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        }
        return lista;
    }

    public boolean existeTraslape(long idAsignacion, int diaSemana, LocalTime inicio, LocalTime fin,
                                  LocalDate desde, LocalDate hasta, Long excluirIdHorario) throws SQLException {
        String sql = "SELECT COUNT(*) FROM HorarioMedico hm "
                + "INNER JOIN MedicoAsignacion ma_ext ON ma_ext.id_asignacion = hm.id_asignacion "
                + "INNER JOIN MedicoAsignacion ma_new ON ma_new.id_asignacion = ? "
                + "WHERE ma_ext.id_medico = ma_new.id_medico "
                + "AND hm.dia_semana = ? "
                + "AND hm.hora_inicio < ? AND hm.hora_fin > ? "
                + "AND (hm.vigente_hasta IS NULL OR hm.vigente_hasta >= ?) "
                + "AND (? IS NULL OR hm.vigente_desde <= ?) "
                + (excluirIdHorario != null && excluirIdHorario > 0 ? "AND hm.id_horario <> ?" : "");
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idAsignacion);
            ps.setInt(2, diaSemana);
            ps.setTime(3, Time.valueOf(fin));
            ps.setTime(4, Time.valueOf(inicio));
            ps.setDate(5, Date.valueOf(desde));
            if (hasta == null) {
                ps.setNull(6, Types.DATE);
                ps.setNull(7, Types.DATE);
            } else {
                ps.setDate(6, Date.valueOf(hasta));
                ps.setDate(7, Date.valueOf(hasta));
            }
            if (excluirIdHorario != null && excluirIdHorario > 0) {
                ps.setLong(8, excluirIdHorario);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    public void insertar(HorarioMedico h) throws SQLException {
        String sql = "INSERT INTO HorarioMedico (id_asignacion, dia_semana, hora_inicio, hora_fin, vigente_desde, vigente_hasta) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, h.getIdAsignacion());
            ps.setInt(2, h.getDiaSemana());
            ps.setTime(3, Time.valueOf(h.getHoraInicio()));
            ps.setTime(4, Time.valueOf(h.getHoraFin()));
            ps.setDate(5, Date.valueOf(h.getVigenteDesde()));
            if (h.getVigenteHasta() == null) {
                ps.setNull(6, Types.DATE);
            } else {
                ps.setDate(6, Date.valueOf(h.getVigenteHasta()));
            }
            ps.executeUpdate();
        }
    }

    public void eliminar(long idHorario) throws SQLException {
        String sql = "DELETE FROM HorarioMedico WHERE id_horario = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idHorario);
            ps.executeUpdate();
        }
    }

    private HorarioMedico mapear(ResultSet rs) throws SQLException {
        HorarioMedico h = new HorarioMedico();
        h.setIdHorario(rs.getLong("id_horario"));
        h.setIdAsignacion(rs.getLong("id_asignacion"));
        h.setDiaSemana(rs.getInt("dia_semana"));
        h.setHoraInicio(rs.getTime("hora_inicio").toLocalTime());
        h.setHoraFin(rs.getTime("hora_fin").toLocalTime());
        h.setVigenteDesde(rs.getDate("vigente_desde").toLocalDate());
        Date hasta = rs.getDate("vigente_hasta");
        h.setVigenteHasta(hasta != null ? hasta.toLocalDate() : null);
        h.setNombreMedico(rs.getString("nombre_medico"));
        h.setNombreSucursal(rs.getString("nombre_sucursal"));
        h.setNombreEspecialidad(rs.getString("nombre_especialidad"));
        return h;
    }
}
