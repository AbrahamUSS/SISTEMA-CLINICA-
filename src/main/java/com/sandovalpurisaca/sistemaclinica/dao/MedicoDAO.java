package com.sandovalpurisaca.sistemaclinica.dao;

import com.sandovalpurisaca.sistemaclinica.modelo.Medico;

import java.sql.SQLException;
import java.util.List;

public interface MedicoDAO {

    List<Medico> listar() throws SQLException;

    Medico obtenerPorId(long id) throws SQLException;

    void insertar(Medico medico) throws SQLException;

    void actualizar(Medico medico) throws SQLException;

    void eliminar(long id) throws SQLException;
}
