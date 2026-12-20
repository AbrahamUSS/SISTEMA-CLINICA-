package com.sandovalpurisaca.sistemaclinica.controlador;

import com.sandovalpurisaca.sistemaclinica.dao.CitaMedicaDAO;
import com.sandovalpurisaca.sistemaclinica.dao.EspecialidadDAO;
import com.sandovalpurisaca.sistemaclinica.dao.MedicoDAO;
import com.sandovalpurisaca.sistemaclinica.dao.PacienteDAO;
import com.sandovalpurisaca.sistemaclinica.dao.ProgramacionMedicaDAO;
import com.sandovalpurisaca.sistemaclinica.dao.SucursalDAO;
import com.sandovalpurisaca.sistemaclinica.dao.impl.MedicoDAOImpl;
import com.sandovalpurisaca.sistemaclinica.modelo.CitaMedica;
import com.sandovalpurisaca.sistemaclinica.modelo.TipoUsuario;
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

    private static final String VISTA_LISTAR = "/WEB-INF/views/cita/listar.jsp";
    private static final String VISTA_RESERVAR = "/WEB-INF/views/cita/reservar.jsp";

    private final CitaMedicaDAO citaDAO = new CitaMedicaDAO();
    private final ProgramacionMedicaDAO progDAO = new ProgramacionMedicaDAO();
    private final PacienteDAO pacienteDAO = new PacienteDAO();
    private final SucursalDAO sucursalDAO = new SucursalDAO();
    private final EspecialidadDAO especialidadDAO = new EspecialidadDAO();
    private final MedicoDAO medicoDAO = new MedicoDAOImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String accion = ServletUtil.texto(req, "accion");
        if ("nueva".equals(accion)) {
            mostrarReserva(req, res);
            return;
        }
        listar(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = ServletUtil.texto(req, "accion");
        switch (accion) {
            case "reservar" -> {
                reservar(req, res);
                return;
            }
            case "confirmar" -> cambiarEstado(req, CitaMedica.ESTADO_CONFIRMADA);
            case "cancelar" -> cambiarEstado(req, CitaMedica.ESTADO_CANCELADA);
        }
        res.sendRedirect(req.getContextPath() + "/citas");
    }

    private void listar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        UsuarioSesion u = (UsuarioSesion) req.getAttribute("usuarioActual");
        String desdeStr = ServletUtil.texto(req, "desde");
        String hastaStr = ServletUtil.texto(req, "hasta");
        LocalDate desde = desdeStr.isEmpty() ? LocalDate.now().minusDays(7) : LocalDate.parse(desdeStr);
        LocalDate hasta = hastaStr.isEmpty() ? LocalDate.now().plusDays(30) : LocalDate.parse(hastaStr);
        Long idSucursal = ServletUtil.enteroLargo(req, "idSucursal");
        Long idMedico = ServletUtil.enteroLargo(req, "idMedico");
        Long idPaciente = null;
        String estado = ServletUtil.texto(req, "estado");

        try {
            if (u.isMedico()) {
                idMedico = citaDAO.obtenerIdMedicoPorUsuario(u.getId());
            } else if (u.isPaciente()) {
                idPaciente = citaDAO.obtenerIdPacientePorUsuario(u.getId());
            }
            if (u.isMedico() && idMedico == null) {
                req.setAttribute("error", "Tu usuario médico no está vinculado a un registro de médico.");
            } else if (u.isPaciente() && idPaciente == null) {
                req.setAttribute("error", "Tu usuario no está vinculado a un registro de paciente.");
            } else {
                req.setAttribute("citas", citaDAO.listar(desde, hasta, idSucursal, idMedico, idPaciente, estado));
            }
            req.setAttribute("sucursales", sucursalDAO.listar());
            if (!u.isMedico()) {
                req.setAttribute("medicos", medicoDAO.listar());
            }
            req.setAttribute("desde", desde);
            req.setAttribute("hasta", hasta);
            req.setAttribute("filtroSucursal", idSucursal);
            req.setAttribute("filtroMedico", idMedico);
            req.setAttribute("filtroEstado", estado);
        } catch (SQLException e) {
            req.setAttribute("error", "No se pudo cargar las citas médicas: " + e.getMessage());
        }
        req.getRequestDispatcher(VISTA_LISTAR).forward(req, res);
    }

    private void mostrarReserva(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        UsuarioSesion u = (UsuarioSesion) req.getAttribute("usuarioActual");
        Long idSucursal = ServletUtil.enteroLargo(req, "idSucursal");
        Long idEspecialidad = ServletUtil.enteroLargo(req, "idEspecialidad");
        Long idMedico = ServletUtil.enteroLargo(req, "idMedico");
        Long idProgramacion = ServletUtil.enteroLargo(req, "idProgramacion");

        try {
            LocalDate hoy = LocalDate.now();
            req.setAttribute("programaciones", progDAO.listar(hoy, hoy.plusDays(60), idSucursal, idEspecialidad, idMedico));
            req.setAttribute("sucursales", sucursalDAO.listar());
            req.setAttribute("especialidades", especialidadDAO.listar());
            req.setAttribute("medicos", medicoDAO.listar());
            req.setAttribute("filtroSucursal", idSucursal);
            req.setAttribute("filtroEspecialidad", idEspecialidad);
            req.setAttribute("filtroMedico", idMedico);

            if (TipoUsuario.PACIENTE.equals(u.getRol())) {
                req.setAttribute("idPacientePropio", citaDAO.obtenerIdPacientePorUsuario(u.getId()));
            } else {
                req.setAttribute("pacientes", pacienteDAO.listar(null));
            }

            if (idProgramacion != null && idProgramacion > 0) {
                req.setAttribute("progSeleccionada", progDAO.obtenerPorId(idProgramacion));
                req.setAttribute("slots", citaDAO.calcularSlots(idProgramacion));
            }
        } catch (SQLException e) {
            req.setAttribute("error", "No se pudo cargar la disponibilidad: " + e.getMessage());
        }
        req.getRequestDispatcher(VISTA_RESERVAR).forward(req, res);
    }

    private void reservar(HttpServletRequest req, HttpServletResponse res) throws IOException {
        UsuarioSesion u = (UsuarioSesion) req.getAttribute("usuarioActual");
        Long idProgramacion = ServletUtil.enteroLargo(req, "idProgramacion");
        String slotStr = ServletUtil.texto(req, "slot"); // "HH:mm|HH:mm"
        String motivo = ServletUtil.texto(req, "motivoCita");

        try {
            Long idPaciente;
            if (TipoUsuario.PACIENTE.equals(u.getRol())) {
                idPaciente = citaDAO.obtenerIdPacientePorUsuario(u.getId());
            } else {
                idPaciente = ServletUtil.enteroLargo(req, "idPaciente");
            }

            if (idPaciente == null || idProgramacion == null || slotStr.isEmpty() || !slotStr.contains("|")) {
                ServletUtil.guardarMensajeFlash(req, "error", "Debe seleccionar paciente, turno y horario disponible.");
                res.sendRedirect(req.getContextPath() + "/citas?accion=nueva"
                        + (idProgramacion != null ? "&idProgramacion=" + idProgramacion : ""));
                return;
            }

            String[] partes = slotStr.split("\\|");
            LocalTime inicio = LocalTime.parse(partes[0]);
            LocalTime fin = LocalTime.parse(partes[1]);
            citaDAO.reservar(idPaciente, idProgramacion, inicio, fin, motivo);
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Cita médica reservada correctamente.");
            res.sendRedirect(req.getContextPath() + "/citas");
        } catch (Exception e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo reservar la cita: " + e.getMessage());
            res.sendRedirect(req.getContextPath() + "/citas?accion=nueva"
                    + (idProgramacion != null ? "&idProgramacion=" + idProgramacion : ""));
        }
    }

    private void cambiarEstado(HttpServletRequest req, String nuevoEstado) {
        UsuarioSesion u = (UsuarioSesion) req.getAttribute("usuarioActual");
        Long idCita = ServletUtil.enteroLargo(req, "id");
        if (idCita == null || idCita <= 0) {
            return;
        }
        try {
            Long idMedico = null;
            Long idPaciente = null;
            if (u.isMedico()) {
                idMedico = citaDAO.obtenerIdMedicoPorUsuario(u.getId());
                if (idMedico == null) {
                    ServletUtil.guardarMensajeFlash(req, "error", "Tu usuario médico no está vinculado a un registro de médico.");
                    return;
                }
            } else if (u.isPaciente()) {
                if (!CitaMedica.ESTADO_CANCELADA.equals(nuevoEstado)) {
                    ServletUtil.guardarMensajeFlash(req, "error", "No tienes permiso para confirmar citas.");
                    return;
                }
                idPaciente = citaDAO.obtenerIdPacientePorUsuario(u.getId());
                if (idPaciente == null) {
                    ServletUtil.guardarMensajeFlash(req, "error", "Solo puedes cancelar tus propias citas.");
                    return;
                }
            }
            if (!citaDAO.cambiarEstado(idCita, nuevoEstado, idMedico, idPaciente)) {
                String regla = CitaMedica.ESTADO_CONFIRMADA.equals(nuevoEstado)
                        ? "Solo puedes confirmar citas PROGRAMADAS a las que tienes acceso."
                        : "Solo puedes cancelar citas vigentes a las que tienes acceso.";
                ServletUtil.guardarMensajeFlash(req, "error", regla);
                return;
            }
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Cita actualizada a estado " + nuevoEstado + ".");
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo actualizar la cita: " + e.getMessage());
        }
    }
}
