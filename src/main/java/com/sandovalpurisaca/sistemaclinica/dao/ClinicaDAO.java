package com.sandovalpurisaca.sistemaclinica.dao;

import com.sandovalpurisaca.sistemaclinica.config.Conexion;
import com.sandovalpurisaca.sistemaclinica.modelo.Clinica;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class ClinicaDAO {

    public List<Clinica> listar() throws SQLException {
        String sql = "SELECT id_clinica, nombre, razon_social, ruc, direccion_fiscal, telefono, correo "
                + "FROM Clinica ORDER BY nombre";
        List<Clinica> lista = new ArrayList<>();
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(mapear(rs));
            }
        }
        return lista;
    }

    public Clinica obtenerPorId(long id) throws SQLException {
        String sql = "SELECT id_clinica, nombre, razon_social, ruc, direccion_fiscal, telefono, correo "
                + "FROM Clinica WHERE id_clinica = ?";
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

    public void insertar(Clinica c) throws SQLException {
        String sql = "INSERT INTO Clinica (nombre, razon_social, ruc, direccion_fiscal, telefono, correo) "
                + "VALUES (?, NULLIF(?, ''), ?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''))";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, c.getNombre());
            ps.setString(2, c.getRazonSocial());
            ps.setString(3, c.getRuc());
            ps.setString(4, c.getDireccionFiscal());
            ps.setString(5, c.getTelefono());
            ps.setString(6, c.getCorreo());
            ps.executeUpdate();
        }
    }

    public void actualizar(Clinica c) throws SQLException {
        String sql = "UPDATE Clinica SET nombre = ?, razon_social = NULLIF(?, ''), ruc = ?, "
                + "direccion_fiscal = NULLIF(?, ''), telefono = NULLIF(?, ''), correo = NULLIF(?, '') "
                + "WHERE id_clinica = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, c.getNombre());
            ps.setString(2, c.getRazonSocial());
            ps.setString(3, c.getRuc());
            ps.setString(4, c.getDireccionFiscal());
            ps.setString(5, c.getTelefono());
            ps.setString(6, c.getCorreo());
            ps.setLong(7, c.getIdClinica());
            ps.executeUpdate();
        }
    }

    public void eliminar(long id) throws SQLException {
        String sql = "DELETE FROM Clinica WHERE id_clinica = ?";
        try (Connection con = Conexion.getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, id);
            ps.executeUpdate();
        }
    }

    private Clinica mapear(ResultSet rs) throws SQLException {
        Clinica c = new Clinica();
        c.setIdClinica(rs.getLong("id_clinica"));
        c.setNombre(rs.getString("nombre"));
        c.setRazonSocial(rs.getString("razon_social"));
        c.setRuc(rs.getString("ruc"));
        c.setDireccionFiscal(rs.getString("direccion_fiscal"));
        c.setTelefono(rs.getString("telefono"));
        c.setCorreo(rs.getString("correo"));
        return c;
    }
}
