<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />
<c:set var="vista" value="${requestScope['jakarta.servlet.forward.servlet_path']}" />
<c:set var="agendaActiva" value="${vista eq '/citas' and param.accion ne 'nueva'}" />
<aside class="menu ${u.paciente ? 'menu-portal' : ''}">
    <a class="menu-marca" href="${ctx}/">Clínica San Rafael</a>
    <nav aria-label="Navegación principal">
        <c:if test="${u.admin}">
            <a class="${vista eq '/inicio' or vista eq '/index.jsp' or vista eq '' ? 'menu-activo' : ''}" href="${ctx}/inicio">Resumen</a>
        </c:if>
        <a class="${agendaActiva ? 'menu-activo' : ''}" href="${ctx}/citas">
            ${u.paciente ? 'Mis citas' : u.medico ? 'Mi agenda' : u.recepcionista ? 'Turnos de hoy' : 'Agenda'}
        </a>
        <c:if test="${u.paciente}">
            <a class="${param.accion eq 'nueva' ? 'menu-activo' : ''}" href="${ctx}/citas?accion=nueva">Reservar una cita</a>
        </c:if>
        <c:if test="${u.recepcionista}">
            <a class="${reporteRecepcion ? 'menu-activo' : ''}" href="${ctx}/inicio?accion=reportes">Reportes</a>
        </c:if>
        <c:if test="${u.admin or u.recepcionista or u.medico}">
            <a class="${vista eq '/pacientes' ? 'menu-activo' : ''}" href="${ctx}/pacientes">${u.medico ? 'Mis pacientes' : 'Pacientes'}</a>
        </c:if>
        <c:if test="${u.admin}">
            <details class="menu-grupo">
                <summary>Planificación</summary>
                <a href="${ctx}/programaciones">Programación médica</a>
                <a href="${ctx}/horarios">Horarios semanales</a>
                <a href="${ctx}/asignaciones">Asignaciones</a>
            </details>
            <details class="menu-grupo">
                <summary>Catálogos</summary>
                <a href="${ctx}/medicos">Médicos</a>
                <a href="${ctx}/especialidades">Especialidades</a>
                <a href="${ctx}/clinicas">Clínicas</a>
                <a href="${ctx}/sucursales">Sucursales</a>
            </details>
            <a class="${vista eq '/usuarios' ? 'menu-activo' : ''}" href="${ctx}/usuarios">Usuarios y roles</a>
            <a href="${ctx}/inicio#reportes">Reportes</a>
        </c:if>
    </nav>
    <details class="menu-usuario">
        <summary><strong><c:out value="${u.nombre}" /></strong></summary>
        <small>${u.admin ? 'Administración' : u.recepcionista ? 'Recepción' : u.medico ? 'Profesional médico' : 'Paciente'}</small>
        <a href="${ctx}/logout">Cerrar sesión</a>
        <a href="${ctx}/logout?todas=1">Cerrar en todos los equipos</a>
    </details>
</aside>
