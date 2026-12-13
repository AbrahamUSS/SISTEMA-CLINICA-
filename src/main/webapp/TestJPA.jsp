<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="jakarta.persistence.EntityManager,
                 jakarta.persistence.StoredProcedureQuery,
                 com.sandovalpurisaca.sistemaclinica.config.JPAUtil,
                 com.sandovalpurisaca.sistemaclinica.modelo.Medico,
                 java.util.List" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Prueba de JPA</title>
</head>
<body>
<%
    EntityManager em = null;
    try {
        em = JPAUtil.getEntityManager();

        // Procedimiento que devuelve entidades
        List<?> medicos = em.createStoredProcedureQuery("sp_listar_medicos", Medico.class)
                            .getResultList();

        // Consulta JPQL (JPA puro) para contar registros
        Long total = (Long) em.createQuery("SELECT COUNT(m) FROM Medico m")
                              .getSingleResult();

        out.println("<h2 style='color:green'>JPA y procedimientos funcionando correctamente</h2>");
        out.println("<p>Médicos devueltos por el procedimiento: " + medicos.size() + "</p>");
        out.println("<p>Total de médicos (JPQL): " + total + "</p>");
    } catch (Exception e) {
        out.println("<h2 style='color:red'>Error: " + e.getMessage() + "</h2>");
        Throwable causa = e.getCause();
        while (causa != null) {
            out.println("<p>Causa: " + causa.getMessage() + "</p>");
            causa = causa.getCause();
        }
    } finally {
        if (em != null) {
            em.close();
        }
    }
%>
<p><a href="<%= request.getContextPath() %>/index.jsp">Volver al inicio</a></p>
</body>
</html>
