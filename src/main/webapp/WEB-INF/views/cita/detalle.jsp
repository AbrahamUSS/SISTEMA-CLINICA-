<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${usuarioActual}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Detalle de cita | Clínica San Rafael</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout ${u.paciente ? 'layout-portal' : ''}">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <a class="volver" href="${ctx}/citas">← ${u.paciente ? 'Mis citas' : 'Volver a la agenda'}</a>
        <header class="encabezado">
            <h1>Detalle de cita</h1>
            <span class="badge badge-${cita.estado}"><c:out value="${cita.etiquetaEstado}" /></span>
        </header>
        <jsp:include page="mensajes.jsp" />
        <div class="grid-2">
            <section class="panel">
                <h2>Datos de la cita</h2>
                <dl class="ficha-cita">
                    <dt>Paciente</dt><dd><c:out value="${cita.nombrePaciente}" /></dd>
                    <dt>Médico</dt><dd><c:out value="${cita.nombreMedico}" /></dd>
                    <dt>Especialidad</dt><dd><c:out value="${cita.nombreEspecialidad}" /></dd>
                    <dt>Fecha y hora</dt><dd>${cita.fecha} · ${cita.horaInicio}–${cita.horaFin}</dd>
                    <dt>Sucursal</dt><dd><c:out value="${cita.nombreSucursal}" /></dd>
                    <c:if test="${not empty cita.nombreConsultorio}">
                        <dt>Consultorio</dt><dd><c:out value="${cita.nombreConsultorio}" /></dd>
                    </c:if>
                    <c:if test="${not empty cita.motivoCita}">
                        <dt>Motivo</dt><dd><c:out value="${cita.motivoCita}" /></dd>
                    </c:if>
                </dl>
                <c:set var="citaAccion" value="${cita}" scope="request" />
                <jsp:include page="acciones.jsp" />
            </section>
            <section class="panel">
                <h2>Historial de la cita</h2>
                <ol class="historial">
                    <c:forEach var="evento" items="${historial}">
                        <li>
                            <strong><c:out value="${evento.accion}" /></strong>
                            <small class="texto-suave">${evento.fecha}<c:if test="${not u.paciente and not empty evento.actor}"> · <c:out value="${evento.actor}" /></c:if></small>
                            <c:if test="${not empty evento.anterior}">
                                <small>Antes: ${evento.anterior} · Nuevo: ${evento.nuevo}</small>
                            </c:if>
                        </li>
                    </c:forEach>
                </ol>
                <c:if test="${empty historial}"><p class="texto-suave">Esta cita todavía no tiene cambios registrados.</p></c:if>
            </section>
        </div>
    </main>
</div>
</body>
</html>

