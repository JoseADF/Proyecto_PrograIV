using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.SignalR;
using Proyecto_Final.Hubs;
using Microsoft.EntityFrameworkCore;
using Proyecto_Final.Data;
using Proyecto_Final.Models.Entities;
using Proyecto_Final.ViewModels;

namespace Proyecto_Final.Services;

public interface IPublicacionService
{
    IQueryable<Publicacion> Buscar(string? modelo, int? marcaId, int? anioDesde, int? anioHasta, decimal? precioMin, decimal? precioMax, int? kmMax, int? tipoId, int? transmisionId, int? combustibleId);
    Task<int> CrearAsync(PublicacionFormVM vm, int usuarioId, CancellationToken ct = default);
    Task ActualizarAsync(PublicacionFormVM vm, int usuarioId, CancellationToken ct = default);
    Task CambiarEstadoAsync(int id, string estado, int usuarioId, bool admin = false, CancellationToken ct = default);
    Task EliminarAsync(int id, int usuarioId, bool admin = false, CancellationToken ct = default);
    Task MarcarFotoPrincipalAsync(int publicacionId, int fotoId, int usuarioId, CancellationToken ct = default);
    Task EliminarFotoAsync(int publicacionId, int fotoId, int usuarioId, CancellationToken ct = default);
    Task EnviarMensajeAsync(int publicacionId, int remitenteId, string asunto, string contenido, CancellationToken ct = default);
    Task ReportarAsync(int publicacionId, int usuarioId, string motivo, CancellationToken ct = default);
    Task CambiarEstadoUsuarioAsync(int usuarioId, bool activo, int adminId, CancellationToken ct = default);
    Task ValidarCatalogoDesactivableAsync(string tipo, int catalogoId, CancellationToken ct = default);
}

public sealed class PublicacionService(ApplicationDbContext db, IWebHostEnvironment environment, IHubContext<PublicacionesHub> hub, ILogger<PublicacionService> logger) : IPublicacionService
{
    // Avisa a todos los navegadores conectados que el catálogo cambió.
    private async Task NotificarCambioAsync()
    {
        try { await hub.Clients.All.SendAsync(PublicacionesHub.EventoActualizacion); }
        catch (Exception ex) { logger.LogWarning(ex, "No se pudo enviar la notificación en tiempo real."); }
    }

    private const long MaxFotoBytes = 5 * 1024 * 1024;
    private static readonly HashSet<string> Extensiones = new(StringComparer.OrdinalIgnoreCase) { ".jpg", ".jpeg", ".png", ".webp" };

    public IQueryable<Publicacion> Buscar(string? modelo, int? marcaId, int? anioDesde, int? anioHasta, decimal? precioMin, decimal? precioMax, int? kmMax, int? tipoId, int? transmisionId, int? combustibleId)
    {
        IQueryable<Publicacion> q = db.Publicaciones.AsNoTracking().Where(x => x.Estado == "Activa");
        if (!string.IsNullOrWhiteSpace(modelo)) q = q.Where(x => x.Vehiculo.Modelo.Contains(modelo.Trim()));
        if (marcaId.HasValue) q = q.Where(x => x.Vehiculo.MarcaId == marcaId.Value);
        if (anioDesde.HasValue) q = q.Where(x => x.Vehiculo.Anio >= anioDesde.Value);
        if (anioHasta.HasValue) q = q.Where(x => x.Vehiculo.Anio <= anioHasta.Value);
        if (precioMin.HasValue) q = q.Where(x => x.Precio >= precioMin.Value);
        if (precioMax.HasValue) q = q.Where(x => x.Precio <= precioMax.Value);
        if (kmMax.HasValue) q = q.Where(x => x.Vehiculo.Kilometraje <= kmMax.Value);
        if (tipoId.HasValue) q = q.Where(x => x.Vehiculo.TipoVehiculoId == tipoId.Value);
        if (transmisionId.HasValue) q = q.Where(x => x.Vehiculo.TransmisionId == transmisionId.Value);
        if (combustibleId.HasValue) q = q.Where(x => x.Vehiculo.CombustibleId == combustibleId.Value);
        return q;
    }

