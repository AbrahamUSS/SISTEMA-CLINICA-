<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Clínicas</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <div class="encabezado">
            <h1>Clínicas</h1>
            <div class="acciones">
                <c:if test="${u.admin}">
                    <a class="btn" href="${ctx}/clinicas?accion=nuevo">+ Nueva clínica</a>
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
                    <th>Nombre</th>
                    <th>Razón social</th>
                    <th>RUC</th>
                    <th>Dirección fiscal</th>
                    <th>Teléfono</th>
                    <th>Correo</th>
                    <th>Acciones</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="c" items="${clinicas}">
                    <tr>
                        <td><c:out value="${c.nombre}" /></td>
                        <td><c:out value="${c.razonSocial}" /></td>
                        <td><c:out value="${c.ruc}" /></td>
                        <td><c:out value="${c.direccionFiscal}" /></td>
                        <td><c:out value="${c.telefono}" /></td>
                        <td><c:out value="${c.correo}" /></td>
                        <td>
                            <c:choose>
                                <c:when test="${u.admin}">
                                    <div class="acciones">
                                        <a class="btn btn-sm btn-secundario" href="${ctx}/clinicas?accion=editar&amp;id=${c.idClinica}">Editar</a>
                                        <form method="post" action="${ctx}/clinicas" onsubmit="return confirm('¿Eliminar esta clínica?');">
                                            <input type="hidden" name="accion" value="eliminar">
                                            <input type="hidden" name="id" value="${c.idClinica}">
                                            <button type="submit" class="btn btn-sm btn-peligro">Eliminar</button>
                                        </form>
                                    </div>
                                </c:when>
                                <c:otherwise><span class="texto-suave">Solo lectura</span></c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty clinicas and empty error}">
                    <tr><td colspan="7" class="vacio">No hay clínicas registradas.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </main>
</div>
</body>
</html>
