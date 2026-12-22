<%@ page pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${not empty mensaje}">
    <p class="alerta alerta-exito" role="status"><c:out value="${mensaje}" /></p>
</c:if>
<c:if test="${not empty error}">
    <p class="alerta alerta-error" role="alert"><c:out value="${error}" /></p>
</c:if>

