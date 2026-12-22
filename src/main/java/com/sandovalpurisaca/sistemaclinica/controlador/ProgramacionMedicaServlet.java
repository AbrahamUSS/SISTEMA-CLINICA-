package com.sandovalpurisaca.sistemaclinica.controlador;

import com.sandovalpurisaca.sistemaclinica.dao.ConsultorioDAO;
import com.sandovalpurisaca.sistemaclinica.dao.EspecialidadDAO;
import com.sandovalpurisaca.sistemaclinica.dao.MedicoAsignacionDAO;
import com.sandovalpurisaca.sistemaclinica.dao.MedicoDAO;
import com.sandovalpurisaca.sistemaclinica.dao.ProgramacionMedicaDAO;
import com.sandovalpurisaca.sistemaclinica.dao.SucursalDAO;
import com.sandovalpurisaca.sistemaclinica.dao.impl.MedicoDAOImpl;
import com.sandovalpurisaca.sistemaclinica.modelo.BloqueoHorario;
import com.sandovalpurisaca.sistemaclinica.modelo.ProgramacionMedica;
import com.sandovalpurisaca.sistemaclinica.seguridad.UsuarioSesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.time.LocalDate;
import java.time.LocalTime;

@WebServlet("/programaciones")
public class ProgramacionMedicaServlet extends HttpServlet {

    private static final String VISTA_LISTAR = "/WEB-INF/views/programacion/listar.jsp";
    private static final String VISTA_BLOQUEOS = "/WEB-INF/views/programacion/bloqueos.jsp";

    private final ProgramacionMedicaDAO dao = new ProgramacionMedicaDAO();
    private final ConsultorioDAO consultorioDAO = new ConsultorioDAO();
    private final MedicoAsignacionDAO asignacionDAO = new MedicoAsignacionDAO();
    private final SucursalDAO sucursalDAO = new SucursalDAO();
    private final EspecialidadDAO especialidadDAO = new EspecialidadDAO();
    private final MedicoDAO medicoDAO = new MedicoDAOImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String accion = ServletUtil.texto(req, "accion");
        if ("bloqueos".equals(accion)) {
            verBloqueos(req, res);
            return;
        }
        listar(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = ServletUtil.texto(req, "accion");
        switch (accion) {
            case "guardar" -> guardarManual(req);
            case "crearConsultorio" -> crearConsultorio(req);
            case "asignarConsultorio" -> asignarConsultorio(req);
            case "generar" -> generarDesdeHorarios(req);
            case "eliminar" -> eliminar(req);
            case "agregarBloqueo" -> {
                agregarBloqueo(req, res);
                return;
            }
            case "eliminarBloqueo" -> {
                eliminarBloqueo(req, res);
                return;
            }
        }
        res.sendRedirect(req.getContextPath() + "/programaciones");
    }

    private void listar(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        String desdeStr = ServletUtil.texto(req, "desde");
        String hastaStr = ServletUtil.texto(req, "hasta");
        LocalDate desde = desdeStr.isEmpty() ? LocalDate.now() : LocalDate.parse(desdeStr);
        LocalDate hasta = hastaStr.isEmpty() ? desde.plusDays(30) : LocalDate.parse(hastaStr);
        Long idSucursal = ServletUtil.enteroLargo(req, "idSucursal");
        Long idEspecialidad = ServletUtil.enteroLargo(req, "idEspecialidad");
        Long idMedico = ServletUtil.enteroLargo(req, "idMedico");

        try {
            req.setAttribute("programaciones", dao.listar(desde, hasta, idSucursal, idEspecialidad, idMedico));
            req.setAttribute("asignaciones", asignacionDAO.listar(null, null));
            req.setAttribute("sucursales", sucursalDAO.listar());
            UsuarioSesion usuario = (UsuarioSesion) req.getAttribute("usuarioActual");
            if (usuario.isAdmin()) {
                req.setAttribute("consultorios", consultorioDAO.listar());
            }
            req.setAttribute("especialidades", especialidadDAO.listar());
            req.setAttribute("medicos", medicoDAO.listar());
            req.setAttribute("desde", desde);
            req.setAttribute("hasta", hasta);
            req.setAttribute("filtroSucursal", idSucursal);
            req.setAttribute("filtroEspecialidad", idEspecialidad);
            req.setAttribute("filtroMedico", idMedico);
        } catch (SQLException e) {
            req.setAttribute("error", "No se pudo cargar la programación médica: " + e.getMessage());
        }
        req.getRequestDispatcher(VISTA_LISTAR).forward(req, res);
    }

