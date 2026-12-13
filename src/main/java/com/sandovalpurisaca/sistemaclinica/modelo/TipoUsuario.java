package com.sandovalpurisaca.sistemaclinica.modelo;

import java.io.Serializable;

public class TipoUsuario implements Serializable {

    private static final long serialVersionUID = 1L;

    public static final String ADMINISTRADOR = "ADMINISTRADOR";
    public static final String MEDICO = "MEDICO";
    public static final String RECEPCIONISTA = "RECEPCIONISTA";
    public static final String PACIENTE = "PACIENTE";

    private Integer idTipoUsuario;
    private String nombre;
    private String descripcion;

    public TipoUsuario() {
    }

    public Integer getIdTipoUsuario() {
        return idTipoUsuario;
    }

    public void setIdTipoUsuario(Integer idTipoUsuario) {
        this.idTipoUsuario = idTipoUsuario;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion;
    }
}
