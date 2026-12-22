<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${usuarioActual}" />
<c:set var="titulo" value="${u.medico ? 'Mi agenda' : u.paciente ? 'Mis citas' : u.recepcionista ? 'Turnos de hoy' : 'Agenda de citas'}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${titulo} | Clínica San Rafael</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout ${u.paciente ? 'layout-portal' : ''}">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <header class="encabezado">
            <div>
                <h1>${titulo}</h1>
                <p class="texto-suave"><c:out value="${u.nombre}" /></p>
            </div>
            <c:if test="${u.admin or u.recepcionista or u.paciente}">
                <a class="btn" href="${ctx}/citas?accion=nueva">${u.paciente ? 'Reservar una cita' : '+ Nueva cita'}</a>
            </c:if>
        </header>
        <jsp:include page="mensajes.jsp" />

        <c:if test="${u.recepcionista}">
            <nav class="pestanas" aria-label="Cola de recepción">
                <c:forEach var="tab" items="${['', 'EN_ESPERA', 'ATENDIDA']}">
                    <c:url var="rutaTab" value="/citas">
                        <c:param name="desde" value="${desde}" /><c:param name="hasta" value="${hasta}" />
                        <c:param name="idSucursal" value="${filtroSucursal}" /><c:param name="idMedico" value="${filtroMedico}" />
                        <c:param name="q" value="${q}" /><c:param name="estado" value="${tab}" />
                    </c:url>
                    <a class="${filtroEstado eq tab ? 'pestana-activa' : ''}" href="<c:out value='${rutaTab}' />">
                        ${tab eq 'EN_ESPERA' ? 'En espera' : tab eq 'ATENDIDA' ? 'Atendidas' : 'Todas'}
                    </a>
                </c:forEach>
            </nav>
        </c:if>

        <form class="barra-filtros" method="get" action="${ctx}/citas">
            <label class="filtro">Desde <input name="desde" type="date" value="${desde}" required></label>
            <label class="filtro">Hasta <input name="hasta" type="date" value="${hasta}" required></label>
            <label class="filtro">Sucursal
                <select name="idSucursal">
                    <option value="">Todas las sedes</option>
                    <c:forEach var="s" items="${sucursales}">
                        <option value="${s.idSucursal}" ${s.idSucursal eq filtroSucursal ? 'selected' : ''}><c:out value="${s.nombre}" /></option>
                    </c:forEach>
                </select>
            </label>
            <c:if test="${u.admin or u.recepcionista}">
                <label class="filtro">Médico
                    <select name="idMedico">
                        <option value="">Todos los médicos</option>
                        <c:forEach var="m" items="${medicos}">
                            <option value="${m.idMedico}" ${m.idMedico eq filtroMedico ? 'selected' : ''}><c:out value="${m.nombreCompleto}" /></option>
                        </c:forEach>
                    </select>
                </label>
                <label class="filtro">Paciente <input name="q" type="search" value="${fn:escapeXml(q)}" placeholder="Nombre o documento"></label>
            </c:if>
            <label class="filtro">Estado
                <select name="estado">
                    <option value="">Todos</option>
                    <c:forEach var="e" items="${{'PROGRAMADA':'Programada','CONFIRMADA':'Confirmada','EN_ESPERA':'En espera','ATENDIDA':'Atendida','NO_ASISTIO':'No asistió','CANCELADA':'Cancelada'}}">
                        <option value="${e.key}" ${filtroEstado eq e.key ? 'selected' : ''}>${e.value}</option>
                    </c:forEach>
                </select>
            </label>
            <button class="btn btn-secundario" type="submit">Filtrar</button>
        </form>

        <c:choose>
            <c:when test="${empty citas}">
                <section class="panel"><p class="texto-suave">No hay citas con estos filtros.</p></section>
            </c:when>
            <c:when test="${u.medico}">
                <div class="grid-2">
                    <section class="panel panel-agenda" aria-label="Citas del médico">
                        <c:forEach var="cita" items="${citas}">
                            <a class="turno-item ${seleccion.idCita eq cita.idCita ? 'turno-activo' : ''}"
                               href="${ctx}/citas?accion=detalle&amp;id=${cita.idCita}">
                                <span class="turno-hora"><small>${cita.fecha}</small><strong>${cita.horaInicio}</strong></span>
                                <span><strong><c:out value="${cita.nombrePaciente}" /></strong>
                                    <small class="texto-suave"><c:out value="${cita.etiquetaEstado}" /></small></span>
                            </a>
                        </c:forEach>
                    </section>
                    <section class="panel">
                        <h2><c:out value="${seleccion.nombrePaciente}" /></h2>
                        <span class="badge badge-${seleccion.estado}"><c:out value="${seleccion.etiquetaEstado}" /></span>
                        <p><c:out value="${seleccion.nombreEspecialidad}" /> · <c:out value="${seleccion.nombreSucursal}" /></p>
                        <p>${seleccion.fecha} · ${seleccion.horaInicio}–${seleccion.horaFin}
                            <c:if test="${not empty seleccion.nombreConsultorio}"> · <c:out value="${seleccion.nombreConsultorio}" /></c:if></p>
                        <c:if test="${not empty seleccion.motivoCita}">
                            <p class="texto-suave">Motivo de la consulta</p><p><c:out value="${seleccion.motivoCita}" /></p>
                        </c:if>
                        <c:set var="citaAccion" value="${seleccion}" scope="request" />
                        <c:set var="origenAccion" value="agenda" scope="request" />
                        <jsp:include page="acciones.jsp" />
                        <a class="enlace-panel" href="${ctx}/citas?accion=detalle&amp;id=${seleccion.idCita}">Ver detalle de cita</a>
                    </section>
                </div>
            </c:when>
            <c:when test="${u.paciente}">
                <div class="citas-portal">
                    <c:forEach var="cita" items="${citas}">
                        <article class="panel cita-paciente">
                            <div><span class="badge badge-${cita.estado}"><c:out value="${cita.etiquetaEstado}" /></span>
                                <h2><c:out value="${cita.nombreEspecialidad}" /></h2>
                                <p><c:out value="${cita.nombreMedico}" /> · <c:out value="${cita.nombreSucursal}" /></p></div>
                            <div><strong>${cita.fecha} · ${cita.horaInicio}</strong>
                                <a class="enlace-panel" href="${ctx}/citas?accion=detalle&amp;id=${cita.idCita}">Ver cita</a></div>
                        </article>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="tabla-contenedor">
                    <table class="tabla tabla-turnos">
                        <thead><tr><th>Fecha y hora</th><th>Paciente</th><th>Médico</th><th>Sucursal</th><th>Estado</th><th>Acciones</th></tr></thead>
                        <tbody>
                        <c:forEach var="cita" items="${citas}">
                            <tr class="${cita.estado eq 'EN_ESPERA' ? 'fila-activa' : ''}">
                                <td><strong>${cita.horaInicio}</strong><br><small>${cita.fecha}</small></td>
                                <td><strong><c:out value="${cita.nombrePaciente}" /></strong></td>
                                <td><c:out value="${cita.nombreMedico}" /><br><small class="texto-suave"><c:out value="${cita.nombreEspecialidad}" /></small></td>
                                <td><c:out value="${cita.nombreSucursal}" />
                                    <c:if test="${not empty cita.nombreConsultorio}"><br><small><c:out value="${cita.nombreConsultorio}" /></small></c:if></td>
                                <td><span class="badge badge-${cita.estado}"><c:out value="${cita.etiquetaEstado}" /></span></td>
                                <td><div class="acciones">
                                    <c:set var="citaAccion" value="${cita}" scope="request" />
                                    <c:set var="origenAccion" value="agenda" scope="request" />
                                    <jsp:include page="acciones.jsp" />
                                    <a class="btn btn-sm btn-secundario" href="${ctx}/citas?accion=detalle&amp;id=${cita.idCita}">Detalle</a>
                                </div></td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </main>
</div>
</body>
</html>
