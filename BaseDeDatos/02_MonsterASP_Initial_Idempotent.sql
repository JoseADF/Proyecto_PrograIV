/*
  MonsterASP.NET - inicialización compatible con SQL Server y EF Core.
  Idempotente: crea objetos faltantes y agrega catálogos solo si no existen.
  Generado desde ApplicationDbContext; no incluye usuarios ni publicaciones de prueba.
  Ejecutar conectado a la base vacía db84134. Repetir no duplica esquema ni catálogos.
*/
IF OBJECT_ID(N'[dbo].[Marcas]', N'U') IS NULL
CREATE TABLE [Marcas] (
    [MarcaId] int NOT NULL IDENTITY,
    [Nombre] nvarchar(60) NOT NULL,
    [Activa] bit NOT NULL DEFAULT CAST(1 AS bit),
    CONSTRAINT [PK_Marcas] PRIMARY KEY ([MarcaId])
);
GO

IF OBJECT_ID(N'[dbo].[Roles]', N'U') IS NULL
CREATE TABLE [Roles] (
    [RolId] int NOT NULL IDENTITY,
    [Nombre] nvarchar(30) NOT NULL,
    CONSTRAINT [PK_Roles] PRIMARY KEY ([RolId])
);
GO

IF OBJECT_ID(N'[dbo].[TiposCombustible]', N'U') IS NULL
CREATE TABLE [TiposCombustible] (
    [CombustibleId] int NOT NULL IDENTITY,
    [Nombre] nvarchar(50) NOT NULL,
    [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
    CONSTRAINT [PK_TiposCombustible] PRIMARY KEY ([CombustibleId])
);
GO

IF OBJECT_ID(N'[dbo].[TiposTransmision]', N'U') IS NULL
CREATE TABLE [TiposTransmision] (
    [TransmisionId] int NOT NULL IDENTITY,
    [Nombre] nvarchar(50) NOT NULL,
    [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
    CONSTRAINT [PK_TiposTransmision] PRIMARY KEY ([TransmisionId])
);
GO

IF OBJECT_ID(N'[dbo].[TiposVehiculo]', N'U') IS NULL
CREATE TABLE [TiposVehiculo] (
    [TipoVehiculoId] int NOT NULL IDENTITY,
    [Nombre] nvarchar(50) NOT NULL,
    [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
    CONSTRAINT [PK_TiposVehiculo] PRIMARY KEY ([TipoVehiculoId])
);
GO

IF OBJECT_ID(N'[dbo].[Usuarios]', N'U') IS NULL
CREATE TABLE [Usuarios] (
    [UsuarioId] int NOT NULL IDENTITY,
    [NombreCompleto] nvarchar(120) NOT NULL,
    [Correo] nvarchar(150) NOT NULL,
    [PasswordHash] nvarchar(500) NOT NULL,
    [Telefono] nvarchar(20) NULL,
    [Provincia] nvarchar(50) NULL,
    [RolId] int NOT NULL,
    [Estado] nvarchar(10) NOT NULL DEFAULT N'Activo',
    [FechaRegistro] datetime2(0) NOT NULL DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT [PK_Usuarios] PRIMARY KEY ([UsuarioId]),
    CONSTRAINT [CK_Usuarios_Correo] CHECK ([Correo] LIKE N'%_@_%._%'),
    CONSTRAINT [CK_Usuarios_Estado] CHECK ([Estado] IN (N'Inactivo',N'Activo')),
    CONSTRAINT [FK_Usuarios_Roles_RolId] FOREIGN KEY ([RolId]) REFERENCES [Roles] ([RolId]) ON DELETE NO ACTION
);
GO

IF OBJECT_ID(N'[dbo].[Vehiculos]', N'U') IS NULL
CREATE TABLE [Vehiculos] (
    [VehiculoId] int NOT NULL IDENTITY,
    [MarcaId] int NOT NULL,
    [TipoVehiculoId] int NOT NULL,
    [CombustibleId] int NOT NULL,
    [TransmisionId] int NOT NULL,
    [Modelo] nvarchar(80) NOT NULL,
    [Annio] int NOT NULL,
    [Kilometraje] int NOT NULL,
    [Color] nvarchar(40) NULL,
    [CaracteristicasAdicionales] nvarchar(1000) NULL,
    CONSTRAINT [PK_Vehiculos] PRIMARY KEY ([VehiculoId]),
    CONSTRAINT [CK_Vehiculos_Anio] CHECK ([Annio] >= 1950 AND [Annio] <= 2100),
    CONSTRAINT [CK_Vehiculos_Km] CHECK ([Kilometraje] >= 0),
    CONSTRAINT [FK_Vehiculos_Marcas_MarcaId] FOREIGN KEY ([MarcaId]) REFERENCES [Marcas] ([MarcaId]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Vehiculos_TiposCombustible_CombustibleId] FOREIGN KEY ([CombustibleId]) REFERENCES [TiposCombustible] ([CombustibleId]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Vehiculos_TiposTransmision_TransmisionId] FOREIGN KEY ([TransmisionId]) REFERENCES [TiposTransmision] ([TransmisionId]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Vehiculos_TiposVehiculo_TipoVehiculoId] FOREIGN KEY ([TipoVehiculoId]) REFERENCES [TiposVehiculo] ([TipoVehiculoId]) ON DELETE NO ACTION
);
GO

IF OBJECT_ID(N'[dbo].[Publicaciones]', N'U') IS NULL
CREATE TABLE [Publicaciones] (
    [PublicacionId] int NOT NULL IDENTITY,
    [VehiculoId] int NOT NULL,
    [UsuarioId] int NOT NULL,
    [Precio] decimal(18,2) NOT NULL,
    [Descripcion] nvarchar(2000) NULL,
    [Ubicacion] nvarchar(100) NULL,
    [Estado] nvarchar(10) NOT NULL DEFAULT N'Activa',
    [FechaPublicacion] datetime2(0) NOT NULL DEFAULT (SYSUTCDATETIME()),
    [FechaActualizacion] datetime2(0) NULL,
    CONSTRAINT [PK_Publicaciones] PRIMARY KEY ([PublicacionId]),
    CONSTRAINT [CK_Publicaciones_Estado] CHECK ([Estado] IN (N'Inactiva',N'Vendida',N'Activa')),
    CONSTRAINT [CK_Publicaciones_Precio] CHECK ([Precio] > 0),
    CONSTRAINT [FK_Publicaciones_Usuarios_UsuarioId] FOREIGN KEY ([UsuarioId]) REFERENCES [Usuarios] ([UsuarioId]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Publicaciones_Vehiculos_VehiculoId] FOREIGN KEY ([VehiculoId]) REFERENCES [Vehiculos] ([VehiculoId]) ON DELETE NO ACTION
);
GO

IF OBJECT_ID(N'[dbo].[FotografiasVehiculo]', N'U') IS NULL
CREATE TABLE [FotografiasVehiculo] (
    [FotografiaId] int NOT NULL IDENTITY,
    [PublicacionId] int NOT NULL,
    [RutaArchivo] nvarchar(300) NOT NULL,
    [EsPrincipal] bit NOT NULL DEFAULT CAST(0 AS bit),
    [Orden] int NOT NULL DEFAULT 0,
    CONSTRAINT [PK_FotografiasVehiculo] PRIMARY KEY ([FotografiaId]),
    CONSTRAINT [CK_Fotos_Orden] CHECK ([Orden] >= 0),
    CONSTRAINT [CK_Fotos_Ruta] CHECK (LEN([RutaArchivo]) > 0),
    CONSTRAINT [FK_FotografiasVehiculo_Publicaciones_PublicacionId] FOREIGN KEY ([PublicacionId]) REFERENCES [Publicaciones] ([PublicacionId]) ON DELETE CASCADE
);
GO

IF OBJECT_ID(N'[dbo].[MensajesContacto]', N'U') IS NULL
CREATE TABLE [MensajesContacto] (
    [MensajeId] int NOT NULL IDENTITY,
    [PublicacionId] int NOT NULL,
    [UsuarioRemitenteId] int NOT NULL,
    [UsuarioDestinatarioId] int NOT NULL,
    [Asunto] nvarchar(150) NOT NULL,
    [Contenido] nvarchar(2000) NOT NULL,
    [FechaEnvio] datetime2(0) NOT NULL DEFAULT (SYSUTCDATETIME()),
    [Leido] bit NOT NULL DEFAULT CAST(0 AS bit),
    CONSTRAINT [PK_MensajesContacto] PRIMARY KEY ([MensajeId]),
    CONSTRAINT [CK_Mensajes_NoAutoEnvio] CHECK ([UsuarioRemitenteId] <> [UsuarioDestinatarioId]),
    CONSTRAINT [FK_MensajesContacto_Publicaciones_PublicacionId] FOREIGN KEY ([PublicacionId]) REFERENCES [Publicaciones] ([PublicacionId]) ON DELETE CASCADE,
    CONSTRAINT [FK_MensajesContacto_Usuarios_UsuarioDestinatarioId] FOREIGN KEY ([UsuarioDestinatarioId]) REFERENCES [Usuarios] ([UsuarioId]) ON DELETE NO ACTION,
    CONSTRAINT [FK_MensajesContacto_Usuarios_UsuarioRemitenteId] FOREIGN KEY ([UsuarioRemitenteId]) REFERENCES [Usuarios] ([UsuarioId]) ON DELETE NO ACTION
);
GO

IF OBJECT_ID(N'[dbo].[ReportesPublicacion]', N'U') IS NULL
CREATE TABLE [ReportesPublicacion] (
    [ReporteId] int NOT NULL IDENTITY,
    [PublicacionId] int NOT NULL,
    [UsuarioReportaId] int NOT NULL,
    [Motivo] nvarchar(500) NOT NULL,
    [FechaReporte] datetime2(0) NOT NULL DEFAULT (SYSUTCDATETIME()),
    [EstadoReporte] nvarchar(10) NOT NULL DEFAULT N'Pendiente',
    CONSTRAINT [PK_ReportesPublicacion] PRIMARY KEY ([ReporteId]),
    CONSTRAINT [CK_Reportes_Estado] CHECK ([EstadoReporte] IN (N'Revisado',N'Pendiente')),
    CONSTRAINT [FK_ReportesPublicacion_Publicaciones_PublicacionId] FOREIGN KEY ([PublicacionId]) REFERENCES [Publicaciones] ([PublicacionId]) ON DELETE CASCADE,
    CONSTRAINT [FK_ReportesPublicacion_Usuarios_UsuarioReportaId] FOREIGN KEY ([UsuarioReportaId]) REFERENCES [Usuarios] ([UsuarioId]) ON DELETE NO ACTION
);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_FotografiasVehiculo_PublicacionId' AND [object_id] = OBJECT_ID(N'[dbo].[FotografiasVehiculo]'))
CREATE UNIQUE INDEX [IX_FotografiasVehiculo_PublicacionId] ON [FotografiasVehiculo] ([PublicacionId]) WHERE [EsPrincipal] = 1;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_FotografiasVehiculo_PublicacionId_Orden' AND [object_id] = OBJECT_ID(N'[dbo].[FotografiasVehiculo]'))
CREATE INDEX [IX_FotografiasVehiculo_PublicacionId_Orden] ON [FotografiasVehiculo] ([PublicacionId], [Orden]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_Marcas_Nombre' AND [object_id] = OBJECT_ID(N'[dbo].[Marcas]'))
CREATE UNIQUE INDEX [IX_Marcas_Nombre] ON [Marcas] ([Nombre]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_MensajesContacto_PublicacionId' AND [object_id] = OBJECT_ID(N'[dbo].[MensajesContacto]'))
CREATE INDEX [IX_MensajesContacto_PublicacionId] ON [MensajesContacto] ([PublicacionId]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_MensajesContacto_UsuarioDestinatarioId_FechaEnvio' AND [object_id] = OBJECT_ID(N'[dbo].[MensajesContacto]'))
CREATE INDEX [IX_MensajesContacto_UsuarioDestinatarioId_FechaEnvio] ON [MensajesContacto] ([UsuarioDestinatarioId], [FechaEnvio]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_MensajesContacto_UsuarioRemitenteId' AND [object_id] = OBJECT_ID(N'[dbo].[MensajesContacto]'))
CREATE INDEX [IX_MensajesContacto_UsuarioRemitenteId] ON [MensajesContacto] ([UsuarioRemitenteId]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_Publicaciones_Estado_Precio' AND [object_id] = OBJECT_ID(N'[dbo].[Publicaciones]'))
CREATE INDEX [IX_Publicaciones_Estado_Precio] ON [Publicaciones] ([Estado], [Precio]) INCLUDE ([VehiculoId], [FechaPublicacion]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_Publicaciones_UsuarioId' AND [object_id] = OBJECT_ID(N'[dbo].[Publicaciones]'))
CREATE INDEX [IX_Publicaciones_UsuarioId] ON [Publicaciones] ([UsuarioId]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_Publicaciones_VehiculoId' AND [object_id] = OBJECT_ID(N'[dbo].[Publicaciones]'))
CREATE UNIQUE INDEX [IX_Publicaciones_VehiculoId] ON [Publicaciones] ([VehiculoId]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_ReportesPublicacion_EstadoReporte_FechaReporte' AND [object_id] = OBJECT_ID(N'[dbo].[ReportesPublicacion]'))
CREATE INDEX [IX_ReportesPublicacion_EstadoReporte_FechaReporte] ON [ReportesPublicacion] ([EstadoReporte], [FechaReporte]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_ReportesPublicacion_PublicacionId_UsuarioReportaId' AND [object_id] = OBJECT_ID(N'[dbo].[ReportesPublicacion]'))
CREATE UNIQUE INDEX [IX_ReportesPublicacion_PublicacionId_UsuarioReportaId] ON [ReportesPublicacion] ([PublicacionId], [UsuarioReportaId]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_ReportesPublicacion_UsuarioReportaId' AND [object_id] = OBJECT_ID(N'[dbo].[ReportesPublicacion]'))
CREATE INDEX [IX_ReportesPublicacion_UsuarioReportaId] ON [ReportesPublicacion] ([UsuarioReportaId]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_Roles_Nombre' AND [object_id] = OBJECT_ID(N'[dbo].[Roles]'))
CREATE UNIQUE INDEX [IX_Roles_Nombre] ON [Roles] ([Nombre]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_TiposCombustible_Nombre' AND [object_id] = OBJECT_ID(N'[dbo].[TiposCombustible]'))
CREATE UNIQUE INDEX [IX_TiposCombustible_Nombre] ON [TiposCombustible] ([Nombre]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_TiposTransmision_Nombre' AND [object_id] = OBJECT_ID(N'[dbo].[TiposTransmision]'))
CREATE UNIQUE INDEX [IX_TiposTransmision_Nombre] ON [TiposTransmision] ([Nombre]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_TiposVehiculo_Nombre' AND [object_id] = OBJECT_ID(N'[dbo].[TiposVehiculo]'))
CREATE UNIQUE INDEX [IX_TiposVehiculo_Nombre] ON [TiposVehiculo] ([Nombre]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_Usuarios_Correo' AND [object_id] = OBJECT_ID(N'[dbo].[Usuarios]'))
CREATE UNIQUE INDEX [IX_Usuarios_Correo] ON [Usuarios] ([Correo]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_Usuarios_RolId' AND [object_id] = OBJECT_ID(N'[dbo].[Usuarios]'))
CREATE INDEX [IX_Usuarios_RolId] ON [Usuarios] ([RolId]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_Vehiculos_CombustibleId' AND [object_id] = OBJECT_ID(N'[dbo].[Vehiculos]'))
CREATE INDEX [IX_Vehiculos_CombustibleId] ON [Vehiculos] ([CombustibleId]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_Vehiculos_MarcaId_TipoVehiculoId_CombustibleId_TransmisionId_Annio' AND [object_id] = OBJECT_ID(N'[dbo].[Vehiculos]'))
CREATE INDEX [IX_Vehiculos_MarcaId_TipoVehiculoId_CombustibleId_TransmisionId_Annio] ON [Vehiculos] ([MarcaId], [TipoVehiculoId], [CombustibleId], [TransmisionId], [Annio]) INCLUDE ([Modelo], [Kilometraje]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_Vehiculos_TipoVehiculoId' AND [object_id] = OBJECT_ID(N'[dbo].[Vehiculos]'))
CREATE INDEX [IX_Vehiculos_TipoVehiculoId] ON [Vehiculos] ([TipoVehiculoId]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE [name] = N'IX_Vehiculos_TransmisionId' AND [object_id] = OBJECT_ID(N'[dbo].[Vehiculos]'))
CREATE INDEX [IX_Vehiculos_TransmisionId] ON [Vehiculos] ([TransmisionId]);
GO

IF NOT EXISTS (SELECT 1 FROM [Roles] WHERE [Nombre] = N'Usuario') INSERT INTO [Roles] ([Nombre]) VALUES (N'Usuario');
IF NOT EXISTS (SELECT 1 FROM [Roles] WHERE [Nombre] = N'Administrador') INSERT INTO [Roles] ([Nombre]) VALUES (N'Administrador');
IF NOT EXISTS (SELECT 1 FROM [Marcas] WHERE [Nombre] = N'Toyota') INSERT INTO [Marcas] ([Nombre]) VALUES (N'Toyota');
IF NOT EXISTS (SELECT 1 FROM [Marcas] WHERE [Nombre] = N'Honda') INSERT INTO [Marcas] ([Nombre]) VALUES (N'Honda');
IF NOT EXISTS (SELECT 1 FROM [Marcas] WHERE [Nombre] = N'Nissan') INSERT INTO [Marcas] ([Nombre]) VALUES (N'Nissan');
IF NOT EXISTS (SELECT 1 FROM [Marcas] WHERE [Nombre] = N'Hyundai') INSERT INTO [Marcas] ([Nombre]) VALUES (N'Hyundai');
IF NOT EXISTS (SELECT 1 FROM [Marcas] WHERE [Nombre] = N'Kia') INSERT INTO [Marcas] ([Nombre]) VALUES (N'Kia');
IF NOT EXISTS (SELECT 1 FROM [Marcas] WHERE [Nombre] = N'Mazda') INSERT INTO [Marcas] ([Nombre]) VALUES (N'Mazda');
IF NOT EXISTS (SELECT 1 FROM [Marcas] WHERE [Nombre] = N'Suzuki') INSERT INTO [Marcas] ([Nombre]) VALUES (N'Suzuki');
IF NOT EXISTS (SELECT 1 FROM [Marcas] WHERE [Nombre] = N'Ford') INSERT INTO [Marcas] ([Nombre]) VALUES (N'Ford');
IF NOT EXISTS (SELECT 1 FROM [Marcas] WHERE [Nombre] = N'Chevrolet') INSERT INTO [Marcas] ([Nombre]) VALUES (N'Chevrolet');
IF NOT EXISTS (SELECT 1 FROM [Marcas] WHERE [Nombre] = N'Volkswagen') INSERT INTO [Marcas] ([Nombre]) VALUES (N'Volkswagen');
IF NOT EXISTS (SELECT 1 FROM [TiposCombustible] WHERE [Nombre] = N'Gasolina') INSERT INTO [TiposCombustible] ([Nombre]) VALUES (N'Gasolina');
IF NOT EXISTS (SELECT 1 FROM [TiposCombustible] WHERE [Nombre] = N'Diésel') INSERT INTO [TiposCombustible] ([Nombre]) VALUES (N'Diésel');
IF NOT EXISTS (SELECT 1 FROM [TiposCombustible] WHERE [Nombre] = N'Eléctrico') INSERT INTO [TiposCombustible] ([Nombre]) VALUES (N'Eléctrico');
IF NOT EXISTS (SELECT 1 FROM [TiposCombustible] WHERE [Nombre] = N'Híbrido') INSERT INTO [TiposCombustible] ([Nombre]) VALUES (N'Híbrido');
IF NOT EXISTS (SELECT 1 FROM [TiposTransmision] WHERE [Nombre] = N'Manual') INSERT INTO [TiposTransmision] ([Nombre]) VALUES (N'Manual');
IF NOT EXISTS (SELECT 1 FROM [TiposTransmision] WHERE [Nombre] = N'Automática') INSERT INTO [TiposTransmision] ([Nombre]) VALUES (N'Automática');
IF NOT EXISTS (SELECT 1 FROM [TiposTransmision] WHERE [Nombre] = N'Dual') INSERT INTO [TiposTransmision] ([Nombre]) VALUES (N'Dual');
IF NOT EXISTS (SELECT 1 FROM [TiposVehiculo] WHERE [Nombre] = N'Sedán') INSERT INTO [TiposVehiculo] ([Nombre]) VALUES (N'Sedán');
IF NOT EXISTS (SELECT 1 FROM [TiposVehiculo] WHERE [Nombre] = N'SUV') INSERT INTO [TiposVehiculo] ([Nombre]) VALUES (N'SUV');
IF NOT EXISTS (SELECT 1 FROM [TiposVehiculo] WHERE [Nombre] = N'Pick-up') INSERT INTO [TiposVehiculo] ([Nombre]) VALUES (N'Pick-up');
IF NOT EXISTS (SELECT 1 FROM [TiposVehiculo] WHERE [Nombre] = N'Hatchback') INSERT INTO [TiposVehiculo] ([Nombre]) VALUES (N'Hatchback');
IF NOT EXISTS (SELECT 1 FROM [TiposVehiculo] WHERE [Nombre] = N'Coupé') INSERT INTO [TiposVehiculo] ([Nombre]) VALUES (N'Coupé');
IF NOT EXISTS (SELECT 1 FROM [TiposVehiculo] WHERE [Nombre] = N'Van') INSERT INTO [TiposVehiculo] ([Nombre]) VALUES (N'Van');
IF NOT EXISTS (SELECT 1 FROM [TiposVehiculo] WHERE [Nombre] = N'Convertible') INSERT INTO [TiposVehiculo] ([Nombre]) VALUES (N'Convertible');
GO
IF OBJECT_ID(N'[dbo].[__EFMigrationsHistory]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[__EFMigrationsHistory] ([MigrationId] nvarchar(150) NOT NULL, [ProductVersion] nvarchar(32) NOT NULL, CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY ([MigrationId]));
END;
GO
IF NOT EXISTS (SELECT 1 FROM [dbo].[__EFMigrationsHistory] WHERE [MigrationId] = N'20261123223622_BaselineExistente')
    INSERT INTO [dbo].[__EFMigrationsHistory] ([MigrationId], [ProductVersion]) VALUES (N'20261123223622_BaselineExistente', N'10.0.0');
GO

