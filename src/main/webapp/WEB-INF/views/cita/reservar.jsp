<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${usuarioActual}" />
<c:set var="reprogramar" value="${not empty citaOriginal}" />
<c:set var="accion" value="${reprogramar ? 'reprogramar' : 'nueva'}" />
<c:set var="titulo" value="${reprogramar ? 'Reprogramar cita' : 'Reservar una cita'}" />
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
                <c:if test="${reprogramar}"><p class="texto-suave"><c:out value="${citaOriginal.nombrePaciente}" /> · Horario actual: ${citaOriginal.fecha} a las ${citaOriginal.horaInicio}</p></c:if>
            </div>
            <a class="btn btn-secundario" href="${ctx}/citas${reprogramar ? '?accion=detalle&id='.concat(citaOriginal.idCita) : ''}">Volver</a>
        </header>
        <jsp:include page="mensajes.jsp" />
        <c:if test="${not sinPerfil}">
            <ol class="pasos" aria-label="Pasos de la reserva">
                <li class="${empty progSeleccionada ? 'paso-activo' : ''}">Especialidad y turno</li>
                <li class="${not empty progSeleccionada and empty slotElegido ? 'paso-activo' : ''}">Horario</li>
                <li class="${not empty slotElegido ? 'paso-activo' : ''}">Confirmación</li>
            </ol>

            <form method="get" action="${ctx}/citas" class="barra-filtros">
                <input type="hidden" name="accion" value="${accion}">
                <c:if test="${reprogramar}"><input type="hidden" name="id" value="${citaOriginal.idCita}"></c:if>
                <label class="filtro">Especialidad
                    <select name="idEspecialidad">
                        <option value="">Todas las especialidades</option>
                        <c:forEach var="e" items="${especialidades}">
                            <option value="${e.idEspecialidad}" ${e.idEspecialidad eq filtroEspecialidad ? 'selected' : ''}><c:out value="${e.nombre}" /></option>
                        </c:forEach>
                    </select>
                </label>
                <label class="filtro">Sucursal
                    <select name="idSucursal">
                        <option value="">Todas las sedes</option>
                        <c:forEach var="s" items="${sucursales}">
                            <option value="${s.idSucursal}" ${s.idSucursal eq filtroSucursal ? 'selected' : ''}><c:out value="${s.nombre}" /></option>
                        </c:forEach>
                    </select>
                </label>
                <label class="filtro">Médico
                    <select name="idMedico">
                        <option value="">Todos los médicos</option>
                        <c:forEach var="m" items="${medicos}">
                            <option value="${m.idMedico}" ${m.idMedico eq filtroMedico ? 'selected' : ''}><c:out value="${m.nombreCompleto}" /></option>
                        </c:forEach>
                    </select>
                </label>
                <button type="submit" class="btn btn-secundario">Buscar turnos</button>
            </form>

            <div class="reserva-grid">
                <section class="panel panel-agenda">
                    <h2>Turnos disponibles</h2>
                    <div class="lista-turnos">
                        <c:forEach var="turno" items="${programaciones}">
                            <c:url var="rutaTurno" value="/citas">
                                <c:param name="accion" value="${accion}" /><c:param name="id" value="${citaOriginal.idCita}" />
                                <c:param name="idProgramacion" value="${turno.idProgramacion}" />
                                <c:param name="idSucursal" value="${filtroSucursal}" /><c:param name="idEspecialidad" value="${filtroEspecialidad}" />
                                <c:param name="idMedico" value="${filtroMedico}" />
                            </c:url>
                            <a class="turno-item ${turno.idProgramacion eq progSeleccionada.idProgramacion ? 'turno-activo' : ''}" href="<c:out value='${rutaTurno}' />">
                                <span class="turno-hora"><strong>${turno.fecha}</strong><small>${turno.horaInicio}–${turno.horaFin}</small></span>
                                <span><strong><c:out value="${turno.nombreMedico}" /></strong>
                                    <small class="texto-suave"><c:out value="${turno.nombreEspecialidad}" /> · <c:out value="${turno.nombreSucursal}" /></small></span>
                            </a>
                        </c:forEach>
                    </div>
                    <c:if test="${empty programaciones}"><p class="texto-suave">No hay turnos próximos con estos filtros.</p></c:if>
                </section>
                <section class="panel panel-reserva">
                    <c:choose>
                        <c:when test="${empty progSeleccionada}">
                            <h2>Elige un turno</h2>
                            <p class="texto-suave">Selecciona un turno para consultar sus horas disponibles.</p>
                        </c:when>
                        <c:otherwise>
                            <h2>${empty slotElegido ? 'Elige un horario' : 'Revisa tu cita'}</h2>
                            <dl class="ficha-cita">
                                <dt>Médico</dt><dd><c:out value="${progSeleccionada.nombreMedico}" /></dd>
                                <dt>Especialidad</dt><dd><c:out value="${progSeleccionada.nombreEspecialidad}" /></dd>
                                <dt>Sucursal</dt><dd><c:out value="${progSeleccionada.nombreSucursal}" /></dd>
                                <c:if test="${not empty progSeleccionada.nombreConsultorio}">
                                    <dt>Consultorio</dt><dd><c:out value="${progSeleccionada.nombreConsultorio}" /></dd>
                                </c:if>
                                <dt>Fecha</dt><dd>${progSeleccionada.fecha}</dd>
                                <c:if test="${not empty slotElegido}"><dt>Hora</dt><dd>${slotElegido.horaInicio}–${slotElegido.horaFin}</dd></c:if>
                            </dl>
                            <c:choose>
                                <c:when test="${empty slotElegido}">
                                    <form method="get" action="${ctx}/citas">
                                        <input type="hidden" name="accion" value="${accion}">
                                        <input type="hidden" name="idProgramacion" value="${progSeleccionada.idProgramacion}">
                                        <input type="hidden" name="id" value="${citaOriginal.idCita}">
                                        <input type="hidden" name="idSucursal" value="${filtroSucursal}">
                                        <input type="hidden" name="idEspecialidad" value="${filtroEspecialidad}">
                                        <input type="hidden" name="idMedico" value="${filtroMedico}">
                                        <fieldset class="grupo-horarios">
                                            <legend>Horarios</legend>
                                            <div class="slots-grid">
                                                <c:forEach var="s" items="${slots}">
                                                    <label class="slot-item ${s.disponible ? 'slot-libre' : 'slot-ocupado'}">
                                                        <input type="radio" name="slot" value="${s.horaInicio}|${s.horaFin}" ${s.disponible ? '' : 'disabled'} required>
                                                        <span>${s.horaInicio}</span>
                                                        <c:if test="${not s.disponible}"><small>No disponible</small></c:if>
                                                    </label>
                                                </c:forEach>
                                            </div>
                                        </fieldset>
                                        <button class="btn btn-bloque" type="submit" ${not hayDisponibles ? 'disabled' : ''}>Continuar</button>
                                        <c:if test="${not hayDisponibles}"><p class="texto-suave">No quedan horarios disponibles en este turno.</p></c:if>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <form method="post" action="${ctx}/citas">
                                        <input type="hidden" name="accion" value="${reprogramar ? 'reprogramar' : 'reservar'}">
                                        <input type="hidden" name="id" value="${citaOriginal.idCita}">
                                        <input type="hidden" name="idProgramacion" value="${progSeleccionada.idProgramacion}">
                                        <input type="hidden" name="slot" value="<c:out value='${valorSlot}' />">
                                        <c:if test="${not reprogramar and not u.paciente}">
                                            <div class="campo">
                                                <label for="idPaciente">Paciente</label>
                                                <select id="idPaciente" name="idPaciente" required>
                                                    <option value="">Seleccionar paciente</option>
                                                    <c:forEach var="p" items="${pacientes}">
                                                        <option value="${p.idPaciente}"><c:out value="${p.nombreCompleto}" /> · <c:out value="${p.numeroDocumento}" /></option>
                                                    </c:forEach>
                                                </select>
                                            </div>
                                        </c:if>
                                        <c:if test="${not reprogramar}">
                                            <div class="campo">
                                                <label for="motivoCita">Motivo de la consulta (opcional)</label>
                                                <textarea id="motivoCita" name="motivoCita" maxlength="250" rows="2"></textarea>
                                            </div>
                                        </c:if>
                                        <button class="btn btn-bloque" type="submit">${reprogramar ? 'Guardar nuevo horario' : 'Confirmar reserva'}</button>
                                    </form>
                                </c:otherwise>
                            </c:choose>
                        </c:otherwise>
                    </c:choose>
                </section>
            </div>
        </c:if>
    </main>
</div>
</body>
</html>
