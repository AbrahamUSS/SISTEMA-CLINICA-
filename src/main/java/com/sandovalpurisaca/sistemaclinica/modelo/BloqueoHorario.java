package com.sandovalpurisaca.sistemaclinica.modelo;

import java.io.Serializable;
import java.time.LocalTime;

public class BloqueoHorario implements Serializable {

    private static final long serialVersionUID = 1L;

    private long idBloqueo;
    private long idProgramacion;
    private LocalTime horaInicio;
    private LocalTime horaFin;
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
