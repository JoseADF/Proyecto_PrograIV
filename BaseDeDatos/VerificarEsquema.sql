USE [BDVehiculo];
GO

-- Tablas que debe contener la base creada con 01_CrearBaseDeDatos.sql.
SELECT s.name AS Esquema, t.name AS Tabla
FROM sys.tables AS t
JOIN sys.schemas AS s ON s.schema_id = t.schema_id
WHERE s.name = N'dbo'
ORDER BY t.name;
GO

-- Columnas y tipos relevantes; Annio es el nombre físico esperado.
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH,
       NUMERIC_PRECISION, NUMERIC_SCALE, DATETIME_PRECISION, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = N'dbo'
  AND TABLE_NAME IN (N'Usuarios',N'Vehiculos',N'Publicaciones',N'FotografiasVehiculo',
                     N'MensajesContacto',N'ReportesPublicacion',N'Roles',N'Marcas',
                     N'TiposVehiculo',N'TiposCombustible',N'TiposTransmision')
ORDER BY TABLE_NAME, ORDINAL_POSITION;
GO

-- Si esta tabla no existe, la base aún no tiene historial EF.
IF OBJECT_ID(N'dbo.__EFMigrationsHistory', N'U') IS NULL
    SELECT N'Sin historial EF' AS Estado;
ELSE
    SELECT MigrationId, ProductVersion FROM dbo.__EFMigrationsHistory;
GO
