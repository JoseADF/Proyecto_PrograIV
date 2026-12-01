USE [master]
GO
/****** Object:  Database [BDVehiculo]    Script Date: 11/22/2026 7:14:30 PM ******/
CREATE DATABASE [BDVehiculo]
 CONTAINMENT = NONE
 ON  PRIMARY 
( NAME = N'BDVehiculo', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL17.SQL2025EDE\MSSQL\DATA\BDVehiculo.mdf' , SIZE = 8192KB , MAXSIZE = UNLIMITED, FILEGROWTH = 65536KB )
 LOG ON 
( NAME = N'BDVehiculo_log', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL17.SQL2025EDE\MSSQL\DATA\BDVehiculo_log.ldf' , SIZE = 8192KB , MAXSIZE = 2048GB , FILEGROWTH = 65536KB )
 WITH CATALOG_COLLATION = DATABASE_DEFAULT, LEDGER = OFF
GO
ALTER DATABASE [BDVehiculo] SET COMPATIBILITY_LEVEL = 170
GO
IF (1 = FULLTEXTSERVICEPROPERTY('IsFullTextInstalled'))
begin
EXEC [BDVehiculo].[dbo].[sp_fulltext_database] @action = 'enable'
end
GO
ALTER DATABASE [BDVehiculo] SET ANSI_NULL_DEFAULT OFF 
GO
ALTER DATABASE [BDVehiculo] SET ANSI_NULLS OFF 
GO
ALTER DATABASE [BDVehiculo] SET ANSI_PADDING OFF 
GO
ALTER DATABASE [BDVehiculo] SET ANSI_WARNINGS OFF 
GO
ALTER DATABASE [BDVehiculo] SET ARITHABORT OFF 
GO
ALTER DATABASE [BDVehiculo] SET AUTO_CLOSE OFF 
GO
ALTER DATABASE [BDVehiculo] SET AUTO_SHRINK OFF 
GO
ALTER DATABASE [BDVehiculo] SET AUTO_UPDATE_STATISTICS ON 
GO
ALTER DATABASE [BDVehiculo] SET CURSOR_CLOSE_ON_COMMIT OFF 
GO
ALTER DATABASE [BDVehiculo] SET CURSOR_DEFAULT  GLOBAL 
GO
ALTER DATABASE [BDVehiculo] SET CONCAT_NULL_YIELDS_NULL OFF 
GO
ALTER DATABASE [BDVehiculo] SET NUMERIC_ROUNDABORT OFF 
GO
ALTER DATABASE [BDVehiculo] SET QUOTED_IDENTIFIER OFF 
GO
ALTER DATABASE [BDVehiculo] SET RECURSIVE_TRIGGERS OFF 
GO
ALTER DATABASE [BDVehiculo] SET  ENABLE_BROKER 
GO
ALTER DATABASE [BDVehiculo] SET AUTO_UPDATE_STATISTICS_ASYNC OFF 
GO
ALTER DATABASE [BDVehiculo] SET DATE_CORRELATION_OPTIMIZATION OFF 
GO
ALTER DATABASE [BDVehiculo] SET TRUSTWORTHY OFF 
GO
ALTER DATABASE [BDVehiculo] SET ALLOW_SNAPSHOT_ISOLATION OFF 
GO
ALTER DATABASE [BDVehiculo] SET PARAMETERIZATION SIMPLE 
GO
ALTER DATABASE [BDVehiculo] SET READ_COMMITTED_SNAPSHOT OFF 
GO
ALTER DATABASE [BDVehiculo] SET HONOR_BROKER_PRIORITY OFF 
GO
ALTER DATABASE [BDVehiculo] SET RECOVERY FULL 
GO
ALTER DATABASE [BDVehiculo] SET  MULTI_USER 
GO
ALTER DATABASE [BDVehiculo] SET PAGE_VERIFY CHECKSUM  
GO
ALTER DATABASE [BDVehiculo] SET DB_CHAINING OFF 
GO
ALTER DATABASE [BDVehiculo] SET FILESTREAM( NON_TRANSACTED_ACCESS = OFF ) 
GO
ALTER DATABASE [BDVehiculo] SET TARGET_RECOVERY_TIME = 60 SECONDS 
GO
ALTER DATABASE [BDVehiculo] SET DELAYED_DURABILITY = DISABLED 
GO
ALTER DATABASE [BDVehiculo] SET OPTIMIZED_LOCKING = OFF 
GO
ALTER DATABASE [BDVehiculo] SET ACCELERATED_DATABASE_RECOVERY = OFF  
GO
EXEC sys.sp_db_vardecimal_storage_format N'BDVehiculo', N'ON'
GO
ALTER DATABASE [BDVehiculo] SET QUERY_STORE = ON
GO
ALTER DATABASE [BDVehiculo] SET QUERY_STORE (OPERATION_MODE = READ_WRITE, CLEANUP_POLICY = (STALE_QUERY_THRESHOLD_DAYS = 30), DATA_FLUSH_INTERVAL_SECONDS = 900, INTERVAL_LENGTH_MINUTES = 60, MAX_STORAGE_SIZE_MB = 1000, QUERY_CAPTURE_MODE = AUTO, SIZE_BASED_CLEANUP_MODE = AUTO, MAX_PLANS_PER_QUERY = 200, WAIT_STATS_CAPTURE_MODE = ON)
GO
USE [BDVehiculo]
GO
/****** Object:  Table [dbo].[FotografiasVehiculo]    Script Date: 11/22/2026 7:14:30 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[FotografiasVehiculo](
	[FotografiaId] [int] IDENTITY(1,1) NOT NULL,
	[PublicacionId] [int] NOT NULL,
	[RutaArchivo] [nvarchar](300) NOT NULL,
	[EsPrincipal] [bit] NOT NULL,
	[Orden] [int] NOT NULL,
 CONSTRAINT [PK_FotografiasVehiculo] PRIMARY KEY CLUSTERED 
(
	[FotografiaId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Marcas]    Script Date: 11/22/2026 7:14:30 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Marcas](
	[MarcaId] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [nvarchar](60) NOT NULL,
	[Activa] [bit] NOT NULL,
 CONSTRAINT [PK_Marcas] PRIMARY KEY CLUSTERED 
(
	[MarcaId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MensajesContacto]    Script Date: 11/22/2026 7:14:30 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MensajesContacto](
	[MensajeId] [int] IDENTITY(1,1) NOT NULL,
	[PublicacionId] [int] NOT NULL,
	[UsuarioRemitenteId] [int] NOT NULL,
	[UsuarioDestinatarioId] [int] NOT NULL,
	[Asunto] [nvarchar](150) NOT NULL,
	[Contenido] [nvarchar](2000) NOT NULL,
	[FechaEnvio] [datetime2](0) NOT NULL,
	[Leido] [bit] NOT NULL,
 CONSTRAINT [PK_MensajesContacto] PRIMARY KEY CLUSTERED 
(
	[MensajeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Publicaciones]    Script Date: 11/22/2026 7:14:30 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Publicaciones](
	[PublicacionId] [int] IDENTITY(1,1) NOT NULL,
	[VehiculoId] [int] NOT NULL,
	[UsuarioId] [int] NOT NULL,
	[Precio] [decimal](18, 2) NOT NULL,
	[Descripcion] [nvarchar](2000) NULL,
	[Ubicacion] [nvarchar](100) NULL,
	[Estado] [nvarchar](10) NOT NULL,
	[FechaPublicacion] [datetime2](0) NOT NULL,
	[FechaActualizacion] [datetime2](0) NULL,
 CONSTRAINT [PK_Publicaciones] PRIMARY KEY CLUSTERED 
(
	[PublicacionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ReportesPublicacion]    Script Date: 11/22/2026 7:14:30 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ReportesPublicacion](
	[ReporteId] [int] IDENTITY(1,1) NOT NULL,
	[PublicacionId] [int] NOT NULL,
	[UsuarioReportaId] [int] NOT NULL,
	[Motivo] [nvarchar](500) NOT NULL,
	[FechaReporte] [datetime2](0) NOT NULL,
	[EstadoReporte] [nvarchar](10) NOT NULL,
 CONSTRAINT [PK_ReportesPublicacion] PRIMARY KEY CLUSTERED 
(
	[ReporteId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Roles]    Script Date: 11/22/2026 7:14:30 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Roles](
	[RolId] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [nvarchar](30) NOT NULL,
 CONSTRAINT [PK_Roles] PRIMARY KEY CLUSTERED 
(
	[RolId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[TiposCombustible]    Script Date: 11/22/2026 7:14:30 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[TiposCombustible](
	[CombustibleId] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [nvarchar](50) NOT NULL,
	[Activo] [bit] NOT NULL,
 CONSTRAINT [PK_TiposCombustible] PRIMARY KEY CLUSTERED 
(
	[CombustibleId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[TiposTransmision]    Script Date: 11/22/2026 7:14:30 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[TiposTransmision](
	[TransmisionId] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [nvarchar](50) NOT NULL,
	[Activo] [bit] NOT NULL,
 CONSTRAINT [PK_TiposTransmision] PRIMARY KEY CLUSTERED 
(
	[TransmisionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[TiposVehiculo]    Script Date: 11/22/2026 7:14:30 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[TiposVehiculo](
	[TipoVehiculoId] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [nvarchar](50) NOT NULL,
	[Activo] [bit] NOT NULL,
 CONSTRAINT [PK_TiposVehiculo] PRIMARY KEY CLUSTERED 
(
	[TipoVehiculoId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Usuarios]    Script Date: 11/22/2026 7:14:30 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Usuarios](
	[UsuarioId] [int] IDENTITY(1,1) NOT NULL,
	[NombreCompleto] [nvarchar](120) NOT NULL,
	[Correo] [nvarchar](150) NOT NULL,
	[PasswordHash] [nvarchar](500) NOT NULL,
	[Telefono] [nvarchar](20) NULL,
	[Provincia] [nvarchar](50) NULL,
	[RolId] [int] NOT NULL,
	[Estado] [nvarchar](10) NOT NULL,
	[FechaRegistro] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_Usuarios] PRIMARY KEY CLUSTERED 
(
	[UsuarioId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Vehiculos]    Script Date: 11/22/2026 7:14:30 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Vehiculos](
	[VehiculoId] [int] IDENTITY(1,1) NOT NULL,
	[MarcaId] [int] NOT NULL,
	[TipoVehiculoId] [int] NOT NULL,
	[CombustibleId] [int] NOT NULL,
	[TransmisionId] [int] NOT NULL,
	[Modelo] [nvarchar](80) NOT NULL,
	[Annio] [int] NOT NULL,
	[Kilometraje] [int] NOT NULL,
	[Color] [nvarchar](40) NULL,
	[CaracteristicasAdicionales] [nvarchar](1000) NULL,
 CONSTRAINT [PK_Vehiculos] PRIMARY KEY CLUSTERED 
(
	[VehiculoId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET IDENTITY_INSERT [dbo].[FotografiasVehiculo] ON 
GO
INSERT [dbo].[FotografiasVehiculo] ([FotografiaId], [PublicacionId], [RutaArchivo], [EsPrincipal], [Orden]) VALUES (1, 1, N'/uploads/vehiculos/rav4-1.jpg', 1, 1)
GO
INSERT [dbo].[FotografiasVehiculo] ([FotografiaId], [PublicacionId], [RutaArchivo], [EsPrincipal], [Orden]) VALUES (2, 1, N'/uploads/vehiculos/rav4-2.jpg', 0, 2)
GO
INSERT [dbo].[FotografiasVehiculo] ([FotografiaId], [PublicacionId], [RutaArchivo], [EsPrincipal], [Orden]) VALUES (3, 2, N'/uploads/vehiculos/civic-1.jpg', 1, 1)
GO
INSERT [dbo].[FotografiasVehiculo] ([FotografiaId], [PublicacionId], [RutaArchivo], [EsPrincipal], [Orden]) VALUES (4, 3, N'/uploads/vehiculos/hilux-1.jpg', 1, 1)
GO
SET IDENTITY_INSERT [dbo].[FotografiasVehiculo] OFF
GO
SET IDENTITY_INSERT [dbo].[Marcas] ON 
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (1, N'Toyota', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (2, N'Honda', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (3, N'Nissan', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (4, N'Hyundai', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (5, N'Kia', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (6, N'Mazda', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (7, N'Suzuki', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (8, N'Ford', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (9, N'Chevrolet', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (10, N'Volkswagen', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (11, N'BMW', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (12, N'Mercedes-Benz', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (13, N'Mitsubishi', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (14, N'Subaru', 1)
GO
INSERT [dbo].[Marcas] ([MarcaId], [Nombre], [Activa]) VALUES (15, N'Tesla', 1)
GO
SET IDENTITY_INSERT [dbo].[Marcas] OFF
GO
SET IDENTITY_INSERT [dbo].[MensajesContacto] ON 
GO
INSERT [dbo].[MensajesContacto] ([MensajeId], [PublicacionId], [UsuarioRemitenteId], [UsuarioDestinatarioId], [Asunto], [Contenido], [FechaEnvio], [Leido]) VALUES (1, 1, 5, 4, N'Consulta sobre el RAV4', N'Hola, ¿sigue disponible? ¿Aceptaría un vehículo como parte de pago?', CAST(N'2026-11-22T23:55:00.0000000' AS DateTime2), 0)
GO
SET IDENTITY_INSERT [dbo].[MensajesContacto] OFF
GO
SET IDENTITY_INSERT [dbo].[Publicaciones] ON 
GO
INSERT [dbo].[Publicaciones] ([PublicacionId], [VehiculoId], [UsuarioId], [Precio], [Descripcion], [Ubicacion], [Estado], [FechaPublicacion], [FechaActualizacion]) VALUES (1, 2, 4, CAST(14250000.00 AS Decimal(18, 2)), N'Único dueño, mantenimientos al día en agencia.', N'Heredia', N'Activa', CAST(N'2026-11-22T18:40:36.0000000' AS DateTime2), NULL)
GO
INSERT [dbo].[Publicaciones] ([PublicacionId], [VehiculoId], [UsuarioId], [Precio], [Descripcion], [Ubicacion], [Estado], [FechaPublicacion], [FechaActualizacion]) VALUES (2, 3, 4, CAST(7100000.00 AS Decimal(18, 2)), N'Excelente estado, listo para traspaso.', N'Heredia', N'Activa', CAST(N'2026-11-22T18:40:36.0000000' AS DateTime2), NULL)
GO
INSERT [dbo].[Publicaciones] ([PublicacionId], [VehiculoId], [UsuarioId], [Precio], [Descripcion], [Ubicacion], [Estado], [FechaPublicacion], [FechaActualizacion]) VALUES (3, 4, 4, CAST(15950000.00 AS Decimal(18, 2)), N'Ideal para trabajo y campo, llantas nuevas.', N'Heredia', N'Inactiva', CAST(N'2026-11-22T18:40:36.0000000' AS DateTime2), NULL)
GO
SET IDENTITY_INSERT [dbo].[Publicaciones] OFF
GO
SET IDENTITY_INSERT [dbo].[ReportesPublicacion] ON 
GO
INSERT [dbo].[ReportesPublicacion] ([ReporteId], [PublicacionId], [UsuarioReportaId], [Motivo], [FechaReporte], [EstadoReporte]) VALUES (1, 2, 5, N'El precio publicado parece sospechosamente bajo.', CAST(N'2026-11-22T23:55:18.0000000' AS DateTime2), N'Pendiente')
GO
SET IDENTITY_INSERT [dbo].[ReportesPublicacion] OFF
GO
SET IDENTITY_INSERT [dbo].[Roles] ON 
GO
INSERT [dbo].[Roles] ([RolId], [Nombre]) VALUES (2, N'Administrador')
GO
INSERT [dbo].[Roles] ([RolId], [Nombre]) VALUES (1, N'Usuario')
GO
SET IDENTITY_INSERT [dbo].[Roles] OFF
GO
SET IDENTITY_INSERT [dbo].[TiposCombustible] ON 
GO
INSERT [dbo].[TiposCombustible] ([CombustibleId], [Nombre], [Activo]) VALUES (1, N'Gasolina', 1)
GO
INSERT [dbo].[TiposCombustible] ([CombustibleId], [Nombre], [Activo]) VALUES (2, N'Diésel', 1)
GO
INSERT [dbo].[TiposCombustible] ([CombustibleId], [Nombre], [Activo]) VALUES (3, N'Eléctrico', 1)
GO
INSERT [dbo].[TiposCombustible] ([CombustibleId], [Nombre], [Activo]) VALUES (4, N'Híbrido', 1)
GO
SET IDENTITY_INSERT [dbo].[TiposCombustible] OFF
GO
SET IDENTITY_INSERT [dbo].[TiposTransmision] ON 
GO
INSERT [dbo].[TiposTransmision] ([TransmisionId], [Nombre], [Activo]) VALUES (1, N'Manual', 1)
GO
INSERT [dbo].[TiposTransmision] ([TransmisionId], [Nombre], [Activo]) VALUES (2, N'Automática', 1)
GO
INSERT [dbo].[TiposTransmision] ([TransmisionId], [Nombre], [Activo]) VALUES (3, N'Dual', 1)
GO
SET IDENTITY_INSERT [dbo].[TiposTransmision] OFF
GO
SET IDENTITY_INSERT [dbo].[TiposVehiculo] ON 
GO
INSERT [dbo].[TiposVehiculo] ([TipoVehiculoId], [Nombre], [Activo]) VALUES (1, N'Sedán', 1)
GO
INSERT [dbo].[TiposVehiculo] ([TipoVehiculoId], [Nombre], [Activo]) VALUES (2, N'SUV', 1)
GO
INSERT [dbo].[TiposVehiculo] ([TipoVehiculoId], [Nombre], [Activo]) VALUES (3, N'Pick-up', 1)
GO
INSERT [dbo].[TiposVehiculo] ([TipoVehiculoId], [Nombre], [Activo]) VALUES (4, N'Hatchback', 1)
GO
INSERT [dbo].[TiposVehiculo] ([TipoVehiculoId], [Nombre], [Activo]) VALUES (5, N'Coupé', 1)
GO
INSERT [dbo].[TiposVehiculo] ([TipoVehiculoId], [Nombre], [Activo]) VALUES (6, N'Van', 1)
GO
INSERT [dbo].[TiposVehiculo] ([TipoVehiculoId], [Nombre], [Activo]) VALUES (7, N'Convertible', 1)
GO
SET IDENTITY_INSERT [dbo].[TiposVehiculo] OFF
GO
SET IDENTITY_INSERT [dbo].[Usuarios] ON 
GO
INSERT [dbo].[Usuarios] ([UsuarioId], [NombreCompleto], [Correo], [PasswordHash], [Telefono], [Provincia], [RolId], [Estado], [FechaRegistro]) VALUES (3, N'Administrador del Sistema', N'admin@automarket.com', N'AQAAAAEAACcQAAAAEJ1LLmfarkm8RcCgsfwvN6ETkR6APMMninjjJVV+wrqpk2fF0Psgm1AOhwBCww0Ecg==', N'+506 2222-0000', N'San José', 2, N'Activo', CAST(N'2026-11-22T18:13:43.0000000' AS DateTime2))
GO
INSERT [dbo].[Usuarios] ([UsuarioId], [NombreCompleto], [Correo], [PasswordHash], [Telefono], [Provincia], [RolId], [Estado], [FechaRegistro]) VALUES (4, N'Usuario de Prueba', N'usuario@automarket.com', N'AQAAAAEAACcQAAAAECE2j8vZQ2hVhvHPXwBkyos/sUV3Ka9aswB7GDFzumtsm5Hl09oqWRLxEgkukvrzNg==', N'+506 8888-0000', N'Heredia', 1, N'Activo', CAST(N'2026-11-22T18:13:43.0000000' AS DateTime2))
GO
INSERT [dbo].[Usuarios] ([UsuarioId], [NombreCompleto], [Correo], [PasswordHash], [Telefono], [Provincia], [RolId], [Estado], [FechaRegistro]) VALUES (5, N'Comprador de Prueba', N'comprador@automarket.com', N'AQAAAAEAACcQAAAAECE2j8vZQ2hVhvHPXwBkyos/sUV3Ka9aswB7GDFzumtsm5Hl09oqWRLxEgkukvrzNg==', N'+506 7777-0000', N'Alajuela', 1, N'Activo', CAST(N'2026-11-22T18:13:43.0000000' AS DateTime2))
GO
SET IDENTITY_INSERT [dbo].[Usuarios] OFF
GO
SET IDENTITY_INSERT [dbo].[Vehiculos] ON 
GO
INSERT [dbo].[Vehiculos] ([VehiculoId], [MarcaId], [TipoVehiculoId], [CombustibleId], [TransmisionId], [Modelo], [Annio], [Kilometraje], [Color], [CaracteristicasAdicionales]) VALUES (2, 1, 2, 4, 2, N'RAV4', 2021, 38000, N'Blanco', N'Aire acondicionado,Cámara de reversa,Bluetooth,Sensores de parqueo')
GO
INSERT [dbo].[Vehiculos] ([VehiculoId], [MarcaId], [TipoVehiculoId], [CombustibleId], [TransmisionId], [Modelo], [Annio], [Kilometraje], [Color], [CaracteristicasAdicionales]) VALUES (3, 2, 1, 1, 1, N'Civic', 2017, 92000, N'Gris', N'Aire acondicionado,Vidrios eléctricos,USB')
GO
INSERT [dbo].[Vehiculos] ([VehiculoId], [MarcaId], [TipoVehiculoId], [CombustibleId], [TransmisionId], [Modelo], [Annio], [Kilometraje], [Color], [CaracteristicasAdicionales]) VALUES (4, 1, 3, 2, 1, N'Hilux', 2019, 65000, N'Negro', N'4x4,Doble cabina,Barra antivuelco')
GO
SET IDENTITY_INSERT [dbo].[Vehiculos] OFF
GO
/****** Object:  Index [IX_Fotos_Publicacion]    Script Date: 11/22/2026 7:14:30 PM ******/
CREATE NONCLUSTERED INDEX [IX_Fotos_Publicacion] ON [dbo].[FotografiasVehiculo]
(
	[PublicacionId] ASC,
	[Orden] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_Marcas_Nombre]    Script Date: 11/22/2026 7:14:30 PM ******/
ALTER TABLE [dbo].[Marcas] ADD  CONSTRAINT [UQ_Marcas_Nombre] UNIQUE NONCLUSTERED 
(
	[Nombre] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Mensajes_Destinatario]    Script Date: 11/22/2026 7:14:30 PM ******/
CREATE NONCLUSTERED INDEX [IX_Mensajes_Destinatario] ON [dbo].[MensajesContacto]
(
	[UsuarioDestinatarioId] ASC,
	[Leido] ASC,
	[FechaEnvio] DESC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Mensajes_Remitente]    Script Date: 11/22/2026 7:14:30 PM ******/
CREATE NONCLUSTERED INDEX [IX_Mensajes_Remitente] ON [dbo].[MensajesContacto]
(
	[UsuarioRemitenteId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_Publicaciones_Vehiculo]    Script Date: 11/22/2026 7:14:30 PM ******/
ALTER TABLE [dbo].[Publicaciones] ADD  CONSTRAINT [UQ_Publicaciones_Vehiculo] UNIQUE NONCLUSTERED 
(
	[VehiculoId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Publicaciones_Estado]    Script Date: 11/22/2026 7:14:30 PM ******/
CREATE NONCLUSTERED INDEX [IX_Publicaciones_Estado] ON [dbo].[Publicaciones]
(
	[Estado] ASC,
	[Precio] ASC
)
INCLUDE([VehiculoId],[FechaPublicacion]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Publicaciones_Usuario]    Script Date: 11/22/2026 7:14:30 PM ******/
CREATE NONCLUSTERED INDEX [IX_Publicaciones_Usuario] ON [dbo].[Publicaciones]
(
	[UsuarioId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_Reportes_UsuarioPublicacion]    Script Date: 11/22/2026 7:14:30 PM ******/
ALTER TABLE [dbo].[ReportesPublicacion] ADD  CONSTRAINT [UQ_Reportes_UsuarioPublicacion] UNIQUE NONCLUSTERED 
(
	[PublicacionId] ASC,
	[UsuarioReportaId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Reportes_Estado]    Script Date: 11/22/2026 7:14:30 PM ******/
CREATE NONCLUSTERED INDEX [IX_Reportes_Estado] ON [dbo].[ReportesPublicacion]
(
	[EstadoReporte] ASC,
	[FechaReporte] DESC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_Roles_Nombre]    Script Date: 11/22/2026 7:14:30 PM ******/
ALTER TABLE [dbo].[Roles] ADD  CONSTRAINT [UQ_Roles_Nombre] UNIQUE NONCLUSTERED 
(
	[Nombre] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_TiposCombustible_Nombre]    Script Date: 11/22/2026 7:14:30 PM ******/
ALTER TABLE [dbo].[TiposCombustible] ADD  CONSTRAINT [UQ_TiposCombustible_Nombre] UNIQUE NONCLUSTERED 
(
	[Nombre] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_TiposTransmision_Nombre]    Script Date: 11/22/2026 7:14:30 PM ******/
ALTER TABLE [dbo].[TiposTransmision] ADD  CONSTRAINT [UQ_TiposTransmision_Nombre] UNIQUE NONCLUSTERED 
(
	[Nombre] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_TiposVehiculo_Nombre]    Script Date: 11/22/2026 7:14:30 PM ******/
ALTER TABLE [dbo].[TiposVehiculo] ADD  CONSTRAINT [UQ_TiposVehiculo_Nombre] UNIQUE NONCLUSTERED 
(
	[Nombre] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_Usuarios_Correo]    Script Date: 11/22/2026 7:14:30 PM ******/
ALTER TABLE [dbo].[Usuarios] ADD  CONSTRAINT [UQ_Usuarios_Correo] UNIQUE NONCLUSTERED 
(
	[Correo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Vehiculos_Filtros]    Script Date: 11/22/2026 7:14:30 PM ******/
CREATE NONCLUSTERED INDEX [IX_Vehiculos_Filtros] ON [dbo].[Vehiculos]
(
	[MarcaId] ASC,
	[TipoVehiculoId] ASC,
	[CombustibleId] ASC,
	[TransmisionId] ASC,
	[Annio] ASC
)
INCLUDE([Modelo],[Kilometraje]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[FotografiasVehiculo] ADD  CONSTRAINT [DF_Fotos_Principal]  DEFAULT ((0)) FOR [EsPrincipal]
GO
ALTER TABLE [dbo].[FotografiasVehiculo] ADD  CONSTRAINT [DF_Fotos_Orden]  DEFAULT ((0)) FOR [Orden]
GO
ALTER TABLE [dbo].[Marcas] ADD  CONSTRAINT [DF_Marcas_Activa]  DEFAULT ((1)) FOR [Activa]
GO
ALTER TABLE [dbo].[MensajesContacto] ADD  CONSTRAINT [DF_Mensajes_Fecha]  DEFAULT (sysutcdatetime()) FOR [FechaEnvio]
GO
ALTER TABLE [dbo].[MensajesContacto] ADD  CONSTRAINT [DF_Mensajes_Leido]  DEFAULT ((0)) FOR [Leido]
GO
ALTER TABLE [dbo].[Publicaciones] ADD  CONSTRAINT [DF_Publicaciones_Estado]  DEFAULT (N'Activa') FOR [Estado]
GO
ALTER TABLE [dbo].[Publicaciones] ADD  CONSTRAINT [DF_Publicaciones_FPub]  DEFAULT (sysutcdatetime()) FOR [FechaPublicacion]
GO
ALTER TABLE [dbo].[ReportesPublicacion] ADD  CONSTRAINT [DF_Reportes_Fecha]  DEFAULT (sysutcdatetime()) FOR [FechaReporte]
GO
ALTER TABLE [dbo].[ReportesPublicacion] ADD  CONSTRAINT [DF_Reportes_Estado]  DEFAULT (N'Pendiente') FOR [EstadoReporte]
GO
ALTER TABLE [dbo].[TiposCombustible] ADD  CONSTRAINT [DF_TiposCombustible_Activo]  DEFAULT ((1)) FOR [Activo]
GO
ALTER TABLE [dbo].[TiposTransmision] ADD  CONSTRAINT [DF_TiposTransmision_Activo]  DEFAULT ((1)) FOR [Activo]
GO
ALTER TABLE [dbo].[TiposVehiculo] ADD  CONSTRAINT [DF_TiposVehiculo_Activo]  DEFAULT ((1)) FOR [Activo]
GO
ALTER TABLE [dbo].[Usuarios] ADD  CONSTRAINT [DF_Usuarios_Estado]  DEFAULT (N'Activo') FOR [Estado]
GO
ALTER TABLE [dbo].[Usuarios] ADD  CONSTRAINT [DF_Usuarios_Fecha]  DEFAULT (sysutcdatetime()) FOR [FechaRegistro]
GO
ALTER TABLE [dbo].[FotografiasVehiculo]  WITH CHECK ADD  CONSTRAINT [FK_Fotos_Publicaciones] FOREIGN KEY([PublicacionId])
REFERENCES [dbo].[Publicaciones] ([PublicacionId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[FotografiasVehiculo] CHECK CONSTRAINT [FK_Fotos_Publicaciones]
GO
ALTER TABLE [dbo].[MensajesContacto]  WITH CHECK ADD  CONSTRAINT [FK_Mensajes_Destinatario] FOREIGN KEY([UsuarioDestinatarioId])
REFERENCES [dbo].[Usuarios] ([UsuarioId])
GO
ALTER TABLE [dbo].[MensajesContacto] CHECK CONSTRAINT [FK_Mensajes_Destinatario]
GO
ALTER TABLE [dbo].[MensajesContacto]  WITH CHECK ADD  CONSTRAINT [FK_Mensajes_Publicacion] FOREIGN KEY([PublicacionId])
REFERENCES [dbo].[Publicaciones] ([PublicacionId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[MensajesContacto] CHECK CONSTRAINT [FK_Mensajes_Publicacion]
GO
ALTER TABLE [dbo].[MensajesContacto]  WITH CHECK ADD  CONSTRAINT [FK_Mensajes_Remitente] FOREIGN KEY([UsuarioRemitenteId])
REFERENCES [dbo].[Usuarios] ([UsuarioId])
GO
ALTER TABLE [dbo].[MensajesContacto] CHECK CONSTRAINT [FK_Mensajes_Remitente]
GO
ALTER TABLE [dbo].[Publicaciones]  WITH CHECK ADD  CONSTRAINT [FK_Publicaciones_Usuario] FOREIGN KEY([UsuarioId])
REFERENCES [dbo].[Usuarios] ([UsuarioId])
GO
ALTER TABLE [dbo].[Publicaciones] CHECK CONSTRAINT [FK_Publicaciones_Usuario]
GO
ALTER TABLE [dbo].[Publicaciones]  WITH CHECK ADD  CONSTRAINT [FK_Publicaciones_Vehiculo] FOREIGN KEY([VehiculoId])
REFERENCES [dbo].[Vehiculos] ([VehiculoId])
GO
ALTER TABLE [dbo].[Publicaciones] CHECK CONSTRAINT [FK_Publicaciones_Vehiculo]
GO
ALTER TABLE [dbo].[ReportesPublicacion]  WITH CHECK ADD  CONSTRAINT [FK_Reportes_Publicacion] FOREIGN KEY([PublicacionId])
REFERENCES [dbo].[Publicaciones] ([PublicacionId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[ReportesPublicacion] CHECK CONSTRAINT [FK_Reportes_Publicacion]
GO
ALTER TABLE [dbo].[ReportesPublicacion]  WITH CHECK ADD  CONSTRAINT [FK_Reportes_Usuario] FOREIGN KEY([UsuarioReportaId])
REFERENCES [dbo].[Usuarios] ([UsuarioId])
GO
ALTER TABLE [dbo].[ReportesPublicacion] CHECK CONSTRAINT [FK_Reportes_Usuario]
GO
ALTER TABLE [dbo].[Usuarios]  WITH CHECK ADD  CONSTRAINT [FK_Usuarios_Roles] FOREIGN KEY([RolId])
REFERENCES [dbo].[Roles] ([RolId])
GO
ALTER TABLE [dbo].[Usuarios] CHECK CONSTRAINT [FK_Usuarios_Roles]
GO
ALTER TABLE [dbo].[Vehiculos]  WITH CHECK ADD  CONSTRAINT [FK_Vehiculos_Combustible] FOREIGN KEY([CombustibleId])
REFERENCES [dbo].[TiposCombustible] ([CombustibleId])
GO
ALTER TABLE [dbo].[Vehiculos] CHECK CONSTRAINT [FK_Vehiculos_Combustible]
GO
ALTER TABLE [dbo].[Vehiculos]  WITH CHECK ADD  CONSTRAINT [FK_Vehiculos_Marcas] FOREIGN KEY([MarcaId])
REFERENCES [dbo].[Marcas] ([MarcaId])
GO
ALTER TABLE [dbo].[Vehiculos] CHECK CONSTRAINT [FK_Vehiculos_Marcas]
GO
ALTER TABLE [dbo].[Vehiculos]  WITH CHECK ADD  CONSTRAINT [FK_Vehiculos_Tipos] FOREIGN KEY([TipoVehiculoId])
REFERENCES [dbo].[TiposVehiculo] ([TipoVehiculoId])
GO
ALTER TABLE [dbo].[Vehiculos] CHECK CONSTRAINT [FK_Vehiculos_Tipos]
GO
ALTER TABLE [dbo].[Vehiculos]  WITH CHECK ADD  CONSTRAINT [FK_Vehiculos_Transmision] FOREIGN KEY([TransmisionId])
REFERENCES [dbo].[TiposTransmision] ([TransmisionId])
GO
ALTER TABLE [dbo].[Vehiculos] CHECK CONSTRAINT [FK_Vehiculos_Transmision]
GO
ALTER TABLE [dbo].[FotografiasVehiculo]  WITH CHECK ADD  CONSTRAINT [CK_Fotos_Orden] CHECK  (([Orden]>=(0)))
GO
ALTER TABLE [dbo].[FotografiasVehiculo] CHECK CONSTRAINT [CK_Fotos_Orden]
GO
ALTER TABLE [dbo].[FotografiasVehiculo]  WITH CHECK ADD  CONSTRAINT [CK_Fotos_Ruta] CHECK  ((len([RutaArchivo])>(0)))
GO
ALTER TABLE [dbo].[FotografiasVehiculo] CHECK CONSTRAINT [CK_Fotos_Ruta]
GO
ALTER TABLE [dbo].[MensajesContacto]  WITH CHECK ADD  CONSTRAINT [CK_Mensajes_NoAutoEnvio] CHECK  (([UsuarioRemitenteId]<>[UsuarioDestinatarioId]))
GO
ALTER TABLE [dbo].[MensajesContacto] CHECK CONSTRAINT [CK_Mensajes_NoAutoEnvio]
GO
ALTER TABLE [dbo].[Publicaciones]  WITH CHECK ADD  CONSTRAINT [CK_Publicaciones_Estado] CHECK  (([Estado]=N'Inactiva' OR [Estado]=N'Vendida' OR [Estado]=N'Activa'))
GO
ALTER TABLE [dbo].[Publicaciones] CHECK CONSTRAINT [CK_Publicaciones_Estado]
GO
ALTER TABLE [dbo].[Publicaciones]  WITH CHECK ADD  CONSTRAINT [CK_Publicaciones_Precio] CHECK  (([Precio]>(0)))
GO
ALTER TABLE [dbo].[Publicaciones] CHECK CONSTRAINT [CK_Publicaciones_Precio]
GO
ALTER TABLE [dbo].[ReportesPublicacion]  WITH CHECK ADD  CONSTRAINT [CK_Reportes_Estado] CHECK  (([EstadoReporte]=N'Revisado' OR [EstadoReporte]=N'Pendiente'))
GO
ALTER TABLE [dbo].[ReportesPublicacion] CHECK CONSTRAINT [CK_Reportes_Estado]
GO
ALTER TABLE [dbo].[Usuarios]  WITH CHECK ADD  CONSTRAINT [CK_Usuarios_Correo] CHECK  (([Correo] like N'%_@_%._%'))
GO
ALTER TABLE [dbo].[Usuarios] CHECK CONSTRAINT [CK_Usuarios_Correo]
GO
ALTER TABLE [dbo].[Usuarios]  WITH CHECK ADD  CONSTRAINT [CK_Usuarios_Estado] CHECK  (([Estado]=N'Inactivo' OR [Estado]=N'Activo'))
GO
ALTER TABLE [dbo].[Usuarios] CHECK CONSTRAINT [CK_Usuarios_Estado]
GO
ALTER TABLE [dbo].[Vehiculos]  WITH CHECK ADD  CONSTRAINT [CK_Vehiculos_Anio] CHECK  (([Annio]>=(1950) AND [Annio]<=(2100)))
GO
ALTER TABLE [dbo].[Vehiculos] CHECK CONSTRAINT [CK_Vehiculos_Anio]
GO
ALTER TABLE [dbo].[Vehiculos]  WITH CHECK ADD  CONSTRAINT [CK_Vehiculos_Km] CHECK  (([Kilometraje]>=(0)))
GO
ALTER TABLE [dbo].[Vehiculos] CHECK CONSTRAINT [CK_Vehiculos_Km]
GO
USE [master]
GO
ALTER DATABASE [BDVehiculo] SET  READ_WRITE 
GO
