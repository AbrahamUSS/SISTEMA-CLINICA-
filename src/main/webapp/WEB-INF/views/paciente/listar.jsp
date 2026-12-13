<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${requestScope.usuarioActual}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Pacientes</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <div class="encabezado">
            <h1>Pacientes</h1>
            <div class="acciones">
                <c:if test="${u.admin or u.recepcionista}">
                    <a class="btn" href="${ctx}/pacientes?accion=nuevo">+ Nuevo paciente</a>
                </c:if>
            </div>
        </div>

        <c:if test="${not empty mensaje}">
            <div class="alerta alerta-exito"><c:out value="${mensaje}" /></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alerta alerta-error"><c:out value="${error}" /></div>
        </c:if>

        <form class="barra-filtros" method="get" action="${ctx}/pacientes">
            <input type="text" name="q" placeholder="Buscar por documento, nombre o apellido..." value="${fn:escapeXml(q)}" style="min-width:280px">
            <button type="submit" class="btn btn-secundario">Buscar</button>
            <c:if test="${not empty q}">
                <a class="btn btn-secundario" href="${ctx}/pacientes">Limpiar</a>
            </c:if>
        </form>

        <div class="tabla-contenedor">
            <table class="tabla">
                <thead>
                <tr>
                    <th>Tipo Doc.</th>
                    <th>N° Documento</th>
                    <th>Nombres</th>
                    <th>Apellido paterno</th>
                    <th>Apellido materno</th>
                    <th>Teléfono</th>
                    <th>Correo</th>
                    <th>Acciones</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="p" items="${pacientes}">
                    <tr>
                        <td><c:out value="${p.tipoDocumento}" /></td>
                        <td><c:out value="${p.numeroDocumento}" /></td>
                        <td><c:out value="${p.nombres}" /></td>
                        <td><c:out value="${p.apellidoPaterno}" /></td>
                        <td><c:out value="${p.apellidoMaterno}" /></td>
                        <td><c:out value="${p.telefono}" /></td>
                        <td><c:out value="${p.correo}" /></td>
                        <td>
                            <c:choose>
                                <c:when test="${u.admin or u.recepcionista}">
                                    <div class="acciones">
                                        <a class="btn btn-sm btn-secundario" href="${ctx}/pacientes?accion=editar&amp;id=${p.idPaciente}">Editar</a>
                                        <c:if test="${u.admin}">
                                            <form method="post" action="${ctx}/pacientes" onsubmit="return confirm('¿Eliminar este paciente?');">
                                                <input type="hidden" name="accion" value="eliminar">
                                                <input type="hidden" name="id" value="${p.idPaciente}">
                                                <button type="submit" class="btn btn-sm btn-peligro">Eliminar</button>
                                            </form>
                                        </c:if>
                                    </div>
                                </c:when>
                                <c:otherwise><span class="texto-suave">Solo lectura</span></c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty pacientes and empty error}">
                    <tr><td colspan="8" class="vacio">No hay pacientes registrados.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </main>
</div>
</body>
</html>
