# Sistema de Gestión Clínica (`sistemaclinica`)

Aplicación web en **Java 17 (Jakarta EE 10 / Servlets + JSP + JSTL + JDBC + JPA/Hibernate)** con autenticación **JWT** en cookies HttpOnly y control de acceso por roles para la gestión integral de una clínica.

## Módulos incluidos

- **Seguridad y Usuarios:** Login con JWT y revocación de sesiones (`TokenSesion`), contraseñas con BCrypt y gestión de usuarios/roles (`ADMINISTRADOR`, `RECEPCIONISTA`, `MEDICO`, `PACIENTE`).
- **Clínicas, Sucursales y Especialidades:** CRUD completo y habilitación de especialidades por sucursal (`SucursalEspecialidad`).
- **Médicos y Asignaciones:** Registro de médicos (`Persona` + `Medico` con teléfonos/correos JSON) y asignación a sucursales/especialidades (`MedicoAsignacion`).
- **Horarios, Programación y Bloqueos:** Horarios semanales recurrentes con detección de traslapes, generación automática de turnos (`ProgramacionMedica`) y bloqueos de horario (`BloqueoHorario`).
- **Pacientes y Citas Médicas:** Registro de pacientes, cálculo dinámico de horarios disponibles (`SlotDisponible`) descontando citas activas y bloqueos, reserva transaccional (`FOR UPDATE`), confirmación y cancelación.

## Requisitos

- **JDK 17+**
- **Maven 3.8+**
- **MySQL 8.0+** (o MariaDB compatible)
- **Apache Tomcat 10.1+ / 11** (Jakarta EE 10)

## Configuración de Base de Datos

1. Crea la base de datos y tablas `sistema_clinica` con el script DDL del proyecto.
2. Ejecuta los scripts ubicados en `src/main/resources/sql/` en el siguiente orden:
   - `vista_medicos.sql`
   - `procedimientos_sistema.sql` *(script unificado con los 52 procedimientos almacenados del sistema)*
   - `datos_ejemplo.sql` *(opcional, carga datos de prueba con fechas vigentes)*
3. Verifica la conexión en:
   - `src/main/resources/db.properties`
   - `src/main/resources/META-INF/persistence.xml`
4. Para producción, cambia `jwt.secreto` en `src/main/resources/jwt.properties` (o define la variable de entorno `JWT_SECRETO`).

## Usuarios de prueba

| Usuario | Contraseña | Rol |
| :--- | :--- | :--- |
| `admin` | `admin123` | `ADMINISTRADOR` |
| `recepcion` | `vendedor123` | `RECEPCIONISTA` |
| `medico1` | `Medico123!` | `MEDICO` |
| `paciente1` | `Paciente123!` | `PACIENTE` |

## Compilación y Despliegue

```bash
mvn clean package
```

Esto generará el archivo `target/sistemaclinica.war`, listo para desplegar en Tomcat.
