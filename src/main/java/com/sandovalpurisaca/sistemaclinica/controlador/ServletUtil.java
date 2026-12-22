package com.sandovalpurisaca.sistemaclinica.controlador;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.List;

/**
 * Utilidades compartidas para los servlets del sistema.
 */
public final class ServletUtil {

    private ServletUtil() {
    }

    public static String texto(HttpServletRequest request, String nombre) {
        String valor = request.getParameter(nombre);
        return valor == null ? "" : valor.trim();
    }

    public static Long enteroLargo(HttpServletRequest request, String nombre) {
        String valor = texto(request, nombre);
        if (valor.isEmpty()) {
            return null;
        }
        try {
            return Long.parseLong(valor);
        } catch (NumberFormatException e) {
            return null;
        }
    }

    public static Integer entero(HttpServletRequest request, String nombre) {
        String valor = texto(request, nombre);
        if (valor.isEmpty()) {
            return null;
        }
        try {
            return Integer.parseInt(valor);
        } catch (NumberFormatException e) {
            return null;
        }
    }

    public static LocalDate fecha(HttpServletRequest request, String nombre, LocalDate predeterminada) {
        try {
            return LocalDate.parse(texto(request, nombre));
        } catch (DateTimeParseException e) {
            return predeterminada;
        }
    }

    public static void validarRequerido(List<String> errores, String etiqueta, String valor, int maximo) {
        if (valor == null || valor.isEmpty()) {
            errores.add(etiqueta + " es obligatorio.");
        } else {
            validarLongitud(errores, etiqueta, valor, maximo);
        }
    }

    public static void validarLongitud(List<String> errores, String etiqueta, String valor, int maximo) {
        if (valor != null && valor.length() > maximo) {
            errores.add(etiqueta + " no debe superar " + maximo + " caracteres.");
        }
    }

    public static void guardarMensajeFlash(HttpServletRequest request, String tipo, String mensaje) {
        request.getSession().setAttribute(tipo, mensaje);
    }

    public static void moverMensajeFlash(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return;
        }
        for (String tipo : new String[]{"mensaje", "error"}) {
            Object valor = session.getAttribute(tipo);
            if (valor != null) {
                request.setAttribute(tipo, valor);
                session.removeAttribute(tipo);
            }
        }
    }
}
