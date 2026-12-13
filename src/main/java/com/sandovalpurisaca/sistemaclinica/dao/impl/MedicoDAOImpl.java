package com.sandovalpurisaca.sistemaclinica.dao.impl;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.sandovalpurisaca.sistemaclinica.config.Conexion;
import com.sandovalpurisaca.sistemaclinica.dao.MedicoDAO;
import com.sandovalpurisaca.sistemaclinica.modelo.Medico;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class MedicoDAOImpl implements MedicoDAO {

    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();
    private static final TypeReference<List<String>> LISTA_CADENAS = new TypeReference<>() {
    };

    @Override
    public List<Medico> listar() throws SQLException {
        List<Medico> medicos = new ArrayList<>();
        String sql = "{CALL sp_listar_medicos()}";
        try (Connection con = Conexion.getConexion();
             CallableStatement cs = con.prepareCall(sql);
             ResultSet rs = cs.executeQuery()) {
            while (rs.next()) {
                medicos.add(mapear(rs));
            }
        }
        return medicos;
    }

    @Override
    public Medico obtenerPorId(long id) throws SQLException {
        String sql = "{CALL sp_obtener_medico(?)}";
        try (Connection con = Conexion.getConexion();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setLong(1, id);
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    @Override
    public void insertar(Medico medico) throws SQLException {
        String sql = "{CALL sp_insertar_medico(?,?,?,?,?,?,?,?)}";
        try (Connection con = Conexion.getConexion();
             CallableStatement cs = con.prepareCall(sql)) {
            asignarDatos(cs, medico);
            cs.execute();
        }
    }

    @Override
    public void actualizar(Medico medico) throws SQLException {
        String sql = "{CALL sp_actualizar_medico(?,?,?,?,?,?,?,?,?)}";
        try (Connection con = Conexion.getConexion();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setLong(1, medico.getIdMedico());
            cs.setString(2, medico.getTipoDocumento());
            cs.setString(3, medico.getNumeroDocumento());
            cs.setString(4, medico.getNombres());
            cs.setString(5, medico.getApellidoPaterno());
            cs.setString(6, medico.getApellidoMaterno());
            cs.setString(7, medico.getNumeroColegiatura());
            cs.setString(8, serializar(medico.getTelefonos()));
            cs.setString(9, serializar(medico.getCorreos()));
            cs.execute();
        }
    }

    @Override
    public void eliminar(long id) throws SQLException {
        String sql = "{CALL sp_eliminar_medico(?)}";
        try (Connection con = Conexion.getConexion();
             CallableStatement cs = con.prepareCall(sql)) {
            cs.setLong(1, id);
            cs.execute();
        }
    }

    private void asignarDatos(CallableStatement cs, Medico medico) throws SQLException {
        cs.setString(1, medico.getTipoDocumento());
        cs.setString(2, medico.getNumeroDocumento());
        cs.setString(3, medico.getNombres());
        cs.setString(4, medico.getApellidoPaterno());
        cs.setString(5, medico.getApellidoMaterno());
        cs.setString(6, medico.getNumeroColegiatura());
        cs.setString(7, serializar(medico.getTelefonos()));
        cs.setString(8, serializar(medico.getCorreos()));
    }

    private Medico mapear(ResultSet rs) throws SQLException {
        Medico medico = new Medico();
        medico.setIdMedico(rs.getLong("id_medico"));
        medico.setIdPersona(rs.getLong("id_persona"));
        medico.setTipoDocumento(rs.getString("tipo_documento"));
        medico.setNumeroDocumento(rs.getString("numero_documento"));
        medico.setNombres(rs.getString("nombres"));
        medico.setApellidoPaterno(rs.getString("apellido_paterno"));
        medico.setApellidoMaterno(rs.getString("apellido_materno"));
        medico.setNumeroColegiatura(rs.getString("numero_colegiatura"));
        medico.setTelefonos(deserializar(rs.getString("telefonos")));
        medico.setCorreos(deserializar(rs.getString("correos")));
        return medico;
    }

    private String serializar(List<String> valores) throws SQLException {
        if (valores == null || valores.isEmpty()) {
            return null;
        }
        try {
            return OBJECT_MAPPER.writeValueAsString(valores);
        } catch (JsonProcessingException e) {
            throw new SQLException("No se pudo convertir la lista de contacto a JSON.", e);
        }
    }

    private List<String> deserializar(String json) throws SQLException {
        if (json == null || json.isBlank()) {
            return new ArrayList<>();
        }
        try {
            return OBJECT_MAPPER.readValue(json, LISTA_CADENAS);
        } catch (JsonProcessingException e) {
            throw new SQLException("No se pudo leer la lista de contacto desde JSON.", e);
        }
    }
}
