<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Citas Médicas</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <div class="encabezado">
            <h1>Agenda de Citas Médicas</h1>
            <div class="acciones">
                <c:if test="${u.admin or u.recepcionista or u.paciente}">
                    <a class="btn" href="${ctx}/citas?accion=nueva">+ Reservar nueva cita</a>
                </c:if>
            </div>
        </div>

        <c:if test="${not empty mensaje}">
            <div class="alerta alerta-exito"><c:out value="${mensaje}" /></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alerta alerta-error"><c:out value="${error}" /></div>
        </c:if>

        <form class="barra-filtros" method="get" action="${ctx}/citas">
            <input type="date" name="desde" value="${desde}">
            <input type="date" name="hasta" value="${hasta}">
            <select name="idSucursal">
                <option value="">Todas las sucursales</option>
                <c:forEach var="s" items="${sucursales}">
                    <option value="${s.idSucursal}" ${s.idSucursal == filtroSucursal ? 'selected' : ''}><c:out value="${s.nombre}" /></option>
                </c:forEach>
            </select>
            <c:if test="${not u.medico}">
                <select name="idMedico">
                    <option value="">Todos los médicos</option>
                    <c:forEach var="m" items="${medicos}">
                        <option value="${m.idMedico}" ${m.idMedico == filtroMedico ? 'selected' : ''}><c:out value="${m.nombreCompleto}" /></option>
                    </c:forEach>
                </select>
            </c:if>
            <select name="estado">
                <option value="">Todos los estados</option>
                <option value="PROGRAMADA" ${filtroEstado == 'PROGRAMADA' ? 'selected' : ''}>PROGRAMADA</option>
                <option value="CONFIRMADA" ${filtroEstado == 'CONFIRMADA' ? 'selected' : ''}>CONFIRMADA</option>
                <option value="CANCELADA" ${filtroEstado == 'CANCELADA' ? 'selected' : ''}>CANCELADA</option>
            </select>
            <button type="submit" class="btn btn-secundario">Filtrar</button>
        </form>

        <div class="tabla-contenedor">
            <table class="tabla">
                <thead>
                <tr>
                    <th>Fecha</th>
                    <th>Horario</th>
                    <th>Paciente</th>
                    <th>Sucursal</th>
                    <th>Especialidad</th>
                    <th>Médico</th>
                    <th>Motivo</th>
                    <th>Estado</th>
                    <th>Acciones</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="c" items="${citas}">
                    <tr>
                        <td>${c.fecha}</td>
                        <td>${c.horaInicio} - ${c.horaFin}</td>
                        <td>
                            <strong><c:out value="${c.nombrePaciente}" /></strong><br>
                            <small class="texto-suave"><c:out value="${c.documentoPaciente}" /></small>
                        </td>
                        <td><c:out value="${c.nombreSucursal}" /></td>
                        <td><c:out value="${c.nombreEspecialidad}" /></td>
                        <td><c:out value="${c.nombreMedico}" /></td>
                        <td><c:out value="${c.motivoCita}" /></td>
                        <td>
                            <span class="badge badge-${c.estado}"><c:out value="${c.estado}" /></span>
                        </td>
                        <td>
                            <div class="acciones">
                                <c:if test="${c.estado == 'PROGRAMADA' and (u.admin or u.recepcionista or u.medico)}">
                                    <form method="post" action="${ctx}/citas">
                                        <input type="hidden" name="accion" value="confirmar">
                                        <input type="hidden" name="id" value="${c.idCita}">
                                        <button type="submit" class="btn btn-sm">Confirmar</button>
                                    </form>
                                </c:if>
                                <c:if test="${c.estado != 'CANCELADA'}">
                                    <form method="post" action="${ctx}/citas" onsubmit="return confirm('¿Cancelar esta cita médica?');">
                                        <input type="hidden" name="accion" value="cancelar">
                                        <input type="hidden" name="id" value="${c.idCita}">
                                        <button type="submit" class="btn btn-sm btn-peligro">Cancelar</button>
                                    </form>
                                </c:if>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty citas and empty error}">
                    <tr><td colspan="9" class="vacio">No hay citas médicas para los filtros seleccionados.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </main>
</div>
</body>
</html>
