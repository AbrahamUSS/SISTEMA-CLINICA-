<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Sucursales</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <div class="encabezado">
            <h1>Sucursales</h1>
            <div class="acciones">
                <c:if test="${u.admin}">
                    <a class="btn" href="${ctx}/sucursales?accion=nuevo">+ Nueva sucursal</a>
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
                    <th>Clínica</th>
                    <th>Sucursal</th>
                    <th>Dirección</th>
                    <th>Ubicación</th>
                    <th>Teléfono</th>
                    <th>Correo</th>
                    <th>Acciones</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="s" items="${sucursales}">
                    <tr>
                        <td><c:out value="${s.nombreClinica}" /></td>
                        <td><c:out value="${s.nombre}" /></td>
                        <td><c:out value="${s.direccion}" /></td>
                        <td><c:out value="${s.distrito}" /> <c:out value="${s.provincia}" /> <c:out value="${s.departamento}" /></td>
                        <td><c:out value="${s.telefono}" /></td>
                        <td><c:out value="${s.correo}" /></td>
                        <td>
                            <div class="acciones">
                                <a class="btn btn-sm btn-secundario" href="${ctx}/sucursales?accion=especialidades&amp;id=${s.idSucursal}">Especialidades</a>
                                <c:if test="${u.admin}">
                                    <a class="btn btn-sm btn-secundario" href="${ctx}/sucursales?accion=editar&amp;id=${s.idSucursal}">Editar</a>
                                    <form method="post" action="${ctx}/sucursales" onsubmit="return confirm('¿Eliminar esta sucursal?');">
                                        <input type="hidden" name="accion" value="eliminar">
                                        <input type="hidden" name="id" value="${s.idSucursal}">
                                        <button type="submit" class="btn btn-sm btn-peligro">Eliminar</button>
                                    </form>
                                </c:if>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty sucursales and empty error}">
                    <tr><td colspan="7" class="vacio">No hay sucursales registradas.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </main>
</div>
</body>
</html>