    private void crearConsultorio(HttpServletRequest req) {
        Long sucursal = ServletUtil.enteroLargo(req, "sucursalConsultorio");
        String nombre = ServletUtil.texto(req, "nombreConsultorio");
        if (sucursal == null || nombre.isEmpty() || nombre.length() > 80) {
            ServletUtil.guardarMensajeFlash(req, "error", "Indica la sucursal y un nombre de hasta 80 caracteres.");
            return;
        }
        try {
            consultorioDAO.crear(sucursal, nombre);
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Consultorio creado.");
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo crear el consultorio. Verifica la sucursal y que el nombre esté disponible.");
        }
    }

    private void asignarConsultorio(HttpServletRequest req) {
        Long turno = ServletUtil.enteroLargo(req, "id");
        Long consultorio = ServletUtil.enteroLargo(req, "idConsultorio");
        if (turno == null) {
            return;
        }
        try {
            if (consultorioDAO.asignar(turno, consultorio)) {
                ServletUtil.guardarMensajeFlash(req, "mensaje", consultorio == null
                        ? "Se quitó el consultorio del turno." : "Consultorio asignado.");
            } else {
                ServletUtil.guardarMensajeFlash(req, "error", "El consultorio debe pertenecer a la sede del turno y estar libre durante todo el horario.");
            }
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo actualizar el consultorio del turno.");
        }
    }

