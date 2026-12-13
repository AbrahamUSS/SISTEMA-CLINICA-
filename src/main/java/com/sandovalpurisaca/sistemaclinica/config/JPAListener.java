package com.sandovalpurisaca.sistemaclinica.config;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/**
 * Se ejecuta cuando Tomcat inicia y detiene la aplicación.
 * Abre la fábrica JPA al arrancar y la cierra al detener.
 */
@WebListener
public class JPAListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        JPAUtil.getEntityManagerFactory();
        System.out.println(">> Unidad de persistencia sistemaclinicaPU iniciada");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        JPAUtil.cerrar();
        System.out.println(">> Unidad de persistencia sistemaclinicaPU cerrada");
    }
}
