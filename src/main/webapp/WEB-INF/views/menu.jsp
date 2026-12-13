<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />

<aside class="menu">
    <div class="menu-marca">Sistema Clínica</div>
    <nav>
        <p class="menu-titulo">General</p>
        <a href="${ctx}/">Inicio</a>

        <p class="menu-titulo">Agenda y Atención</p>
        <a href="${ctx}/citas">Agenda de citas</a>
        <c:if test="${u.admin or u.recepcionista or u.paciente}">
            <a href="${ctx}/citas?accion=nueva">Reservar nueva cita</a>
        </c:if>
        <c:if test="${u.admin or u.recepcionista or u.medico}">
            <a href="${ctx}/pacientes">Pacientes</a>
        </c:if>

        <c:if test="${u.admin or u.recepcionista or u.medico}">
            <p class="menu-titulo">Planificación</p>
            <a href="${ctx}/programaciones">Programación médica</a>
            <a href="${ctx}/horarios">Horarios semanales</a>
            <a href="${ctx}/asignaciones">Asignación de médicos</a>

            <p class="menu-titulo">Catálogos</p>
            <a href="${ctx}/medicos">Médicos</a>
            <a href="${ctx}/especialidades">Especialidades</a>
            <a href="${ctx}/clinicas">Clínicas</a>
            <a href="${ctx}/sucursales">Sucursales</a>
        </c:if>

        <c:if test="${u.admin}">
            <p class="menu-titulo">Administración</p>
            <a href="${ctx}/usuarios">Usuarios y roles</a>
            <a href="${ctx}/TestJPA.jsp">Probar conexión JPA</a>
            <a href="${ctx}/TestConexion.jsp">Probar conexión JDBC</a>
        </c:if>
    </nav>

    <div class="menu-usuario">
        <strong><c:out value="${u.nombre}" /></strong>
        <span class="rol"><c:out value="${u.rol}" /></span>
        <small>Sesión válida hasta
            <fmt:formatDate value="${u.expira}" pattern="HH:mm" timeZone="America/Lima" /></small>
        <a href="${ctx}/logout">Cerrar sesión</a>
        <a href="${ctx}/logout?todas=1" class="secundario">Cerrar en todos los equipos</a>
    </div>
</aside>