    private void guardarManual(HttpServletRequest req) {
        Long idAsignacion = ServletUtil.enteroLargo(req, "idAsignacion");
        String fechaStr = ServletUtil.texto(req, "fecha");
        String inicioStr = ServletUtil.texto(req, "horaInicio");
        String finStr = ServletUtil.texto(req, "horaFin");
        Integer duracion = ServletUtil.entero(req, "duracionCitaMinutos");

        if (idAsignacion == null || fechaStr.isEmpty() || inicioStr.isEmpty()
                || finStr.isEmpty() || duracion == null) {
            ServletUtil.guardarMensajeFlash(req, "error", "Complete todos los campos de la programación.");
            return;
        }
        try {
            LocalTime inicio = LocalTime.parse(inicioStr);
            LocalTime fin = LocalTime.parse(finStr);
            if (!inicio.isBefore(fin)) {
                ServletUtil.guardarMensajeFlash(req, "error", "La hora de inicio debe ser menor a la hora de fin.");
                return;
            }
            if (duracion < 5 || duracion > 480) {
                ServletUtil.guardarMensajeFlash(req, "error", "La duración de cita debe estar entre 5 y 480 minutos.");
                return;
            }
            ProgramacionMedica pm = new ProgramacionMedica();
            pm.setIdAsignacion(idAsignacion);
            pm.setIdHorario(null); // jornada extraordinaria
            pm.setFecha(LocalDate.parse(fechaStr));
            pm.setHoraInicio(inicio);
            pm.setHoraFin(fin);
            pm.setDuracionCitaMinutos(duracion);
            dao.insertar(pm);
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Turno médico registrado correctamente.");
        } catch (SQLIntegrityConstraintViolationException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "Ya existe una programación para esa asignación, fecha y hora.");
        } catch (Exception e) {
            ServletUtil.guardarMensajeFlash(req, "error", "Error al guardar programación: " + e.getMessage());
        }
    }

    private void generarDesdeHorarios(HttpServletRequest req) {
        String desdeStr = ServletUtil.texto(req, "genDesde");
        String hastaStr = ServletUtil.texto(req, "genHasta");
        Integer duracion = ServletUtil.entero(req, "genDuracion");
        Long idAsignacion = ServletUtil.enteroLargo(req, "genIdAsignacion");

        if (desdeStr.isEmpty() || hastaStr.isEmpty() || duracion == null) {
            ServletUtil.guardarMensajeFlash(req, "error", "Indique fecha desde, hasta y duración para generar turnos.");
            return;
        }
        try {
            LocalDate desde = LocalDate.parse(desdeStr);
            LocalDate hasta = LocalDate.parse(hastaStr);
            if (hasta.isBefore(desde) || hasta.isAfter(desde.plusDays(90))) {
                ServletUtil.guardarMensajeFlash(req, "error", "El rango de generación debe ser válido y máximo de 90 días.");
                return;
            }
            int creadas = dao.generarDesdeHorarios(desde, hasta, duracion, idAsignacion);
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Se generaron " + creadas + " turnos médicos desde los horarios vigentes.");
        } catch (Exception e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo generar la programación: " + e.getMessage());
        }
    }

    private void eliminar(HttpServletRequest req) {
        Long id = ServletUtil.enteroLargo(req, "id");
        if (id == null || id <= 0) {
            return;
        }
        try {
            dao.eliminar(id);
            ServletUtil.guardarMensajeFlash(req, "mensaje", "Turno eliminado correctamente.");
        } catch (SQLIntegrityConstraintViolationException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se puede eliminar porque tiene citas o bloqueos registrados.");
        } catch (SQLException e) {
            ServletUtil.guardarMensajeFlash(req, "error", "No se pudo eliminar el turno: " + e.getMessage());
        }
    }

    private void verBloqueos(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        ServletUtil.moverMensajeFlash(req);
        Long id = ServletUtil.enteroLargo(req, "id");
        if (id == null || id <= 0) {
            res.sendRedirect(req.getContextPath() + "/programaciones");
            return;
        }
        try {
            ProgramacionMedica pm = dao.obtenerPorId(id);
            if (pm == null) {
                ServletUtil.guardarMensajeFlash(req, "error", "La programación solicitada no existe.");
                res.sendRedirect(req.getContextPath() + "/programaciones");
                return;
            }
            req.setAttribute("programacion", pm);
            req.setAttribute("bloqueos", dao.listarBloqueos(id));
        } catch (SQLException e) {
            req.setAttribute("error", "No se pudieron cargar los bloqueos: " + e.getMessage());
        }
        req.getRequestDispatcher(VISTA_BLOQUEOS).forward(req, res);
    }

    private void agregarBloqueo(HttpServletRequest req, HttpServletResponse res) throws IOException {
        Long idProgramacion = ServletUtil.enteroLargo(req, "idProgramacion");
        String inicioStr = ServletUtil.texto(req, "horaInicio");
        String finStr = ServletUtil.texto(req, "horaFin");
        String motivo = ServletUtil.texto(req, "motivo");

        if (idProgramacion == null) {
            res.sendRedirect(req.getContextPath() + "/programaciones");
            return;
        }
        try {
            ProgramacionMedica pm = dao.obtenerPorId(idProgramacion);
            LocalTime inicio = LocalTime.parse(inicioStr);
            LocalTime fin = LocalTime.parse(finStr);
            if (!inicio.isBefore(fin) || inicio.isBefore(pm.getHoraInicio()) || fin.isAfter(pm.getHoraFin())) {
                ServletUtil.guardarMensajeFlash(req, "error", "El bloqueo debe estar dentro del horario del turno.");
            } else if (motivo.isEmpty()) {
                ServletUtil.guardarMensajeFlash(req, "error", "Debe indicar el motivo del bloqueo.");
            } else {
                BloqueoHorario b = new BloqueoHorario();
                b.setIdProgramacion(idProgramacion);
                b.setHoraInicio(inicio);
                b.setHoraFin(fin);
                b.setMotivo(motivo);
                dao.insertarBloqueo(b);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Bloqueo de horario registrado.");
            }
        } catch (Exception e) {
            ServletUtil.guardarMensajeFlash(req, "error", "Error al registrar bloqueo: " + e.getMessage());
        }
        res.sendRedirect(req.getContextPath() + "/programaciones?accion=bloqueos&id=" + idProgramacion);
    }

    private void eliminarBloqueo(HttpServletRequest req, HttpServletResponse res) throws IOException {
        Long idProgramacion = ServletUtil.enteroLargo(req, "idProgramacion");
        Long idBloqueo = ServletUtil.enteroLargo(req, "idBloqueo");
        if (idBloqueo != null && idBloqueo > 0) {
            try {
                dao.eliminarBloqueo(idBloqueo);
                ServletUtil.guardarMensajeFlash(req, "mensaje", "Bloqueo eliminado.");
            } catch (SQLException e) {
                ServletUtil.guardarMensajeFlash(req, "error", "No se pudo eliminar el bloqueo: " + e.getMessage());
            }
        }
        res.sendRedirect(req.getContextPath() + "/programaciones?accion=bloqueos&id=" + idProgramacion);
    }
}
