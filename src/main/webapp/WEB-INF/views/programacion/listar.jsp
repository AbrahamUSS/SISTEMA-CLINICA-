<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Programación Médica</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <div class="encabezado">
            <h1>Programación Médica (Turnos)</h1>
        </div>

        <c:if test="${not empty mensaje}">
            <div class="alerta alerta-exito"><c:out value="${mensaje}" /></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alerta alerta-error"><c:out value="${error}" /></div>
        </c:if>

        <c:if test="${u.admin}">
            <div class="grid-2" style="margin-bottom:20px">
                <form class="formulario" method="post" action="${ctx}/programaciones">
                    <input type="hidden" name="accion" value="generar">
                    <h3 style="margin-top:0">Generar turnos desde horarios semanales</h3>
                    <div class="campo">
                        <label for="genIdAsignacion">Asignación (opcional, vacío = todas)</label>
                        <select id="genIdAsignacion" name="genIdAsignacion">
                            <option value="">Todas las asignaciones</option>
                            <c:forEach var="a" items="${asignaciones}">
                                <option value="${a.idAsignacion}"><c:out value="${a.etiqueta}" /></option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="grid-3">
                        <div class="campo">
                            <label for="genDesde">Desde</label>
                            <input type="date" id="genDesde" name="genDesde" value="${desde}" required>
                        </div>
                        <div class="campo">
                            <label for="genHasta">Hasta</label>
                            <input type="date" id="genHasta" name="genHasta" value="${hasta}" required>
                        </div>
                        <div class="campo">
                            <label for="genDuracion">Duración cita (min)</label>
                            <input type="number" id="genDuracion" name="genDuracion" min="5" max="480" value="20" required>
                        </div>
                    </div>
                    <div class="acciones acciones-formulario">
                        <button type="submit" class="btn">Generar turnos</button>
                    </div>
                </form>

                <form class="formulario" method="post" action="${ctx}/programaciones">
                    <input type="hidden" name="accion" value="guardar">
                    <h3 style="margin-top:0">Registrar turno extraordinario / manual</h3>
                    <div class="campo">
                        <label for="idAsignacion">Asignación</label>
                        <select id="idAsignacion" name="idAsignacion" required>
                            <option value="">-- Seleccione --</option>
                            <c:forEach var="a" items="${asignaciones}">
                                <option value="${a.idAsignacion}"><c:out value="${a.etiqueta}" /></option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="grid-4">
                        <div class="campo">
                            <label for="fecha">Fecha</label>
                            <input type="date" id="fecha" name="fecha" required>
                        </div>
                        <div class="campo">
                            <label for="horaInicio">Inicio</label>
                            <input type="time" id="horaInicio" name="horaInicio" required>
                        </div>
                        <div class="campo">
                            <label for="horaFin">Fin</label>
                            <input type="time" id="horaFin" name="horaFin" required>
                        </div>
                        <div class="campo">
                            <label for="duracionCitaMinutos">Min/cita</label>
                            <input type="number" id="duracionCitaMinutos" name="duracionCitaMinutos" min="5" max="480" value="20" required>
                        </div>
                    </div>
                    <div class="acciones acciones-formulario">
                        <button type="submit" class="btn btn-secundario">+ Crear turno</button>
                    </div>
                </form>
            </div>
        </c:if>

        <c:if test="${u.admin}">
            <form class="barra-filtros" method="post" action="${ctx}/programaciones">
                <input type="hidden" name="accion" value="crearConsultorio">
                <label class="filtro">Sucursal
                    <select name="sucursalConsultorio" required>
                        <option value="">Seleccionar</option>
                        <c:forEach var="s" items="${sucursales}">
                            <option value="${s.idSucursal}"><c:out value="${s.nombre}" /></option>
                        </c:forEach>
                    </select>
                </label>
                <label class="filtro">Nombre del consultorio <input name="nombreConsultorio" maxlength="80" required></label>
                <button type="submit" class="btn btn-secundario">Crear consultorio</button>
            </form>
        </c:if>
        <form class="barra-filtros" method="get" action="${ctx}/programaciones">
            <input type="date" name="desde" value="${desde}">
            <input type="date" name="hasta" value="${hasta}">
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
            <button type="submit" class="btn btn-secundario">Filtrar</button>
        </form>

        <div class="tabla-contenedor">
            <table class="tabla">
                <thead>
                <tr>
                    <th>Fecha</th>
                    <th>Horario</th>
                    <th>Duración</th>
                    <th>Sucursal</th>
                    <th>Especialidad</th>
                    <th>Médico</th>
                    <th>Consultorio</th>
                    <th>Citas activas</th>
                    <th>Acciones</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="pm" items="${programaciones}">
                    <tr>
                        <td>${pm.fecha}</td>
                        <td>${pm.horaInicio} - ${pm.horaFin}</td>
                        <td>${pm.duracionCitaMinutos} min</td>
                        <td><c:out value="${pm.nombreSucursal}" /></td>
                        <td><c:out value="${pm.nombreEspecialidad}" /></td>
                        <td><c:out value="${pm.nombreMedico}" /></td>
                        <td>
                            <c:choose>
                                <c:when test="${u.admin}">
                                    <form method="post" action="${ctx}/programaciones" class="fila-inline">
                                        <input type="hidden" name="accion" value="asignarConsultorio">
                                        <input type="hidden" name="id" value="${pm.idProgramacion}">
                                        <select name="idConsultorio" aria-label="Consultorio del turno">
                                            <option value="">Sin asignar</option>
                                            <c:forEach var="sala" items="${consultorios}">
                                                <c:if test="${sala.idSucursal eq pm.idSucursal}">
                                                    <option value="${sala.id}" ${sala.id eq pm.idConsultorio ? 'selected' : ''}><c:out value="${sala.nombre}" /></option>
                                                </c:if>
                                            </c:forEach>
                                        </select>
                                        <button type="submit" class="btn btn-sm btn-secundario">Asignar</button>
                                    </form>
                                </c:when>
                                <c:otherwise><c:out value="${pm.nombreConsultorio}" default="Sin asignar" /></c:otherwise>
                            </c:choose>
                        </td>
                        <td>${pm.totalCitasActivas}</td>
                        <td>
                            <div class="acciones">
                                <c:if test="${u.admin or u.recepcionista}">
                                    <a class="btn btn-sm" href="${ctx}/citas?accion=nueva&amp;idProgramacion=${pm.idProgramacion}">Reservar cita</a>
                                </c:if>
                                <c:if test="${u.admin}">
                                    <a class="btn btn-sm btn-secundario" href="${ctx}/programaciones?accion=bloqueos&amp;id=${pm.idProgramacion}">Bloqueos</a>
                                    <form method="post" action="${ctx}/programaciones" onsubmit="return confirm('¿Eliminar este turno?');">
                                        <input type="hidden" name="accion" value="eliminar">
                                        <input type="hidden" name="id" value="${pm.idProgramacion}">
                                        <button type="submit" class="btn btn-sm btn-peligro">Eliminar</button>
                                    </form>
                                </c:if>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty programaciones and empty error}">
                    <tr><td colspan="9" class="vacio">No hay turnos programados en el rango seleccionado.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </main>
</div>
</body>
</html>