    public async Task<int> CrearAsync(PublicacionFormVM vm, int usuarioId, CancellationToken ct = default)
    {
        ValidarDatos(vm);
        ValidarArchivos(vm.Fotos);
        if (vm.Fotos.Count is < 1 or > 10) throw new InvalidOperationException("Una publicación debe tener entre 1 y 10 fotografías.");
        await using var tx = await db.Database.BeginTransactionAsync(System.Data.IsolationLevel.Serializable, ct);
        var usuario = await db.Usuarios.Include(x => x.Rol).FirstOrDefaultAsync(x => x.UsuarioId == usuarioId && x.Estado == "Activo", ct)
            ?? throw new InvalidOperationException("La cuenta no está activa.");
        if (usuario.Rol.Nombre == "Usuario" && await db.Publicaciones.CountAsync(x => x.UsuarioId == usuarioId && x.Estado == "Activa", ct) >= 5)
            throw new InvalidOperationException("El máximo para una cuenta de usuario es cinco publicaciones activas.");
        await ValidarCatalogosActivos(vm, ct);
        var guardadas = new List<string>();
        try
        {
            var vehiculo = CrearVehiculo(vm, usuarioId);
            await db.Vehiculos.AddAsync(vehiculo, ct);
            var publicacion = CrearPublicacion(vm, usuarioId, vehiculo);
            await db.Publicaciones.AddAsync(publicacion, ct);
            for (var i = 0; i < vm.Fotos.Count; i++)
            {
                var ruta = await GuardarFotoAsync(vm.Fotos[i], ct); guardadas.Add(ruta);
                publicacion.Fotografias.Add(new FotografiaVehiculo { RutaArchivo = ruta, EsPrincipal = i == 0, Orden = i });
            }
            await db.SaveChangesAsync(ct);
            await tx.CommitAsync(ct);
            await NotificarCambioAsync();
            return publicacion.PublicacionId;
        }
        catch { await tx.RollbackAsync(ct); foreach (var ruta in guardadas) BorrarArchivo(ruta); throw; }
    }

    public async Task ActualizarAsync(PublicacionFormVM vm, int usuarioId, CancellationToken ct = default)
    {
        ValidarDatos(vm); ValidarArchivos(vm.Fotos);
        var p = await db.Publicaciones.Include(x => x.Vehiculo).Include(x => x.Fotografias).FirstOrDefaultAsync(x => x.PublicacionId == vm.PublicacionId, ct)
            ?? throw new KeyNotFoundException("Publicación no encontrada.");
        VerificarPropietario(p, usuarioId);
        if (p.Estado == "Vendida") throw new InvalidOperationException("Una publicación vendida no se puede editar.");
        if (p.Fotografias.Count + vm.Fotos.Count > 10) throw new InvalidOperationException("El máximo es 10 fotografías.");
        if (p.Fotografias.Count + vm.Fotos.Count < 1) throw new InvalidOperationException("La publicación debe conservar al menos una fotografía.");
        await ValidarCatalogosActivos(vm, ct);
        var anterior = new { p.Vehiculo.MarcaId, p.Vehiculo.TipoVehiculoId, p.Vehiculo.CombustibleId, p.Vehiculo.TransmisionId, p.Vehiculo.Modelo, p.Vehiculo.Anio, p.Vehiculo.Kilometraje, p.Vehiculo.Color, p.Vehiculo.CaracteristicasAdicionales, p.Precio, p.Descripcion, p.Ubicacion };
        var guardadas = new List<string>();
        try
        {
            AplicarVehiculo(p.Vehiculo, vm); p.Precio = vm.Precio; p.Descripcion = vm.Descripcion?.Trim(); p.Ubicacion = vm.Ubicacion?.Trim(); p.FechaActualizacion = DateTime.UtcNow;
            var orden = p.Fotografias.Count;
            foreach (var archivo in vm.Fotos) { var ruta = await GuardarFotoAsync(archivo, ct); guardadas.Add(ruta); p.Fotografias.Add(new FotografiaVehiculo { RutaArchivo = ruta, EsPrincipal = p.Fotografias.Count == 0, Orden = orden++ }); }
            if (!p.Fotografias.Any(f => f.EsPrincipal)) p.Fotografias.OrderBy(f => f.Orden).First().EsPrincipal = true;
            await db.SaveChangesAsync(ct);
            await NotificarCambioAsync();
        }
        catch
        {
            foreach (var ruta in guardadas) BorrarArchivo(ruta);
            p.Vehiculo.MarcaId = anterior.MarcaId; p.Vehiculo.TipoVehiculoId = anterior.TipoVehiculoId; p.Vehiculo.CombustibleId = anterior.CombustibleId; p.Vehiculo.TransmisionId = anterior.TransmisionId; p.Vehiculo.Modelo = anterior.Modelo; p.Vehiculo.Anio = anterior.Anio; p.Vehiculo.Kilometraje = anterior.Kilometraje; p.Vehiculo.Color = anterior.Color; p.Vehiculo.CaracteristicasAdicionales = anterior.CaracteristicasAdicionales; p.Precio = anterior.Precio; p.Descripcion = anterior.Descripcion; p.Ubicacion = anterior.Ubicacion;
            throw;
        }
    }

