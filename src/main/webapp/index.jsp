<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ page import="com.sandovalpurisaca.sistemaclinica.dao.CitaMedicaDAO, com.sandovalpurisaca.sistemaclinica.seguridad.UsuarioSesion" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    UsuarioSesion usuario = (UsuarioSesion) request.getAttribute("usuarioActual");
    if (usuario != null && (usuario.isAdmin() || usuario.isRecepcionista())) {
        try {
            request.setAttribute("resumen", new CitaMedicaDAO().resumenDashboard());
        } catch (java.sql.SQLException ignored) {
        }
    }
%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Sistema de Clínica</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <div class="encabezado">
            <div>
                <h1>Sistema de Gestión Clínica</h1>
                <p class="texto-suave">Bienvenido, <strong><c:out value="${u.nombre}" /></strong> (<c:out value="${u.rol}" />)</p>
            </div>
            <div class="acciones">
                <c:if test="${u.admin or u.recepcionista or u.paciente}">
                    <a class="btn" href="${ctx}/citas?accion=nueva">+ Reservar cita</a>
                </c:if>
                <a class="btn btn-secundario" href="${ctx}/citas">Ver agenda</a>
            </div>
        </div>

        <c:if test="${not empty resumen}">
            <div class="tarjetas-dashboard">
                <div class="tarjeta-metrica">
                    <span class="metrica-valor">${resumen.citasHoy}</span>
                    <span class="metrica-etiqueta">Citas para hoy</span>
                </div>
                <div class="tarjeta-metrica">
                    <span class="metrica-valor">${resumen.citasActivas}</span>
                    <span class="metrica-etiqueta">Citas activas</span>
                </div>
                <div class="tarjeta-metrica">
                    <span class="metrica-valor">${resumen.turnosProximos}</span>
                    <span class="metrica-etiqueta">Turnos próximos</span>
                </div>
                <div class="tarjeta-metrica">
                    <span class="metrica-valor">${resumen.totalPacientes}</span>
                    <span class="metrica-etiqueta">Pacientes</span>
                </div>
                <div class="tarjeta-metrica">
                    <span class="metrica-valor">${resumen.totalMedicos}</span>
                    <span class="metrica-etiqueta">Médicos</span>
                </div>
                <div class="tarjeta-metrica">
                    <span class="metrica-valor">${resumen.totalSucursales}</span>
                    <span class="metrica-etiqueta">Sucursales</span>
                </div>
            </div>
        </c:if>

        <section class="tarjeta-inicio" style="max-width:none">
            <h2>Accesos rápidos</h2>
            <p class="texto-suave">Selecciona el módulo con el que deseas trabajar:</p>
            <div class="acciones">
                <a class="btn" href="${ctx}/citas">Agenda de citas</a>
                <c:if test="${u.admin or u.recepcionista or u.paciente}">
                    <a class="btn btn-secundario" href="${ctx}/citas?accion=nueva">Reservar nueva cita</a>
                </c:if>
                <c:if test="${u.admin or u.recepcionista or u.medico}">
                    <a class="btn btn-secundario" href="${ctx}/pacientes">Pacientes</a>
                </c:if>
                <c:if test="${u.admin or u.recepcionista}">
                    <a class="btn btn-secundario" href="${ctx}/programaciones">Programación médica</a>
                    <a class="btn btn-secundario" href="${ctx}/medicos">Médicos</a>
                </c:if>
                <c:if test="${u.admin}">
                    <a class="btn btn-secundario" href="${ctx}/sucursales">Sucursales</a>
                    <a class="btn btn-secundario" href="${ctx}/usuarios">Usuarios</a>
                </c:if>
            </div>
        </section>
    </main>
</div>
</body>
</html>
