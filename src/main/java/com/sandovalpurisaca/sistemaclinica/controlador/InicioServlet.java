package com.sandovalpurisaca.sistemaclinica.controlador;

import com.sandovalpurisaca.sistemaclinica.dao.CitaMedicaDAO;
import com.sandovalpurisaca.sistemaclinica.dao.SucursalDAO;
import com.sandovalpurisaca.sistemaclinica.dao.UsuarioDAO;
import com.sandovalpurisaca.sistemaclinica.seguridad.UsuarioSesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;

@WebServlet("/inicio")
public class InicioServlet extends HttpServlet {

    private final CitaMedicaDAO citaDAO = new CitaMedicaDAO();
    private final SucursalDAO sucursalDAO = new SucursalDAO();
    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        UsuarioSesion usuario = (UsuarioSesion) req.getAttribute("usuarioActual");
        boolean mostrarReporte = usuario.isRecepcionista() && "reportes".equals(req.getParameter("accion"));
        if (!usuario.isAdmin() && !mostrarReporte) {
            res.sendRedirect(req.getContextPath() + "/citas");
            return;
        }
        LocalDate hoy = LocalDate.now();
        LocalDate desde = ServletUtil.fecha(req, "desde", hoy.minusDays(6));
        LocalDate hasta = ServletUtil.fecha(req, "hasta", hoy);
        Long sucursal = ServletUtil.enteroLargo(req, "idSucursal");
        req.setAttribute("desde", desde);
        req.setAttribute("hasta", hasta);
        req.setAttribute("filtroSucursal", sucursal);
        req.setAttribute("reporteRecepcion", mostrarReporte);
        try {
            req.setAttribute("sucursales", sucursalDAO.listar());
            if (usuario.isAdmin()) {
                req.setAttribute("usuariosVisibles", usuarioDAO.listar().stream().limit(5).toList());
            }
            if (hasta.isBefore(desde)) {
                req.setAttribute("error", "La fecha final debe ser igual o posterior a la fecha inicial.");
            } else {
                var resumen = citaDAO.resumenPorSucursal(desde, hasta, sucursal);
                req.setAttribute("resumen", resumen);
                for (String metrica : new String[]{"total", "atendidas", "ausencias", "canceladas"}) {
                    req.setAttribute(metrica, resumen.stream().mapToInt(sede -> (int) sede.get(metrica)).sum());
                }
            }
        } catch (SQLException e) {
            getServletContext().log("Error al cargar el resumen", e);
            req.setAttribute("error", "No se pudo consultar el resumen de la clínica.");
        }
        req.getRequestDispatcher("/WEB-INF/views/inicio/admin.jsp").forward(req, res);
    }
}
