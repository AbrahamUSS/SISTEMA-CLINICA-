package com.sandovalpurisaca.sistemaclinica.controlador;

import com.sandovalpurisaca.sistemaclinica.dao.UsuarioDAO;
import com.sandovalpurisaca.sistemaclinica.modelo.Persona;
import com.sandovalpurisaca.sistemaclinica.seguridad.UsuarioSesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;

@WebServlet("/usuarios")
public class UsuarioServlet extends HttpServlet {

    private static final String VISTA_LISTAR = "/WEB-INF/views/usuario/listar.jsp";
    private final UsuarioDAO dao = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        try {
            req.setAttribute("usuarios", dao.listar());
            req.setAttribute("tiposUsuario", dao.listarTipos());
        } catch (SQLException e) {
            req.setAttribute("error", "No se pudo cargar los usuarios: " + e.getMessage());
        }
        req.getRequestDispatcher(VISTA_LISTAR).forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = ServletUtil.texto(req, "accion");
        switch (accion) {
            case "crear" -> crear(req);
            case "estado" -> cambiarEstado(req);
            case "clave" -> cambiarClave(req);
        }
        res.sendRedirect(req.getContextPath() + "/usuarios");
    }

    private void crear(HttpServletRequest req) {
        String tipoDoc = ServletUtil.texto(req, "tipoDocumento");
        String numDoc = ServletUtil.texto(req, "numeroDocumento");
        String nombres = ServletUtil.texto(req, "nombres");
        String apePat = ServletUtil.texto(req, "apellidoPaterno");
        String apeMat = ServletUtil.texto(req, "apellidoMaterno");
        String telefono = ServletUtil.texto(req, "telefono");
        String correo = ServletUtil.texto(req, "correo");
        Integer idTipo = ServletUtil.entero(req, "idTipoUsuario");
        String username = ServletUtil.texto(req, "username");
        String password = ServletUtil.texto(req, "password");

        if (tipoDoc.isEmpty() || numDoc.isEmpty() || nombres.isEmpty() || apePat.isEmpty()
                || idTipo == null || username.isEmpty() || password.length() < 6) {
            ServletUtil.guardarMensajeFlash(req, "error", "Complete los campos obligatorios. La contraseña debe tener al menos 6 caracteres.");
            return;
        }

        Persona p = new Persona();
        p.setTipoDocumento(tipoDoc);
        p.setNumeroDocumento(numDoc);
        p.setNombres(nombres);
        p.setApellidoPaterno(apePat);
        p.setApellidoMaterno(apeMat);
        p.setTelefono(telefono);
        p.setCorreo(correo);

        String hash = BCrypt.hashpw(password, BCrypt.gensalt(10));
        try {
            dao.crear(p, idTipo, username, hash);
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Usuario '" + username + "' creado correctamente.");
        } catch (SQLIntegrityConstraintViolationException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "El username o la persona ya cuenta con un usuario registrado.");
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo crear el usuario: " + e.getMessage());
        }
    }

    private void cambiarEstado(HttpServletRequest req) {
        UsuarioSesion actual = (UsuarioSesion) req.getAttribute("usuarioActual");
        Integer idUsuario = ServletUtil.entero(req, "idUsuario");
        boolean activo = "1".equals(ServletUtil.texto(req, "activo"));
        if (idUsuario == null) {
            return;
        }
        if (actual != null && idUsuario.equals(actual.getId()) && !activo) {
            ServletUtil.guardarMensajeFlash(req, "error", "No puedes desactivar tu propio usuario.");
            return;
        }
        try {
            dao.cambiarEstado(idUsuario, activo);
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Estado del usuario actualizado.");
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo actualizar el estado: " + e.getMessage());
        }
    }

    private void cambiarClave(HttpServletRequest req) {
        Integer idUsuario = ServletUtil.entero(req, "idUsuario");
        String nuevaClave = ServletUtil.texto(req, "nuevaClave");
        if (idUsuario == null || nuevaClave.length() < 6) {
            ServletUtil.guardarMensajeFlash(req, "error", "La nueva contraseña debe tener al menos 6 caracteres.");
            return;
        }
        try {
            dao.actualizarPassword(idUsuario, BCrypt.hashpw(nuevaClave, BCrypt.gensalt(10)));
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Contraseña actualizada correctamente.");
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo actualizar la contraseña: " + e.getMessage());
        }
    }
}
