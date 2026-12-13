<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="esEdicion" value="${especialidad.idEspecialidad > 0}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${esEdicion ? 'Editar especialidad' : 'Nueva especialidad'}</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido contenedor-angosto">
        <div class="encabezado">
            <h1>${esEdicion ? 'Editar especialidad' : 'Nueva especialidad'}</h1>
        </div>

        <c:if test="${not empty errores}">
            <div class="alerta alerta-error">
                <strong>Revisa los siguientes datos:</strong>
                <ul class="lista-errores">
                    <c:forEach var="err" items="${errores}"><li><c:out value="${err}" /></li></c:forEach>
                </ul>
            </div>
        </c:if>

        <form class="formulario" method="post" action="${ctx}/especialidades">
            <input type="hidden" name="accion" value="guardar">
            <input type="hidden" name="idEspecialidad" value="${esEdicion ? especialidad.idEspecialidad : ''}">

            <div class="campo">
                <label for="nombre">Nombre</label>
                <input type="text" id="nombre" name="nombre" maxlength="120" required value="${fn:escapeXml(especialidad.nombre)}">
            </div>

            <div class="campo">
                <label for="descripcion">Descripción (opcional)</label>
                <textarea id="descripcion" name="descripcion" maxlength="250" rows="3"><c:out value="${especialidad.descripcion}" /></textarea>
            </div>

            <div class="acciones acciones-formulario">
                <a class="btn btn-secundario" href="${ctx}/especialidades">Cancelar</a>
                <button type="submit" class="btn">${esEdicion ? 'Actualizar' : 'Registrar'}</button>
            </div>
        </form>
    </main>
</div>
</body>
</html>
