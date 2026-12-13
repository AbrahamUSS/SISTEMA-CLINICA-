package com.sandovalpurisaca.sistemaclinica.controlador;

import com.sandovalpurisaca.sistemaclinica.dao.HorarioMedicoDAO;
import com.sandovalpurisaca.sistemaclinica.dao.MedicoAsignacionDAO;
import com.sandovalpurisaca.sistemaclinica.modelo.HorarioMedico;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.time.LocalDate;
import java.time.LocalTime;

@WebServlet("/horarios")
public class HorarioMedicoServlet extends HttpServlet {

    private static final String VISTA_LISTAR = "/WEB-INF/views/horario/listar.jsp";

    private final HorarioMedicoDAO dao = new HorarioMedicoDAO();
    private final MedicoAsignacionDAO asignacionDAO = new MedicoAsignacionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        Long idAsignacion = ServletUtil.enteroLargo(req, "idAsignacion");
        try {
            req.setAttribute("horarios", dao.listar(idAsignacion));
            req.setAttribute("asignaciones", asignacionDAO.listar(null, null));
            req.setAttribute("filtroAsignacion", idAsignacion);
        } catch (SQLException e) {
            req.setAttribute("error", "No se pudo cargar los horarios médicos: " + e.getMessage());
        }
        req.getRequestDispatcher(VISTA_LISTAR).forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = ServletUtil.texto(req, "accion");
        if ("guardar".equals(accion)) {
            guardar(req);
        } else if ("eliminar".equals(accion)) {
            eliminar(req);
        }
        res.sendRedirect(req.getContextPath() + "/horarios");
    }

    private void guardar(HttpServletRequest req) {
        Long idAsignacion = ServletUtil.enteroLargo(req, "idAsignacion");
        Integer diaSemana = ServletUtil.entero(req, "diaSemana");
        String horaInicioStr = ServletUtil.texto(req, "horaInicio");
        String horaFinStr = ServletUtil.texto(req, "horaFin");
        String desdeStr = ServletUtil.texto(req, "vigenteDesde");
        String hastaStr = ServletUtil.texto(req, "vigenteHasta");

        if (idAsignacion == null || diaSemana == null || horaInicioStr.isEmpty()
                || horaFinStr.isEmpty() || desdeStr.isEmpty()) {
            ServletUtil.guardarMensajeFlash(req, "error", "Todos los campos obligatorios del horario deben completarse.");
            return;
        }
        try {
            LocalTime inicio = LocalTime.parse(horaInicioStr);
            LocalTime fin = LocalTime.parse(horaFinStr);
            LocalDate desde = LocalDate.parse(desdeStr);
            LocalDate hasta = hastaStr.isEmpty() ? null : LocalDate.parse(hastaStr);

            if (!inicio.isBefore(fin)) {
                ServletUtil.guardarMensajeFlash(req, "error", "La hora de inicio debe ser menor a la hora de fin.");
                return;
            }
            if (hasta != null && hasta.isBefore(desde)) {
                ServletUtil.guardarMensajeFlash(req, "error", "La fecha fin de vigencia no puede ser anterior al inicio.");
                return;
            }
            if (dao.existeTraslape(idAsignacion, diaSemana, inicio, fin, desde, hasta, null)) {
                ServletUtil.guardarMensajeFlash(req, "error", "El médico ya tiene un horario que se cruza en ese día y rango.");
                return;
            }

            HorarioMedico h = new HorarioMedico();
            h.setIdAsignacion(idAsignacion);
            h.setDiaSemana(diaSemana);
            h.setHoraInicio(inicio);
            h.setHoraFin(fin);
            h.setVigenteDesde(desde);
            h.setVigenteHasta(hasta);
            dao.insertar(h);
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Horario semanal registrado correctamente.");
        } catch (Exception e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo registrar el horario: " + e.getMessage());
        }
    }

    private void eliminar(HttpServletRequest req) {
        Long id = ServletUtil.enteroLargo(req, "id");
        if (id == null || id <= 0) {
            return;
        }
        try {
            dao.eliminar(id);
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Horario eliminado correctamente.");
        } catch (SQLIntegrityConstraintViolationException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se puede eliminar porque tiene programaciones médicas vinculadas.");
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo eliminar el horario: " + e.getMessage());
        }
    }
}
