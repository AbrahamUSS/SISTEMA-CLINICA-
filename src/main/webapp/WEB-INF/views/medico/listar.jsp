<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Médicos</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
<main class="contenido">
    <div class="encabezado">
        <h1>Listado de médicos</h1>
        <div class="acciones">
            <c:if test="${u.admin}">
                <a class="btn" href="${ctx}/medicos?accion=nuevo">+ Nuevo médico</a>
            </c:if>
        </div>
    </div>

    <c:if test="${not empty mensaje}">
        <div class="alerta alerta-exito"><c:out value="${mensaje}" /></div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alerta alerta-error"><c:out value="${error}" /></div>
    </c:if>

    <div class="tabla-contenedor">
        <table class="tabla">
            <thead>
            <tr>
                <th>Tipo documento</th>
                <th>Número documento</th>
                <th>Nombres</th>
                <th>Apellido paterno</th>
                <th>Apellido materno</th>
                <th>Número de colegiatura</th>
                <th>Teléfonos</th>
                <th>Correos</th>
                <th>Acciones</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="medico" items="${medicos}">
                <tr>
                    <td><c:out value="${medico.tipoDocumento}" /></td>
                    <td><c:out value="${medico.numeroDocumento}" /></td>
                    <td><c:out value="${medico.nombres}" /></td>
                    <td><c:out value="${medico.apellidoPaterno}" /></td>
                    <td><c:out value="${medico.apellidoMaterno}" /></td>
                    <td><c:out value="${medico.numeroColegiatura}" /></td>
                    <td><c:out value="${medico.telefonosTexto}" /></td>
                    <td><c:out value="${medico.correosTexto}" /></td>
                    <td>
                        <c:choose>
                            <c:when test="${u.admin}">
                                <div class="acciones">
                                    <a class="btn btn-sm btn-secundario"
                                       href="${ctx}/medicos?accion=editar&amp;id=${medico.idMedico}">Editar</a>
                                    <form method="post" action="${ctx}/medicos"
                                          onsubmit="return confirm('¿Eliminar este médico?');">
                                        <input type="hidden" name="accion" value="eliminar">
                                        <input type="hidden" name="id" value="${medico.idMedico}">
                                        <button type="submit" class="btn btn-sm btn-peligro">Eliminar</button>
                                    </form>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <span class="texto-suave">Solo lectura</span>
                            </c:otherwise>
                        </c:choose>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty medicos and empty error}">
                <tr><td colspan="9" class="vacio">No hay médicos registrados.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</main>
</div>
</body>
</html>