    public async Task CambiarEstadoAsync(int id, string estado, int usuarioId, bool admin = false, CancellationToken ct = default)
    {
        if (estado is not ("Activa" or "Inactiva" or "Vendida")) throw new ArgumentException("Estado no válido.");
        await using var tx = await db.Database.BeginTransactionAsync(System.Data.IsolationLevel.Serializable, ct);
        var p = await db.Publicaciones.Include(x => x.Fotografias).Include(x => x.Usuario).Include(x => x.Usuario.Rol).FirstOrDefaultAsync(x => x.PublicacionId == id, ct)
            ?? throw new KeyNotFoundException("Publicación no encontrada.");
        if (!admin) VerificarPropietario(p, usuarioId);
        if (p.Estado == "Vendida" && estado != "Vendida") throw new InvalidOperationException("Una publicación vendida no se puede reactivar.");
        if (estado == "Activa")
        {
            if (p.Fotografias.Count is < 1 or > 10 || p.Fotografias.Count(x => x.EsPrincipal) != 1) throw new InvalidOperationException("Para activar debe tener entre 1 y 10 fotos y exactamente una principal.");
            if (p.Usuario.Rol.Nombre == "Usuario" && p.Estado != "Activa" && await db.Publicaciones.CountAsync(x => x.UsuarioId == p.UsuarioId && x.Estado == "Activa", ct) >= 5) throw new InvalidOperationException("El máximo de publicaciones activas es cinco.");
        }
        p.Estado = estado; p.FechaActualizacion = DateTime.UtcNow; await db.SaveChangesAsync(ct); await tx.CommitAsync(ct);
        await NotificarCambioAsync();
    }

    public async Task MarcarFotoPrincipalAsync(int publicacionId, int fotoId, int usuarioId, CancellationToken ct = default)
    {
        var p = await db.Publicaciones.Include(x => x.Fotografias).FirstOrDefaultAsync(x => x.PublicacionId == publicacionId, ct) ?? throw new KeyNotFoundException();
        VerificarPropietario(p, usuarioId); if (p.Estado == "Vendida") throw new InvalidOperationException("La publicación vendida no se puede modificar.");
        var foto = p.Fotografias.FirstOrDefault(x => x.FotografiaId == fotoId) ?? throw new KeyNotFoundException("La fotografía no pertenece a esta publicación.");
        await using var tx = await db.Database.BeginTransactionAsync(ct);
        foreach (var f in p.Fotografias) f.EsPrincipal = false;
        await db.SaveChangesAsync(ct);
        foto.EsPrincipal = true;
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        await NotificarCambioAsync();
    }
    public async Task EliminarFotoAsync(int publicacionId, int fotoId, int usuarioId, CancellationToken ct = default)
    {
        var p = await db.Publicaciones.Include(x => x.Fotografias).FirstOrDefaultAsync(x => x.PublicacionId == publicacionId, ct) ?? throw new KeyNotFoundException();
        VerificarPropietario(p, usuarioId); if (p.Estado == "Vendida") throw new InvalidOperationException("La publicación vendida no se puede modificar.");
        var foto = p.Fotografias.FirstOrDefault(x => x.FotografiaId == fotoId) ?? throw new KeyNotFoundException();
        if (p.Fotografias.Count <= 1) throw new InvalidOperationException("La publicación debe tener al menos una fotografía.");
        var eraPrincipal = foto.EsPrincipal; var ruta = foto.RutaArchivo;
        await using var tx = await db.Database.BeginTransactionAsync(ct);
        db.FotografiasVehiculo.Remove(foto);
        if (eraPrincipal) foto.EsPrincipal = false;
        await db.SaveChangesAsync(ct);
        if (eraPrincipal) { p.Fotografias.First(x => x.FotografiaId != fotoId).EsPrincipal = true; await db.SaveChangesAsync(ct); }
        await tx.CommitAsync(ct);
        BorrarArchivo(ruta);
        await NotificarCambioAsync();
    }
    public async Task EliminarAsync(int id, int usuarioId, bool admin = false, CancellationToken ct = default)
    {
        var p = await db.Publicaciones.Include(x => x.Vehiculo).Include(x => x.Fotografias).FirstOrDefaultAsync(x => x.PublicacionId == id, ct) ?? throw new KeyNotFoundException();
        if (!admin) VerificarPropietario(p, usuarioId);
        var rutas = p.Fotografias.Select(x => x.RutaArchivo).ToList(); var vehiculo = p.Vehiculo;
        db.Publicaciones.Remove(p); db.Vehiculos.Remove(vehiculo); await db.SaveChangesAsync(ct);
        foreach (var ruta in rutas) BorrarArchivo(ruta);
        await NotificarCambioAsync();
    }

