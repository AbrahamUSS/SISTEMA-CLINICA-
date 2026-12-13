package com.sandovalpurisaca.sistemaclinica.controlador;

import com.sandovalpurisaca.sistemaclinica.dao.ClinicaDAO;
import com.sandovalpurisaca.sistemaclinica.dao.EspecialidadDAO;
import com.sandovalpurisaca.sistemaclinica.dao.SucursalDAO;
import com.sandovalpurisaca.sistemaclinica.modelo.Sucursal;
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

@WebServlet("/sucursales")
public class SucursalServlet extends HttpServlet {

    private static final String VISTA_LISTAR = "/WEB-INF/views/sucursal/listar.jsp";
    private static final String VISTA_FORMULARIO = "/WEB-INF/views/sucursal/formulario.jsp";
    private static final String VISTA_ESPECIALIDADES = "/WEB-INF/views/sucursal/especialidades.jsp";

    private final SucursalDAO dao = new SucursalDAO();
    private final ClinicaDAO clinicaDAO = new ClinicaDAO();
    private final EspecialidadDAO especialidadDAO = new EspecialidadDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String accion = ServletUtil.texto(req, "accion");
        switch (accion) {
            case "nuevo" -> mostrarFormulario(req, res, new Sucursal(), null);
            case "editar" -> editar(req, res);
            case "especialidades" -> verEspecialidades(req, res);
            default -> listar(req, res);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = ServletUtil.texto(req, "accion");
        switch (accion) {
            case "guardar" -> guardar(req, res);
            case "eliminar" -> eliminar(req, res);
            case "agregarEspecialidad" -> agregarEspecialidad(req, res);
            case "quitarEspecialidad" -> quitarEspecialidad(req, res);
            default -> res.sendRedirect(req.getContextPath() + "/sucursales");
        }
    }

