package com.sandovalpurisaca.sistemaclinica.controlador;

import com.sandovalpurisaca.sistemaclinica.dao.CitaMedicaDAO;
import com.sandovalpurisaca.sistemaclinica.dao.EspecialidadDAO;
import com.sandovalpurisaca.sistemaclinica.dao.MedicoDAO;
import com.sandovalpurisaca.sistemaclinica.dao.PacienteDAO;
import com.sandovalpurisaca.sistemaclinica.dao.ProgramacionMedicaDAO;
import com.sandovalpurisaca.sistemaclinica.dao.SucursalDAO;
import com.sandovalpurisaca.sistemaclinica.dao.impl.MedicoDAOImpl;
import com.sandovalpurisaca.sistemaclinica.modelo.CitaMedica;
import com.sandovalpurisaca.sistemaclinica.modelo.ProgramacionMedica;
import com.sandovalpurisaca.sistemaclinica.seguridad.Permisos;
import com.sandovalpurisaca.sistemaclinica.seguridad.UsuarioSesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalTime;

@WebServlet("/citas")
public class CitaMedicaServlet extends HttpServlet {

    private static final String VISTAS = "/WEB-INF/views/cita/";
    private final CitaMedicaDAO citaDAO = new CitaMedicaDAO();
    private final ProgramacionMedicaDAO progDAO = new ProgramacionMedicaDAO();
    private final PacienteDAO pacienteDAO = new PacienteDAO();
    private final SucursalDAO sucursalDAO = new SucursalDAO();
    private final EspecialidadDAO especialidadDAO = new EspecialidadDAO();
    private final MedicoDAO medicoDAO = new MedicoDAOImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        switch (ServletUtil.texto(req, "accion")) {
            case "nueva" -> mostrarReserva(req, res, false);
            case "reprogramar" -> mostrarReserva(req, res, true);
            case "detalle" -> mostrarDetalle(req, res);
            default -> listar(req, res);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = ServletUtil.texto(req, "accion");
        UsuarioSesion usuario = usuario(req);
        if (usuario == null || !Permisos.permitido(usuario.getRol(), req.getMethod(), "/citas", accion)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        String destino = switch (accion) {
            case "reservar" -> guardarReserva(req, false);
            case "reprogramar" -> guardarReserva(req, true);
            case "confirmar" -> cambiarEstado(req, CitaMedica.ESTADO_CONFIRMADA);
            case "cancelar" -> cambiarEstado(req, CitaMedica.ESTADO_CANCELADA);
            case "llegada" -> cambiarEstado(req, CitaMedica.ESTADO_EN_ESPERA);
            case "atender" -> cambiarEstado(req, CitaMedica.ESTADO_ATENDIDA);
            case "inasistencia" -> cambiarEstado(req, CitaMedica.ESTADO_NO_ASISTIO);
            default -> "/citas";
        };
        res.sendRedirect(req.getContextPath() + destino);
    }

    private void listar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        UsuarioSesion u = usuario(req);
        LocalDate hoy = LocalDate.now();
        LocalDate desde = ServletUtil.fecha(req, "desde", u.isPaciente() ? hoy.minusDays(30) : hoy);
        LocalDate hasta = ServletUtil.fecha(req, "hasta", u.isPaciente() ? hoy.plusDays(60) : u.isMedico() ? desde.plusDays(6) : desde);
        Long idSucursal = ServletUtil.enteroLargo(req, "idSucursal");
        Long idMedico = ServletUtil.enteroLargo(req, "idMedico");
        String estado = ServletUtil.texto(req, "estado");
        String q = u.isAdmin() || u.isRecepcionista() ? ServletUtil.texto(req, "q") : "";
        req.setAttribute("desde", desde);
        req.setAttribute("hasta", hasta);
        req.setAttribute("hoy", hoy);
        req.setAttribute("filtroSucursal", idSucursal);
        req.setAttribute("filtroMedico", idMedico);
        req.setAttribute("filtroEstado", estado);
        req.setAttribute("q", q);

        try {
            Long idPaciente = u.isPaciente() ? citaDAO.obtenerIdPacientePorUsuario(u.getId()) : null;
            if (u.isMedico()) {
                idMedico = citaDAO.obtenerIdMedicoPorUsuario(u.getId());
            }
            if (u.isMedico() && idMedico == null || u.isPaciente() && idPaciente == null) {
                req.setAttribute("error", "Tu cuenta todavía no tiene un perfil asociado.");
            } else if (hasta.isBefore(desde)) {
                req.setAttribute("error", "La fecha final debe ser igual o posterior a la fecha inicial.");
            } else {
                var citas = citaDAO.listar(desde, hasta, idSucursal, idMedico, idPaciente, estado, q);
                req.setAttribute("citas", citas);
                if (u.isMedico()) {
                    req.setAttribute("seleccion", citas.stream()
                            .filter(c -> CitaMedica.ESTADO_EN_ESPERA.equals(c.getEstado())).findFirst()
                            .orElse(citas.isEmpty() ? null : citas.get(0)));
                }
            }
            req.setAttribute("sucursales", sucursalDAO.listar());
            if (u.isAdmin() || u.isRecepcionista()) {
                req.setAttribute("medicos", medicoDAO.listar());
            }
        } catch (SQLException e) {
            getServletContext().log("Error al listar citas", e);
            req.setAttribute("error", "No se pudo cargar la agenda.");
        }
        req.getRequestDispatcher(VISTAS + "listar.jsp").forward(req, res);
    }

