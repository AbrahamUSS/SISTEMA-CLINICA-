<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Iniciar sesión | Clínica San Rafael</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
    <script src="${ctx}/assets/js/login.js" defer></script>
</head>
<body class="pagina-login">
    <div class="foto-login" aria-hidden="true"></div>
    <main class="caja-login">
        <strong class="marca-login">Clínica San Rafael</strong>
        <h1>Iniciar sesión</h1>
        <c:if test="${not empty aviso}">
            <div class="alerta alerta-exito" role="status"><c:out value="${aviso}" /></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alerta alerta-error" role="alert"><c:out value="${error}" /></div>
        </c:if>
        <form method="post" action="${ctx}/login" class="formulario-login">
            <div class="campo">
                <label for="usuario">Usuario</label>
                <input type="text" id="usuario" name="usuario" maxlength="60" autocomplete="username"
                       value="<c:out value='${usuario}'/>" required>
            </div>
            <div class="campo">
                <label for="contrasena">Contraseña</label>
                <div class="campo-clave">
                    <input type="password" id="contrasena" name="contrasena" autocomplete="current-password" required>
                    <button type="button" class="btn btn-secundario btn-sm" id="mostrar-clave"
                            aria-controls="contrasena" hidden>Mostrar</button>
                </div>
            </div>
            <button type="submit" class="btn btn-bloque">Ingresar</button>
        </form>
        <details class="ayuda-login">
            <summary>¿Olvidaste tu contraseña?</summary>
            <p>Solicita el restablecimiento a administración de la clínica.</p>
        </details>
    </main>
</body>
</html>
