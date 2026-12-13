package com.sandovalpurisaca.sistemaclinica.modelo;

import java.io.Serializable;
import java.time.LocalTime;

/**
 * Representa un intervalo disponible dentro de una ProgramacionMedica.
 */
public class SlotDisponible implements Serializable {

    private static final long serialVersionUID = 1L;

    private final LocalTime horaInicio;
    private final LocalTime horaFin;
    private final boolean disponible;
    private final String detalle;

    public SlotDisponible(LocalTime horaInicio, LocalTime horaFin, boolean disponible, String detalle) {
        this.horaInicio = horaInicio;
        this.horaFin = horaFin;
        this.disponible = disponible;
        this.detalle = detalle;
    }

    public LocalTime getHoraInicio() {
        return horaInicio;
    }

    public LocalTime getHoraFin() {
        return horaFin;
    }

    public boolean isDisponible() {
        return disponible;
    }

    public String getDetalle() {
        return detalle;
    }
}
