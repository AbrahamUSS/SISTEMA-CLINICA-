package com.sandovalpurisaca.sistemaclinica.seguridad;

import com.sandovalpurisaca.sistemaclinica.modelo.TipoUsuario;
import org.junit.Test;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

public class PermisosTest {

    @Test
    public void administradorGestionaReservasYConfiguracion() {
        String admin = TipoUsuario.ADMINISTRADOR;
        assertTrue(Permisos.permitido(admin, "GET", "/pacientes", null));
        assertTrue(Permisos.permitido(admin, "HEAD", "/pacientes", "listar"));
        assertTrue(Permisos.permitido(admin, "GET", "/citas", "detalle"));
        assertTrue(Permisos.permitido(admin, "GET", "/citas", "listar"));
        assertTrue(Permisos.permitido(admin, "POST", "/usuarios", "guardar"));
        assertTrue(Permisos.permitido(admin, "POST", "/medicos", "guardar"));
        assertTrue(Permisos.permitido(admin, "POST", "/programaciones", "guardar"));
        assertTrue(Permisos.permitido(admin, "GET", "/inicio", null));
        assertTrue(Permisos.permitido(admin, "GET", "/citas", "nueva"));
        assertTrue(Permisos.permitido(admin, "GET", "/citas", "reprogramar"));
        for (String accion : new String[]{"reservar", "confirmar", "reprogramar", "cancelar"}) {
            assertTrue(accion, Permisos.permitido(admin, "POST", "/citas", accion));
            assertTrue(accion, Permisos.permitido(TipoUsuario.RECEPCIONISTA, "POST", "/citas", accion));
        }
    }

    @Test
    public void administracionYRecepcionPuedenCrearYEditarPacientes() {
        for (String rol : new String[]{
                TipoUsuario.ADMINISTRADOR, TipoUsuario.RECEPCIONISTA, TipoUsuario.MEDICO, TipoUsuario.PACIENTE}) {
            boolean gestionaPacientes = TipoUsuario.ADMINISTRADOR.equals(rol) || TipoUsuario.RECEPCIONISTA.equals(rol);
            assertEquals(rol, gestionaPacientes, Permisos.permitido(rol, "GET", "/pacientes", "nuevo"));
            assertEquals(rol, gestionaPacientes, Permisos.permitido(rol, "GET", "/pacientes", "editar"));
            assertEquals(rol, gestionaPacientes, Permisos.permitido(rol, "POST", "/pacientes", "guardar"));
            assertFalse(rol, Permisos.permitido(rol, "POST", "/pacientes", "eliminar"));
        }
    }

    @Test
    public void soloMedicoPuedeAtenderYRecepcionConservaLlegadasEInasistencias() {
        for (String rol : new String[]{
                TipoUsuario.ADMINISTRADOR, TipoUsuario.RECEPCIONISTA, TipoUsuario.MEDICO, TipoUsuario.PACIENTE}) {
            assertEquals(rol, TipoUsuario.MEDICO.equals(rol), Permisos.permitido(rol, "POST", "/citas", "atender"));
            assertEquals(rol, TipoUsuario.RECEPCIONISTA.equals(rol), Permisos.permitido(rol, "POST", "/citas", "llegada"));
            assertEquals(rol, TipoUsuario.RECEPCIONISTA.equals(rol), Permisos.permitido(rol, "POST", "/citas", "inasistencia"));
            assertFalse(rol, Permisos.permitido(rol, "GET", "/citas", "atender"));
        }
        assertTrue(Permisos.permitido(TipoUsuario.PACIENTE, "POST", "/citas", "reservar"));
    }
}
