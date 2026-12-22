package com.sandovalpurisaca.sistemaclinica.seguridad;

import com.sandovalpurisaca.sistemaclinica.modelo.TipoUsuario;

/**
 * Qué puede hacer cada rol. El rol se lee del claim "rol" del JWT.
 */
public final class Permisos {

    private Permisos() {
    }

    public static boolean permitido(String rol, String metodo, String ruta, String accion) {
        if (TipoUsuario.ADMINISTRADOR.equals(rol)) {
            return permitidoAdministrador(metodo, ruta, accion);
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

    private static boolean permitidoAdministrador(String metodo, String ruta, String accion) {
        return switch (ruta) {
            case "/pacientes" -> permitidoGestionPacientes(metodo, accion);
            case "/citas" -> permitidoGestionReservas(metodo, accion);
            case "/usuarios", "/medicos", "/clinicas", "/sucursales", "/especialidades",
                 "/asignaciones", "/horarios", "/programaciones", "/TestJPA.jsp", "/TestConexion.jsp" -> true;
            default -> permitidoInicioYApi(metodo, ruta);
        };
    }

    private static boolean permitidoRecepcion(String metodo, String ruta, String accion) {
        return switch (ruta) {
            case "/pacientes" -> permitidoGestionPacientes(metodo, accion);
            case "/citas" -> permitidoGestionReservas(metodo, accion)
                    || ("POST".equalsIgnoreCase(metodo) && ("llegada".equals(accion) || "inasistencia".equals(accion)));
            default -> permitidoSoloLecturaCatalogos(metodo, ruta, accion);
        };
    }

    private static boolean permitidoGestionPacientes(String metodo, String accion) {
        if ("POST".equalsIgnoreCase(metodo)) {
            return "guardar".equals(accion);
        }
        return esLectura(metodo) && (esListado(accion) || "nuevo".equals(accion) || "editar".equals(accion));
    }

    private static boolean permitidoGestionReservas(String metodo, String accion) {
        if ("POST".equalsIgnoreCase(metodo)) {
            return "reservar".equals(accion) || "confirmar".equals(accion) || "cancelar".equals(accion)
                    || "reprogramar".equals(accion);
        }
        return esLectura(metodo) && (esListado(accion) || "nueva".equals(accion)
                || "detalle".equals(accion) || "reprogramar".equals(accion));
    }

    private static boolean permitidoMedico(String metodo, String ruta, String accion) {
        if (ruta.equals("/citas")) {
            if ("POST".equalsIgnoreCase(metodo)) {
                return "confirmar".equals(accion) || "cancelar".equals(accion) || "atender".equals(accion);
            }
            return esLectura(metodo) && (esListado(accion) || "detalle".equals(accion));
        }
        if (ruta.equals("/pacientes")) {
            return esLectura(metodo) && esListado(accion);
        }
        return permitidoInicioYApi(metodo, ruta);
    }

    private static boolean esLectura(String metodo) {
        return "GET".equalsIgnoreCase(metodo) || "HEAD".equalsIgnoreCase(metodo);
    }

    private static boolean esListado(String accion) {
        return accion == null || accion.isEmpty() || "listar".equals(accion);
    }

    private static boolean permitidoPaciente(String metodo, String ruta, String accion) {
        if (ruta.equals("/citas")) {
            if ("POST".equalsIgnoreCase(metodo)) {
                return "reservar".equals(accion) || "cancelar".equals(accion);
            }
            return esLectura(metodo) && (esListado(accion) || "nueva".equals(accion) || "detalle".equals(accion));
        }
        return permitidoInicioYApi(metodo, ruta);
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
            return esListado(accion) || "especialidades".equals(accion);
        }
        return permitidoInicioYApi(metodo, ruta);
    }

    private static boolean permitidoInicioYApi(String metodo, String ruta) {
        if (ruta.startsWith("/api/")) {
            return "GET".equalsIgnoreCase(metodo) || ruta.equals("/api/logout");
        }
        return ruta.equals("/") || ruta.equals("/index.jsp") || ruta.equals("/inicio") || ruta.startsWith("/assets/");
    }
}
