<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Especialidades de Sucursal</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido contenedor-angosto">
        <div class="encabezado">
            <div>
                <h1>Especialidades en <c:out value="${sucursal.nombre}" /></h1>
                <p class="texto-suave"><c:out value="${sucursal.nombreClinica}" /> — <c:out value="${sucursal.direccion}" /></p>
            </div>
            <a class="btn btn-secundario" href="${ctx}/sucursales">Volver a sucursales</a>
        </div>

        <c:if test="${not empty mensaje}">
            <div class="alerta alerta-exito"><c:out value="${mensaje}" /></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alerta alerta-error"><c:out value="${error}" /></div>
        </c:if>

        <c:if test="${u.admin}">
            <form class="formulario" style="margin-bottom:20px" method="post" action="${ctx}/sucursales">
                <input type="hidden" name="accion" value="agregarEspecialidad">
                <input type="hidden" name="idSucursal" value="${sucursal.idSucursal}">
                <div class="fila-inline">
                    <div class="campo" style="flex:1;margin-bottom:0">
                        <label for="idEspecialidad">Habilitar especialidad en esta sucursal</label>
                        <select id="idEspecialidad" name="idEspecialidad" required>
                            <option value="">-- Seleccione especialidad --</option>
                            <c:forEach var="e" items="${todasEspecialidades}">
                                <option value="${e.idEspecialidad}"><c:out value="${e.nombre}" /></option>
                            </c:forEach>
                        </select>
                    </div>
                    <button type="submit" class="btn">+ Agregar</button>
                </div>
            </form>
        </c:if>

        <div class="tabla-contenedor">
            <table class="tabla">
                <thead>
                <tr>
                    <th>Especialidad habilitada</th>
                    <th>Acciones</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="se" items="${asignadas}">
                    <tr>
                        <td><c:out value="${se.nombreEspecialidad}" /></td>
                        <td>
                            <c:choose>
                                <c:when test="${u.admin}">
                                    <form method="post" action="${ctx}/sucursales" onsubmit="return confirm('¿Retirar especialidad de esta sucursal?');">
                                        <input type="hidden" name="accion" value="quitarEspecialidad">
                                        <input type="hidden" name="idSucursal" value="${sucursal.idSucursal}">
                                        <input type="hidden" name="idSucursalEspecialidad" value="${se.idSucursalEspecialidad}">
                                        <button type="submit" class="btn btn-sm btn-peligro">Retirar</button>
                                    </form>
                                </c:when>
                                <c:otherwise><span class="texto-suave">Solo lectura</span></c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty asignadas}">
                    <tr><td colspan="2" class="vacio">Esta sucursal aún no tiene especialidades habilitadas.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </main>
</div>
</body>
</html>
