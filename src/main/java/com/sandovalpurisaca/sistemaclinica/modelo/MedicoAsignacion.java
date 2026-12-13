package com.sandovalpurisaca.sistemaclinica.modelo;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.Transient;

import java.io.Serializable;

@Entity
@Table(name = "medicoasignacion")
public class MedicoAsignacion implements Serializable {

    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_asignacion")
    private long idAsignacion;

    @Column(name = "id_medico", nullable = false)
    private long idMedico;

    @Column(name = "id_sucursal_especialidad", nullable = false)
    private long idSucursalEspecialidad;

    @Transient
    private long idSucursal;

    @Transient
    private long idEspecialidad;

    @Transient
    private String nombreMedico;

    @Transient
    private String numeroColegiatura;

    @Transient
    private String nombreSucursal;

    @Transient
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