    private void mostrarDetalle(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        try {
            CitaMedica cita = citaVisible(usuario(req), ServletUtil.enteroLargo(req, "id"));
            if (cita == null) {
                res.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            req.setAttribute("cita", cita);
            req.setAttribute("historial", citaDAO.historial(cita.getIdCita()));
            req.setAttribute("hoy", LocalDate.now());
            req.getRequestDispatcher(VISTAS + "detalle.jsp").forward(req, res);
        } catch (SQLException e) {
            throw new ServletException("No se pudo consultar la cita.", e);
        }
    }

    private void mostrarReserva(HttpServletRequest req, HttpServletResponse res, boolean reprogramar)
            throws ServletException, IOException {
        UsuarioSesion u = usuario(req);
        Long idSucursal = ServletUtil.enteroLargo(req, "idSucursal");
        Long idEspecialidad = ServletUtil.enteroLargo(req, "idEspecialidad");
        Long idMedico = ServletUtil.enteroLargo(req, "idMedico");
        Long idProgramacion = ServletUtil.enteroLargo(req, "idProgramacion");
        String horario = ServletUtil.texto(req, "slot");
        try {
            if (reprogramar) {
                CitaMedica cita = citaVisible(u, ServletUtil.enteroLargo(req, "id"));
                if (cita == null) {
                    res.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }
                if (!cita.isPendiente()) {
                    ServletUtil.guardarMensajeFlash(req, "error", "Solo se pueden reprogramar citas pendientes.");
                    res.sendRedirect(req.getContextPath() + rutaDetalle(cita.getIdCita()));
                    return;
                }
                req.setAttribute("citaOriginal", cita);
            }
            LocalDate hoy = LocalDate.now();
            req.setAttribute("programaciones", progDAO.listar(hoy, hoy.plusDays(60), idSucursal, idEspecialidad, idMedico));
            req.setAttribute("sucursales", sucursalDAO.listar());
            req.setAttribute("especialidades", especialidadDAO.listar());
            req.setAttribute("medicos", medicoDAO.listar());
            req.setAttribute("filtroSucursal", idSucursal);
            req.setAttribute("filtroEspecialidad", idEspecialidad);
            req.setAttribute("filtroMedico", idMedico);

            if (!reprogramar && !u.isPaciente()) {
                req.setAttribute("pacientes", pacienteDAO.listar(null));
            }
            if (u.isPaciente() && citaDAO.obtenerIdPacientePorUsuario(u.getId()) == null) {
                req.setAttribute("error", "Tu cuenta todavía no tiene un perfil de paciente asociado.");
                req.setAttribute("sinPerfil", true);
            }

            if (idProgramacion != null) {
                ProgramacionMedica turno = progDAO.obtenerPorId(idProgramacion);
                if (turno != null && !turno.getFecha().isBefore(hoy)) {
                    var slots = citaDAO.calcularSlots(idProgramacion);
                    req.setAttribute("progSeleccionada", turno);
                    req.setAttribute("slots", slots);
                    req.setAttribute("hayDisponibles", slots.stream().anyMatch(s -> s.isDisponible()));
                    if (!horario.isBlank()) {
                        var elegido = slots.stream().filter(s -> s.isDisponible()
                                && (s.getHoraInicio() + "|" + s.getHoraFin()).equals(horario)).findFirst();
                        if (elegido.isPresent()) {
                            req.setAttribute("slotElegido", elegido.get());
                            req.setAttribute("valorSlot", horario);
                        } else {
                            req.setAttribute("error", "Ese horario ya no está disponible. Elige otro.");
                        }
                    }
                }
            }
        } catch (SQLException e) {
            getServletContext().log("Error al consultar disponibilidad", e);
            req.setAttribute("error", "No se pudo cargar la disponibilidad.");
        }
        req.getRequestDispatcher(VISTAS + "reservar.jsp").forward(req, res);
    }

    private String guardarReserva(HttpServletRequest req, boolean reprogramar) {
        UsuarioSesion u = usuario(req);
        Long idCita = reprogramar ? ServletUtil.enteroLargo(req, "id") : null;
        Long idProgramacion = ServletUtil.enteroLargo(req, "idProgramacion");
        String regreso = reprogramar ? "/citas?accion=reprogramar&id=" + idCita : "/citas?accion=nueva";
        if (idProgramacion != null) {
            regreso += "&idProgramacion=" + idProgramacion;
        }
        try {
            Long idPaciente = reprogramar ? null : (u.isPaciente()
                    ? citaDAO.obtenerIdPacientePorUsuario(u.getId()) : ServletUtil.enteroLargo(req, "idPaciente"));
            String[] horario = ServletUtil.texto(req, "slot").split("\\|", -1);
            String motivo = ServletUtil.texto(req, "motivoCita");
            if (idProgramacion == null || idProgramacion <= 0 || horario.length != 2 || motivo.length() > 250
                    || reprogramar && (idCita == null || idCita <= 0)
                    || !reprogramar && (idPaciente == null || idPaciente <= 0)) {
                throw new IllegalArgumentException();
            }
            long guardada = citaDAO.agendar(idCita, idPaciente, idProgramacion, LocalTime.parse(horario[0]),
                    LocalTime.parse(horario[1]), motivo, u.getId());
            ServletUtil.guardarMensajeFlash(req, "mensaje", reprogramar
                    ? "Cita reprogramada. El nuevo horario queda pendiente de confirmación."
                    : "Cita reservada. Consulta su confirmación en el detalle.");
            return rutaDetalle(guardada);
        } catch (IllegalArgumentException | java.time.DateTimeException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "Selecciona un paciente y un horario disponible. El motivo admite hasta 250 caracteres.");
        } catch (SQLException e) {
            getServletContext().log("Error al guardar una cita", e);
            ServletUtil.guardarMensajeFlash(req, "error", e.getSQLState() == null ? e.getMessage()
                    : "No se pudo guardar la cita. Revisa la disponibilidad y vuelve a intentarlo.");
        }
        return regreso;
    }

