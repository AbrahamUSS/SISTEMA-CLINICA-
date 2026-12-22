package com.sandovalpurisaca.sistemaclinica.seguridad;

import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

public final class CookieUtil {

    public static final String COOKIE_NOMBRE = "JWT_TOKEN";

    private CookieUtil() {
    }

    public static void guardar(HttpServletRequest req, HttpServletResponse res, String token, int maxAgeSegundos) {
        Cookie cookie = baseCookie(req);
        cookie.setValue(token);
        cookie.setMaxAge(maxAgeSegundos);
        res.addCookie(cookie);
    }

    public static String leerToken(HttpServletRequest req) {
        // 1) Cabecera Authorization: Bearer <token>
        String auth = req.getHeader("Authorization");
        if (auth != null && auth.startsWith("Bearer ")) {
            String token = auth.substring(7).trim();
            if (!token.isEmpty()) return token;
        }
        // 2) Cookie
        Cookie[] cookies = req.getCookies();
        if (cookies == null) return null;
        for (Cookie c : cookies) {
            if (COOKIE_NOMBRE.equals(c.getName())) {
                String v = c.getValue();
                return (v == null || v.isBlank()) ? null : v;
            }
        }
        return null;
    }

    public static void eliminar(HttpServletRequest req, HttpServletResponse res) {
        Cookie cookie = baseCookie(req);
        cookie.setValue("");
        cookie.setMaxAge(0);
        res.addCookie(cookie);
    }

    private static Cookie baseCookie(HttpServletRequest req) {
        Cookie cookie = new Cookie(COOKIE_NOMBRE, "");
        cookie.setHttpOnly(true);
        cookie.setAttribute("SameSite", "Lax");
        cookie.setSecure(JwtUtil.isCookieSegura() || req.isSecure());
        cookie.setPath(req.getContextPath().isEmpty() ? "/" : req.getContextPath());
        return cookie;
    }
}
