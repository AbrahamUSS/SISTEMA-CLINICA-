<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Asignación de Médicos</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <div class="encabezado">
            <h1>Asignación de Médicos a Sucursal / Especialidad</h1>
        </div>

        <c:if test="${not empty mensaje}">
            <div class="alerta alerta-exito"><c:out value="${mensaje}" /></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alerta alerta-error"><c:out value="${error}" /></div>
        </c:if>

        <c:if test="${u.admin}">
            <form class="formulario" style="margin-bottom:20px" method="post" action="${ctx}/asignaciones">
                <input type="hidden" name="accion" value="guardar">
                <div class="grid-2">
                    <div class="campo">
                        <label for="idMedico">Médico</label>
                        <select id="idMedico" name="idMedico" required>
                            <option value="">-- Seleccione médico --</option>
                            <c:forEach var="m" items="${medicos}">
                                <option value="${m.idMedico}">
                                    <c:out value="${m.nombreCompleto}" /> (<c:out value="${m.numeroColegiatura}" />)
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="campo">
                        <label for="idSucursalEspecialidad">Sucursal y Especialidad</label>
                        <select id="idSucursalEspecialidad" name="idSucursalEspecialidad" required>
                            <option value="">-- Seleccione sucursal y especialidad --</option>
                            <c:forEach var="se" items="${sucursalEspecialidades}">
                                <option value="${se.idSucursalEspecialidad}"><c:out value="${se.etiqueta}" /></option>
                            </c:forEach>
                        </select>
                    </div>
                </div>
                <div class="acciones acciones-formulario">
                    <button type="submit" class="btn">+ Asignar médico</button>
                </div>
            </form>
        </c:if>

        <form class="barra-filtros" method="get" action="${ctx}/asignaciones">
            <select name="idSucursal">
                <option value="">Todas las sucursales</option>
                <c:forEach var="s" items="${sucursales}">
                    <option value="${s.idSucursal}" ${s.idSucursal == filtroSucursal ? 'selected' : ''}>
                        <c:out value="${s.nombre}" />
                    </option>
                </c:forEach>
            </select>
            <select name="idMedico">
                <option value="">Todos los médicos</option>
                <c:forEach var="m" items="${medicos}">
                    <option value="${m.idMedico}" ${m.idMedico == filtroMedico ? 'selected' : ''}>
                        <c:out value="${m.nombreCompleto}" />
                    </option>
                </c:forEach>
            </select>
            <button type="submit" class="btn btn-secundario">Filtrar</button>
        </form>

        <div class="tabla-contenedor">
            <table class="tabla">
                <thead>
                <tr>
                    <th>Médico</th>
                    <th>Colegiatura</th>
                    <th>Sucursal</th>
                    <th>Especialidad</th>
                    <th>Acciones</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="a" items="${asignaciones}">
                    <tr>
                        <td><c:out value="${a.nombreMedico}" /></td>
                        <td><c:out value="${a.numeroColegiatura}" /></td>
                        <td><c:out value="${a.nombreSucursal}" /></td>
                        <td><c:out value="${a.nombreEspecialidad}" /></td>
                        <td>
                            <div class="acciones">
                                <a class="btn btn-sm btn-secundario" href="${ctx}/horarios?idAsignacion=${a.idAsignacion}">Ver horarios</a>
                                <c:if test="${u.admin}">
                                    <form method="post" action="${ctx}/asignaciones" onsubmit="return confirm('¿Eliminar esta asignación?');">
                                        <input type="hidden" name="accion" value="eliminar">
                                        <input type="hidden" name="id" value="${a.idAsignacion}">
                                        <button type="submit" class="btn btn-sm btn-peligro">Eliminar</button>
                                    </form>
                                </c:if>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty asignaciones and empty error}">
                    <tr><td colspan="5" class="vacio">No hay asignaciones registradas.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </main>
</div>
</body>
</html>
