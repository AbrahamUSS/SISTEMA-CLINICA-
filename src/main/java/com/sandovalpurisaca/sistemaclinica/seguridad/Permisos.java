package com.sandovalpurisaca.sistemaclinica.seguridad;

import com.sandovalpurisaca.sistemaclinica.modelo.TipoUsuario;

/**
 * Qué puede hacer cada rol. El rol se lee del claim "rol" del JWT.
 *
 * Adaptado a sistema clínica:
 * - ADMINISTRADOR: acceso total.
 * - MEDICO/RECEPCIONISTA: puede ver médicos, no crear/editar/eliminar.
 * - Otros: solo inicio y perfil.
 */
public final class Permisos {

    private Permisos() {
    }

    public static boolean permitido(String rol, String metodo, String ruta, String accion) {
        if (TipoUsuario.ADMINISTRADOR.equals(rol)) {
            return true;
        }
        if (TipoUsuario.RECEPCIONISTA.equals(rol)) {
            return permitidoRecepcion(metodo, ruta, accion);
        }
        if (TipoUsuario.MEDICO.equals(rol)) {
            return permitidoMedico(metodo, ruta, accion);
        }
        if (TipoUsuario.PACIENTE.equals(rol)) {
            return permitidoPaciente(metodo, ruta, accion);
        }
        return ruta.equals("/") || ruta.equals("/index.jsp") || ruta.equals("/api/perfil");
    }

    private static boolean permitidoRecepcion(String metodo, String ruta, String accion) {
        if (ruta.equals("/pacientes") || ruta.equals("/citas")) {
            return true;
        }
        return permitidoSoloLecturaCatalogos(metodo, ruta, accion);
    }

    private static boolean permitidoMedico(String metodo, String ruta, String accion) {
        if (ruta.equals("/citas")) {
            if ("POST".equalsIgnoreCase(metodo)) {
                return "confirmar".equals(accion) || "cancelar".equals(accion);
            }
            return accion == null || accion.isEmpty() || "listar".equals(accion);
        }
        if (ruta.equals("/pacientes")) {
            return !"POST".equalsIgnoreCase(metodo) && (accion == null || accion.isEmpty() || "listar".equals(accion));
        }
        return permitidoSoloLecturaCatalogos(metodo, ruta, accion);
    }

    private static boolean permitidoPaciente(String metodo, String ruta, String accion) {
        if (ruta.equals("/citas")) {
            if ("POST".equalsIgnoreCase(metodo)) {
                return "reservar".equals(accion) || "cancelar".equals(accion);
            }
            return accion == null || accion.isEmpty() || "listar".equals(accion) || "nueva".equals(accion);
        }
        if (ruta.startsWith("/api/")) {
            return "GET".equalsIgnoreCase(metodo) || ruta.equals("/api/logout");
        }
        return ruta.equals("/") || ruta.equals("/index.jsp") || ruta.startsWith("/assets/");
    }

    private static boolean permitidoSoloLecturaCatalogos(String metodo, String ruta, String accion) {
        if (ruta.equals("/TestJPA.jsp") || ruta.equals("/TestConexion.jsp") || ruta.equals("/usuarios")) {
            return false;
        }
        if (ruta.equals("/medicos") || ruta.equals("/clinicas") || ruta.equals("/sucursales")
                || ruta.equals("/especialidades") || ruta.equals("/asignaciones")
                || ruta.equals("/horarios") || ruta.equals("/programaciones")) {
            if ("POST".equalsIgnoreCase(metodo)) {
                return false;
            }
            return accion == null || accion.isEmpty() || "listar".equals(accion) || "especialidades".equals(accion);
        }
        if (ruta.startsWith("/api/")) {
            return "GET".equalsIgnoreCase(metodo) || ruta.equals("/api/logout");
        }
        return ruta.equals("/") || ruta.equals("/index.jsp") || ruta.startsWith("/assets/");
    }
}
