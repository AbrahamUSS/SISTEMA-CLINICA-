<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.Connection, com.sandovalpurisaca.sistemaclinica.config.Conexion" %>
<!DOCTYPE html>
<html>
<head><title>Prueba de conexión</title></head>
<body>
<%
    try (Connection cn = Conexion.getConexion()) {
        out.println("<h2 style='color:green'>Conexión exitosa a: " + cn.getCatalog()
+ "</h2>");
    } catch (Exception e) {
        out.println("<h2 style='color:red'>Error: " + e.getMessage() + "</h2>");
    }
%>
</body>
</html>