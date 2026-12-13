<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Horarios Médicos</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <div class="encabezado">
            <h1>Horarios Semanales de Atención</h1>
            <a class="btn btn-secundario" href="${ctx}/programaciones">Ir a Programación de Turnos</a>
        </div>

        <c:if test="${not empty mensaje}">
            <div class="alerta alerta-exito"><c:out value="${mensaje}" /></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alerta alerta-error"><c:out value="${error}" /></div>
        </c:if>

        <c:if test="${u.admin}">
            <form class="formulario" style="margin-bottom:20px" method="post" action="${ctx}/horarios">
                <input type="hidden" name="accion" value="guardar">
                <div class="grid-2">
                    <div class="campo">
                        <label for="idAsignacion">Médico / Sucursal / Especialidad</label>
                        <select id="idAsignacion" name="idAsignacion" required>
                            <option value="">-- Seleccione asignación --</option>
                            <c:forEach var="a" items="${asignaciones}">
                                <option value="${a.idAsignacion}" ${a.idAsignacion == filtroAsignacion ? 'selected' : ''}>
                                    <c:out value="${a.etiqueta}" />
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="campo">
                        <label for="diaSemana">Día de la semana</label>
                        <select id="diaSemana" name="diaSemana" required>
                            <option value="1">Lunes</option>
                            <option value="2">Martes</option>
                            <option value="3">Miércoles</option>
                            <option value="4">Jueves</option>
                            <option value="5">Viernes</option>
                            <option value="6">Sábado</option>
                            <option value="7">Domingo</option>
                        </select>
                    </div>
                </div>
                <div class="grid-4">
                    <div class="campo">
                        <label for="horaInicio">Hora inicio</label>
                        <input type="time" id="horaInicio" name="horaInicio" required>
                    </div>
                    <div class="campo">
                        <label for="horaFin">Hora fin</label>
                        <input type="time" id="horaFin" name="horaFin" required>
                    </div>
                    <div class="campo">
                        <label for="vigenteDesde">Vigente desde</label>
                        <input type="date" id="vigenteDesde" name="vigenteDesde" required>
                    </div>
                    <div class="campo">
                        <label for="vigenteHasta">Vigente hasta (opcional)</label>
                        <input type="date" id="vigenteHasta" name="vigenteHasta">
                    </div>
                </div>
                <div class="acciones acciones-formulario">
                    <button type="submit" class="btn">+ Registrar horario</button>
                </div>
            </form>
        </c:if>

        <div class="tabla-contenedor">
            <table class="tabla">
                <thead>
                <tr>
                    <th>Médico</th>
                    <th>Sucursal</th>
                    <th>Especialidad</th>
                    <th>Día</th>
                    <th>Horario</th>
                    <th>Vigencia</th>
                    <th>Acciones</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="h" items="${horarios}">
                    <tr>
                        <td><c:out value="${h.nombreMedico}" /></td>
                        <td><c:out value="${h.nombreSucursal}" /></td>
                        <td><c:out value="${h.nombreEspecialidad}" /></td>
                        <td><c:out value="${h.nombreDia}" /></td>
                        <td>${h.horaInicio} - ${h.horaFin}</td>
                        <td>${h.vigenteDesde} <c:if test="${not empty h.vigenteHasta}">al ${h.vigenteHasta}</c:if><c:if test="${empty h.vigenteHasta}">(indefinido)</c:if></td>
                        <td>
                            <c:choose>
                                <c:when test="${u.admin}">
                                    <form method="post" action="${ctx}/horarios" onsubmit="return confirm('¿Eliminar este horario?');">
                                        <input type="hidden" name="accion" value="eliminar">
                                        <input type="hidden" name="id" value="${h.idHorario}">
                                        <button type="submit" class="btn btn-sm btn-peligro">Eliminar</button>
                                    </form>
                                </c:when>
                                <c:otherwise><span class="texto-suave">Solo lectura</span></c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty horarios and empty error}">
                    <tr><td colspan="7" class="vacio">No hay horarios semanales registrados.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </main>
</div>
</body>
</html>
