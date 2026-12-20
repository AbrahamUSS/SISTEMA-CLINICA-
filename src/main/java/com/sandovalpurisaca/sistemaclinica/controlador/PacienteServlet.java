package com.sandovalpurisaca.sistemaclinica.controlador;

import com.sandovalpurisaca.sistemaclinica.dao.CitaMedicaDAO;
import com.sandovalpurisaca.sistemaclinica.dao.PacienteDAO;
import com.sandovalpurisaca.sistemaclinica.modelo.Paciente;
import com.sandovalpurisaca.sistemaclinica.seguridad.UsuarioSesion;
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

@WebServlet("/pacientes")
public class PacienteServlet extends HttpServlet {

    private static final String VISTA_LISTAR = "/WEB-INF/views/paciente/listar.jsp";
    private static final String VISTA_FORMULARIO = "/WEB-INF/views/paciente/formulario.jsp";
    private final PacienteDAO dao = new PacienteDAO();
    private final CitaMedicaDAO citaDAO = new CitaMedicaDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String accion = ServletUtil.texto(req, "accion");
        switch (accion) {
            case "nuevo" -> mostrarFormulario(req, res, new Paciente(), null);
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
            res.sendRedirect(req.getContextPath() + "/pacientes");
        }
    }

    private void listar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        String q = ServletUtil.texto(req, "q");
        req.setAttribute("q", q);
        UsuarioSesion usuario = (UsuarioSesion) req.getAttribute("usuarioActual");
        try {
            if (usuario.isMedico()) {
                Long idMedico = citaDAO.obtenerIdMedicoPorUsuario(usuario.getId());
                if (idMedico == null) {
                    req.setAttribute("error", "Tu usuario médico no está vinculado a un registro de médico.");
                } else {
                    req.setAttribute("pacientes", dao.listarPorMedico(q, idMedico));
                }
            } else {
                req.setAttribute("pacientes", dao.listar(q));
            }
        } catch (SQLException e) {
            req.setAttribute("error", "No se pudo cargar los pacientes: " + e.getMessage());
        }
        req.getRequestDispatcher(VISTA_LISTAR).forward(req, res);
    }

    private void editar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Long id = ServletUtil.enteroLargo(req, "id");
        if (id == null || id <= 0) {
            ServletUtil.guardarMensajeFlash(req, "error", "Identificador de paciente no válido.");
            res.sendRedirect(req.getContextPath() + "/pacientes");
            return;
        }
        try {
            Paciente pac = dao.obtenerPorId(id);
            if (pac == null) {
                ServletUtil.guardarMensajeFlash(req, "error", "El paciente solicitado no existe.");
                res.sendRedirect(req.getContextPath() + "/pacientes");
                return;
            }
            mostrarFormulario(req, res, pac, null);
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo obtener el paciente: " + e.getMessage());
            res.sendRedirect(req.getContextPath() + "/pacientes");
        }
    }

    private void guardar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        List<String> errores = new ArrayList<>();
        Paciente pac = new Paciente();
        Long id = ServletUtil.enteroLargo(req, "idPaciente");
        if (id != null && id > 0) {
            pac.setIdPaciente(id);
        }
        pac.setTipoDocumento(ServletUtil.texto(req, "tipoDocumento"));
        pac.setNumeroDocumento(ServletUtil.texto(req, "numeroDocumento"));
        pac.setNombres(ServletUtil.texto(req, "nombres"));
        pac.setApellidoPaterno(ServletUtil.texto(req, "apellidoPaterno"));
        pac.setApellidoMaterno(ServletUtil.texto(req, "apellidoMaterno"));
        pac.setTelefono(ServletUtil.texto(req, "telefono"));
        pac.setCorreo(ServletUtil.texto(req, "correo"));

        ServletUtil.validarRequerido(errores, "El tipo de documento", pac.getTipoDocumento(), 15);
        ServletUtil.validarRequerido(errores, "El número de documento", pac.getNumeroDocumento(), 30);
        ServletUtil.validarRequerido(errores, "Los nombres", pac.getNombres(), 100);
        ServletUtil.validarRequerido(errores, "El apellido paterno", pac.getApellidoPaterno(), 80);
        ServletUtil.validarLongitud(errores, "El apellido materno", pac.getApellidoMaterno(), 80);
        ServletUtil.validarLongitud(errores, "El teléfono", pac.getTelefono(), 20);
        ServletUtil.validarLongitud(errores, "El correo", pac.getCorreo(), 150);

        if (!errores.isEmpty()) {
            mostrarFormulario(req, res, pac, errores);
            return;
        }

        try {
            if (pac.getIdPaciente() > 0) {
                dao.actualizar(pac);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Paciente actualizado correctamente.");
            } else {
                dao.insertar(pac);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Paciente registrado correctamente.");
            }
            res.sendRedirect(req.getContextPath() + "/pacientes");
        } catch (SQLIntegrityConstraintViolationException e) {
            errores.add("Ya existe un paciente registrado con ese documento.");
            mostrarFormulario(req, res, pac, errores);
        } catch (SQLException e) {
            errores.add("No se pudo guardar el paciente: " + e.getMessage());
            mostrarFormulario(req, res, pac, errores);
        }
    }

    private void eliminar(HttpServletRequest req, HttpServletResponse res) throws IOException {
        Long id = ServletUtil.enteroLargo(req, "id");
        if (id == null || id <= 0) {
            ServletUtil.guardarMensajeFlash(req, "error", "Identificador de paciente no válido.");
        } else {
            try {
                dao.eliminar(id);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Paciente eliminado correctamente.");
            } catch (SQLIntegrityConstraintViolationException e) {
                ServletUtil.guardarMensajeFlash(req, "error", "No se puede eliminar el paciente porque tiene citas médicas registradas.");
            } catch (SQLException e) {
                ServletUtil.guardarMensajeFlash(req, "error", "No se pudo eliminar el paciente: " + e.getMessage());
            }
        }
        res.sendRedirect(req.getContextPath() + "/pacientes");
    }

    private void mostrarFormulario(HttpServletRequest req, HttpServletResponse res, Paciente pac, List<String> errores)
            throws ServletException, IOException {
        req.setAttribute("paciente", pac);
        req.setAttribute("errores", errores);
        req.getRequestDispatcher(VISTA_FORMULARIO).forward(req, res);
    }
}
