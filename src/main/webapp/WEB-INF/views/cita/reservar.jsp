<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Reservar Cita Médica</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <div class="encabezado">
            <h1>Reservar Nueva Cita Médica</h1>
            <a class="btn btn-secundario" href="${ctx}/citas">Volver a la agenda</a>
        </div>

        <c:if test="${not empty mensaje}">
            <div class="alerta alerta-exito"><c:out value="${mensaje}" /></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alerta alerta-error"><c:out value="${error}" /></div>
        </c:if>

        <form class="barra-filtros" method="get" action="${ctx}/citas">
            <input type="hidden" name="accion" value="nueva">
            <select name="idSucursal">
                <option value="">Todas las sucursales</option>
                <c:forEach var="s" items="${sucursales}">
                    <option value="${s.idSucursal}" ${s.idSucursal == filtroSucursal ? 'selected' : ''}><c:out value="${s.nombre}" /></option>
                </c:forEach>
            </select>
            <select name="idEspecialidad">
                <option value="">Todas las especialidades</option>
                <c:forEach var="e" items="${especialidades}">
                    <option value="${e.idEspecialidad}" ${e.idEspecialidad == filtroEspecialidad ? 'selected' : ''}><c:out value="${e.nombre}" /></option>
                </c:forEach>
            </select>
            <select name="idMedico">
                <option value="">Todos los médicos</option>
                <c:forEach var="m" items="${medicos}">
                    <option value="${m.idMedico}" ${m.idMedico == filtroMedico ? 'selected' : ''}><c:out value="${m.nombreCompleto}" /></option>
                </c:forEach>
            </select>
            <button type="submit" class="btn btn-secundario">Buscar turnos</button>
        </form>

        <div class="grid-2" style="align-items:start">
            <div class="tabla-contenedor">
                <table class="tabla">
                    <thead>
                    <tr>
                        <th>Fecha</th>
                        <th>Horario</th>
                        <th>Sucursal / Especialidad</th>
                        <th>Médico</th>
                        <th></th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="pm" items="${programaciones}">
                        <tr class="${progSeleccionada != null and progSeleccionada.idProgramacion == pm.idProgramacion ? 'fila-activa' : ''}">
                            <td>${pm.fecha}</td>
                            <td>${pm.horaInicio} - ${pm.horaFin}<br><small class="texto-suave">${pm.duracionCitaMinutos} min/cita</small></td>
                            <td><strong><c:out value="${pm.nombreEspecialidad}" /></strong><br><small class="texto-suave"><c:out value="${pm.nombreSucursal}" /></small></td>
                            <td><c:out value="${pm.nombreMedico}" /></td>
                            <td>
                                <a class="btn btn-sm"
                                   href="${ctx}/citas?accion=nueva&amp;idProgramacion=${pm.idProgramacion}&amp;idSucursal=${filtroSucursal}&amp;idEspecialidad=${filtroEspecialidad}&amp;idMedico=${filtroMedico}">
                                    Ver horarios
                                </a>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty programaciones}">
                        <tr><td colspan="5" class="vacio">No hay turnos programados próximos con esos filtros.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>

            <div class="formulario">
                <c:choose>
                    <c:when test="${progSeleccionada == null}">
                        <h3 style="margin-top:0">1. Selecciona un turno</h3>
                        <p class="texto-suave">Elige un turno de la lista de la izquierda para ver los horarios disponibles y completar tu reserva.</p>
                    </c:when>
                    <c:otherwise>
                        <h3 style="margin-top:0">2. Completar reserva</h3>
                        <p class="texto-suave">
                            <strong><c:out value="${progSeleccionada.nombreMedico}" /></strong> —
                            <c:out value="${progSeleccionada.nombreEspecialidad}" /> (<c:out value="${progSeleccionada.nombreSucursal}" />)<br>
                            Fecha: <strong>${progSeleccionada.fecha}</strong>
                        </p>

                        <form method="post" action="${ctx}/citas">
                            <input type="hidden" name="accion" value="reservar">
                            <input type="hidden" name="idProgramacion" value="${progSeleccionada.idProgramacion}">

                            <c:if test="${not u.paciente}">
                                <div class="campo">
                                    <label for="idPaciente">Paciente</label>
                                    <select id="idPaciente" name="idPaciente" required>
                                        <option value="">-- Seleccione paciente --</option>
                                        <c:forEach var="pac" items="${pacientes}">
                                            <option value="${pac.idPaciente}">
                                                <c:out value="${pac.nombreCompleto}" /> (<c:out value="${pac.numeroDocumento}" />)
                                            </option>
                                        </c:forEach>
                                    </select>
                                </div>
                            </c:if>

                            <div class="campo">
                                <label>Horario disponible</label>
                                <div class="slots-grid">
                                    <c:forEach var="s" items="${slots}" varStatus="st">
                                        <label class="slot-item ${s.disponible ? 'slot-libre' : 'slot-ocupado'}">
                                            <input type="radio" name="slot" value="${s.horaInicio}|${s.horaFin}"
                                                   ${s.disponible ? '' : 'disabled'} required>
                                            <span>${s.horaInicio} - ${s.horaFin}</span>
                                            <small><c:out value="${s.detalle}" /></small>
                                        </label>
                                    </c:forEach>
                                </div>
                            </div>

                            <div class="campo">
                                <label for="motivoCita">Motivo de la consulta</label>
                                <input type="text" id="motivoCita" name="motivoCita" maxlength="250" placeholder="Ej. Control general, evaluación...">
                            </div>

                            <div class="acciones acciones-formulario">
                                <button type="submit" class="btn">Confirmar reserva</button>
                            </div>
                        </form>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </main>
</div>
</body>
</html>
