<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Gestión de Usuarios</title>
    <link rel="stylesheet" href="${ctx}/assets/css/estilos.css">
</head>
<body>
<div class="layout">
    <jsp:include page="/WEB-INF/views/menu.jsp" />
    <main class="contenido">
        <div class="encabezado">
            <h1>Usuarios del Sistema</h1>
        </div>

        <c:if test="${not empty mensaje}">
            <div class="alerta alerta-exito"><c:out value="${mensaje}" /></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alerta alerta-error"><c:out value="${error}" /></div>
        </c:if>

        <form class="formulario" style="margin-bottom:20px" method="post" action="${ctx}/usuarios">
            <input type="hidden" name="accion" value="crear">
            <h3 style="margin-top:0">Nuevo Usuario</h3>
            <div class="grid-4">
                <div class="campo">
                    <label for="tipoDocumento">Tipo Doc.</label>
                    <input type="text" id="tipoDocumento" name="tipoDocumento" value="DNI" maxlength="15" required>
                </div>
                <div class="campo">
                    <label for="numeroDocumento">N° Documento</label>
                    <input type="text" id="numeroDocumento" name="numeroDocumento" maxlength="30" required>
                </div>
                <div class="campo">
                    <label for="nombres">Nombres</label>
                    <input type="text" id="nombres" name="nombres" maxlength="100" required>
                </div>
                <div class="campo">
                    <label for="apellidoPaterno">Apellido Paterno</label>
                    <input type="text" id="apellidoPaterno" name="apellidoPaterno" maxlength="80" required>
                </div>
            </div>
            <div class="grid-3">
                <div class="campo">
                    <label for="apellidoMaterno">Apellido Materno</label>
                    <input type="text" id="apellidoMaterno" name="apellidoMaterno" maxlength="80">
                </div>
                <div class="campo">
                    <label for="telefono">Teléfono</label>
                    <input type="text" id="telefono" name="telefono" maxlength="20">
                </div>
                <div class="campo">
                    <label for="correo">Correo</label>
                    <input type="email" id="correo" name="correo" maxlength="150">
                </div>
            </div>
            <div class="grid-3">
                <div class="campo">
                    <label for="idTipoUsuario">Rol</label>
                    <select id="idTipoUsuario" name="idTipoUsuario" required>
                        <c:forEach var="t" items="${tiposUsuario}">
                            <option value="${t.idTipoUsuario}"><c:out value="${t.nombre}" /></option>
                        </c:forEach>
                    </select>
                </div>
                <div class="campo">
                    <label for="username">Username</label>
                    <input type="text" id="username" name="username" maxlength="60" required>
                </div>
                <div class="campo">
                    <label for="password">Contraseña (mín. 6)</label>
                    <input type="password" id="password" name="password" minlength="6" required>
                </div>
            </div>
            <div class="acciones acciones-formulario">
                <button type="submit" class="btn">+ Crear usuario</button>
            </div>
        </form>

        <div class="tabla-contenedor">
            <table class="tabla">
                <thead>
                <tr>
                    <th>Username</th>
                    <th>Persona</th>
                    <th>Documento</th>
                    <th>Rol</th>
                    <th>Estado</th>
                    <th>Acciones</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="usr" items="${usuarios}">
                    <tr>
                        <td><strong><c:out value="${usr.username}" /></strong></td>
                        <td><c:out value="${usr.persona.nombreCompleto}" /></td>
                        <td><c:out value="${usr.persona.tipoDocumento}" /> <c:out value="${usr.persona.numeroDocumento}" /></td>
                        <td><span class="badge badge-rol"><c:out value="${usr.tipoUsuario.nombre}" /></span></td>
                        <td>
                            <span class="badge ${usr.activo ? 'badge-CONFIRMADA' : 'badge-CANCELADA'}">
                                ${usr.activo ? 'Activo' : 'Inactivo'}
                            </span>
                        </td>
                        <td>
                            <div class="acciones">
                                <form method="post" action="${ctx}/usuarios">
                                    <input type="hidden" name="accion" value="estado">
                                    <input type="hidden" name="idUsuario" value="${usr.idUsuario}">
                                    <input type="hidden" name="activo" value="${usr.activo ? '0' : '1'}">
                                    <button type="submit" class="btn btn-sm btn-secundario">
                                        ${usr.activo ? 'Desactivar' : 'Activar'}
                                    </button>
                                </form>
                                <form method="post" action="${ctx}/usuarios" class="fila-inline">
                                    <input type="hidden" name="accion" value="clave">
                                    <input type="hidden" name="idUsuario" value="${usr.idUsuario}">
                                    <input type="password" name="nuevaClave" minlength="6" placeholder="Nueva clave" required style="width:120px;padding:4px 8px">
                                    <button type="submit" class="btn btn-sm">Cambiar</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </main>
</div>
</body>
</html>
