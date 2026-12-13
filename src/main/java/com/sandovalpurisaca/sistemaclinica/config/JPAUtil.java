package com.sandovalpurisaca.sistemaclinica.config;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.persistence.Persistence;

/**
 * Crea una sola fábrica de EntityManager (EntityManagerFactory) para toda
 * la aplicación. Crearla es costoso; crear EntityManager es barato.
 */
public final class JPAUtil {

    private static final String UNIDAD_PERSISTENCIA = "sistemaclinicaPU";
    private static EntityManagerFactory emf;

    private JPAUtil() {
    }

    public static synchronized EntityManagerFactory getEntityManagerFactory() {
        if (emf == null || !emf.isOpen()) {
            emf = Persistence.createEntityManagerFactory(UNIDAD_PERSISTENCIA);
        }
        return emf;
    }

    /** Devuelve un EntityManager nuevo. Quien lo usa debe cerrarlo. */
    public static EntityManager getEntityManager() {
        return getEntityManagerFactory().createEntityManager();
    }

    public static synchronized void cerrar() {
        if (emf != null && emf.isOpen()) {
            emf.close();
        }
    }
}
