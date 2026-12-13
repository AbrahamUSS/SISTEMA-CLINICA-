<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Acceso denegado | Sistema Clínica</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <h1>403 · Acceso denegado</h1>
        <div class="alerta alerta-error">
            Su rol <strong><c:out value="${usuarioActual.rol}" /></strong>
            no tiene permiso para realizar esta acción.
        </div>
        <a class="btn" href="${ctx}/">Volver al inicio</a>
    </main>
</div>
</body>
</html>
