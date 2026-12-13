package com.sandovalpurisaca.sistemaclinica.seguridad;

import com.sandovalpurisaca.sistemaclinica.dao.TokenSesionDAO;
import com.sandovalpurisaca.sistemaclinica.dao.UsuarioDAO;
import com.sandovalpurisaca.sistemaclinica.modelo.TokenSesion;
import com.sandovalpurisaca.sistemaclinica.modelo.Usuario;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.ExpiredJwtException;
import io.jsonwebtoken.JwtException;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.SQLException;
import java.time.LocalDateTime;
import java.time.ZoneId;

public class AutenticacionServicio {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();
    private final TokenSesionDAO tokenDAO = new TokenSesionDAO();

    public JwtUtil.TokenGenerado iniciarSesion(String username, String contrasena, String ip, String agente) {
        if (vacio(username) || vacio(contrasena)) {
            throw new AutenticacionException("Ingrese usuario y contraseña.");
        }
        try {
            Usuario u = usuarioDAO.buscarParaLogin(username.trim());
            if (u == null || !contrasenaCorrecta(contrasena, u.getPasswordHash())) {
                throw new AutenticacionException("Usuario o contraseña incorrectos.");
            }
            if (!u.isActivo()) {
                throw new AutenticacionException("El usuario está deshabilitado.");
            }

            JwtUtil.TokenGenerado tg = JwtUtil.generar(u);

            TokenSesion ts = new TokenSesion();
            ts.setUsuario(u);
            ts.setJti(tg.jti());
            ts.setFechaEmision(LocalDateTime.ofInstant(tg.emision(), ZoneId.systemDefault()));
            ts.setFechaExpiracion(LocalDateTime.ofInstant(tg.expiracion(), ZoneId.systemDefault()));
            ts.setIp(ip);
            ts.setAgenteUsuario(agente);
            tokenDAO.registrar(ts);

            usuarioDAO.registrarAcceso(u.getIdUsuario());
            return tg;
        } catch (SQLException e) {
            throw new AutenticacionException("Error de autenticación: " + e.getMessage(), e);
        }
    }

    public void cerrarSesion(String token, boolean todas) {
        if (vacio(token)) return;
        UsuarioSesion us;
        try {
            us = JwtUtil.validar(token);
        } catch (ExpiredJwtException e) {
            Claims c = e.getClaims();
            us = JwtUtil.aUsuarioSesion(c);
        } catch (JwtException | IllegalArgumentException e) {
            return;
        }
        try {
            if (todas && us.getId() != null) {
                tokenDAO.revocarTodas(us.getId());
            } else {
                tokenDAO.revocar(us.getJti());
            }
        } catch (SQLException e) {
            System.err.println("No se pudo revocar token: " + e.getMessage());
        }
    }

    private boolean contrasenaCorrecta(String plana, String hash) {
        try {
            return hash != null && BCrypt.checkpw(plana, hash);
        } catch (IllegalArgumentException e) {
            System.err.println("La contraseña en BD no es un hash BCrypt válido");
            return false;
        }
    }

    private boolean vacio(String s) {
        return s == null || s.isBlank();
    }

    public static class AutenticacionException extends RuntimeException {
        public AutenticacionException(String mensaje) {
            super(mensaje);
        }

        public AutenticacionException(String mensaje, Throwable causa) {
            super(mensaje, causa);
        }
    }
}
