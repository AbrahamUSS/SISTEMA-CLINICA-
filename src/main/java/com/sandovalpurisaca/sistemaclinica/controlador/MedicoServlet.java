package com.sandovalpurisaca.sistemaclinica.controlador;

import com.sandovalpurisaca.sistemaclinica.dao.MedicoDAO;
import com.sandovalpurisaca.sistemaclinica.dao.impl.MedicoDAOImpl;
import com.sandovalpurisaca.sistemaclinica.modelo.Medico;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

@WebServlet("/medicos")
public class MedicoServlet extends HttpServlet {

    private static final String VISTA_LISTAR = "/WEB-INF/views/medico/listar.jsp";
    private static final String VISTA_FORMULARIO = "/WEB-INF/views/medico/formulario.jsp";

    private final MedicoDAO medicoDAO = new MedicoDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accion = request.getParameter("accion");
        if (accion == null) {
            accion = "listar";
        }

        switch (accion) {
            case "nuevo" -> mostrarFormulario(request, response, new Medico(), null);
            case "editar" -> editar(request, response);
            default -> listar(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");

        if ("guardar".equals(accion)) {
            guardar(request, response);
        } else if ("eliminar".equals(accion)) {
            eliminar(request, response);
        } else {
            redirigirAlListado(request, response);
        }
    }

    private void listar(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        moverMensajeFlash(request);
        try {
            request.setAttribute("medicos", medicoDAO.listar());
        } catch (SQLException e) {
            request.setAttribute("error", "No se pudo cargar el listado de médicos: " + e.getMessage());
        }
        request.getRequestDispatcher(VISTA_LISTAR).forward(request, response);
    }

    private void editar(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            long id = Long.parseLong(texto(request, "id"));
            if (id <= 0) {
                throw new NumberFormatException();
            }
            Medico medico = medicoDAO.obtenerPorId(id);
            if (medico == null) {
                guardarMensajeFlash(request, "error", "El médico solicitado no existe.");
                redirigirAlListado(request, response);
                return;
            }
            mostrarFormulario(request, response, medico, null);
        } catch (NumberFormatException e) {
            guardarMensajeFlash(request, "error", "El identificador del médico no es válido.");
            redirigirAlListado(request, response);
        } catch (SQLException e) {
            guardarMensajeFlash(request, "error", "No se pudo obtener el médico: " + e.getMessage());
            redirigirAlListado(request, response);
        }
    }

    private void guardar(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<String> errores = new ArrayList<>();
        Medico medico = leerFormulario(request, errores);

        if (!errores.isEmpty()) {
            mostrarFormulario(request, response, medico, errores);
            return;
        }

        try {
            if (medico.getIdMedico() > 0) {
                medicoDAO.actualizar(medico);
                guardarMensajeFlash(request, "mensaje", "Médico actualizado correctamente.");
            } else {
                medicoDAO.insertar(medico);
                guardarMensajeFlash(request, "mensaje", "Médico registrado correctamente.");
            }
            redirigirAlListado(request, response);
        } catch (SQLIntegrityConstraintViolationException e) {
            errores.add("Ya existe un médico con ese documento o número de colegiatura.");
            mostrarFormulario(request, response, medico, errores);
        } catch (SQLException e) {
            errores.add("No se pudo guardar el médico: " + e.getMessage());
            mostrarFormulario(request, response, medico, errores);
        }
    }

    private void eliminar(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            long id = Long.parseLong(texto(request, "id"));
            if (id <= 0) {
                throw new NumberFormatException();
            }
            medicoDAO.eliminar(id);
            guardarMensajeFlash(request, "mensaje", "Médico eliminado correctamente.");
        } catch (NumberFormatException e) {
            guardarMensajeFlash(request, "error", "El identificador del médico no es válido.");
        } catch (SQLException e) {
            guardarMensajeFlash(request, "error", "No se pudo eliminar el médico: " + e.getMessage());
        }
        redirigirAlListado(request, response);
    }

    private void mostrarFormulario(HttpServletRequest request, HttpServletResponse response,
                                   Medico medico, List<String> errores)
            throws ServletException, IOException {
        request.setAttribute("medico", medico);
        request.setAttribute("errores", errores);
        request.getRequestDispatcher(VISTA_FORMULARIO).forward(request, response);
    }

    private Medico leerFormulario(HttpServletRequest request, List<String> errores) {
        Medico medico = new Medico();
        String id = texto(request, "idMedico");
        if (!id.isEmpty()) {
            try {
                medico.setIdMedico(Long.parseLong(id));
                if (medico.getIdMedico() <= 0) {
                    errores.add("El identificador del médico no es válido.");
                }
            } catch (NumberFormatException e) {
                errores.add("El identificador del médico no es válido.");
            }
        }

        medico.setTipoDocumento(texto(request, "tipoDocumento"));
        medico.setNumeroDocumento(texto(request, "numeroDocumento"));
        medico.setNombres(texto(request, "nombres"));
        medico.setApellidoPaterno(texto(request, "apellidoPaterno"));
        medico.setApellidoMaterno(texto(request, "apellidoMaterno"));
        medico.setNumeroColegiatura(texto(request, "numeroColegiatura"));
        medico.setTelefonos(lineas(texto(request, "telefonos")));
        medico.setCorreos(lineas(texto(request, "correos")));

        validarRequerido(errores, "El tipo de documento", medico.getTipoDocumento(), 15);
        validarRequerido(errores, "El número de documento", medico.getNumeroDocumento(), 30);
        validarRequerido(errores, "Los nombres", medico.getNombres(), 100);
        validarRequerido(errores, "El apellido paterno", medico.getApellidoPaterno(), 80);
        validarLongitud(errores, "El apellido materno", medico.getApellidoMaterno(), 80);
        validarRequerido(errores, "El número de colegiatura", medico.getNumeroColegiatura(), 40);

        return medico;
    }

    private void validarRequerido(List<String> errores, String etiqueta, String valor, int maximo) {
        if (valor == null || valor.isEmpty()) {
            errores.add(etiqueta + " es obligatorio.");
        } else {
            validarLongitud(errores, etiqueta, valor, maximo);
        }
    }

    private void validarLongitud(List<String> errores, String etiqueta, String valor, int maximo) {
        if (valor != null && valor.length() > maximo) {
            errores.add(etiqueta + " no debe superar " + maximo + " caracteres.");
        }
    }

    private List<String> lineas(String valor) {
        if (valor.isBlank()) {
            return null;
        }
        return Arrays.stream(valor.split("\\R"))
                .map(String::trim)
                .filter(linea -> !linea.isEmpty())
                .toList();
    }

    private String texto(HttpServletRequest request, String nombre) {
        String valor = request.getParameter(nombre);
        return valor == null ? "" : valor.trim();
    }

    private void guardarMensajeFlash(HttpServletRequest request, String tipo, String mensaje) {
        request.getSession().setAttribute(tipo, mensaje);
    }

    private void moverMensajeFlash(HttpServletRequest request) {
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

    private void redirigirAlListado(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.sendRedirect(request.getContextPath() + "/medicos");
    }
}
