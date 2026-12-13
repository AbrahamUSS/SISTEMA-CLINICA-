package com.sandovalpurisaca.sistemaclinica.controlador;

import com.sandovalpurisaca.sistemaclinica.dao.EspecialidadDAO;
import com.sandovalpurisaca.sistemaclinica.modelo.Especialidad;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/especialidades")
public class EspecialidadServlet extends HttpServlet {

    private static final String VISTA_LISTAR = "/WEB-INF/views/especialidad/listar.jsp";
    private static final String VISTA_FORMULARIO = "/WEB-INF/views/especialidad/formulario.jsp";
    private final EspecialidadDAO dao = new EspecialidadDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String accion = ServletUtil.texto(req, "accion");
        switch (accion) {
            case "nuevo" -> mostrarFormulario(req, res, new Especialidad(), null);
            case "editar" -> editar(req, res);
            default -> listar(req, res);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = ServletUtil.texto(req, "accion");
        if ("guardar".equals(accion)) {
            guardar(req, res);
        } else if ("eliminar".equals(accion)) {
            eliminar(req, res);
        } else {
            res.sendRedirect(req.getContextPath() + "/especialidades");
        }
    }

    private void listar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        try {
            req.setAttribute("especialidades", dao.listar());
        } catch (SQLException e) {
            req.setAttribute("error", "No se pudo cargar las especialidades: " + e.getMessage());
        }
        req.getRequestDispatcher(VISTA_LISTAR).forward(req, res);
    }

    private void editar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Long id = ServletUtil.enteroLargo(req, "id");
        if (id == null || id <= 0) {
            ServletUtil.guardarMensajeFlash(req, "error", "Identificador de especialidad no válido.");
            res.sendRedirect(req.getContextPath() + "/especialidades");
            return;
        }
        try {
            Especialidad esp = dao.obtenerPorId(id);
            if (esp == null) {
                ServletUtil.guardarMensajeFlash(req, "error", "La especialidad solicitada no existe.");
                res.sendRedirect(req.getContextPath() + "/especialidades");
                return;
            }
            mostrarFormulario(req, res, esp, null);
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo obtener la especialidad: " + e.getMessage());
            res.sendRedirect(req.getContextPath() + "/especialidades");
        }
    }

    private void guardar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        List<String> errores = new ArrayList<>();
        Especialidad esp = new Especialidad();
        Long id = ServletUtil.enteroLargo(req, "idEspecialidad");
        if (id != null && id > 0) {
            esp.setIdEspecialidad(id);
        }
        esp.setNombre(ServletUtil.texto(req, "nombre"));
        esp.setDescripcion(ServletUtil.texto(req, "descripcion"));

        ServletUtil.validarRequerido(errores, "El nombre", esp.getNombre(), 120);
        ServletUtil.validarLongitud(errores, "La descripción", esp.getDescripcion(), 250);

        if (!errores.isEmpty()) {
            mostrarFormulario(req, res, esp, errores);
            return;
        }

        try {
            if (esp.getIdEspecialidad() > 0) {
                dao.actualizar(esp);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Especialidad actualizada correctamente.");
            } else {
                dao.insertar(esp);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Especialidad registrada correctamente.");
            }
            res.sendRedirect(req.getContextPath() + "/especialidades");
        } catch (SQLIntegrityConstraintViolationException e) {
            errores.add("Ya existe una especialidad con ese nombre.");
            mostrarFormulario(req, res, esp, errores);
        } catch (SQLException e) {
            errores.add("No se pudo guardar la especialidad: " + e.getMessage());
            mostrarFormulario(req, res, esp, errores);
        }
    }

    private void eliminar(HttpServletRequest req, HttpServletResponse res) throws IOException {
        Long id = ServletUtil.enteroLargo(req, "id");
        if (id == null || id <= 0) {
            ServletUtil.guardarMensajeFlash(req, "error", "Identificador de especialidad no válido.");
        } else {
            try {
                dao.eliminar(id);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Especialidad eliminada correctamente.");
            } catch (SQLIntegrityConstraintViolationException e) {
                ServletUtil.guardarMensajeFlash(req, "error", "No se puede eliminar la especialidad porque está asignada a sucursales.");
            } catch (SQLException e) {
                ServletUtil.guardarMensajeFlash(req, "error", "No se pudo eliminar la especialidad: " + e.getMessage());
            }
        }
        res.sendRedirect(req.getContextPath() + "/especialidades");
    }

    private void mostrarFormulario(HttpServletRequest req, HttpServletResponse res, Especialidad esp, List<String> errores)
            throws ServletException, IOException {
        req.setAttribute("especialidad", esp);
        req.setAttribute("errores", errores);
        req.getRequestDispatcher(VISTA_FORMULARIO).forward(req, res);
    }
}
