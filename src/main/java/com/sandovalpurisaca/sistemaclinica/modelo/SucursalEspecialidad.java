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
@Table(name = "sucursalespecialidad")
public class SucursalEspecialidad implements Serializable {

    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_sucursal_especialidad")
    private long idSucursalEspecialidad;

    @Column(name = "id_sucursal", nullable = false)
    private long idSucursal;

    @Column(name = "id_especialidad", nullable = false)
    private long idEspecialidad;

    @Transient
    private String nombreSucursal;

    @Transient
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