    public async Task EnviarMensajeAsync(int publicacionId, int remitenteId, string asunto, string contenido, CancellationToken ct = default)
    {
        var p = await db.Publicaciones.Include(x => x.Usuario).FirstOrDefaultAsync(x => x.PublicacionId == publicacionId, ct) ?? throw new KeyNotFoundException();
        if (p.Estado != "Activa") throw new InvalidOperationException("La publicación no recibe mensajes.");
        if (p.UsuarioId == remitenteId) throw new InvalidOperationException("No puedes contactarte a ti mismo.");
        if (p.Usuario.Estado != "Activo") throw new InvalidOperationException("El vendedor está inactivo.");
        await db.MensajesContacto.AddAsync(new() { PublicacionId = publicacionId, UsuarioRemitenteId = remitenteId, UsuarioDestinatarioId = p.UsuarioId, Asunto = asunto.Trim(), Contenido = contenido.Trim(), FechaEnvio = DateTime.UtcNow }); await db.SaveChangesAsync(ct);
    }

    public async Task ReportarAsync(int publicacionId, int usuarioId, string motivo, CancellationToken ct = default)
    {
        var p = await db.Publicaciones.FirstOrDefaultAsync(x => x.PublicacionId == publicacionId, ct) ?? throw new KeyNotFoundException();
        if (p.UsuarioId == usuarioId) throw new InvalidOperationException("No puedes reportar tu propia publicación.");
        if (await db.ReportesPublicacion.AnyAsync(x => x.PublicacionId == publicacionId && x.UsuarioReportaId == usuarioId, ct)) throw new InvalidOperationException("Ya reportaste esta publicación.");
        await db.ReportesPublicacion.AddAsync(new() { PublicacionId = publicacionId, UsuarioReportaId = usuarioId, Motivo = motivo.Trim(), FechaReporte = DateTime.UtcNow, EstadoReporte = "Pendiente" }, ct); await db.SaveChangesAsync(ct);
    }

