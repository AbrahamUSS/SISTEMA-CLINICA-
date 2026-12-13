package com.sandovalpurisaca.sistemaclinica.modelo;

import java.io.Serializable;

public class MedicoAsignacion implements Serializable {

    private static final long serialVersionUID = 1L;

    private long idAsignacion;
    private long idMedico;
    private long idSucursalEspecialidad;
    private long idSucursal;
    private long idEspecialidad;
    private String nombreMedico;
    private String numeroColegiatura;
    private String nombreSucursal;
    private String nombreEspecialidad;

    public long getIdAsignacion() {
        return idAsignacion;
    }

    public void setIdAsignacion(long idAsignacion) {
        this.idAsignacion = idAsignacion;
    }

    public long getIdMedico() {
        return idMedico;
    }

    public void setIdMedico(long idMedico) {
        this.idMedico = idMedico;
    }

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

    public String getNombreMedico() {
        return nombreMedico;
    }

    public void setNombreMedico(String nombreMedico) {
        this.nombreMedico = nombreMedico;
    }

    public String getNumeroColegiatura() {
        return numeroColegiatura;
    }

    public void setNumeroColegiatura(String numeroColegiatura) {
        this.numeroColegiatura = numeroColegiatura;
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
        return (nombreMedico == null ? "" : nombreMedico)
                + " (" + (nombreSucursal == null ? "" : nombreSucursal)
                + " - " + (nombreEspecialidad == null ? "" : nombreEspecialidad) + ")";
    }
}
