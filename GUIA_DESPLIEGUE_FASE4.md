# Fase 4 — Preparación y guía de despliegue

Proyecto objetivo: `Proyecto_PrograIV_Corregido/Proyecto_Final.csproj` (`net10.0`). Esta guía cubre preparación y operación manual. No se ha publicado la aplicación ni se ha ejecutado SQL en un servidor remoto.

## 1. Auditoría antes de publicar

Revisa estos archivos de esta solución:

- `Program.cs`: registro del `ApplicationDbContext`, middleware de errores/HSTS, HTTPS, autenticación/autorización y archivos estáticos. En producción no debe estar activada la página de excepción de desarrollo.
- `Services/PublicacionService.cs`: guardado y borrado de fotos, ruta basada en `IWebHostEnvironment`, validación de extensión/tamaño/número. El servicio crea el directorio al guardar; `Program.cs` también intenta prepararlo al arrancar. Una falta de permisos queda en el log y el sitio puede iniciar, pero la acción de subir fotos muestra un error entendible.
- `appsettings*.json` y configuración del hosting: la cadena local se quitó de `appsettings.json`; la app requiere `ConnectionStrings__BDVehiculo` al iniciar. Nunca guardes la cadena real ni perfiles de publicación con secretos en Git.
- `Data/ApplicationDbContext.cs`, `Migrations/` y `BaseDeDatos/`: confirma que la base remota corresponde exactamente al esquema y que el método de instalación elegido es el correcto (ver sección 2).
- `Controllers/CuentaController.cs`: cookies, hash de contraseñas, acceso a roles y respuestas de error; `Controllers/AdminController.cs`: protección de administrador.
- `Properties/PublishProfiles/` y `web.config` generado al publicar: confirma configuración de destino/runtime. No se encontró perfil de publicación configurado en este checkout.
- `wwwroot/`: recursos estáticos y carpeta de destino `uploads/vehiculos`. Los archivos subidos deben tener respaldo persistente.

Código equivalente para preparar de forma segura la carpeta (ya incorporado en `Program.cs`):

```csharp
var uploads = Path.Combine(
    app.Environment.WebRootPath ?? Path.Combine(app.Environment.ContentRootPath, "wwwroot"),
    "uploads", "vehiculos");
try
{
    Directory.CreateDirectory(uploads); // idempotente
}
catch (Exception ex) when (ex is IOException or UnauthorizedAccessException)
{
    app.Logger.LogError(ex, "No se pudo preparar el almacenamiento de fotos: {Path}", uploads);
    // No se detiene el catálogo. El guardado informa que faltan permisos.
}
```

`Directory.CreateDirectory` no garantiza acceso de escritura si el App Pool no tiene permisos. La aplicación intenta crear la carpeta al inicio y de nuevo al guardar; no cambia ACL del servidor ni puede concederse permisos a sí misma.

## 2. Base de datos y script idempotente

**Estado particular de esta solución:** `Migrations/20261123223622_BaselineExistente.cs` es una migración vacía para registrar EF en una base que ya tenía sus tablas. El script idempotente de esa migración solo registra el historial de EF; **no** crea el esquema ni los datos de negocio. No lo uses como instalador de una base nueva.

Para una base nueva, primero crea una migración inicial completa revisando el modelo/esquema y generando desde la solución correcta. En Visual Studio, Package Manager Console con proyecto predeterminado `Proyecto_Final`:

```powershell
Add-Migration InitialProduction -Context ApplicationDbContext
Script-Migration -Idempotent -Context ApplicationDbContext -Output .\BaseDeDatos\Deploy_InitialProduction.sql
```

O desde la carpeta del `.csproj`:

```powershell
dotnet ef migrations add InitialProduction --context ApplicationDbContext
dotnet ef migrations script --idempotent --context ApplicationDbContext --output BaseDeDatos/Deploy_InitialProduction.sql
```

Inspecciona el SQL antes de ejecutarlo en SSMS/panel SQL: tablas, índices, constraints, `__EFMigrationsHistory` y cualquier `INSERT` de semilla. `Script-Migration` incluye cambios de esquema de las migraciones; **no agrega automáticamente usuarios semilla** si no se modelaron mediante `HasData` o una migración con `InsertData`. Los catálogos se pueden incluir con `HasData`/`InsertData` y volver a generar el script.

Si la base remota ya contiene el esquema idéntico del proyecto, usa solo el baseline vacío para registrar EF, luego verifica `__EFMigrationsHistory`. No vuelvas a ejecutar `01_CrearBaseDeDatos.sql` sobre una base existente: contiene creación e inserciones que no son idempotentes. Para semilla manual usa `IF NOT EXISTS` con claves naturales (p.ej., nombre único de rol/catálogo). No insertes usuarios de prueba con contraseñas conocidas en producción; créalos usando el formulario de registro y asigna el rol de administrador de forma controlada. Los hash de prueba existentes en el SQL no son una política de credenciales para producción.