    private String cambiarEstado(HttpServletRequest req, String estado) {
        UsuarioSesion u = usuario(req);
        Long id = ServletUtil.enteroLargo(req, "id");
        try {
            CitaMedica cita = citaVisible(u, id);
            if (cita == null) {
                ServletUtil.guardarMensajeFlash(req, "error", "No tienes acceso a esa cita.");
                return "/citas";
            }
            Long idMedico = u.isMedico() ? citaDAO.obtenerIdMedicoPorUsuario(u.getId()) : null;
            Long idPaciente = u.isPaciente() ? citaDAO.obtenerIdPacientePorUsuario(u.getId()) : null;
            boolean sinPerfil = u.isMedico() && idMedico == null || u.isPaciente() && idPaciente == null;
            if (sinPerfil || !citaDAO.cambiarEstado(id, estado, idMedico, idPaciente, u.getId())) {
                ServletUtil.guardarMensajeFlash(req, "error", "El estado o el horario actual de la cita no permite esa acción.");
            } else {
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Estado actualizado: " + CitaMedica.etiquetaEstado(estado) + ".");
            }
            return "agenda".equals(req.getParameter("origen")) ? "/citas" : rutaDetalle(id);
        } catch (SQLException e) {
            getServletContext().log("Error al actualizar una cita", e);
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo actualizar la cita.");
            return "/citas";
        }
    }

    private CitaMedica citaVisible(UsuarioSesion u, Long idCita) throws SQLException {
        if (idCita == null || idCita <= 0) {
            return null;
        }
        Long medico = u.isMedico() ? citaDAO.obtenerIdMedicoPorUsuario(u.getId()) : null;
        Long paciente = u.isPaciente() ? citaDAO.obtenerIdPacientePorUsuario(u.getId()) : null;
        if (u.isMedico() && medico == null || u.isPaciente() && paciente == null) {
            return null;
        }
        return citaDAO.obtenerPorId(idCita, medico, paciente);
    }

    private UsuarioSesion usuario(HttpServletRequest req) {
        return (UsuarioSesion) req.getAttribute("usuarioActual");
    }

    private String rutaDetalle(long idCita) {
        return "/citas?accion=detalle&id=" + idCita;
    }
}