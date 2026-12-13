<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="esEdicion" value="${sucursal.idSucursal > 0}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${esEdicion ? 'Editar sucursal' : 'Nueva sucursal'}</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido contenedor-angosto">
        <div class="encabezado">
            <h1>${esEdicion ? 'Editar sucursal' : 'Nueva sucursal'}</h1>
        </div>

        <c:if test="${not empty errores}">
            <div class="alerta alerta-error">
                <strong>Revisa los siguientes datos:</strong>
                <ul class="lista-errores">
                    <c:forEach var="err" items="${errores}"><li><c:out value="${err}" /></li></c:forEach>
                </ul>
            </div>
        </c:if>

        <form class="formulario" method="post" action="${ctx}/sucursales">
            <input type="hidden" name="accion" value="guardar">
            <input type="hidden" name="idSucursal" value="${esEdicion ? sucursal.idSucursal : ''}">

            <div class="grid-2">
                <div class="campo">
                    <label for="idClinica">Clínica</label>
                    <select id="idClinica" name="idClinica" required>
                        <option value="">-- Seleccione --</option>
                        <c:forEach var="c" items="${clinicas}">
                            <option value="${c.idClinica}" ${c.idClinica == sucursal.idClinica ? 'selected' : ''}>
                                <c:out value="${c.nombre}" />
                            </option>
                        </c:forEach>
                    </select>
                </div>
                <div class="campo">
                    <label for="nombre">Nombre de sucursal</label>
                    <input type="text" id="nombre" name="nombre" maxlength="120" required value="${fn:escapeXml(sucursal.nombre)}">
                </div>
            </div>

            <div class="campo">
                <label for="direccion">Dirección</label>
                <input type="text" id="direccion" name="direccion" maxlength="200" required value="${fn:escapeXml(sucursal.direccion)}">
            </div>

            <div class="grid-3">
                <div class="campo">
                    <label for="distrito">Distrito</label>
                    <input type="text" id="distrito" name="distrito" maxlength="100" value="${fn:escapeXml(sucursal.distrito)}">
                </div>
                <div class="campo">
                    <label for="provincia">Provincia</label>
                    <input type="text" id="provincia" name="provincia" maxlength="100" value="${fn:escapeXml(sucursal.provincia)}">
                </div>
                <div class="campo">
                    <label for="departamento">Departamento</label>
                    <input type="text" id="departamento" name="departamento" maxlength="100" value="${fn:escapeXml(sucursal.departamento)}">
                </div>
            </div>

            <div class="grid-2">
                <div class="campo">
                    <label for="telefono">Teléfono</label>
                    <input type="text" id="telefono" name="telefono" maxlength="20" value="${fn:escapeXml(sucursal.telefono)}">
                </div>
                <div class="campo">
                    <label for="correo">Correo</label>
                    <input type="email" id="correo" name="correo" maxlength="150" value="${fn:escapeXml(sucursal.correo)}">
                </div>
            </div>

            <div class="acciones acciones-formulario">
                <a class="btn btn-secundario" href="${ctx}/sucursales">Cancelar</a>
                <button type="submit" class="btn">${esEdicion ? 'Actualizar' : 'Registrar'}</button>
            </div>
        </form>
    </main>
</div>
</body>
</html>
