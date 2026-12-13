package com.sandovalpurisaca.sistemaclinica.seguridad;

import com.sandovalpurisaca.sistemaclinica.modelo.TipoUsuario;

import java.util.Date;

/**
 * Datos del usuario que se leen del JWT en cada petición.
 * El filtro lo deja en request.setAttribute("usuarioActual", ...)
 */
public class UsuarioSesion {

    private final Integer id;
    private final String username;
    private final String nombre;
    private final String rol;
    private final String jti;
    private final Date expira;

    public UsuarioSesion(Integer id, String username, String nombre, String rol, String jti, Date expira) {
        this.id = id;
        this.username = username;
        this.nombre = nombre;
        this.rol = rol;
        this.jti = jti;
        this.expira = expira;
    }

    public boolean isAdmin() {
        return TipoUsuario.ADMINISTRADOR.equals(rol);
    }

    public boolean isMedico() {
        return TipoUsuario.MEDICO.equals(rol);
    }

    public boolean isRecepcionista() {
        return TipoUsuario.RECEPCIONISTA.equals(rol);
    }

    public boolean isPaciente() {
        return TipoUsuario.PACIENTE.equals(rol);
    }

    public Integer getId() {
        return id;
    }

    public String getUsername() {
        return username;
    }

    public String getNombre() {
        return nombre;
    }

    public String getRol() {
        return rol;
    }

    public String getJti() {
        return jti;
    }

    public Date getExpira() {
        return expira;
    }
}
