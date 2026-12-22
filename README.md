# Clínica San Rafael
Sistema web para reservar y gestionar citas médicas en varias sucursales. Está hecho en Java 17 con Servlets, JSP y JSTL, y usa MySQL para los datos. Se distribuye como un archivo WAR para Apache Tomcat 11.

La aplicación abre una pantalla distinta según el rol. En el menú y en la agenda muestra el **nombre registrado de la persona**. El identificador de usuario se usa para iniciar sesión.

## 1. Requisitos
- **JDK 17 o superior**. Java 27 la versión con la que se compila el proyecto.
- **Apache Maven 3.9** para compilar y descargar las dependencias. [Instalación de Maven](https://maven.apache.org/install.html)
- **MySQL Server 8.0 o superior**. MySQL Workbench es opcional y permite ejecutar los archivos SQL desde una interfaz gráfica.
- **Apache Tomcat 11**, que implementa Jakarta Servlet 6.1. [Versiones de Tomcat](https://tomcat.apache.org/whichversion)
- **VS Code**, si quieres ejecutar el proyecto desde el editor. Puedes usar una extensión de Tomcat que te permita seleccionar la instalación y desplegar aplicaciones WAR.

Clona el repositorio o descarga el ZIP con **Code → Download ZIP** en GitHub. Si usas el ZIP, descomprímelo primero. Abre en VS Code la carpeta que contiene `pom.xml` y comprueba en una terminal que Java y Maven están disponibles y que Maven está usando un JDK compatible.

```text
java -version
mvn -version
```

Si la terminal no reconoce alguno de los comandos, agrega el directorio `bin` del JDK o de Maven al `PATH` y abre una terminal nueva.

## 2. Instalar la base de datos
Inicia **MySQL Server** y conéctate con un usuario de MySQL autorizado para crear el esquema, las tablas, los procedimientos y los triggers.

| Orden | Archivo | Qué instala |
| --- | --- | --- |
| 1 | [sistema_clinica_instalacion_final.sql](src/main/resources/sql/sistema_clinica_instalacion_final.sql) | Crea `sistema_clinica`, las 18 tablas, los procedimientos y los triggers del historial. Incluye las cuentas de demostración, una clínica con tres sedes y datos de ejemplo para probar la agenda. Ejecútalo una vez en una instalación nueva. |
| 2, opcional | [sistema_clinica_datos_adicionales.sql](src/main/resources/sql/sistema_clinica_datos_adicionales.sql) | Agrega 10 pacientes y 6 médicos ficticios. Los médicos adicionales quedan en el catálogo para que puedas asignarles sede, especialidad y horario, y crear sus cuentas desde la aplicación. Puedes repetir esta carga en la base de prueba sin duplicar sus registros. |

### Con MySQL Workbench
1. Abre la conexión a tu servidor local y elige **File → Open SQL Script**.
2. Abre el archivo principal. Deja el cursor dentro del editor sin seleccionar texto y usa **Ctrl+Shift+Enter** en Windows, o el botón que ejecuta el script completo. Ambos archivos seleccionan `sistema_clinica` mediante `USE` y el principal crea el esquema.
3. Revisa **Action Output**. Cuando el primero termine correctamente, puedes abrir y ejecutar el archivo opcional de la misma forma.
4. Actualiza el panel **Schemas**. Comprueba que aparezcan `sistema_clinica` y tablas como `Usuario`, `CitaMedica`, `Consultorio` e `HistorialCita`. El archivo opcional muestra cuántos médicos y pacientes del lote encontró. [Barra de herramientas del editor SQL](https://dev.mysql.com/doc/workbench/en/wb-sql-editor-toolbar.html)

El archivo principal está destinado a **una instalación nueva**. Si la PC ya tiene un esquema `sistema_clinica` con información, haz un respaldo y usa una instancia de prueba separada para esta instalación. Si un script se interrumpe, revisa el primer error antes de volver a ejecutarlo.

## 3. Configurar la conexión de la aplicación
Ajusta la dirección, el puerto, el usuario y la contraseña de **MySQL** en los dos archivos. Los valores deben apuntar al mismo servidor y al mismo esquema.

| Archivo | Valores |
| --- | --- |
| [db.properties](src/main/resources/db.properties) | `db.url`, `db.user` y `db.password`. Las operaciones de la aplicación usan esta conexión JDBC. |
| [persistence.xml](src/main/resources/META-INF/persistence.xml) | `jakarta.persistence.jdbc.url`, `jakarta.persistence.jdbc.user` y `jakarta.persistence.jdbc.password`. Hibernate usa esta configuración al iniciar la aplicación. En el XML, conserva `&amp;` entre los parámetros de la URL. |

La configuración local del proyecto apunta a `localhost:3306/sistema_clinica`. Si instalaste MySQL en otro puerto o con otra contraseña, actualiza ambos archivos antes de compilar. Las credenciales de MySQL y las cuentas de inicio de sesión de la clínica son independientes.

Para una instalación fuera de la demostración local, configura un secreto JWT propio en el entorno de Tomcat con `JWT_SECRETO`, en Base64, y usa cuentas con contraseñas propias. Conserva las credenciales locales fuera de Git.

## 4. Compilar y desplegar en Tomcat
Ejecuta el comando de compilación desde la carpeta que contiene `pom.xml`.

```text
mvn clean package
```

Maven descarga las dependencias en la primera compilación. Al ver `BUILD SUCCESS`, el archivo para desplegar queda en `target/sistemaclinica.war`.

### Desde VS Code
1. En tu extensión de Tomcat, agrega y selecciona la carpeta de **Tomcat 11** que contiene `bin`, `conf` y `webapps`.
2. Despliega `target/sistemaclinica.war`. Si la extensión trabaja con el proyecto Maven directamente, selecciona el proyecto y comprueba que haya compilado y desplegado la aplicación.
3. Revisa **Salida → Tomcat** para confirmar la versión del servidor, el puerto HTTP y el nombre con el que se desplegó la aplicación.

### Desde Tomcat
Copia el WAR en `webapps` de la instancia y arráncala. Para ver los mensajes en la terminal, puedes ejecutar `bin\catalina.bat run` en Windows o `bin/catalina.sh run` en Linux o macOS desde la raíz de Tomcat.

Si usas el puerto `8080` y conservas el nombre del WAR, abre [http://localhost:8080/sistemaclinica/login](http://localhost:8080/sistemaclinica/login). Si la extensión lo renombra a `SISTEMA-CLINICA-.war` o usa otro puerto, ajusta esos dos valores en la URL. [Despliegue de aplicaciones en Tomcat](https://tomcat.apache.org/tomcat-11.0-doc/html-manager-howto.html)

## 5. Cuentas de demostración
Estas cuentas se crean con el archivo de instalación principal y son para pruebas locales.

| Usuario | Contraseña de prueba | Qué puede hacer |
| --- | --- | --- |
| `admin` | `admin123` | Gestionar usuarios, catálogos, horarios, turnos y consultorios. Dar de alta y editar pacientes, gestionar reservas y consultar reportes. |
| `recepcion` | `vendedor123` | Gestionar pacientes y reservas, registrar llegadas e inasistencias y consultar reportes. |
| `medico1` | `Medico123!` | Entrar como Lucía Ramírez Torres. Consultar sus propias citas y pacientes, confirmar o cancelar sus citas y marcar como atendidas las que estén en espera. |
| `paciente1` | `Paciente123!` | Entrar como María Gómez Salazar. Reservar, consultar y cancelar sus propias citas según su estado. |

## 6. Probar el flujo de una cita
Un **turno** es la franja de trabajo programada para un médico en una sede. Una **cita** reserva un intervalo de ese turno para un paciente. La pantalla de reserva ofrece los horarios disponibles según las citas y los bloqueos registrados.

1. **Preparar un horario.** Como administrador, entra en **Planificación → Programación médica** y comprueba que el médico tenga un turno. Si hace falta, usa **Generar turnos** a partir de los horarios semanales o registra un turno manual. Puedes asignar un consultorio de la misma sede.
2. **Reservar.** Como paciente, entra en **Reservar una cita**. Como administrador o recepción, usa **Agenda → Nueva cita** y selecciona al paciente. Elige especialidad, sede y horario, y confirma la reserva. La cita queda **Programada**.
3. **Confirmar y registrar la llegada.** Administración, recepción o el médico asignado puede confirmar una cita programada. El día de la cita, recepción pulsa **Registrar llegada** y el estado cambia a **En espera**.
4. **Cerrar la atención.** En **Mi agenda**, el médico asignado abre la cita en espera y pulsa **Marcar como atendida**. El paciente puede consultar el nuevo estado en **Mis citas**.
5. **Consultar el historial y los reportes.** Abre **Detalle de cita** para ver los cambios. Administración y recepción pueden consultar reportes por sede y fechas.

Para probar el recorrido con `medico1`, elige un turno de **Lucía Ramírez Torres**. Si quieres registrarle la llegada en la misma demostración, selecciona un turno **para hoy**. Si la agenda está vacía, amplía el rango de fechas. La agenda de recepción muestra el día actual al abrirse.

Una cita **Programada** o **Confirmada** puede cancelarse. Administración y recepción también pueden reprogramarla. La cita conserva su identificador, vuelve a **Programada** y el historial registra el cambio de horario. Recepción puede marcar una cita como **No asistió** al terminar su franja si el paciente no llegó.

### Preparar un médico de los datos adicionales
1. En **Catálogos → Sucursales**, comprueba que la sede ofrezca la especialidad correspondiente.
2. En **Planificación → Asignaciones**, vincula al médico con esa sede y especialidad.
3. En **Horarios semanales**, registra su disponibilidad. Genera los turnos en **Programación médica**, o crea uno manual.
4. En **Usuarios y roles**, crea la cuenta con el rol `MEDICO` y el mismo tipo y número de documento del médico registrado. La aplicación vincula la cuenta a esa persona.
5. Reserva una cita con ese médico. La cita es el vínculo por el cual el paciente aparece en **Mis pacientes** del médico. Para dar acceso a un paciente, vincula su cuenta del rol `PACIENTE` con su documento registrado de la misma manera.

## Cómo se organiza el proyecto
- [Código Java](src/main/java/com/sandovalpurisaca/sistemaclinica). Los servlets reciben las solicitudes, el filtro de seguridad valida la sesión y el rol, y los DAO consultan o actualizan MySQL.
- [Vistas JSP](src/main/webapp/WEB-INF/views). Incluyen el login, los menús por rol, los formularios y la agenda de citas.
- [Recursos](src/main/resources). Contienen la configuración de MySQL y JWT y los dos SQL de la instalación.

## Solución de problemas
| Síntoma | Qué revisar |
| --- | --- |
| **Tomcat devuelve 404** | Confirma que está activo Tomcat 11, que el WAR se desplegó y que la URL usa el puerto y el nombre de contexto que aparecen en el log. |
| **MySQL devuelve `Access denied` al arrancar** | Verifica el puerto, el usuario y la contraseña de MySQL en `db.properties` y `persistence.xml`. |
| **Falta un procedimiento al iniciar sesión** | Revisa que la instalación principal haya terminado completa. El login y la validación de sesiones llaman procedimientos de ese archivo. |
| **La agenda está vacía o solo muestra una sede** | Amplía el rango de fechas, selecciona **Todas las sedes** y verifica que haya citas en ese período. Para ofrecer reservas debe existir una programación futura. |
| **El médico adicional no puede iniciar sesión o no ofrece horarios** | Comprueba su cuenta, su asignación a sede y especialidad y que tenga turnos generados. |
| **`TestJPA.jsp` informa que falta `vista_medicos`** | Es una limitación del diagnóstico JPA antiguo. Los SQL vigentes no crean esa vista y la pantalla **Médicos** usa procedimientos almacenados. Verifica el despliegue desde el login y las pantallas de la aplicación. |