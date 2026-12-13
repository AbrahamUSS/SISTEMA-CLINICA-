package com.sandovalpurisaca.sistemaclinica.controlador;

import com.sandovalpurisaca.sistemaclinica.dao.ClinicaDAO;
import com.sandovalpurisaca.sistemaclinica.modelo.Clinica;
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

@WebServlet("/clinicas")
public class ClinicaServlet extends HttpServlet {

    private static final String VISTA_LISTAR = "/WEB-INF/views/clinica/listar.jsp";
    private static final String VISTA_FORMULARIO = "/WEB-INF/views/clinica/formulario.jsp";
    private final ClinicaDAO dao = new ClinicaDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String accion = ServletUtil.texto(req, "accion");
        switch (accion) {
            case "nuevo" -> mostrarFormulario(req, res, new Clinica(), null);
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
            res.sendRedirect(req.getContextPath() + "/clinicas");
        }
    }

    private void listar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        try {
            req.setAttribute("clinicas", dao.listar());
        } catch (SQLException e) {
            req.setAttribute("error", "No se pudo cargar las clínicas: " + e.getMessage());
        }
        req.getRequestDispatcher(VISTA_LISTAR).forward(req, res);
    }

    private void editar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Long id = ServletUtil.enteroLargo(req, "id");
        if (id == null || id <= 0) {
            ServletUtil.guardarMensajeFlash(req, "error", "Identificador de clínica no válido.");
            res.sendRedirect(req.getContextPath() + "/clinicas");
            return;
        }
        try {
            Clinica clinica = dao.obtenerPorId(id);
            if (clinica == null) {
                ServletUtil.guardarMensajeFlash(req, "error", "La clínica solicitada no existe.");
                res.sendRedirect(req.getContextPath() + "/clinicas");
                return;
            }
            mostrarFormulario(req, res, clinica, null);
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo obtener la clínica: " + e.getMessage());
            res.sendRedirect(req.getContextPath() + "/clinicas");
        }
    }

    private void guardar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        List<String> errores = new ArrayList<>();
        Clinica c = new Clinica();
        Long id = ServletUtil.enteroLargo(req, "idClinica");
        if (id != null && id > 0) {
            c.setIdClinica(id);
        }
        c.setNombre(ServletUtil.texto(req, "nombre"));
        c.setRazonSocial(ServletUtil.texto(req, "razonSocial"));
        c.setRuc(ServletUtil.texto(req, "ruc"));
        c.setDireccionFiscal(ServletUtil.texto(req, "direccionFiscal"));
        c.setTelefono(ServletUtil.texto(req, "telefono"));
        c.setCorreo(ServletUtil.texto(req, "correo"));

        ServletUtil.validarRequerido(errores, "El nombre", c.getNombre(), 150);
        ServletUtil.validarLongitud(errores, "La razón social", c.getRazonSocial(), 180);
        if (!c.getRuc().matches("^[0-9]{11}$")) {
            errores.add("El RUC debe tener exactamente 11 dígitos numéricos.");
        }
        ServletUtil.validarLongitud(errores, "La dirección fiscal", c.getDireccionFiscal(), 200);
        ServletUtil.validarLongitud(errores, "El teléfono", c.getTelefono(), 20);
        ServletUtil.validarLongitud(errores, "El correo", c.getCorreo(), 150);

        if (!errores.isEmpty()) {
            mostrarFormulario(req, res, c, errores);
            return;
        }

        try {
            if (c.getIdClinica() > 0) {
                dao.actualizar(c);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Clínica actualizada correctamente.");
            } else {
                dao.insertar(c);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Clínica registrada correctamente.");
            }
            res.sendRedirect(req.getContextPath() + "/clinicas");
        } catch (SQLIntegrityConstraintViolationException e) {
            errores.add("Ya existe una clínica registrada con ese RUC.");
            mostrarFormulario(req, res, c, errores);
        } catch (SQLException e) {
            errores.add("No se pudo guardar la clínica: " + e.getMessage());
            mostrarFormulario(req, res, c, errores);
        }
    }

    private void eliminar(HttpServletRequest req, HttpServletResponse res) throws IOException {
        Long id = ServletUtil.enteroLargo(req, "id");
        if (id == null || id <= 0) {
            ServletUtil.guardarMensajeFlash(req, "error", "Identificador de clínica no válido.");
        } else {
            try {
                dao.eliminar(id);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Clínica eliminada correctamente.");
            } catch (SQLIntegrityConstraintViolationException e) {
                ServletUtil.guardarMensajeFlash(req, "error", "No se puede eliminar la clínica porque tiene sucursales asociadas.");
            } catch (SQLException e) {
                ServletUtil.guardarMensajeFlash(req, "error", "No se pudo eliminar la clínica: " + e.getMessage());
            }
        }
        res.sendRedirect(req.getContextPath() + "/clinicas");
    }

    private void mostrarFormulario(HttpServletRequest req, HttpServletResponse res, Clinica c, List<String> errores)
            throws ServletException, IOException {
        req.setAttribute("clinica", c);
        req.setAttribute("errores", errores);
        req.getRequestDispatcher(VISTA_FORMULARIO).forward(req, res);
    }
}