Prueba un script idempotente en una base temporal vacía y ejecútalo una segunda vez; compara tablas/datos antes de usarlo en el hosting. Nunca ejecutes migraciones automáticamente al arrancar el sitio en hosting compartido.

## 3. Connection string y publicación

En desarrollo, configura el secreto fuera del repo con User Secrets (desde la carpeta del proyecto). Este checkout trae una conexión local de Windows Authentication en `appsettings.Development.json` para el SQL Server de desarrollo existente; reemplázala si tu instancia local tiene otro nombre. Si prefieres no guardar ni siquiera la configuración de desarrollo en JSON, User Secrets la sobrescribe:

```powershell
dotnet user-secrets init
dotnet user-secrets set "ConnectionStrings:BDVehiculo" "Server=...;Database=...;User Id=...;Password=...;Encrypt=True;TrustServerCertificate=False"
```

En el panel del hosting crea una variable de entorno llamada `ConnectionStrings__BDVehiculo` con la cadena entregada para **esa base remota**. El doble guion bajo representa `:` en la configuración .NET. En Azure App Service se configura en **Settings > Environment variables**; también se puede agregar como Connection string `BDVehiculo` de tipo SQL Server. No uses `Trusted_Connection=True` con SQL remoto alojado; usa credenciales SQL separadas y de privilegio mínimo, TLS y el certificado válido del proveedor. No pongas una clave en `appsettings.Production.json`, commit, captura ni perfil `.pubxml`.

Para IIS compartido (Somee/MonsterASP), selecciona la versión ASP.NET Core/.NET 10 habilitada para el sitio; publica en `Release`, destino `Folder`, `Framework-dependent` si el proveedor instala el runtime .NET 10 (opción preferida y archivos menores). Usa `Self-contained` solo si el proveedor lo requiere o no instala el runtime y confirma arquitectura Windows x64; aumenta el tamaño. `Portable`/Any CPU aplica al despliegue framework-dependent. `win-x64` fija runtime y no se debe elegir para Azure Linux.

En Azure App Service selecciona el sistema operativo previsto. Framework-dependent suele ser suficiente con el runtime administrado. `win-x64` o `linux-x64` self-contained solo si la estrategia de despliegue lo necesita; el RID debe coincidir con el OS. Confirma que SQL remoto permita conexiones desde el servicio y que el firewall de la base admita su origen.

