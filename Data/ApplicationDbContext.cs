using Microsoft.EntityFrameworkCore;
using Proyecto_Final.Models.Entities;

namespace Proyecto_Final.Data;

public sealed class ApplicationDbContext(DbContextOptions<ApplicationDbContext> options) : DbContext(options)
{
    public DbSet<Rol> Roles => Set<Rol>();
    public DbSet<Usuario> Usuarios => Set<Usuario>();
    public DbSet<Marca> Marcas => Set<Marca>();
    public DbSet<TipoVehiculo> TiposVehiculo => Set<TipoVehiculo>();
    public DbSet<TipoCombustible> TiposCombustible => Set<TipoCombustible>();
    public DbSet<TipoTransmision> TiposTransmision => Set<TipoTransmision>();
    public DbSet<Vehiculo> Vehiculos => Set<Vehiculo>();
    public DbSet<Publicacion> Publicaciones => Set<Publicacion>();
    public DbSet<FotografiaVehiculo> FotografiasVehiculo => Set<FotografiaVehiculo>();
    public DbSet<MensajeContacto> MensajesContacto => Set<MensajeContacto>();
    public DbSet<ReportePublicacion> ReportesPublicacion => Set<ReportePublicacion>();

    protected override void OnModelCreating(ModelBuilder b)
    {
        base.OnModelCreating(b);

        b.Entity<Rol>(e =>
        {
            e.ToTable("Roles");
            e.Property(x => x.Nombre).HasMaxLength(30).IsRequired();
            e.HasIndex(x => x.Nombre).IsUnique();
        });

        b.Entity<Usuario>(e =>
        {
            e.ToTable("Usuarios", t => { t.HasCheckConstraint("CK_Usuarios_Correo", "[Correo] LIKE N'%_@_%._%'"); t.HasCheckConstraint("CK_Usuarios_Estado", "[Estado] IN (N'Inactivo',N'Activo')"); });
            e.Property(x => x.NombreCompleto).HasMaxLength(120).IsRequired();
            e.Property(x => x.Correo).HasMaxLength(150).IsRequired();
            e.Property(x => x.PasswordHash).HasMaxLength(500).IsRequired();
            e.Property(x => x.Telefono).HasMaxLength(20);
            e.Property(x => x.Provincia).HasMaxLength(50);
            e.Property(x => x.Estado).HasMaxLength(10).HasDefaultValue("Activo").IsRequired();
            e.Property(x => x.FechaRegistro).HasColumnType("datetime2(0)").HasDefaultValueSql("SYSUTCDATETIME()");
            e.HasIndex(x => x.Correo).IsUnique();
            e.HasOne(x => x.Rol).WithMany(x => x.Usuarios).HasForeignKey(x => x.RolId).OnDelete(DeleteBehavior.Restrict);
        });

        b.Entity<Marca>(e =>
        {
            e.ToTable("Marcas");
            e.Property(x => x.Nombre).HasMaxLength(60).IsRequired();
            e.Property(x => x.Activa).HasDefaultValue(true);
            e.HasIndex(x => x.Nombre).IsUnique();
        });
        b.Entity<TipoVehiculo>(e => { e.ToTable("TiposVehiculo"); e.Property(x => x.Nombre).HasMaxLength(50).IsRequired(); e.Property(x => x.Activo).HasDefaultValue(true); e.HasIndex(x => x.Nombre).IsUnique(); });
        b.Entity<TipoCombustible>(e => { e.ToTable("TiposCombustible"); e.Property(x => x.Nombre).HasMaxLength(50).IsRequired(); e.Property(x => x.Activo).HasDefaultValue(true); e.HasIndex(x => x.Nombre).IsUnique(); });
        b.Entity<TipoTransmision>(e => { e.ToTable("TiposTransmision"); e.Property(x => x.Nombre).HasMaxLength(50).IsRequired(); e.Property(x => x.Activo).HasDefaultValue(true); e.HasIndex(x => x.Nombre).IsUnique(); });

        b.Entity<Vehiculo>(e =>
        {
            e.ToTable("Vehiculos", t => { t.HasCheckConstraint("CK_Vehiculos_Anio", "[Annio] >= 1950 AND [Annio] <= 2100"); t.HasCheckConstraint("CK_Vehiculos_Km", "[Kilometraje] >= 0"); });
            e.Property(x => x.Modelo).HasMaxLength(80).IsRequired();
            e.Property(x => x.Anio).HasColumnName("Annio");
            e.Property(x => x.Color).HasMaxLength(40);
            e.Property(x => x.CaracteristicasAdicionales).HasMaxLength(1000);
            e.HasIndex(x => new { x.MarcaId, x.TipoVehiculoId, x.CombustibleId, x.TransmisionId, x.Anio })
                .IncludeProperties(x => new { x.Modelo, x.Kilometraje });
            e.HasOne(x => x.Marca).WithMany(x => x.Vehiculos).HasForeignKey(x => x.MarcaId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne(x => x.TipoVehiculo).WithMany(x => x.Vehiculos).HasForeignKey(x => x.TipoVehiculoId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne(x => x.Combustible).WithMany(x => x.Vehiculos).HasForeignKey(x => x.CombustibleId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne(x => x.Transmision).WithMany(x => x.Vehiculos).HasForeignKey(x => x.TransmisionId).OnDelete(DeleteBehavior.Restrict);
        });

        b.Entity<Publicacion>(e =>
        {
            e.ToTable("Publicaciones", t => { t.HasCheckConstraint("CK_Publicaciones_Estado", "[Estado] IN (N'Inactiva',N'Vendida',N'Activa')"); t.HasCheckConstraint("CK_Publicaciones_Precio", "[Precio] > 0"); });
            e.Property(x => x.Precio).HasColumnType("decimal(18,2)");
            e.Property(x => x.Descripcion).HasMaxLength(2000);
            e.Property(x => x.Ubicacion).HasMaxLength(100);
            e.Property(x => x.Estado).HasMaxLength(10).HasDefaultValue("Activa").IsRequired();
            e.Property(x => x.FechaPublicacion).HasColumnType("datetime2(0)").HasDefaultValueSql("SYSUTCDATETIME()");
            e.Property(x => x.FechaActualizacion).HasColumnType("datetime2(0)");
            e.HasIndex(x => x.VehiculoId).IsUnique();
            e.HasIndex(x => new { x.Estado, x.Precio }).IncludeProperties(x => new { x.VehiculoId, x.FechaPublicacion });
            e.HasIndex(x => x.UsuarioId);
            e.HasOne(x => x.Vehiculo).WithOne(x => x.Publicacion).HasForeignKey<Publicacion>(x => x.VehiculoId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne(x => x.Usuario).WithMany(x => x.Publicaciones).HasForeignKey(x => x.UsuarioId).OnDelete(DeleteBehavior.Restrict);
        });

        b.Entity<FotografiaVehiculo>(e =>
        {
            e.ToTable("FotografiasVehiculo", t => { t.HasCheckConstraint("CK_Fotos_Orden", "[Orden] >= 0"); t.HasCheckConstraint("CK_Fotos_Ruta", "LEN([RutaArchivo]) > 0"); });
            e.Property(x => x.RutaArchivo).HasMaxLength(300).IsRequired();
            e.Property(x => x.EsPrincipal).HasDefaultValue(false);
            e.Property(x => x.Orden).HasDefaultValue(0);
            e.HasIndex(x => new { x.PublicacionId, x.Orden });
            e.HasIndex(x => x.PublicacionId).IsUnique().HasFilter("[EsPrincipal] = 1");
            e.HasOne(x => x.Publicacion).WithMany(x => x.Fotografias).HasForeignKey(x => x.PublicacionId).OnDelete(DeleteBehavior.Cascade);
        });

        b.Entity<MensajeContacto>(e =>
        {
            e.ToTable("MensajesContacto", t => { t.HasCheckConstraint("CK_Mensajes_NoAutoEnvio", "[UsuarioRemitenteId] <> [UsuarioDestinatarioId]"); });
            e.Property(x => x.Asunto).HasMaxLength(150).IsRequired();
            e.Property(x => x.Contenido).HasMaxLength(2000).IsRequired();
            e.Property(x => x.FechaEnvio).HasColumnType("datetime2(0)").HasDefaultValueSql("SYSUTCDATETIME()");
            e.Property(x => x.Leido).HasDefaultValue(false);
            e.HasIndex(x => new { x.UsuarioDestinatarioId, x.FechaEnvio });
            e.HasOne(x => x.Publicacion).WithMany(x => x.Mensajes).HasForeignKey(x => x.PublicacionId).OnDelete(DeleteBehavior.Cascade);
            e.HasOne(x => x.Remitente).WithMany(x => x.MensajesEnviados).HasForeignKey(x => x.UsuarioRemitenteId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne(x => x.Destinatario).WithMany(x => x.MensajesRecibidos).HasForeignKey(x => x.UsuarioDestinatarioId).OnDelete(DeleteBehavior.Restrict);
        });

        b.Entity<ReportePublicacion>(e =>
        {
            e.ToTable("ReportesPublicacion", t => { t.HasCheckConstraint("CK_Reportes_Estado", "[EstadoReporte] IN (N'Revisado',N'Pendiente')"); });
            e.Property(x => x.Motivo).HasMaxLength(500).IsRequired();
            e.Property(x => x.FechaReporte).HasColumnType("datetime2(0)").HasDefaultValueSql("SYSUTCDATETIME()");
            e.Property(x => x.EstadoReporte).HasMaxLength(10).HasDefaultValue("Pendiente").IsRequired();
            e.HasIndex(x => new { x.PublicacionId, x.UsuarioReportaId }).IsUnique();
            e.HasIndex(x => new { x.EstadoReporte, x.FechaReporte });
            e.HasOne(x => x.Publicacion).WithMany(x => x.Reportes).HasForeignKey(x => x.PublicacionId).OnDelete(DeleteBehavior.Cascade);
            e.HasOne(x => x.Usuario).WithMany(x => x.Reportes).HasForeignKey(x => x.UsuarioReportaId).OnDelete(DeleteBehavior.Restrict);
        });
    }

}








