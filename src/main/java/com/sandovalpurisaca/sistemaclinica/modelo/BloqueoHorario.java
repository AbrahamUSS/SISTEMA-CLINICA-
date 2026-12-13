package com.sandovalpurisaca.sistemaclinica.modelo;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.io.Serializable;
import java.time.LocalTime;

@Entity
@Table(name = "bloqueohorario")
public class BloqueoHorario implements Serializable {

    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_bloqueo")
    private long idBloqueo;

    @Column(name = "id_programacion", nullable = false)
    private long idProgramacion;

    @Column(name = "hora_inicio", nullable = false)
    private LocalTime horaInicio;

    @Column(name = "hora_fin", nullable = false)
    private LocalTime horaFin;

    @Column(name = "motivo", nullable = false, length = 250)
    private String motivo;

    public long getIdBloqueo() {
        return idBloqueo;
    }

    public void setIdBloqueo(long idBloqueo) {
        this.idBloqueo = idBloqueo;
    }

    public long getIdProgramacion() {
        return idProgramacion;
    }

    public void setIdProgramacion(long idProgramacion) {
        this.idProgramacion = idProgramacion;
    }

    public LocalTime getHoraInicio() {
        return horaInicio;
    }

    public void setHoraInicio(LocalTime horaInicio) {
        this.horaInicio = horaInicio;
    }

    public LocalTime getHoraFin() {
        return horaFin;
    }

    public void setHoraFin(LocalTime horaFin) {
        this.horaFin = horaFin;
    }

    public String getMotivo() {
        return motivo;
    }

    public void setMotivo(String motivo) {
        this.motivo = motivo;
    }
}