    public async Task CambiarEstadoUsuarioAsync(int usuarioId, bool activo, int adminId, CancellationToken ct = default)
    {
        if (!activo && usuarioId == adminId) throw new InvalidOperationException("No puedes desactivar tu propia cuenta.");
        await using var tx = await db.Database.BeginTransactionAsync(ct); var u = await db.Usuarios.FirstOrDefaultAsync(x => x.UsuarioId == usuarioId, ct) ?? throw new KeyNotFoundException(); u.Estado = activo ? "Activo" : "Inactivo";
        if (!activo) await db.Publicaciones.Where(x => x.UsuarioId == usuarioId && x.Estado == "Activa").ExecuteUpdateAsync(s => s.SetProperty(x => x.Estado, "Inactiva"), ct);
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct);
        await NotificarCambioAsync();
    }

    public async Task ValidarCatalogoDesactivableAsync(string tipo, int catalogoId, CancellationToken ct = default)
    {
        var q = db.Publicaciones.Where(x => x.Estado == "Activa"); var usado = tipo switch
        {
            "Marca" => await q.AnyAsync(x => x.Vehiculo.MarcaId == catalogoId, ct), "TipoVehiculo" => await q.AnyAsync(x => x.Vehiculo.TipoVehiculoId == catalogoId, ct),
            "TipoCombustible" => await q.AnyAsync(x => x.Vehiculo.CombustibleId == catalogoId, ct), "TipoTransmision" => await q.AnyAsync(x => x.Vehiculo.TransmisionId == catalogoId, ct),
            _ => throw new ArgumentException("Catálogo desconocido.")
        }; if (usado) throw new InvalidOperationException("No se puede desactivar: hay publicaciones activas que usan el catálogo.");
    }

    private async Task ValidarCatalogosActivos(PublicacionFormVM vm, CancellationToken ct)
    {
        if (!await db.Marcas.AnyAsync(x => x.MarcaId == vm.MarcaId && x.Activa, ct) || !await db.TiposVehiculo.AnyAsync(x => x.TipoVehiculoId == vm.TipoVehiculoId && x.Activo, ct) || !await db.TiposCombustible.AnyAsync(x => x.CombustibleId == vm.CombustibleId && x.Activo, ct) || !await db.TiposTransmision.AnyAsync(x => x.TransmisionId == vm.TransmisionId && x.Activo, ct)) throw new InvalidOperationException("Selecciona catálogos activos.");
    }
    private static void ValidarDatos(PublicacionFormVM vm)
    {
        var max = DateTime.UtcNow.Year + 1; if (vm.Anio < 1950 || vm.Anio > max) throw new InvalidOperationException($"El año debe estar entre 1950 y {max}.");
        if (vm.Kilometraje < 0) throw new InvalidOperationException("El kilometraje no puede ser negativo."); if (vm.Precio <= 0) throw new InvalidOperationException("El precio debe ser mayor que cero.");
    }
    private static void ValidarArchivos(IEnumerable<IFormFile> files)
    {
        foreach (var f in files) { if (f.Length <= 0 || f.Length > MaxFotoBytes) throw new InvalidOperationException("Cada foto debe pesar más de 0 y hasta 5 MB."); if (!Extensiones.Contains(Path.GetExtension(f.FileName))) throw new InvalidOperationException("Solo se permiten archivos JPG, JPEG, PNG o WEBP."); }
    }
    private async Task<string> GuardarFotoAsync(IFormFile file, CancellationToken ct)
    {
        var ext = Path.GetExtension(file.FileName).ToLowerInvariant();
        var dir = Path.Combine(environment.WebRootPath ?? Path.Combine(environment.ContentRootPath, "wwwroot"), "uploads", "vehiculos");
        var name = $"{Guid.NewGuid():N}{ext}";
        try
        {
            Directory.CreateDirectory(dir);
            var fullPath = Path.Combine(dir, name);
            await using var stream = new FileStream(fullPath, FileMode.CreateNew, FileAccess.Write, FileShare.None, 81920, true);
            await file.CopyToAsync(stream, ct);
            return $"/uploads/vehiculos/{name}";
        }
        catch (Exception ex) when (ex is IOException or UnauthorizedAccessException)
        {
            throw new InvalidOperationException("El servidor no permite guardar fotografías. Solicita permiso de escritura para wwwroot/uploads/vehiculos al hosting.", ex);
        }
    }
    private void BorrarArchivo(string ruta) { var path = Path.GetFullPath(Path.Combine(environment.WebRootPath ?? Path.Combine(environment.ContentRootPath, "wwwroot"), ruta.TrimStart('/').Replace('/', Path.DirectorySeparatorChar))); var root = Path.GetFullPath(Path.Combine(environment.WebRootPath ?? Path.Combine(environment.ContentRootPath, "wwwroot"), "uploads", "vehiculos")); var prefix = root.TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar; if (path.StartsWith(prefix, StringComparison.OrdinalIgnoreCase) && File.Exists(path)) File.Delete(path); }
    private static void VerificarPropietario(Publicacion p, int usuarioId) { if (p.UsuarioId != usuarioId) throw new UnauthorizedAccessException("No eres dueño de esta publicación."); }
    private static Vehiculo CrearVehiculo(PublicacionFormVM vm, int usuarioId) { var v = new Vehiculo(); AplicarVehiculo(v, vm); return v; }
    private static void AplicarVehiculo(Vehiculo v, PublicacionFormVM vm) { v.MarcaId=vm.MarcaId;v.TipoVehiculoId=vm.TipoVehiculoId;v.CombustibleId=vm.CombustibleId;v.TransmisionId=vm.TransmisionId;v.Modelo=vm.Modelo.Trim();v.Anio=vm.Anio;v.Kilometraje=vm.Kilometraje;v.Color=vm.Color?.Trim();v.CaracteristicasAdicionales=vm.CaracteristicasAdicionales?.Trim(); }
    private static Publicacion CrearPublicacion(PublicacionFormVM vm, int usuarioId, Vehiculo vehiculo) => new() { Vehiculo=vehiculo,UsuarioId=usuarioId,Precio=vm.Precio,Descripcion=vm.Descripcion?.Trim(),Ubicacion=vm.Ubicacion?.Trim(),Estado="Activa",FechaPublicacion=DateTime.UtcNow };
}




