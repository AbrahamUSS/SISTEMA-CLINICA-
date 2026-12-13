package com.sandovalpurisaca.sistemaclinica.controlador;

import com.sandovalpurisaca.sistemaclinica.dao.MedicoAsignacionDAO;
import com.sandovalpurisaca.sistemaclinica.dao.MedicoDAO;
import com.sandovalpurisaca.sistemaclinica.dao.SucursalDAO;
import com.sandovalpurisaca.sistemaclinica.dao.impl.MedicoDAOImpl;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;

@WebServlet("/asignaciones")
public class MedicoAsignacionServlet extends HttpServlet {

    private static final String VISTA_LISTAR = "/WEB-INF/views/asignacion/listar.jsp";

    private final MedicoAsignacionDAO dao = new MedicoAsignacionDAO();
    private final MedicoDAO medicoDAO = new MedicoDAOImpl();
    private final SucursalDAO sucursalDAO = new SucursalDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        Long idSucursal = ServletUtil.enteroLargo(req, "idSucursal");
        Long idMedico = ServletUtil.enteroLargo(req, "idMedico");
        try {
            req.setAttribute("asignaciones", dao.listar(idSucursal, idMedico));
            req.setAttribute("medicos", medicoDAO.listar());
            req.setAttribute("sucursales", sucursalDAO.listar());
            req.setAttribute("sucursalEspecialidades", sucursalDAO.listarTodasSucursalEspecialidad());
            req.setAttribute("filtroSucursal", idSucursal);
            req.setAttribute("filtroMedico", idMedico);
        } catch (SQLException e) {
            req.setAttribute("error", "No se pudo cargar las asignaciones: " + e.getMessage());
        }
        req.getRequestDispatcher(VISTA_LISTAR).forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = ServletUtil.texto(req, "accion");
        if ("guardar".equals(accion)) {
            Long idMedico = ServletUtil.enteroLargo(req, "idMedico");
            Long idSucursalEspecialidad = ServletUtil.enteroLargo(req, "idSucursalEspecialidad");
            if (idMedico == null || idSucursalEspecialidad == null) {
                ServletUtil.guardarMensajeFlash(req, "error", "Debe seleccionar un médico y una sucursal/especialidad.");
            } else {
                try {
                    dao.insertar(idMedico, idSucursalEspecialidad);
                    ServletUtil.guardarMensajeFlash(req, "mensaje", "Asignación registrada correctamente.");
                } catch (SQLIntegrityConstraintViolationException e) {
                    ServletUtil.guardarMensajeFlash(req, "error", "Ese médico ya está asignado a esa sucursal y especialidad.");
                } catch (SQLException e) {
                    ServletUtil.guardarMensajeFlash(req, "error", "No se pudo registrar la asignación: " + e.getMessage());
                }
            }
        } else if ("eliminar".equals(accion)) {
            Long id = ServletUtil.enteroLargo(req, "id");
            if (id != null && id > 0) {
                try {
                    dao.eliminar(id);
                    ServletUtil.guardarMensajeFlash(req, "mensaje", "Asignación eliminada correctamente.");
                } catch (SQLIntegrityConstraintViolationException e) {
                    ServletUtil.guardarMensajeFlash(req, "error", "No se puede eliminar la asignación porque tiene horarios o programaciones.");
                } catch (SQLException e) {
                    ServletUtil.guardarMensajeFlash(req, "error", "No se pudo eliminar la asignación: " + e.getMessage());
                }
            }
        }
        res.sendRedirect(req.getContextPath() + "/asignaciones");
    }
}