Los proveedores anuncian soporte para .NET 10, pero verifica en el panel del plan/sitio antes de publicar: [Somee: versiones ASP.NET Core](https://www.somee.com/FreeAspNetHosting.aspx), [MonsterASP.NET: tecnologías compatibles](https://help.monsterasp.net/getting-started/first-steps/supported-technologies), [Azure App Service: variables y cadenas](https://learn.microsoft.com/en-us/azure/app-service/configure-common?tabs=cli).

## 4. Publicación y permisos de fotos

1. Desde Visual Studio: clic derecho al proyecto `Proyecto_Final` > **Publish** > **Folder**. Selecciona `Release`, el framework `net10.0` y el deployment mode apropiado arriba; publica primero a una carpeta local y comprueba que incluye `web.config`, `wwwroot` y los ensamblados.
2. En Somee, crea el sitio con ASP.NET Core 10 y usa Web Deploy si el panel ofrece endpoint/credenciales para tu plan; de lo contrario sube el contenido de la carpeta publicada por FTP/File Manager a la raíz del sitio, no la carpeta contenedora. Somee documenta publicación Folder + FTP: [carga de contenido](https://www.somee.com/Doka/Help/Article/69/Uploading_Your_Website_Content).
3. En MonsterASP.NET, configura ASP.NET Core/.NET 10 para el sitio. Su guía indica publicar primero localmente a Folder y subir el contenido publicado; consulta [Publicar una aplicación](https://help.monsterasp.net/getting-started/first-steps/publish-first-application).
4. En Azure, crea App Service con runtime compatible y publica el perfil de Azure desde Visual Studio o despliega artefactos Folder mediante el método habilitado. Agrega la variable de conexión y reinicia la aplicación tras cambiar configuración.
5. En File Manager crea `wwwroot/uploads/vehiculos` bajo la raíz publicada si no aparece. Usa la opción **Permissions/Access control** si existe y asigna escritura a la identidad de la aplicación/App Pool para esa carpeta. Mantén lectura para IIS y no des escritura a todo el sitio ni a `wwwroot` completo.
6. Si IIS rechaza escrituras, solicita al hosting que habilite **Modify/Write** sobre esa carpeta para la identidad real del Application Pool/sitio. En hosting compartido normalmente solo soporte puede modificar ACL; no intentes `Everyone: Full Control`. Si el panel no permite ACL, abre ticket al proveedor antes de QA.
7. Comprueba que una foto guardada devuelve URL `/uploads/vehiculos/<guid>.<ext>` y que persiste tras reiniciar/republicar. El almacenamiento local puede ser efímero en algunos planes Azure; configura almacenamiento persistente/Blob o acepta la limitación antes de operar.

## 5. QA de aceptación en dominio público

- [ ] HTTPS abre sin error; inicio, estilos, imágenes y detalle de publicación cargan. Una ruta inexistente muestra error amigable, sin stack trace.
- [ ] Registro crea usuario normal; logout/login; usuario inactivo no accede; rol `Administrador` sí llega al panel y usuario normal recibe acceso denegado.
- [ ] Usuario normal crea una publicación activa con varias fotos; todas se muestran, la portada cambia, eliminar foto conserva otra portada y los archivos son accesibles en URL pública.
- [ ] Publicación vendida no se edita ni acepta mensajes. Validar también límite de 10 fotos, tamaño 5 MB, formatos permitidos y máximo de 5 publicaciones activas por usuario.
- [ ] Desde una segunda cuenta se envía mensaje; vendedor lo ve en recibidos. No se permite auto contacto ni autorreporte.
- [ ] Administrador consulta reportes, los marca/revisa, gestiona publicaciones y usuarios; al desactivar usuario se desactivan sus publicaciones activas.
- [ ] Confirmar que las fotos no desaparecen tras reciclado del App Pool y que existe una copia de seguridad de BD/fotos.

## Entregable de credenciales (completar solo después de QA)

```text
URL pública: https://________________________________
Fecha de validación: ____ / ____ / ______
Usuario normal: _____________________________________
Contraseña temporal: _________________________________
Usuario administrador: ______________________________
Contraseña temporal: ________________________________
Publicación de prueba: ______________________________
Pruebas de fotos y mensajes: _________________________
```

Entrega las credenciales por un canal privado acordado; no las incluyas en Git ni en este archivo versionado. Cambia o elimina usuarios temporales al terminar la evaluación.

## MonsterASP.NET configurado para esta solución

El sitio de alojamiento creado para la entrega es `automarket-progra4.runasp.net` y la base asociada está vacía hasta importar `BaseDeDatos/02_MonsterASP_Initial_Idempotent.sql`. El script salió del modelo `ApplicationDbContext`, agrega roles y catálogos sin duplicarlos, crea el historial de baseline y no instala usuarios demo ni hashes de contraseñas locales. No ejecutes `01_CrearBaseDeDatos.sql`: contiene rutas y opciones específicas del SQL Server local.

Orden de puesta en marcha:

1. En MonsterASP > MSSQL > **Run T-SQL** (o **Import SQL**), ejecutar `02_MonsterASP_Initial_Idempotent.sql` sobre la base del sitio. Confirmar que aparezcan las 11 tablas y que se registró `20261123223622_BaselineExistente` en `__EFMigrationsHistory`.
2. En la configuración del sitio `automarket-progra4`, configurar el entorno `Production` y agregar `ConnectionStrings__BDVehiculo` con la cadena que muestra el panel en la pestaña **Local access**. Esa cadena contiene la contraseña de la DB: pegarla directamente en el panel, no en este archivo ni en Git. Reiniciar el sitio tras el cambio.
3. Publicar el ZIP `artifacts/Proyecto_Final_MonsterASP.zip` a la raíz del sitio, extrayendo sus archivos (incluidos `web.config`, DLLs y `wwwroot`), no una carpeta contenedora.
4. Probar `https://automarket-progra4.runasp.net`. Si el sitio inicia pero el registro indica error SQL, confirmar el valor de ambiente y que la DB permite acceso **Local** desde ese sitio. Si las fotos fallan, el App Pool necesita Modify/Write en `wwwroot/uploads/vehiculos`; no conceder escritura global.
5. Para habilitar administrador, crear primero una cuenta usando Registro y promoverla desde WebMSSQL cambiando su `RolId` al ID de `Administrador`; no habilitar cuentas admin con contraseña por defecto.

El plan gratuito creado ofrece cuota limitada (sitio 5 GB, base 1 GB, memoria del sitio 256 MB) y región EU. Los archivos en `wwwroot/uploads` dependen de la persistencia y permisos del plan; mantener respaldo fuera del sitio.
