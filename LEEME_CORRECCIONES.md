# Fase 3 — EF Core conectado a la BD existente

La carpeta mantiene el proyecto MVC original como copia independiente e integra EF Core 10 para `net10.0`. Para desplegar, la cadena debe configurarse en el entorno como `ConnectionStrings__BDVehiculo`; no se almacena en `appsettings.json`.

> Consulta [GUIA_DESPLIEGUE_FASE4.md](GUIA_DESPLIEGUE_FASE4.md) para auditoría predespliegue, migración correcta según la base de destino, publicación, permisos de fotos y QA.

## Qué quedó corregido

- Entidades EF separadas y mapeadas a las tablas reales del SQL (`Vehiculos` y `Publicaciones` son entidades distintas).
- `ApplicationDbContext` con relaciones, restricciones, índices, precisión decimal, fechas `datetime2(0)` y valores predeterminados del script.
- EF Core Design, SQL Server y Tools en versión 10.0.0. La dependencia transitiva Pkcs quedó fijada en 9.0.21, que el `dotnet list package --include-transitive` del usuario confirmó resuelta.
- Migración `BaselineExistente` preparada como operación vacía. Solo registra la versión del modelo en `__EFMigrationsHistory`; no crea ni elimina tablas ni altera datos.
- Consulta de comparación: `BaseDeDatos/VerificarEsquema.sql`.

## Pasos para registrar EF en la base ya creada

1. En SSMS, conéctate a `JOSE\SQL2025EDE`, selecciona `BDVehiculo` y ejecuta `BaseDeDatos/VerificarEsquema.sql`. Comprueba que las tablas/columnas corresponden al script `01_CrearBaseDeDatos.sql`.
2. Abre Visual Studio con esta copia: `Proyecto_PrograIV_Corregido/Proyecto_Final.slnx`. Establece `Proyecto_Final` como proyecto de inicio.
3. Abre Tools > NuGet Package Manager > Package Manager Console. En `Default project` elige `Proyecto_Final`.
4. Ejecuta:

```powershell
Update-Database -Migration BaselineExistente -Context ApplicationDbContext
```

Esto crea la tabla de historial de EF si no existe y registra `BaselineExistente`. Como la migración está vacía, no toca el esquema ni los datos existentes. El contexto ya apunta a la instancia y base indicadas; confirma `Database name: BDVehiculo` y `Data source: JOSE\SQL2025EDE` si usas `dotnet ef dbcontext info`.

5. En SSMS, confirma que `__EFMigrationsHistory` contenga `20261123223622_BaselineExistente`.

No ejecutes `Update-Database` con una migración inicial de creación sobre esta base, ni vuelvas a ejecutar el SQL de creación sobre ella. Para una base nueva se debe generar y usar una migración completa aparte.

## Estado funcional

- Catálogo público: búsqueda combinable por marca, modelo, años, precio, kilometraje, tipo, transmisión y combustible; detalle con galería y ficha técnica.
- Cuenta: registro con `PasswordHasher<Usuario>`, login/logout por cookie, perfil y actualización de contraseña; usuarios inactivos no pueden iniciar sesión.
- Publicaciones: alta, edición, panel propio, estados (activa/inactiva/vendida), gestión de portada y eliminación de fotos/publicaciones. Fotos con nombres GUID, extensiones JPG/JPEG/PNG/WEBP y límite de 5 MB; entre 1 y 10 por publicación.
- Contacto: solo autenticados pueden ver contacto y enviar mensajes; bandeja recibida y reportes.
- Administración: usuarios, publicaciones, reportes y CRUD de catálogos con rol `Administrador`.
- Servicios de negocio: fotos/portada, publicaciones vendidas, autocomunicación/autorreporte, año/kilometraje, catálogos en uso, suspensión, máximo cinco publicaciones activas. La BD no incluye columna `EsNuevo`; por eso la regla condicional de kilometraje para vehículos nuevos no puede distinguir esa condición y queda aplicado el rechazo de kilometraje negativo.

La copia compila con `dotnet build Proyecto_Final.csproj --no-restore` (0 advertencias, 0 errores). La conexión de EF fue confirmada por el usuario desde Visual Studio y SSMS muestra `BDVehiculo` en `JOSE\\SQL2025EDE` con las once tablas esperadas. El entorno de edición aislado no pudo ejecutar el comando de migración contra esa instancia local. Para terminar el *baseline* no destructivo, en Visual Studio abre Package Manager Console con proyecto predeterminado `Proyecto_Final` y ejecuta:

```powershell
Update-Database -Migration BaselineExistente -Context ApplicationDbContext
```

La migración es intencionalmente vacía: solo registra `20261123223622_BaselineExistente` en `__EFMigrationsHistory`. El script `dotnet ef migrations script --idempotent` se comprobó y solo crea esa tabla de historial si hace falta e inserta la fila; no crea/borra las tablas del negocio ni modifica los datos.

