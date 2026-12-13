<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="esEdicion" value="${paciente.idPaciente > 0}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${esEdicion ? 'Editar paciente' : 'Nuevo paciente'}</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido contenedor-angosto">
        <div class="encabezado">
            <h1>${esEdicion ? 'Editar paciente' : 'Nuevo paciente'}</h1>
        </div>

        <c:if test="${not empty errores}">
            <div class="alerta alerta-error">
                <strong>Revisa los siguientes datos:</strong>
                <ul class="lista-errores">
                    <c:forEach var="err" items="${errores}"><li><c:out value="${err}" /></li></c:forEach>
                </ul>
            </div>
        </c:if>

        <form class="formulario" method="post" action="${ctx}/pacientes">
            <input type="hidden" name="accion" value="guardar">
            <input type="hidden" name="idPaciente" value="${esEdicion ? paciente.idPaciente : ''}">

            <div class="grid-2">
                <div class="campo">
                    <label for="tipoDocumento">Tipo de documento</label>
                    <input type="text" id="tipoDocumento" name="tipoDocumento" maxlength="15" required
                           value="${empty paciente.tipoDocumento ? 'DNI' : fn:escapeXml(paciente.tipoDocumento)}">
                </div>
                <div class="campo">
                    <label for="numeroDocumento">Número de documento</label>
                    <input type="text" id="numeroDocumento" name="numeroDocumento" maxlength="30" required
                           value="${fn:escapeXml(paciente.numeroDocumento)}">
                </div>
            </div>

            <div class="campo">
                <label for="nombres">Nombres</label>
                <input type="text" id="nombres" name="nombres" maxlength="100" required value="${fn:escapeXml(paciente.nombres)}">
            </div>

            <div class="grid-2">
                <div class="campo">
                    <label for="apellidoPaterno">Apellido paterno</label>
                    <input type="text" id="apellidoPaterno" name="apellidoPaterno" maxlength="80" required value="${fn:escapeXml(paciente.apellidoPaterno)}">
                </div>
                <div class="campo">
                    <label for="apellidoMaterno">Apellido materno (opcional)</label>
                    <input type="text" id="apellidoMaterno" name="apellidoMaterno" maxlength="80" value="${fn:escapeXml(paciente.apellidoMaterno)}">
                </div>
            </div>

            <div class="grid-2">
                <div class="campo">
                    <label for="telefono">Teléfono</label>
                    <input type="text" id="telefono" name="telefono" maxlength="20" value="${fn:escapeXml(paciente.telefono)}">
                </div>
                <div class="campo">
                    <label for="correo">Correo</label>
                    <input type="email" id="correo" name="correo" maxlength="150" value="${fn:escapeXml(paciente.correo)}">
                </div>
            </div>

            <div class="acciones acciones-formulario">
                <a class="btn btn-secundario" href="${ctx}/pacientes">Cancelar</a>
                <button type="submit" class="btn">${esEdicion ? 'Actualizar' : 'Registrar'}</button>
            </div>
        </form>
    </main>
</div>
</body>
</html>
