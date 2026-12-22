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
            + "e.nombre AS nombre_especialidad, s.nombre AS nombre_sucursal, c.nombre AS nombre_consultorio "
            + "FROM CitaMedica cm "
            + "INNER JOIN Paciente pac ON pac.id_paciente = cm.id_paciente "
            + "INNER JOIN Persona pp ON pp.id_persona = pac.id_persona "
            + "INNER JOIN ProgramacionMedica pm ON pm.id_programacion = cm.id_programacion "
            + "INNER JOIN MedicoAsignacion ma ON ma.id_asignacion = pm.id_asignacion "
            + "INNER JOIN Medico m ON m.id_medico = ma.id_medico "
            + "INNER JOIN Persona pm_per ON pm_per.id_persona = m.id_persona "
            + "INNER JOIN SucursalEspecialidad se ON se.id_sucursal_especialidad = ma.id_sucursal_especialidad "
            + "INNER JOIN Sucursal s ON s.id_sucursal = se.id_sucursal "
            + "INNER JOIN Especialidad e ON e.id_especialidad = se.id_especialidad "
            + "LEFT JOIN ConsultorioTurno ct ON ct.id_programacion = pm.id_programacion "
            + "LEFT JOIN Consultorio c ON c.id_consultorio = ct.id_consultorio ";

    public List<CitaMedica> listar(LocalDate desde, LocalDate hasta, Long idSucursal, Long idMedico,
                                   Long idPaciente, String estado, String busqueda) throws SQLException {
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
        if (!busqueda.isBlank()) {
            sql.append("AND CONCAT_WS(' ', pp.nombres, pp.apellido_paterno, pp.apellido_materno, pp.numero_documento) LIKE ? ");
            params.add("%" + busqueda + "%");
        }
        sql.append("ORDER BY pm.fecha ASC, cm.hora_inicio ASC");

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

    public CitaMedica obtenerPorId(long idCita, Long idMedico, Long idPaciente) throws SQLException {
        String sql = SELECT_BASE + "WHERE cm.id_cita = ?"
                + (idMedico == null ? "" : " AND ma.id_medico = ?")
                + (idPaciente == null ? "" : " AND cm.id_paciente = ?");
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idCita);
            int parametro = 2;
            if (idMedico != null) {
                ps.setLong(parametro++, idMedico);
            }
            if (idPaciente != null) {
                ps.setLong(parametro, idPaciente);
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    public List<Map<String, String>> historial(long idCita) throws SQLException {
        String sql = "SELECT h.accion, h.estado_nuevo, h.inicio_anterior, h.inicio_nuevo, h.fecha_evento, "
                + "CONCAT_WS(' ', p.nombres, p.apellido_paterno, p.apellido_materno) AS actor "
                + "FROM HistorialCita h LEFT JOIN Usuario u ON u.id_usuario = h.id_usuario "
                + "LEFT JOIN Persona p ON p.id_persona = u.id_persona "
                + "WHERE h.id_cita = ? ORDER BY h.id_evento DESC";
        List<Map<String, String>> historial = new ArrayList<>();
        var formato = java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
        try (Connection con = Conexion.getConexion(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idCita);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String accion = switch (rs.getString("accion")) {
                        case "REGISTRO_PREVIO" -> "Cita incorporada al historial";
                        case "RESERVA" -> "Reserva registrada";
                        case "REPROGRAMACION" -> "Cita reprogramada";
                        default -> CitaMedica.etiquetaEstado(rs.getString("estado_nuevo"));
                    };
                    Timestamp anterior = rs.getTimestamp("inicio_anterior");
                    Timestamp nuevo = rs.getTimestamp("inicio_nuevo");
                    historial.add(Map.of("accion", accion, "actor", rs.getString("actor"),
                            "fecha", rs.getTimestamp("fecha_evento").toLocalDateTime().format(formato),
                            "anterior", anterior == null ? "" : anterior.toLocalDateTime().format(formato),
                            "nuevo", nuevo == null ? "" : nuevo.toLocalDateTime().format(formato)));
                }
            }
        }
        return historial;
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
        var ahora = java.time.LocalDateTime.now();
        LocalTime cursor = pm.getHoraInicio();
        int duracion = pm.getDuracionCitaMinutos();
        while (!cursor.plusMinutes(duracion).isAfter(pm.getHoraFin())) {
            LocalTime finSlot = cursor.plusMinutes(duracion);
            String motivoOcupado = pm.getFecha().atTime(cursor).isAfter(ahora) ? null : "Horario pasado";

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

    public long agendar(Long idCita, Long idPaciente, long idProgramacion, LocalTime inicio,
                        LocalTime fin, String motivo, int idUsuario) throws SQLException {
        try (Connection con = Conexion.getConexion()) {
            con.setAutoCommit(false);
            try {
                registrarActor(con, idUsuario);
                if (idCita != null) {
                    idPaciente = bloquearCitaReprogramable(con, idCita);
                }
                validarTurno(con, idProgramacion, idPaciente, idCita, inicio, fin);
                if (idCita == null) {
                    idCita = insertarCita(con, idPaciente, idProgramacion, inicio, fin, motivo);
                } else {
                    String sql = "UPDATE CitaMedica SET id_programacion = ?, hora_inicio = ?, hora_fin = ?, "
                            + "estado = 'PROGRAMADA' WHERE id_cita = ? "
                            + "AND (id_programacion <> ? OR hora_inicio <> ? OR hora_fin <> ?)";
                    try (PreparedStatement ps = con.prepareStatement(sql)) {
                        ps.setLong(1, idProgramacion);
                        ps.setTime(2, Time.valueOf(inicio));
                        ps.setTime(3, Time.valueOf(fin));
                        ps.setLong(4, idCita);
                        ps.setLong(5, idProgramacion);
                        ps.setTime(6, Time.valueOf(inicio));
                        ps.setTime(7, Time.valueOf(fin));
                        if (ps.executeUpdate() != 1) {
                            throw new SQLException("Selecciona un horario distinto para reprogramar la cita.");
                        }
                    }
                }
                con.commit();
                return idCita;
            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        }
    }

    private long insertarCita(Connection con, long idPaciente, long idProgramacion, LocalTime inicio,
                              LocalTime fin, String motivo) throws SQLException {
        String sql = "INSERT INTO CitaMedica (id_paciente, id_programacion, hora_inicio, hora_fin, motivo_cita) "
                + "VALUES (?, ?, ?, ?, NULLIF(?, ''))";
        try (PreparedStatement ps = con.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS)) {
            ps.setLong(1, idPaciente);
            ps.setLong(2, idProgramacion);
            ps.setTime(3, Time.valueOf(inicio));
            ps.setTime(4, Time.valueOf(fin));
            ps.setString(5, motivo);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getLong(1);
                }
            }
            throw new SQLException("No se pudo obtener el número de la cita.");
        }
    }

    private long bloquearCitaReprogramable(Connection con, long idCita) throws SQLException {
        String sql = "SELECT id_paciente FROM CitaMedica WHERE id_cita = ? "
                + "AND estado IN ('PROGRAMADA','CONFIRMADA') FOR UPDATE";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idCita);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getLong(1);
                }
                throw new SQLException("Solo se pueden reprogramar citas programadas o confirmadas.");
            }
        }
    }

    private void validarTurno(Connection con, long idProgramacion, long idPaciente, Long idCita,
                              LocalTime inicio, LocalTime fin) throws SQLException {
        String sql = "SELECT pm.fecha, pm.hora_inicio, pm.hora_fin, pm.duracion_cita_minutos, ma.id_medico "
                + "FROM ProgramacionMedica pm JOIN MedicoAsignacion ma ON ma.id_asignacion = pm.id_asignacion "
                + "JOIN Medico m ON m.id_medico = ma.id_medico "
                + "WHERE pm.id_programacion = ? FOR UPDATE";
        LocalDate fecha;
        long idMedico;
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idProgramacion);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    throw new SQLException("La programación médica seleccionada no existe.");
                }
                fecha = rs.getDate("fecha").toLocalDate();
                idMedico = rs.getLong("id_medico");
                LocalTime inicioTurno = rs.getTime("hora_inicio").toLocalTime();
                int duracion = rs.getInt("duracion_cita_minutos");
                long minutos = java.time.Duration.between(inicioTurno, inicio).toMinutes();
                if (!fecha.atTime(inicio).isAfter(java.time.LocalDateTime.now())
                        || inicio.isBefore(inicioTurno) || !fin.isAfter(inicio)
                        || fin.isAfter(rs.getTime("hora_fin").toLocalTime())
                        || inicio.getSecond() != inicioTurno.getSecond() || inicio.getNano() != 0
                        || minutos % duracion != 0 || !fin.equals(inicio.plusMinutes(duracion))) {
                    throw new SQLException("Selecciona un horario futuro que pertenezca al turno.");
                }
            }
        }

        try (PreparedStatement ps = con.prepareStatement("SELECT id_paciente FROM Paciente WHERE id_paciente = ? FOR UPDATE")) {
            ps.setLong(1, idPaciente);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    throw new SQLException("Selecciona un paciente válido.");
                }
            }
        }

        String bloqueo = "SELECT 1 FROM BloqueoHorario WHERE id_programacion = ? "
                + "AND hora_inicio < ? AND hora_fin > ? LIMIT 1 FOR UPDATE";
        try (PreparedStatement ps = con.prepareStatement(bloqueo)) {
            ps.setLong(1, idProgramacion);
            ps.setTime(2, Time.valueOf(fin));
            ps.setTime(3, Time.valueOf(inicio));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    throw new SQLException("El horario elegido está bloqueado.");
                }
            }
        }

        String cruce = "SELECT 1 FROM CitaMedica cm JOIN ProgramacionMedica pm ON pm.id_programacion = cm.id_programacion "
                + "JOIN MedicoAsignacion ma ON ma.id_asignacion = pm.id_asignacion "
                + "WHERE pm.fecha = ? AND (ma.id_medico = ? OR cm.id_paciente = ?) AND cm.id_cita <> ? "
                + "AND cm.estado NOT IN ('CANCELADA','NO_ASISTIO') "
                + "AND cm.hora_inicio < ? AND cm.hora_fin > ? LIMIT 1 FOR UPDATE";
        try (PreparedStatement ps = con.prepareStatement(cruce)) {
            ps.setDate(1, Date.valueOf(fecha));
            ps.setLong(2, idMedico);
            ps.setLong(3, idPaciente);
            ps.setLong(4, idCita == null ? 0 : idCita);
            ps.setTime(5, Time.valueOf(fin));
            ps.setTime(6, Time.valueOf(inicio));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    throw new SQLException("El médico o el paciente ya tiene una cita en ese horario.");
                }
            }
        }
    }

    private void registrarActor(Connection con, int idUsuario) throws SQLException {
        // Conexion abre una conexión nueva por operación. La variable solo vive en esa conexión.
        try (PreparedStatement ps = con.prepareStatement("SET @clinica_id_usuario = ?")) {
            ps.setInt(1, idUsuario);
            ps.execute();
        }
    }

    public boolean cambiarEstado(long idCita, String estado, Long idMedico, Long idPaciente, int idUsuario) throws SQLException {
        if (CitaMedica.ESTADO_ATENDIDA.equals(estado) && idMedico == null) {
            return false;
        }
        String fecha = "(SELECT pm.fecha FROM ProgramacionMedica pm WHERE pm.id_programacion = cm.id_programacion)";
        String condicionEstado = switch (estado) {
            case CitaMedica.ESTADO_CONFIRMADA -> "cm.estado = 'PROGRAMADA'";
            case CitaMedica.ESTADO_CANCELADA -> "cm.estado IN ('PROGRAMADA','CONFIRMADA')";
            case CitaMedica.ESTADO_EN_ESPERA -> "cm.estado = 'CONFIRMADA' AND " + fecha + " = CURDATE()";
            case CitaMedica.ESTADO_ATENDIDA -> "cm.estado = 'EN_ESPERA'";
            case CitaMedica.ESTADO_NO_ASISTIO -> "cm.estado IN ('PROGRAMADA','CONFIRMADA') AND "
                    + "TIMESTAMP(" + fecha + ", cm.hora_fin) <= CURRENT_TIMESTAMP()";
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
            registrarActor(con, idUsuario);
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

    public List<Map<String, Object>> resumenPorSucursal(LocalDate desde, LocalDate hasta, Long idSucursal) throws SQLException {
        List<Map<String, Object>> resumen = new ArrayList<>();
        String sql = "SELECT s.nombre, COUNT(*) AS total, SUM(cm.estado = 'ATENDIDA') AS atendidas, "
                + "SUM(cm.estado = 'NO_ASISTIO') AS ausencias, SUM(cm.estado = 'CANCELADA') AS canceladas "
                + "FROM CitaMedica cm JOIN ProgramacionMedica pm ON pm.id_programacion = cm.id_programacion "
                + "JOIN MedicoAsignacion ma ON ma.id_asignacion = pm.id_asignacion "
                + "JOIN SucursalEspecialidad se ON se.id_sucursal_especialidad = ma.id_sucursal_especialidad "
                + "JOIN Sucursal s ON s.id_sucursal = se.id_sucursal "
                + "WHERE pm.fecha BETWEEN ? AND ? " + (idSucursal == null ? "" : "AND s.id_sucursal = ? ")
                + "GROUP BY s.id_sucursal, s.nombre ORDER BY total DESC, s.nombre";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setDate(1, Date.valueOf(desde));
            ps.setDate(2, Date.valueOf(hasta));
            if (idSucursal != null) {
                ps.setLong(3, idSucursal);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    resumen.add(Map.of("sucursal", rs.getString("nombre"), "total", rs.getInt("total"),
                            "atendidas", rs.getInt("atendidas"), "ausencias", rs.getInt("ausencias"),
                            "canceladas", rs.getInt("canceladas")));
                }
            }
        }
        return resumen;
    }

    private List<CitaMedica> listarCitasActivasDeProgramacion(long idProgramacion) throws SQLException {
        String sql = "SELECT cm.hora_inicio, cm.hora_fin, cm.estado FROM CitaMedica cm "
                + "JOIN ProgramacionMedica pm ON pm.id_programacion = cm.id_programacion "
                + "JOIN MedicoAsignacion ma ON ma.id_asignacion = pm.id_asignacion "
                + "JOIN ProgramacionMedica destino ON destino.id_programacion = ? AND destino.fecha = pm.fecha "
                + "JOIN MedicoAsignacion asignacion ON asignacion.id_asignacion = destino.id_asignacion "
                + "WHERE ma.id_medico = asignacion.id_medico AND cm.estado NOT IN ('CANCELADA','NO_ASISTIO')";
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
        c.setNombreConsultorio(rs.getString("nombre_consultorio"));
        return c;
    }
}