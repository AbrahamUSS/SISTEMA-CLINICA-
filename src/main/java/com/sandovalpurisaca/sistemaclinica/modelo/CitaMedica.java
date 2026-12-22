package com.sandovalpurisaca.sistemaclinica.modelo;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.Transient;

import java.io.Serializable;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

@Entity
@Table(name = "citamedica")
public class CitaMedica implements Serializable {

    private static final long serialVersionUID = 1L;

    public static final String ESTADO_PROGRAMADA = "PROGRAMADA";
    public static final String ESTADO_CONFIRMADA = "CONFIRMADA";
    public static final String ESTADO_CANCELADA = "CANCELADA";
    public static final String ESTADO_EN_ESPERA = "EN_ESPERA";
    public static final String ESTADO_ATENDIDA = "ATENDIDA";
    public static final String ESTADO_NO_ASISTIO = "NO_ASISTIO";

    public static String etiquetaEstado(String estado) {
        return switch (estado) {
            case ESTADO_EN_ESPERA -> "En espera";
            case ESTADO_NO_ASISTIO -> "No asistió";
            default -> estado.substring(0, 1) + estado.substring(1).toLowerCase(java.util.Locale.ROOT);
        };
    }

    public String getEtiquetaEstado() {
        return etiquetaEstado(estado);
    }

    public boolean isPendiente() {
        return ESTADO_PROGRAMADA.equals(estado) || ESTADO_CONFIRMADA.equals(estado);
    }

    public boolean isVencida() {
        return !fecha.atTime(horaFin).isAfter(LocalDateTime.now());
    }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_cita")
    private long idCita;

    @Column(name = "id_paciente", nullable = false)
    private long idPaciente;

    @Column(name = "id_programacion", nullable = false)
    private long idProgramacion;

    @Column(name = "hora_inicio", nullable = false)
    private LocalTime horaInicio;

    @Column(name = "hora_fin", nullable = false)
    private LocalTime horaFin;

    @Column(name = "estado", nullable = false, length = 20)
    private String estado;

    @Column(name = "motivo_cita", length = 250)
    private String motivoCita;

    @Column(name = "fecha_registro", nullable = false)
    private LocalDateTime fechaRegistro;

    // Campos descriptivos (joins)
    @Transient
    private String nombrePaciente;

    @Transient
    private String documentoPaciente;

    @Transient
    private LocalDate fecha;

    @Transient
    private String nombreMedico;

    @Transient
    private String nombreEspecialidad;

    @Transient
    private String nombreSucursal;

    @Transient
    private String nombreConsultorio;

    public String getNombreConsultorio() {
        return nombreConsultorio;
    }

    public void setNombreConsultorio(String nombreConsultorio) {
        this.nombreConsultorio = nombreConsultorio;
    }

    public long getIdCita() {
        return idCita;
    }

    public void setIdCita(long idCita) {
        this.idCita = idCita;
    }

    public long getIdPaciente() {
        return idPaciente;
    }

    public void setIdPaciente(long idPaciente) {
        this.idPaciente = idPaciente;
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

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }

    public String getMotivoCita() {
        return motivoCita;
    }

    public void setMotivoCita(String motivoCita) {
        this.motivoCita = motivoCita;
    }

    public LocalDateTime getFechaRegistro() {
        return fechaRegistro;
    }

    public void setFechaRegistro(LocalDateTime fechaRegistro) {
        this.fechaRegistro = fechaRegistro;
    }

    public String getNombrePaciente() {
        return nombrePaciente;
    }

    public void setNombrePaciente(String nombrePaciente) {
        this.nombrePaciente = nombrePaciente;
    }

    public String getDocumentoPaciente() {
        return documentoPaciente;
    }

    public void setDocumentoPaciente(String documentoPaciente) {
        this.documentoPaciente = documentoPaciente;
    }

    public LocalDate getFecha() {
        return fecha;
    }

    public void setFecha(LocalDate fecha) {
        this.fecha = fecha;
    }

    public String getNombreMedico() {
        return nombreMedico;
    }

    public void setNombreMedico(String nombreMedico) {
        this.nombreMedico = nombreMedico;
    }

    public String getNombreEspecialidad() {
        return nombreEspecialidad;
    }

    public void setNombreEspecialidad(String nombreEspecialidad) {
        this.nombreEspecialidad = nombreEspecialidad;
    }

    public String getNombreSucursal() {
        return nombreSucursal;
    }

    public void setNombreSucursal(String nombreSucursal) {
        this.nombreSucursal = nombreSucursal;
    }
}
