<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Resumen | Clínica San Rafael</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <header class="encabezado">
            <div>
                <h1>Resumen de la clínica</h1>
                <p class="texto-suave"><c:out value="${usuarioActual.nombre}" /></p>
            </div>
            <a class="btn" href="${ctx}/citas?accion=nueva">Nueva cita</a>
        </header>
        <c:if test="${not empty error}"><p role="alert" class="alerta alerta-error"><c:out value="${error}" /></p></c:if>
        <form id="reportes" class="barra-filtros" method="get" action="${ctx}/inicio">
            <c:if test="${reporteRecepcion}"><input type="hidden" name="accion" value="reportes"></c:if>
            <label class="filtro">Desde <input type="date" name="desde" value="${desde}" required></label>
            <label class="filtro">Hasta <input type="date" name="hasta" value="${hasta}" required></label>
            <label class="filtro">Sucursal
                <select name="idSucursal">
                    <option value="">Todas las sedes</option>
                    <c:forEach var="sede" items="${sucursales}">
                        <option value="${sede.idSucursal}" ${sede.idSucursal eq filtroSucursal ? 'selected' : ''}><c:out value="${sede.nombre}" /></option>
                    </c:forEach>
                </select>
            </label>
            <button type="submit" class="btn btn-secundario">Aplicar filtros</button>
        </form>
        <c:if test="${not empty total}">
            <div class="tarjetas-dashboard resumen-metricas">
                <div class="tarjeta-metrica"><span class="metrica-etiqueta">Citas del período</span><strong class="metrica-valor">${total}</strong></div>
                <div class="tarjeta-metrica"><span class="metrica-etiqueta">Atendidas</span><strong class="metrica-valor">${atendidas}</strong></div>
                <div class="tarjeta-metrica"><span class="metrica-etiqueta">No asistieron</span><strong class="metrica-valor">${ausencias}</strong></div>
                <div class="tarjeta-metrica"><span class="metrica-etiqueta">Canceladas</span><strong class="metrica-valor">${canceladas}</strong></div>
            </div>
        </c:if>
        <div class="${usuarioActual.admin ? 'grid-2' : ''}">
            <section class="panel">
                <h2>Citas por sede</h2>
                <c:forEach var="sede" items="${resumen}">
                    <div class="grafico-fila">
                        <span><c:out value="${sede.sucursal}" /></span>
                        <meter min="0" max="${total}" value="${sede.total}" aria-label="Citas de <c:out value='${sede.sucursal}' />"></meter>
                        <strong>${sede.total}</strong>
                    </div>
                </c:forEach>
                <c:if test="${empty resumen}"><p class="texto-suave">No hay citas para los filtros elegidos.</p></c:if>
            </section>
            <c:if test="${usuarioActual.admin}">
            <section class="panel">
                <h2>Usuarios y roles</h2>
                <div class="tabla-contenedor tabla-panel">
                    <table class="tabla">
                        <thead><tr><th>Nombre completo</th><th>Rol</th><th>Estado</th></tr></thead>
                        <tbody>
                        <c:forEach var="cuenta" items="${usuariosVisibles}">
                            <c:set var="rol" value="${cuenta.tipoUsuario.nombre}" />
                            <tr>
                                <td><c:out value="${cuenta.persona.nombreCompleto}" /></td>
                                <td>${rol eq 'ADMINISTRADOR' ? 'Administración' : rol eq 'RECEPCIONISTA' ? 'Recepción' : rol eq 'MEDICO' ? 'Médico' : 'Paciente'}</td>
                                <td>${cuenta.activo ? 'Activo' : 'Inactivo'}</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
                <a class="enlace-panel" href="${ctx}/usuarios">Gestionar usuarios</a>
            </section>
            </c:if>
        </div>
    </main>
</div>
</body>
</html>

