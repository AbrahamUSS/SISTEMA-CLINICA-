package com.sandovalpurisaca.sistemaclinica.dao;

import com.sandovalpurisaca.sistemaclinica.config.Conexion;
import com.sandovalpurisaca.sistemaclinica.modelo.TokenSesion;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;

public class TokenSesionDAO {

    public void registrar(TokenSesion t) throws SQLException {
        String sql = "{CALL sp_tokensesion_registrar(?,?,?,?,?,?)}";
        try (Connection con = Conexion.getConexion();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setInt(1, t.getUsuario().getIdUsuario());
            cs.setString(2, t.getJti());
            cs.setTimestamp(3, Timestamp.valueOf(t.getFechaEmision()));
            cs.setTimestamp(4, Timestamp.valueOf(t.getFechaExpiracion()));
            cs.setString(5, t.getIp());
            cs.setString(6, t.getAgenteUsuario());
            cs.execute();
        }
    }

    public boolean estaActivo(String jti) throws SQLException {
        String sql = "{CALL sp_tokensesion_activo(?)}";
        try (Connection con = Conexion.getConexion();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setString(1, jti);
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("activo") > 0;
                }
            }
        }
        return false;
    }

    public void revocar(String jti) throws SQLException {
        String sql = "{CALL sp_tokensesion_revocar(?)}";
        try (Connection con = Conexion.getConexion();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setString(1, jti);
            cs.execute();
        }
    }

    public void revocarTodas(int idUsuario) throws SQLException {
        String sql = "{CALL sp_tokensesion_revocar_usuario(?)}";
        try (Connection con = Conexion.getConexion();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setInt(1, idUsuario);
            cs.execute();
        }
    }

    public void limpiarVencidos() throws SQLException {
        String sql = "{CALL sp_tokensesion_limpiar()}";
        try (Connection con = Conexion.getConexion();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.execute();
        }
    }
}
