package com.sandovalpurisaca.sistemaclinica.dao;

import com.sandovalpurisaca.sistemaclinica.config.Conexion;
import com.sandovalpurisaca.sistemaclinica.modelo.Sucursal;
import com.sandovalpurisaca.sistemaclinica.modelo.SucursalEspecialidad;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class SucursalDAO {

    public List<Sucursal> listar() throws SQLException {
        String sql = "SELECT s.id_sucursal, s.id_clinica, c.nombre AS nombre_clinica, s.nombre, "
                + "s.direccion, s.distrito, s.provincia, s.departamento, s.telefono, s.correo "
                + "FROM Sucursal s INNER JOIN Clinica c ON c.id_clinica = s.id_clinica "
                + "ORDER BY c.nombre, s.nombre";
        List<Sucursal> lista = new ArrayList<>();
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(mapear(rs));
            }
        }
        return lista;
    }

    public Sucursal obtenerPorId(long id) throws SQLException {
        String sql = "SELECT s.id_sucursal, s.id_clinica, c.nombre AS nombre_clinica, s.nombre, "
                + "s.direccion, s.distrito, s.provincia, s.departamento, s.telefono, s.correo "
                + "FROM Sucursal s INNER JOIN Clinica c ON c.id_clinica = s.id_clinica "
                + "WHERE s.id_sucursal = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    public void insertar(Sucursal s) throws SQLException {
        String sql = "INSERT INTO Sucursal (id_clinica, nombre, direccion, distrito, provincia, departamento, telefono, correo) "
                + "VALUES (?, ?, ?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''))";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, s.getIdClinica());
            ps.setString(2, s.getNombre());
            ps.setString(3, s.getDireccion());
            ps.setString(4, s.getDistrito());
            ps.setString(5, s.getProvincia());
            ps.setString(6, s.getDepartamento());
            ps.setString(7, s.getTelefono());
            ps.setString(8, s.getCorreo());
            ps.executeUpdate();
        }
    }

    public void actualizar(Sucursal s) throws SQLException {
        String sql = "UPDATE Sucursal SET id_clinica = ?, nombre = ?, direccion = ?, "
                + "distrito = NULLIF(?, ''), provincia = NULLIF(?, ''), departamento = NULLIF(?, ''), "
                + "telefono = NULLIF(?, ''), correo = NULLIF(?, '') "
                + "WHERE id_sucursal = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, s.getIdClinica());
            ps.setString(2, s.getNombre());
            ps.setString(3, s.getDireccion());
            ps.setString(4, s.getDistrito());
            ps.setString(5, s.getProvincia());
            ps.setString(6, s.getDepartamento());
            ps.setString(7, s.getTelefono());
            ps.setString(8, s.getCorreo());
            ps.setLong(9, s.getIdSucursal());
            ps.executeUpdate();
        }
    }

    public void eliminar(long id) throws SQLException {
        String sql = "DELETE FROM Sucursal WHERE id_sucursal = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, id);
            ps.executeUpdate();
        }
    }

    public List<SucursalEspecialidad> listarEspecialidadesDeSucursal(long idSucursal) throws SQLException {
        String sql = "SELECT se.id_sucursal_especialidad, se.id_sucursal, se.id_especialidad, "
                + "s.nombre AS nombre_sucursal, e.nombre AS nombre_especialidad "
                + "FROM SucursalEspecialidad se "
                + "INNER JOIN Sucursal s ON s.id_sucursal = se.id_sucursal "
                + "INNER JOIN Especialidad e ON e.id_especialidad = se.id_especialidad "
                + "WHERE se.id_sucursal = ? ORDER BY e.nombre";
        List<SucursalEspecialidad> lista = new ArrayList<>();
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idSucursal);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapearSE(rs));
                }
            }
        }
        return lista;
    }

    public List<SucursalEspecialidad> listarTodasSucursalEspecialidad() throws SQLException {
        String sql = "SELECT se.id_sucursal_especialidad, se.id_sucursal, se.id_especialidad, "
                + "s.nombre AS nombre_sucursal, e.nombre AS nombre_especialidad "
                + "FROM SucursalEspecialidad se "
                + "INNER JOIN Sucursal s ON s.id_sucursal = se.id_sucursal "
                + "INNER JOIN Especialidad e ON e.id_especialidad = se.id_especialidad "
                + "ORDER BY s.nombre, e.nombre";
        List<SucursalEspecialidad> lista = new ArrayList<>();
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(mapearSE(rs));
            }
        }
        return lista;
    }

    public void agregarEspecialidad(long idSucursal, long idEspecialidad) throws SQLException {
        String sql = "INSERT INTO SucursalEspecialidad (id_sucursal, id_especialidad) VALUES (?, ?)";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idSucursal);
            ps.setLong(2, idEspecialidad);
            ps.executeUpdate();
        }
    }

    public void quitarEspecialidad(long idSucursalEspecialidad) throws SQLException {
        String sql = "DELETE FROM SucursalEspecialidad WHERE id_sucursal_especialidad = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, idSucursalEspecialidad);
            ps.executeUpdate();
        }
    }

    private Sucursal mapear(ResultSet rs) throws SQLException {
        Sucursal s = new Sucursal();
        s.setIdSucursal(rs.getLong("id_sucursal"));
        s.setIdClinica(rs.getLong("id_clinica"));
        s.setNombreClinica(rs.getString("nombre_clinica"));
        s.setNombre(rs.getString("nombre"));
        s.setDireccion(rs.getString("direccion"));
        s.setDistrito(rs.getString("distrito"));
        s.setProvincia(rs.getString("provincia"));
        s.setDepartamento(rs.getString("departamento"));
        s.setTelefono(rs.getString("telefono"));
        s.setCorreo(rs.getString("correo"));
        return s;
    }

    private SucursalEspecialidad mapearSE(ResultSet rs) throws SQLException {
        SucursalEspecialidad se = new SucursalEspecialidad();
        se.setIdSucursalEspecialidad(rs.getLong("id_sucursal_especialidad"));
        se.setIdSucursal(rs.getLong("id_sucursal"));
        se.setIdEspecialidad(rs.getLong("id_especialidad"));
        se.setNombreSucursal(rs.getString("nombre_sucursal"));
        se.setNombreEspecialidad(rs.getString("nombre_especialidad"));
        return se;
    }
}
