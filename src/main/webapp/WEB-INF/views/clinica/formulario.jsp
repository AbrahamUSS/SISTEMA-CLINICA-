<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="esEdicion" value="${clinica.idClinica > 0}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${esEdicion ? 'Editar clínica' : 'Nueva clínica'}</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido contenedor-angosto">
        <div class="encabezado">
            <h1>${esEdicion ? 'Editar clínica' : 'Nueva clínica'}</h1>
        </div>

        <c:if test="${not empty errores}">
            <div class="alerta alerta-error">
                <strong>Revisa los siguientes datos:</strong>
                <ul class="lista-errores">
                    <c:forEach var="err" items="${errores}"><li><c:out value="${err}" /></li></c:forEach>
                </ul>
            </div>
        </c:if>

        <form class="formulario" method="post" action="${ctx}/clinicas">
            <input type="hidden" name="accion" value="guardar">
            <input type="hidden" name="idClinica" value="${esEdicion ? clinica.idClinica : ''}">

            <div class="grid-2">
                <div class="campo">
                    <label for="nombre">Nombre comercial</label>
                    <input type="text" id="nombre" name="nombre" maxlength="150" required value="${fn:escapeXml(clinica.nombre)}">
                </div>
                <div class="campo">
                    <label for="ruc">RUC (11 dígitos)</label>
                    <input type="text" id="ruc" name="ruc" maxlength="11" pattern="[0-9]{11}" required value="${fn:escapeXml(clinica.ruc)}">
                </div>
            </div>

            <div class="campo">
                <label for="razonSocial">Razón social</label>
                <input type="text" id="razonSocial" name="razonSocial" maxlength="180" value="${fn:escapeXml(clinica.razonSocial)}">
            </div>

            <div class="campo">
                <label for="direccionFiscal">Dirección fiscal</label>
                <input type="text" id="direccionFiscal" name="direccionFiscal" maxlength="200" value="${fn:escapeXml(clinica.direccionFiscal)}">
            </div>

            <div class="grid-2">
                <div class="campo">
                    <label for="telefono">Teléfono</label>
                    <input type="text" id="telefono" name="telefono" maxlength="20" value="${fn:escapeXml(clinica.telefono)}">
                </div>
                <div class="campo">
                    <label for="correo">Correo</label>
                    <input type="email" id="correo" name="correo" maxlength="150" value="${fn:escapeXml(clinica.correo)}">
                </div>
            </div>

            <div class="acciones acciones-formulario">
                <a class="btn btn-secundario" href="${ctx}/clinicas">Cancelar</a>
                <button type="submit" class="btn">${esEdicion ? 'Actualizar' : 'Registrar'}</button>
            </div>
        </form>
    </main>
</div>
</body>
</html>
