<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Bloqueos de Horario</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido contenedor-angosto">
        <div class="encabezado">
            <div>
                <h1>Bloqueos de Horario</h1>
                <p class="texto-suave">
                    Turno del ${programacion.fecha} (${programacion.horaInicio} - ${programacion.horaFin}) —
                    <c:out value="${programacion.nombreMedico}" /> (<c:out value="${programacion.nombreSucursal}" /> / <c:out value="${programacion.nombreEspecialidad}" />)
                </p>
            </div>
            <a class="btn btn-secundario" href="${ctx}/programaciones">Volver a programación</a>
        </div>

        <c:if test="${not empty mensaje}">
            <div class="alerta alerta-exito"><c:out value="${mensaje}" /></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alerta alerta-error"><c:out value="${error}" /></div>
        </c:if>

        <form class="formulario" style="margin-bottom:20px" method="post" action="${ctx}/programaciones">
            <input type="hidden" name="accion" value="agregarBloqueo">
            <input type="hidden" name="idProgramacion" value="${programacion.idProgramacion}">
            <div class="grid-3">
                <div class="campo">
                    <label for="horaInicio">Hora inicio</label>
                    <input type="time" id="horaInicio" name="horaInicio" min="${programacion.horaInicio}" max="${programacion.horaFin}" required>
                </div>
                <div class="campo">
                    <label for="horaFin">Hora fin</label>
                    <input type="time" id="horaFin" name="horaFin" min="${programacion.horaInicio}" max="${programacion.horaFin}" required>
                </div>
                <div class="campo">
                    <label for="motivo">Motivo</label>
                    <input type="text" id="motivo" name="motivo" maxlength="250" placeholder="Ej. Capacitación, emergencia" required>
                </div>
            </div>
            <div class="acciones acciones-formulario">
                <button type="submit" class="btn">+ Agregar bloqueo</button>
            </div>
        </form>

        <div class="tabla-contenedor">
            <table class="tabla">
                <thead>
                <tr>
                    <th>Hora inicio</th>
                    <th>Hora fin</th>
                    <th>Motivo</th>
                    <th>Acciones</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="b" items="${bloqueos}">
                    <tr>
                        <td>${b.horaInicio}</td>
                        <td>${b.horaFin}</td>
                        <td><c:out value="${b.motivo}" /></td>
                        <td>
                            <form method="post" action="${ctx}/programaciones" onsubmit="return confirm('¿Eliminar este bloqueo?');">
                                <input type="hidden" name="accion" value="eliminarBloqueo">
                                <input type="hidden" name="idProgramacion" value="${programacion.idProgramacion}">
                                <input type="hidden" name="idBloqueo" value="${b.idBloqueo}">
                                <button type="submit" class="btn btn-sm btn-peligro">Eliminar</button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty bloqueos}">
                    <tr><td colspan="4" class="vacio">No hay bloqueos registrados en este turno.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </main>
</div>
</body>
</html>
