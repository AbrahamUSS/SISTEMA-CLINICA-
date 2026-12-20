package com.sandovalpurisaca.sistemaclinica.dao;

import com.sandovalpurisaca.sistemaclinica.config.Conexion;
import com.sandovalpurisaca.sistemaclinica.modelo.BloqueoHorario;
import com.sandovalpurisaca.sistemaclinica.modelo.CitaMedica;
import com.sandovalpurisaca.sistemaclinica.modelo.ProgramacionMedica;
import com.sandovalpurisaca.sistemaclinica.modelo.SlotDisponible;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class CitaMedicaDAO {

    private static final String SELECT_BASE =
            "SELECT cm.id_cita, cm.id_paciente, cm.id_programacion, cm.hora_inicio, cm.hora_fin, "
            + "cm.estado, cm.motivo_cita, cm.fecha_registro, "
            + "CONCAT(pp.nombres, ' ', pp.apellido_paterno, COALESCE(CONCAT(' ', pp.apellido_materno), '')) AS nombre_paciente, "
            + "CONCAT(pp.tipo_documento, ' ', pp.numero_documento) AS documento_paciente, "
            + "pm.fecha, "
            + "CONCAT(pm_per.nombres, ' ', pm_per.apellido_paterno, COALESCE(CONCAT(' ', pm_per.apellido_materno), '')) AS nombre_medico, "
            + "e.nombre AS nombre_especialidad, s.nombre AS nombre_sucursal "
            + "FROM CitaMedica cm "
            + "INNER JOIN Paciente pac ON pac.id_paciente = cm.id_paciente "
            + "INNER JOIN Persona pp ON pp.id_persona = pac.id_persona "
            + "INNER JOIN ProgramacionMedica pm ON pm.id_programacion = cm.id_programacion "
            + "INNER JOIN MedicoAsignacion ma ON ma.id_asignacion = pm.id_asignacion "
            + "INNER JOIN Medico m ON m.id_medico = ma.id_medico "
            + "INNER JOIN Persona pm_per ON pm_per.id_persona = m.id_persona "
            + "INNER JOIN SucursalEspecialidad se ON se.id_sucursal_especialidad = ma.id_sucursal_especialidad "
            + "INNER JOIN Sucursal s ON s.id_sucursal = se.id_sucursal "
            + "INNER JOIN Especialidad e ON e.id_especialidad = se.id_especialidad ";

    public List<CitaMedica> listar(LocalDate desde, LocalDate hasta, Long idSucursal, Long idMedico,
                                   Long idPaciente, String estado) throws SQLException {
        StringBuilder sql = new StringBuilder(SELECT_BASE).append("WHERE 1=1 ");
        List<Object> params = new ArrayList<>();
        if (desde != null) {
            sql.append("AND pm.fecha >= ? ");
            params.add(Date.valueOf(desde));
        }
        if (hasta != null) {
            sql.append("AND pm.fecha <= ? ");
            params.add(Date.valueOf(hasta));
        }
        if (idSucursal != null && idSucursal > 0) {
            sql.append("AND s.id_sucursal = ? ");
            params.add(idSucursal);
        }
        if (idMedico != null && idMedico > 0) {
            sql.append("AND m.id_medico = ? ");
            params.add(idMedico);
        }
        if (idPaciente != null && idPaciente > 0) {
            sql.append("AND pac.id_paciente = ? ");
            params.add(idPaciente);
        }
        if (estado != null && !estado.isBlank()) {
            sql.append("AND cm.estado = ? ");
            params.add(estado);
        }
        sql.append("ORDER BY pm.fecha DESC, cm.hora_inicio ASC");

        List<CitaMedica> lista = new ArrayList<>();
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

    public CitaMedica obtenerPorId(long idCita) throws SQLException {
        String sql = SELECT_BASE + "WHERE cm.id_cita = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idCita);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    public List<SlotDisponible> calcularSlots(long idProgramacion) throws SQLException {
        ProgramacionMedicaDAO progDAO = new ProgramacionMedicaDAO();
        ProgramacionMedica pm = progDAO.obtenerPorId(idProgramacion);
        if (pm == null) {
            return List.of();
        }
        List<BloqueoHorario> bloqueos = progDAO.listarBloqueos(idProgramacion);
        List<CitaMedica> citasActivas = listarCitasActivasDeProgramacion(idProgramacion);

        List<SlotDisponible> slots = new ArrayList<>();
        LocalTime cursor = pm.getHoraInicio();
        int duracion = pm.getDuracionCitaMinutos();
        while (!cursor.plusMinutes(duracion).isAfter(pm.getHoraFin())) {
            LocalTime finSlot = cursor.plusMinutes(duracion);
            String motivoOcupado = null;

            for (BloqueoHorario b : bloqueos) {
                if (b.getHoraInicio().isBefore(finSlot) && b.getHoraFin().isAfter(cursor)) {
                    motivoOcupado = "Bloqueado: " + b.getMotivo();
                    break;
                }
            }
            if (motivoOcupado == null) {
                for (CitaMedica c : citasActivas) {
                    if (c.getHoraInicio().isBefore(finSlot) && c.getHoraFin().isAfter(cursor)) {
                        motivoOcupado = "Ocupado (" + c.getEstado() + ")";
                        break;
                    }
                }
            }
            slots.add(new SlotDisponible(cursor, finSlot, motivoOcupado == null,
                    motivoOcupado == null ? "Disponible" : motivoOcupado));
            cursor = finSlot;
        }
        return slots;
    }

    public void reservar(long idPaciente, long idProgramacion, LocalTime horaInicio, LocalTime horaFin, String motivoCita)
            throws SQLException {
        try (Connection con = Conexion.getConexion()) {
            con.setAutoCommit(false);
            try {
                // Bloqueamos la fila de ProgramacionMedica para evitar reservas simultáneas en el mismo horario
                LocalTime progInicio;
                LocalTime progFin;
                String lockSql = "SELECT hora_inicio, hora_fin FROM ProgramacionMedica WHERE id_programacion = ? FOR UPDATE";
                try (PreparedStatement ps = con.prepareStatement(lockSql)) {
                    ps.setLong(1, idProgramacion);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException("La programación médica seleccionada no existe.");
                        }
                        progInicio = rs.getTime("hora_inicio").toLocalTime();
                        progFin = rs.getTime("hora_fin").toLocalTime();
                    }
                }

                if (horaInicio.isBefore(progInicio) || horaFin.isAfter(progFin) || !horaInicio.isBefore(horaFin)) {
                    throw new SQLException("El horario elegido está fuera del turno del médico.");
                }

                String chkBloqueo = "SELECT 1 FROM BloqueoHorario WHERE id_programacion = ? "
                        + "AND hora_inicio < ? AND hora_fin > ? LIMIT 1";
                try (PreparedStatement ps = con.prepareStatement(chkBloqueo)) {
                    ps.setLong(1, idProgramacion);
                    ps.setTime(2, Time.valueOf(horaFin));
                    ps.setTime(3, Time.valueOf(horaInicio));
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            throw new SQLException("El horario elegido se encuentra bloqueado.");
                        }
                    }
                }

                String chkCita = "SELECT 1 FROM CitaMedica WHERE id_programacion = ? "
                        + "AND estado <> 'CANCELADA' AND hora_inicio < ? AND hora_fin > ? LIMIT 1";
                try (PreparedStatement ps = con.prepareStatement(chkCita)) {
                    ps.setLong(1, idProgramacion);
                    ps.setTime(2, Time.valueOf(horaFin));
                    ps.setTime(3, Time.valueOf(horaInicio));
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            throw new SQLException("El horario elegido ya fue reservado por otro paciente.");
                        }
                    }
                }

                String insertSql = "INSERT INTO CitaMedica (id_paciente, id_programacion, hora_inicio, hora_fin, estado, motivo_cita) "
                        + "VALUES (?, ?, ?, ?, 'PROGRAMADA', NULLIF(?, ''))";
                try (PreparedStatement ps = con.prepareStatement(insertSql)) {
                    ps.setLong(1, idPaciente);
                    ps.setLong(2, idProgramacion);
                    ps.setTime(3, Time.valueOf(horaInicio));
                    ps.setTime(4, Time.valueOf(horaFin));
                    ps.setString(5, motivoCita);
                    ps.executeUpdate();
                }

                con.commit();
            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        }
    }

    public boolean cambiarEstado(long idCita, String estado, Long idMedico, Long idPaciente) throws SQLException {
        String condicionEstado = switch (estado) {
            case CitaMedica.ESTADO_CONFIRMADA -> "cm.estado = 'PROGRAMADA'";
            case CitaMedica.ESTADO_CANCELADA -> "cm.estado <> 'CANCELADA'";
            default -> throw new IllegalArgumentException("Estado de destino no admitido: " + estado);
        };
        StringBuilder sql = new StringBuilder("UPDATE CitaMedica cm SET estado = ? WHERE cm.id_cita = ? AND ")
                .append(condicionEstado);
        if (idMedico != null) {
            sql.append(" AND EXISTS (SELECT 1 FROM ProgramacionMedica pm "
                    + "INNER JOIN MedicoAsignacion ma ON ma.id_asignacion = pm.id_asignacion "
                    + "WHERE pm.id_programacion = cm.id_programacion AND ma.id_medico = ?)");
        }
        if (idPaciente != null) {
            sql.append(" AND cm.id_paciente = ?");
        }
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            ps.setString(1, estado);
            ps.setLong(2, idCita);
            int parametro = 3;
            if (idMedico != null) {
                ps.setLong(parametro++, idMedico);
            }
            if (idPaciente != null) {
                ps.setLong(parametro, idPaciente);
            }
            return ps.executeUpdate() == 1;
        }
    }

    public Long obtenerIdPacientePorUsuario(int idUsuario) throws SQLException {
        String sql = "SELECT pac.id_paciente FROM Paciente pac "
                + "INNER JOIN Usuario u ON u.id_persona = pac.id_persona WHERE u.id_usuario = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getLong(1) : null;
            }
        }
    }

    public Long obtenerIdMedicoPorUsuario(int idUsuario) throws SQLException {
        String sql = "SELECT m.id_medico FROM Medico m "
                + "INNER JOIN Usuario u ON u.id_persona = m.id_persona WHERE u.id_usuario = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getLong(1) : null;
            }
        }
    }

    public Map<String, Integer> resumenDashboard() throws SQLException {
        Map<String, Integer> resumen = new HashMap<>();
        String sql = "SELECT "
                + "(SELECT COUNT(*) FROM CitaMedica cm INNER JOIN ProgramacionMedica pm ON pm.id_programacion = cm.id_programacion "
                + " WHERE pm.fecha = CURDATE() AND cm.estado <> 'CANCELADA') AS citas_hoy, "
                + "(SELECT COUNT(*) FROM CitaMedica WHERE estado IN ('PROGRAMADA','CONFIRMADA')) AS citas_activas, "
                + "(SELECT COUNT(*) FROM Paciente) AS total_pacientes, "
                + "(SELECT COUNT(*) FROM Medico) AS total_medicos, "
                + "(SELECT COUNT(*) FROM ProgramacionMedica WHERE fecha >= CURDATE()) AS turnos_proximos, "
                + "(SELECT COUNT(*) FROM Sucursal) AS total_sucursales";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                resumen.put("citasHoy", rs.getInt("citas_hoy"));
                resumen.put("citasActivas", rs.getInt("citas_activas"));
                resumen.put("totalPacientes", rs.getInt("total_pacientes"));
                resumen.put("totalMedicos", rs.getInt("total_medicos"));
                resumen.put("turnosProximos", rs.getInt("turnos_proximos"));
                resumen.put("totalSucursales", rs.getInt("total_sucursales"));
            }
        }
        return resumen;
    }

    private List<CitaMedica> listarCitasActivasDeProgramacion(long idProgramacion) throws SQLException {
        String sql = "SELECT hora_inicio, hora_fin, estado FROM CitaMedica "
                + "WHERE id_programacion = ? AND estado <> 'CANCELADA'";
        List<CitaMedica> lista = new ArrayList<>();
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idProgramacion);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CitaMedica c = new CitaMedica();
                    c.setHoraInicio(rs.getTime("hora_inicio").toLocalTime());
                    c.setHoraFin(rs.getTime("hora_fin").toLocalTime());
                    c.setEstado(rs.getString("estado"));
                    lista.add(c);
                }
            }
        }
        return lista;
    }

    private CitaMedica mapear(ResultSet rs) throws SQLException {
        CitaMedica c = new CitaMedica();
        c.setIdCita(rs.getLong("id_cita"));
        c.setIdPaciente(rs.getLong("id_paciente"));
        c.setIdProgramacion(rs.getLong("id_programacion"));
        c.setHoraInicio(rs.getTime("hora_inicio").toLocalTime());
        c.setHoraFin(rs.getTime("hora_fin").toLocalTime());
        c.setEstado(rs.getString("estado"));
        c.setMotivoCita(rs.getString("motivo_cita"));
        Timestamp reg = rs.getTimestamp("fecha_registro");
        c.setFechaRegistro(reg != null ? reg.toLocalDateTime() : null);
        c.setNombrePaciente(rs.getString("nombre_paciente"));
        c.setDocumentoPaciente(rs.getString("documento_paciente"));
        c.setFecha(rs.getDate("fecha").toLocalDate());
        c.setNombreMedico(rs.getString("nombre_medico"));
        c.setNombreEspecialidad(rs.getString("nombre_especialidad"));
        c.setNombreSucursal(rs.getString("nombre_sucursal"));
        return c;
    }
}
