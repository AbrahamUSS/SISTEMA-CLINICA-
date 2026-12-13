package com.sandovalpurisaca.sistemaclinica.seguridad;

import org.mindrot.jbcrypt.BCrypt;

/**
 * Utilidad de consola: genera el hash BCrypt de una contraseña.
 */
public class GenerarHash {

    public static void main(String[] args) {
        String clave = (args.length > 0) ? args[0] : "admin123";
        String hash = BCrypt.hashpw(clave, BCrypt.gensalt(10));
        System.out.println("Contraseña : " + clave);
        System.out.println("Hash BCrypt: " + hash);
        System.out.println("Longitud   : " + hash.length() + " caracteres");
        System.out.println("Verificación: " + BCrypt.checkpw(clave, hash));
    }
}
