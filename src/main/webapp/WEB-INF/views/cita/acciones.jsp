<%@ page pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${usuarioActual}" />
<c:set var="c" value="${requestScope.citaAccion}" />
<c:set var="gestionaReservas" value="${u.admin or u.recepcionista}" />
<c:set var="puedeConfirmar" value="${(gestionaReservas or u.medico) and c.estado eq 'PROGRAMADA'}" />
<c:set var="puedeRegistrarLlegada" value="${u.recepcionista and c.estado eq 'CONFIRMADA' and c.fecha eq hoy}" />
<c:set var="puedeAtender" value="${u.medico and c.estado eq 'EN_ESPERA'}" />
<c:set var="puedeCancelar" value="${(gestionaReservas or u.medico or u.paciente) and empty requestScope.origenAccion and c.pendiente}" />
<c:if test="${puedeConfirmar or puedeRegistrarLlegada or puedeAtender or puedeCancelar}">
    <form method="post" action="${ctx}/citas" class="acciones acciones-cita">
        <input type="hidden" name="id" value="${c.idCita}">
        <input type="hidden" name="origen" value="${requestScope.origenAccion}">
        <c:if test="${puedeConfirmar}">
            <button class="btn btn-sm" type="submit" name="accion" value="confirmar">Confirmar</button>
        </c:if>
        <c:if test="${puedeRegistrarLlegada}">
            <button class="btn btn-sm" type="submit" name="accion" value="llegada">Registrar llegada</button>
        </c:if>
        <c:if test="${puedeAtender}">
            <button class="btn btn-sm" type="submit" name="accion" value="atender">Marcar como atendida</button>
        </c:if>
        <c:if test="${puedeCancelar}">
            <c:if test="${gestionaReservas}">
                <a class="btn btn-sm btn-secundario" href="${ctx}/citas?accion=reprogramar&amp;id=${c.idCita}">Reprogramar</a>
            </c:if>
            <c:if test="${u.recepcionista and c.vencida}">
                <button class="btn btn-sm btn-secundario" type="submit" name="accion" value="inasistencia">Marcar inasistencia</button>
            </c:if>
            <button class="btn btn-sm btn-peligro" type="submit" name="accion" value="cancelar"
                    onclick="return confirm('¿Cancelar esta cita?')">Cancelar cita</button>
        </c:if>
    </form>
</c:if>

