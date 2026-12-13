package com.sandovalpurisaca.sistemaclinica.modelo;

import java.io.Serializable;

public class Especialidad implements Serializable {

    private static final long serialVersionUID = 1L;

    private long idEspecialidad;
    private String nombre;
    private String descripcion;

    public long getIdEspecialidad() {
        return idEspecialidad;
    }

    public void setIdEspecialidad(long idEspecialidad) {
        this.idEspecialidad = idEspecialidad;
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
