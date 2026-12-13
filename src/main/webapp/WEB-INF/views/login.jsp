<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Iniciar sesión | Sistema Clínica</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body class="pagina-login">
<main class="caja-login">
    <h1>Sistema Clínica</h1>
    <p class="subtitulo">Ingrese sus credenciales</p>

    <c:if test="${not empty aviso}">
        <div class="alerta alerta-exito"><c:out value="${aviso}" /></div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alerta alerta-error"><c:out value="${error}" /></div>
    </c:if>

    <form method="post" action="${ctx}/login" autocomplete="off" class="formulario-login">
        <div class="campo">
            <label for="usuario">Usuario</label>
            <input type="text" id="usuario" name="usuario" maxlength="60"
                   value="<c:out value='${usuario}'/>" required autofocus>
        </div>
        <div class="campo">
            <label for="contrasena">Contraseña</label>
            <input type="password" id="contrasena" name="contrasena" required>
        </div>
        <button type="submit" class="btn btn-bloque">Ingresar</button>
    </form>
    <p class="pie-login">Autenticación con JSON Web Token (JJWT)</p>
</main>
</body>
</html>
