<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="esEdicion" value="${medico.idMedico > 0}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${esEdicion ? 'Editar médico' : 'Nuevo médico'}</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
<main class="contenido contenedor-angosto">
    <div class="encabezado">
        <h1>${esEdicion ? 'Editar médico' : 'Nuevo médico'}</h1>
    </div>

    <c:if test="${not empty errores}">
        <div class="alerta alerta-error">
            <strong>Revisa los siguientes datos:</strong>
            <ul class="lista-errores">
                <c:forEach var="errorFormulario" items="${errores}">
                    <li><c:out value="${errorFormulario}" /></li>
                </c:forEach>
            </ul>
        </div>
    </c:if>

    <form class="formulario" method="post" action="${ctx}/medicos">
        <input type="hidden" name="accion" value="guardar">
        <input type="hidden" name="idMedico" value="${esEdicion ? medico.idMedico : ''}">

        <div class="grid-2">
            <div class="campo">
                <label for="tipoDocumento">Tipo de documento</label>
                <input type="text" id="tipoDocumento" name="tipoDocumento" maxlength="15" required
                       value="${fn:escapeXml(medico.tipoDocumento)}">
            </div>
            <div class="campo">
                <label for="numeroDocumento">Número de documento</label>
                <input type="text" id="numeroDocumento" name="numeroDocumento" maxlength="30" required
                       value="${fn:escapeXml(medico.numeroDocumento)}">
            </div>
        </div>

        <div class="campo">
            <label for="nombres">Nombres</label>
            <input type="text" id="nombres" name="nombres" maxlength="100" required
                   value="${fn:escapeXml(medico.nombres)}">
        </div>

        <div class="grid-2">
            <div class="campo">
                <label for="apellidoPaterno">Apellido paterno</label>
                <input type="text" id="apellidoPaterno" name="apellidoPaterno" maxlength="80" required
                       value="${fn:escapeXml(medico.apellidoPaterno)}">
            </div>
            <div class="campo">
                <label for="apellidoMaterno">Apellido materno (opcional)</label>
                <input type="text" id="apellidoMaterno" name="apellidoMaterno" maxlength="80"
                       value="${fn:escapeXml(medico.apellidoMaterno)}">
            </div>
        </div>

        <div class="campo">
            <label for="numeroColegiatura">Número de colegiatura</label>
            <input type="text" id="numeroColegiatura" name="numeroColegiatura" maxlength="40" required
                   value="${fn:escapeXml(medico.numeroColegiatura)}">
        </div>

        <div class="grid-2">
            <div class="campo">
                <label for="telefonos">Teléfonos (uno por línea)</label>
                <textarea id="telefonos" name="telefonos" rows="3"><c:out value="${medico.telefonosTexto}" /></textarea>
            </div>
            <div class="campo">
                <label for="correos">Correos (uno por línea)</label>
                <textarea id="correos" name="correos" rows="3"><c:out value="${medico.correosTexto}" /></textarea>
            </div>
        </div>

        <div class="acciones acciones-formulario">
            <a class="btn btn-secundario" href="${ctx}/medicos">Cancelar</a>
            <button type="submit" class="btn">${esEdicion ? 'Actualizar' : 'Registrar'}</button>
        </div>
    </form>
</main>
</div>
</body>
</html>
