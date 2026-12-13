package com.sandovalpurisaca.sistemaclinica.seguridad;

import java.security.SecureRandom;
import java.util.Base64;

/**
 * Utilidad de consola: genera una clave secreta aleatoria de 256 bits
 * en Base64 para la propiedad jwt.secreto.
 */
public class GenerarClave {

    public static void main(String[] args) {
        byte[] bytes = new byte[32]; // 32 bytes = 256 bits
        new SecureRandom().nextBytes(bytes);
        String clave = Base64.getEncoder().encodeToString(bytes);
        System.out.println("jwt.secreto=" + clave);
    }
}
