package com.sandovalpurisaca.sistemaclinica.seguridad;

import com.sandovalpurisaca.sistemaclinica.dao.TokenSesionDAO;
import io.jsonwebtoken.ExpiredJwtException;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebFilter("/*")
public class SeguridadFiltro implements Filter {

    private final TokenSesionDAO tokenDAO = new TokenSesionDAO();

    @Override
    public void doFilter(ServletRequest rq, ServletResponse rs, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) rq;
        HttpServletResponse res = (HttpServletResponse) rs;
        String ruta = req.getServletPath();
        if (req.getPathInfo() != null) {
            ruta += req.getPathInfo();
        }
        if (ruta.isEmpty()) ruta = "/";

        if (esPublica(ruta)) {
            chain.doFilter(rq, rs);
            return;
        }

        String token = CookieUtil.leerToken(req);
        if (token == null) {
            noAutenticado(req, res, ruta, "requerido");
            return;
        }

        UsuarioSesion usuario;
        try {
            usuario = JwtUtil.validar(token);
        } catch (ExpiredJwtException e) {
            CookieUtil.eliminar(req, res);
            noAutenticado(req, res, ruta, "expirado");
            return;
        } catch (JwtException | IllegalArgumentException e) {
            CookieUtil.eliminar(req, res);
            noAutenticado(req, res, ruta, "invalido");
            return;
        }

        try {
            if (!tokenDAO.estaActivo(usuario.getJti())) {
                CookieUtil.eliminar(req, res);
                noAutenticado(req, res, ruta, "revocado");
                return;
            }
        } catch (SQLException e) {
            responderJson(res, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error validando sesión");
            return;
        }

        req.setAttribute("usuarioActual", usuario);

        if (!Permisos.permitido(usuario.getRol(), req.getMethod(), ruta, req.getParameter("accion"))) {
            if (esApi(ruta)) {
                responderJson(res, HttpServletResponse.SC_FORBIDDEN, "No tiene permiso para este recurso");
            } else {
                res.sendError(HttpServletResponse.SC_FORBIDDEN);
            }
            return;
        }

        res.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        res.setHeader("Pragma", "no-cache");

        chain.doFilter(rq, rs);
    }

    private boolean esPublica(String ruta) {
        return ruta.equals("/login")
                || ruta.equals("/logout")
                || ruta.equals("/api/login")
                || ruta.startsWith("/assets/")
                || ruta.equals("/favicon.ico");
    }

    private boolean esApi(String ruta) {
        return ruta.startsWith("/api/");
    }

    private void noAutenticado(HttpServletRequest req, HttpServletResponse res, String ruta, String motivo)
            throws IOException {
        if (esApi(ruta)) {
            responderJson(res, HttpServletResponse.SC_UNAUTHORIZED, "Token " + motivo);
        } else {
            res.sendRedirect(req.getContextPath() + "/login?motivo=" + motivo);
        }
    }

    private void responderJson(HttpServletResponse res, int estado, String mensaje) throws IOException {
        res.setStatus(estado);
        res.setContentType("application/json;charset=UTF-8");
        res.getWriter().write("{\"error\":\"" + mensaje.replace("\"", "\\\"") + "\"}");
    }
}
