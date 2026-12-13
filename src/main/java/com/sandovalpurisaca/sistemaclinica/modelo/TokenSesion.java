package com.sandovalpurisaca.sistemaclinica.modelo;

import java.io.Serializable;
import java.time.LocalDateTime;

public class TokenSesion implements Serializable {

    private static final long serialVersionUID = 1L;

    private Integer idTokenSesion;
    private Usuario usuario;
    private String jti;
    private LocalDateTime fechaEmision;
    private LocalDateTime fechaExpiracion;
    private String ip;
    private String agenteUsuario;
    private Boolean revocado = Boolean.FALSE;
    private LocalDateTime fechaRevocacion;

    public TokenSesion() {
    }

    public Integer getIdTokenSesion() {
        return idTokenSesion;
    }

    public void setIdTokenSesion(Integer idTokenSesion) {
        this.idTokenSesion = idTokenSesion;
    }

    public Usuario getUsuario() {
        return usuario;
    }

    public void setUsuario(Usuario usuario) {
        this.usuario = usuario;
    }

    public String getJti() {
        return jti;
    }

    public void setJti(String jti) {
        this.jti = jti;
    }

    public LocalDateTime getFechaEmision() {
        return fechaEmision;
    }

    public void setFechaEmision(LocalDateTime fechaEmision) {
        this.fechaEmision = fechaEmision;
    }

    public LocalDateTime getFechaExpiracion() {
        return fechaExpiracion;
    }

    public void setFechaExpiracion(LocalDateTime fechaExpiracion) {
        this.fechaExpiracion = fechaExpiracion;
    }

    public String getIp() {
        return ip;
    }

    public void setIp(String ip) {
        this.ip = ip;
    }

    public String getAgenteUsuario() {
        return agenteUsuario;
    }

    public void setAgenteUsuario(String agenteUsuario) {
        this.agenteUsuario = agenteUsuario;
    }

    public Boolean getRevocado() {
        return revocado;
    }

    public void setRevocado(Boolean revocado) {
        this.revocado = revocado;
    }

    public LocalDateTime getFechaRevocacion() {
        return fechaRevocacion;
    }

    public void setFechaRevocacion(LocalDateTime fechaRevocacion) {
        this.fechaRevocacion = fechaRevocacion;
    }
}
