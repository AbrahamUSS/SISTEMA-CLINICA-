package com.sandovalpurisaca.sistemaclinica.modelo;

import java.io.Serializable;

public class SucursalEspecialidad implements Serializable {

    private static final long serialVersionUID = 1L;

    private long idSucursalEspecialidad;
    private long idSucursal;
    private long idEspecialidad;
    private String nombreSucursal;
    private String nombreEspecialidad;

    public long getIdSucursalEspecialidad() {
        return idSucursalEspecialidad;
    }

    public void setIdSucursalEspecialidad(long idSucursalEspecialidad) {
        this.idSucursalEspecialidad = idSucursalEspecialidad;
    }

    public long getIdSucursal() {
        return idSucursal;
    }

    public void setIdSucursal(long idSucursal) {
        this.idSucursal = idSucursal;
    }

    public long getIdEspecialidad() {
        return idEspecialidad;
    }

    public void setIdEspecialidad(long idEspecialidad) {
        this.idEspecialidad = idEspecialidad;
    }

    public String getNombreSucursal() {
        return nombreSucursal;
    }

    public void setNombreSucursal(String nombreSucursal) {
        this.nombreSucursal = nombreSucursal;
    }

    public String getNombreEspecialidad() {
        return nombreEspecialidad;
    }

    public void setNombreEspecialidad(String nombreEspecialidad) {
        this.nombreEspecialidad = nombreEspecialidad;
    }

    public String getEtiqueta() {
        return (nombreSucursal == null ? "" : nombreSucursal)
                + " - "
                + (nombreEspecialidad == null ? "" : nombreEspecialidad);
    }
}
