package com.sandovalpurisaca.sistemaclinica.modelo;

import com.sandovalpurisaca.sistemaclinica.config.ListaJsonConverter;
import jakarta.persistence.Column;
import jakarta.persistence.Convert;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import org.hibernate.annotations.Immutable;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

/**
 * Modelo de Médico.
 * Con la incorporación de Persona para JWT/autenticación, los datos personales
 * se almacenan en Persona y los datos propios del médico en Medico.
 * Esta clase mantiene ambos para compatibilidad con las vistas y el servlet existentes.
 *
 * <p>Entidad JPA de solo lectura mapeada a la vista {@code vista_medicos}, que une
 * {@code persona} y {@code medico}. La vista se crea con
 * {@code src/main/resources/sql/vista_medicos.sql} y devuelve las mismas columnas
 * que el procedimiento {@code sp_listar_medicos}.</p>
 */
@Entity
@Immutable
@Table(name = "vista_medicos")
public class Medico implements Serializable {

    private static final long serialVersionUID = 1L;

    @Id
    @Column(name = "id_medico")
    private long idMedico;

    @Column(name = "id_persona")
    private long idPersona;

    // Datos de Persona
    @Column(name = "tipo_documento")
    private String tipoDocumento;

    @Column(name = "numero_documento")
    private String numeroDocumento;

    @Column(name = "nombres")
    private String nombres;

    @Column(name = "apellido_paterno")
    private String apellidoPaterno;

    @Column(name = "apellido_materno")
    private String apellidoMaterno;

    // Datos de Medico
    @Column(name = "numero_colegiatura")
    private String numeroColegiatura;

    @Convert(converter = ListaJsonConverter.class)
    @Column(name = "telefonos")
    private List<String> telefonos = new ArrayList<>();

    @Convert(converter = ListaJsonConverter.class)
    @Column(name = "correos")
    private List<String> correos = new ArrayList<>();

    public Medico() {
    }

    public Medico(long idMedico, long idPersona, String tipoDocumento, String numeroDocumento, String nombres,
                  String apellidoPaterno, String apellidoMaterno, String numeroColegiatura,
                  List<String> telefonos, List<String> correos) {
        this.idMedico = idMedico;
        this.idPersona = idPersona;
        this.tipoDocumento = tipoDocumento;
        this.numeroDocumento = numeroDocumento;
        this.nombres = nombres;
        this.apellidoPaterno = apellidoPaterno;
        this.apellidoMaterno = apellidoMaterno;
        this.numeroColegiatura = numeroColegiatura;
        this.telefonos = telefonos;
        this.correos = correos;
    }

    public long getIdMedico() {
        return idMedico;
    }

    public void setIdMedico(long idMedico) {
        this.idMedico = idMedico;
    }

    public long getIdPersona() {
        return idPersona;
    }

    public void setIdPersona(long idPersona) {
        this.idPersona = idPersona;
    }

    public String getTipoDocumento() {
        return tipoDocumento;
    }

    public void setTipoDocumento(String tipoDocumento) {
        this.tipoDocumento = tipoDocumento;
    }

    public String getNumeroDocumento() {
        return numeroDocumento;
    }

    public void setNumeroDocumento(String numeroDocumento) {
        this.numeroDocumento = numeroDocumento;
    }

    public String getNombres() {
        return nombres;
    }

    public void setNombres(String nombres) {
        this.nombres = nombres;
    }

    public String getApellidoPaterno() {
        return apellidoPaterno;
    }

    public void setApellidoPaterno(String apellidoPaterno) {
        this.apellidoPaterno = apellidoPaterno;
    }

    public String getApellidoMaterno() {
        return apellidoMaterno;
    }

    public void setApellidoMaterno(String apellidoMaterno) {
        this.apellidoMaterno = apellidoMaterno;
    }

    public String getNumeroColegiatura() {
        return numeroColegiatura;
    }

    public void setNumeroColegiatura(String numeroColegiatura) {
        this.numeroColegiatura = numeroColegiatura;
    }

    public List<String> getTelefonos() {
        return telefonos;
    }

    public void setTelefonos(List<String> telefonos) {
        this.telefonos = telefonos;
    }

    public List<String> getCorreos() {
        return correos;
    }

    public void setCorreos(List<String> correos) {
        this.correos = correos;
    }

    public String getTelefonosTexto() {
        return telefonos == null ? "" : String.join("\n", telefonos);
    }

    public String getCorreosTexto() {
        return correos == null ? "" : String.join("\n", correos);
    }

    public String getNombreCompleto() {
        String apellidos = ((apellidoPaterno == null ? "" : apellidoPaterno) + " "
                + (apellidoMaterno == null ? "" : apellidoMaterno)).trim();
        return ((nombres == null ? "" : nombres) + " " + apellidos).trim();
    }
}