    private void listar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        try {
            req.setAttribute("sucursales", dao.listar());
        } catch (SQLException e) {
            req.setAttribute("error", "No se pudo cargar las sucursales: " + e.getMessage());
        }
        req.getRequestDispatcher(VISTA_LISTAR).forward(req, res);
    }

    private void editar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Long id = ServletUtil.enteroLargo(req, "id");
        if (id == null || id <= 0) {
            ServletUtil.guardarMensajeFlash(req, "error", "Identificador de sucursal no válido.");
            res.sendRedirect(req.getContextPath() + "/sucursales");
            return;
        }
        try {
            Sucursal sucursal = dao.obtenerPorId(id);
            if (sucursal == null) {
                ServletUtil.guardarMensajeFlash(req, "error", "La sucursal solicitada no existe.");
                res.sendRedirect(req.getContextPath() + "/sucursales");
                return;
            }
            mostrarFormulario(req, res, sucursal, null);
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo obtener la sucursal: " + e.getMessage());
            res.sendRedirect(req.getContextPath() + "/sucursales");
        }
    }

    private void guardar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        List<String> errores = new ArrayList<>();
        Sucursal s = new Sucursal();
        Long id = ServletUtil.enteroLargo(req, "idSucursal");
        if (id != null && id > 0) {
            s.setIdSucursal(id);
        }
        Long idClinica = ServletUtil.enteroLargo(req, "idClinica");
        s.setIdClinica(idClinica == null ? 0 : idClinica);
        s.setNombre(ServletUtil.texto(req, "nombre"));
        s.setDireccion(ServletUtil.texto(req, "direccion"));
        s.setDistrito(ServletUtil.texto(req, "distrito"));
        s.setProvincia(ServletUtil.texto(req, "provincia"));
        s.setDepartamento(ServletUtil.texto(req, "departamento"));
        s.setTelefono(ServletUtil.texto(req, "telefono"));
        s.setCorreo(ServletUtil.texto(req, "correo"));

        if (s.getIdClinica() <= 0) {
            errores.add("Debe seleccionar una clínica.");
        }
        ServletUtil.validarRequerido(errores, "El nombre", s.getNombre(), 120);
        ServletUtil.validarRequerido(errores, "La dirección", s.getDireccion(), 200);
        ServletUtil.validarLongitud(errores, "El distrito", s.getDistrito(), 100);
        ServletUtil.validarLongitud(errores, "La provincia", s.getProvincia(), 100);
        ServletUtil.validarLongitud(errores, "El departamento", s.getDepartamento(), 100);
        ServletUtil.validarLongitud(errores, "El teléfono", s.getTelefono(), 20);
        ServletUtil.validarLongitud(errores, "El correo", s.getCorreo(), 150);

        if (!errores.isEmpty()) {
            mostrarFormulario(req, res, s, errores);
            return;
        }

        try {
            if (s.getIdSucursal() > 0) {
                dao.actualizar(s);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Sucursal actualizada correctamente.");
            } else {
                dao.insertar(s);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Sucursal registrada correctamente.");
            }
            res.sendRedirect(req.getContextPath() + "/sucursales");
        } catch (SQLIntegrityConstraintViolationException e) {
            errores.add("Ya existe una sucursal con ese nombre en la clínica seleccionada.");
            mostrarFormulario(req, res, s, errores);
        } catch (SQLException e) {
            errores.add("No se pudo guardar la sucursal: " + e.getMessage());
            mostrarFormulario(req, res, s, errores);
        }
    }

    private void eliminar(HttpServletRequest req, HttpServletResponse res) throws IOException {
        Long id = ServletUtil.enteroLargo(req, "id");
        if (id == null || id <= 0) {
            ServletUtil.guardarMensajeFlash(req, "error", "Identificador de sucursal no válido.");
        } else {
            try {
                dao.eliminar(id);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Sucursal eliminada correctamente.");
            } catch (SQLIntegrityConstraintViolationException e) {
                ServletUtil.guardarMensajeFlash(req, "error", "No se puede eliminar la sucursal porque tiene especialidades o asignaciones vinculadas.");
            } catch (SQLException e) {
                ServletUtil.guardarMensajeFlash(req, "error", "No se pudo eliminar la sucursal: " + e.getMessage());
            }
        }
        res.sendRedirect(req.getContextPath() + "/sucursales");
    }

    private void verEspecialidades(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        Long id = ServletUtil.enteroLargo(req, "id");
        if (id == null || id <= 0) {
            res.sendRedirect(req.getContextPath() + "/sucursales");
            return;
        }
        try {
            Sucursal sucursal = dao.obtenerPorId(id);
            if (sucursal == null) {
                ServletUtil.guardarMensajeFlash(req, "error", "Sucursal no encontrada.");
                res.sendRedirect(req.getContextPath() + "/sucursales");
                return;
            }
            req.setAttribute("sucursal", sucursal);
            req.setAttribute("asignadas", dao.listarEspecialidadesDeSucursal(id));
            req.setAttribute("todasEspecialidades", especialidadDAO.listar());
        } catch (SQLException e) {
            req.setAttribute("error", "No se pudo cargar las especialidades de la sucursal: " + e.getMessage());
        }
        req.getRequestDispatcher(VISTA_ESPECIALIDADES).forward(req, res);
    }

    private void agregarEspecialidad(HttpServletRequest req, HttpServletResponse res) throws IOException {
        Long idSucursal = ServletUtil.enteroLargo(req, "idSucursal");
        Long idEspecialidad = ServletUtil.enteroLargo(req, "idEspecialidad");
        if (idSucursal == null || idEspecialidad == null) {
            ServletUtil.guardarMensajeFlash(req, "error", "Datos incompletos para agregar especialidad.");
            res.sendRedirect(req.getContextPath() + "/sucursales");
            return;
        }
        try {
            dao.agregarEspecialidad(idSucursal, idEspecialidad);
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Especialidad habilitada en la sucursal.");
        } catch (SQLIntegrityConstraintViolationException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "Esa especialidad ya está habilitada en esta sucursal.");
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo agregar la especialidad: " + e.getMessage());
        }
        res.sendRedirect(req.getContextPath() + "/sucursales?accion=especialidades&id=" + idSucursal);
    }

    private void quitarEspecialidad(HttpServletRequest req, HttpServletResponse res) throws IOException {
        Long idSucursal = ServletUtil.enteroLargo(req, "idSucursal");
        Long idSE = ServletUtil.enteroLargo(req, "idSucursalEspecialidad");
        if (idSucursal == null || idSE == null) {
            res.sendRedirect(req.getContextPath() + "/sucursales");
            return;
        }
        try {
            dao.quitarEspecialidad(idSE);
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Especialidad retirada de la sucursal.");
        } catch (SQLIntegrityConstraintViolationException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se puede retirar porque tiene médicos asignados.");
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo retirar la especialidad: " + e.getMessage());
        }
        res.sendRedirect(req.getContextPath() + "/sucursales?accion=especialidades&id=" + idSucursal);
    }

    private void mostrarFormulario(HttpServletRequest req, HttpServletResponse res, Sucursal s, List<String> errores)
            throws ServletException, IOException {
        try {
            req.setAttribute("clinicas", clinicaDAO.listar());
        } catch (SQLException e) {
            if (errores == null) errores = new ArrayList<>();
            errores.add("No se pudieron cargar las clínicas: " + e.getMessage());
        }
        req.setAttribute("sucursal", s);
        req.setAttribute("errores", errores);
        req.getRequestDispatcher(VISTA_FORMULARIO).forward(req, res);
    }
}
