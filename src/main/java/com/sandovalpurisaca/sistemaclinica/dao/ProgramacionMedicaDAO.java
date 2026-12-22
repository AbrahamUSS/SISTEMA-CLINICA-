package com.sandovalpurisaca.sistemaclinica.dao;

import com.sandovalpurisaca.sistemaclinica.config.Conexion;
import com.sandovalpurisaca.sistemaclinica.modelo.BloqueoHorario;
import com.sandovalpurisaca.sistemaclinica.modelo.HorarioMedico;
import com.sandovalpurisaca.sistemaclinica.modelo.ProgramacionMedica;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.sql.Types;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class ProgramacionMedicaDAO {

    private static final String SELECT_BASE =
            "SELECT pm.id_programacion, pm.id_asignacion, pm.id_horario, pm.fecha, pm.hora_inicio, pm.hora_fin, "
            + "pm.duracion_cita_minutos, m.id_medico, "
            + "CONCAT(p.nombres, ' ', p.apellido_paterno, COALESCE(CONCAT(' ', p.apellido_materno), '')) AS nombre_medico, "
            + "s.id_sucursal, s.nombre AS nombre_sucursal, e.id_especialidad, e.nombre AS nombre_especialidad, "
            + "ct.id_consultorio, c.nombre AS nombre_consultorio, "
            + "(SELECT COUNT(*) FROM CitaMedica cm WHERE cm.id_programacion = pm.id_programacion "
            + "AND cm.estado IN ('PROGRAMADA','CONFIRMADA','EN_ESPERA')) AS total_citas "
            + "FROM ProgramacionMedica pm "
            + "INNER JOIN MedicoAsignacion ma ON ma.id_asignacion = pm.id_asignacion "
            + "INNER JOIN Medico m ON m.id_medico = ma.id_medico "
            + "INNER JOIN Persona p ON p.id_persona = m.id_persona "
            + "INNER JOIN SucursalEspecialidad se ON se.id_sucursal_especialidad = ma.id_sucursal_especialidad "
            + "INNER JOIN Sucursal s ON s.id_sucursal = se.id_sucursal "
            + "INNER JOIN Especialidad e ON e.id_especialidad = se.id_especialidad "
            + "LEFT JOIN ConsultorioTurno ct ON ct.id_programacion = pm.id_programacion "
            + "LEFT JOIN Consultorio c ON c.id_consultorio = ct.id_consultorio ";

    public List<ProgramacionMedica> listar(LocalDate desde, LocalDate hasta, Long idSucursal, Long idEspecialidad, Long idMedico)
            throws SQLException {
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
        if (idEspecialidad != null && idEspecialidad > 0) {
            sql.append("AND e.id_especialidad = ? ");
            params.add(idEspecialidad);
        }
        if (idMedico != null && idMedico > 0) {
            sql.append("AND m.id_medico = ? ");
            params.add(idMedico);
        }
        sql.append("ORDER BY pm.fecha, pm.hora_inicio, s.nombre, p.apellido_paterno");

        List<ProgramacionMedica> lista = new ArrayList<>();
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

    public ProgramacionMedica obtenerPorId(long idProgramacion) throws SQLException {
        String sql = SELECT_BASE + "WHERE pm.id_programacion = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idProgramacion);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    public void insertar(ProgramacionMedica pm) throws SQLException {
        String sql = "INSERT INTO ProgramacionMedica (id_asignacion, id_horario, fecha, hora_inicio, hora_fin, duracion_cita_minutos) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, pm.getIdAsignacion());
            if (pm.getIdHorario() == null) {
                ps.setNull(2, Types.INTEGER);
            } else {
                ps.setLong(2, pm.getIdHorario());
            }
            ps.setDate(3, Date.valueOf(pm.getFecha()));
            ps.setTime(4, Time.valueOf(pm.getHoraInicio()));
            ps.setTime(5, Time.valueOf(pm.getHoraFin()));
            ps.setInt(6, pm.getDuracionCitaMinutos());
            ps.executeUpdate();
        }
    }

    /**
     * Genera programaciones médicas a partir de los horarios semanales vigentes en el rango de fechas.
     * Ignora fechas ya programadas para la misma asignación y hora de inicio.
     */
    public int generarDesdeHorarios(LocalDate desde, LocalDate hasta, int duracionMinutos, Long idAsignacionFiltro)
            throws SQLException {
        HorarioMedicoDAO horarioDAO = new HorarioMedicoDAO();
        List<HorarioMedico> horarios = horarioDAO.listar(idAsignacionFiltro);

        String checkSql = "SELECT 1 FROM ProgramacionMedica WHERE id_asignacion = ? AND fecha = ? AND hora_inicio = ?";
        String insertSql = "INSERT INTO ProgramacionMedica (id_asignacion, id_horario, fecha, hora_inicio, hora_fin, duracion_cita_minutos) "
                + "VALUES (?, ?, ?, ?, ?, ?)";

        int creadas = 0;
        try (Connection con = Conexion.getConexion()) {
            con.setAutoCommit(false);
            try (PreparedStatement checkPs = con.prepareStatement(checkSql);
                 PreparedStatement insertPs = con.prepareStatement(insertSql)) {
                LocalDate cursor = desde;
                while (!cursor.isAfter(hasta)) {
                    int diaSemana = cursor.getDayOfWeek().getValue(); // 1=Lunes .. 7=Domingo
                    for (HorarioMedico h : horarios) {
                        if (h.getDiaSemana() != diaSemana) {
                            continue;
                        }
                        if (cursor.isBefore(h.getVigenteDesde())) {
                            continue;
                        }
                        if (h.getVigenteHasta() != null && cursor.isAfter(h.getVigenteHasta())) {
                            continue;
                        }
                        checkPs.setLong(1, h.getIdAsignacion());
                        checkPs.setDate(2, Date.valueOf(cursor));
                        checkPs.setTime(3, Time.valueOf(h.getHoraInicio()));
                        boolean existe;
                        try (ResultSet rs = checkPs.executeQuery()) {
                            existe = rs.next();
                        }
                        if (!existe) {
                            insertPs.setLong(1, h.getIdAsignacion());
                            insertPs.setLong(2, h.getIdHorario());
                            insertPs.setDate(3, Date.valueOf(cursor));
                            insertPs.setTime(4, Time.valueOf(h.getHoraInicio()));
                            insertPs.setTime(5, Time.valueOf(h.getHoraFin()));
                            insertPs.setInt(6, duracionMinutos);
                            insertPs.executeUpdate();
                            creadas++;
                        }
                    }
                    cursor = cursor.plusDays(1);
                }
                con.commit();
            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        }
        return creadas;
    }

    public void eliminar(long idProgramacion) throws SQLException {
        String sql = "DELETE FROM ProgramacionMedica WHERE id_programacion = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idProgramacion);
            ps.executeUpdate();
        }
    }

    public List<BloqueoHorario> listarBloqueos(long idProgramacion) throws SQLException {
        String sql = "SELECT id_bloqueo, id_programacion, hora_inicio, hora_fin, motivo "
                + "FROM BloqueoHorario WHERE id_programacion = ? ORDER BY hora_inicio";
        List<BloqueoHorario> lista = new ArrayList<>();
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idProgramacion);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    BloqueoHorario b = new BloqueoHorario();
                    b.setIdBloqueo(rs.getLong("id_bloqueo"));
                    b.setIdProgramacion(rs.getLong("id_programacion"));
                    b.setHoraInicio(rs.getTime("hora_inicio").toLocalTime());
                    b.setHoraFin(rs.getTime("hora_fin").toLocalTime());
                    b.setMotivo(rs.getString("motivo"));
                    lista.add(b);
                }
            }
        }
        return lista;
    }

    public void insertarBloqueo(BloqueoHorario b) throws SQLException {
        String sql = "INSERT INTO BloqueoHorario (id_programacion, hora_inicio, hora_fin, motivo) VALUES (?, ?, ?, ?)";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, b.getIdProgramacion());
            ps.setTime(2, Time.valueOf(b.getHoraInicio()));
            ps.setTime(3, Time.valueOf(b.getHoraFin()));
            ps.setString(4, b.getMotivo());
            ps.executeUpdate();
        }
    }

    public void eliminarBloqueo(long idBloqueo) throws SQLException {
        String sql = "DELETE FROM BloqueoHorario WHERE id_bloqueo = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idBloqueo);
            ps.executeUpdate();
        }
    }

    private ProgramacionMedica mapear(ResultSet rs) throws SQLException {
        ProgramacionMedica pm = new ProgramacionMedica();
        pm.setIdProgramacion(rs.getLong("id_programacion"));
        pm.setIdAsignacion(rs.getLong("id_asignacion"));
        long idHor = rs.getLong("id_horario");
        pm.setIdHorario(rs.wasNull() ? null : idHor);
        pm.setFecha(rs.getDate("fecha").toLocalDate());
        pm.setHoraInicio(rs.getTime("hora_inicio").toLocalTime());
        pm.setHoraFin(rs.getTime("hora_fin").toLocalTime());
        pm.setDuracionCitaMinutos(rs.getInt("duracion_cita_minutos"));
        pm.setIdMedico(rs.getLong("id_medico"));
        pm.setNombreMedico(rs.getString("nombre_medico"));
        pm.setIdSucursal(rs.getLong("id_sucursal"));
        pm.setNombreSucursal(rs.getString("nombre_sucursal"));
        long idConsultorio = rs.getLong("id_consultorio");
        pm.setIdConsultorio(rs.wasNull() ? null : idConsultorio);
        pm.setNombreConsultorio(rs.getString("nombre_consultorio"));
        pm.setIdEspecialidad(rs.getLong("id_especialidad"));
        pm.setNombreEspecialidad(rs.getString("nombre_especialidad"));
        pm.setTotalCitasActivas(rs.getInt("total_citas"));
        return pm;
    }
}
