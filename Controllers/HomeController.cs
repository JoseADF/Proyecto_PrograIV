using System.Diagnostics;
using System.Globalization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;
using Proyecto_Final.Data;
using Proyecto_Final.Models;
using Proyecto_Final.Models.Entities;
using Proyecto_Final.Services;
using Proyecto_Final.ViewModels;
namespace Proyecto_Final.Controllers;
public sealed class HomeController(ApplicationDbContext db, IPublicacionService service) : Controller
{
    private static readonly int[] RangosKm = [10_000, 25_000, 50_000, 75_000, 100_000, 150_000, 200_000, 300_000];
    private static readonly decimal[] RangosPrecio = [1_000_000, 2_000_000, 3_000_000, 5_000_000, 7_500_000, 10_000_000, 15_000_000, 20_000_000, 30_000_000, 50_000_000];
    private static readonly CultureInfo Cr = CultureInfo.GetCultureInfo("es-CR");

    // Página completa del catálogo
    public async Task<IActionResult> Index([FromQuery] CatalogoBusquedaVM filtros, CancellationToken ct)
        => View(await ConstruirCatalogoAsync(filtros, ct));

    // Solo el bloque de filtros + resultados (se usa por AJAX al cambiar un filtro y cuando SignalR avisa de un cambio)
    [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
    public async Task<IActionResult> Catalogo([FromQuery] CatalogoBusquedaVM filtros, CancellationToken ct)
        => PartialView("_Catalogo", await ConstruirCatalogoAsync(filtros, ct));

    private async Task<CatalogoBusquedaVM> ConstruirCatalogoAsync(CatalogoBusquedaVM f, CancellationToken ct)
    {
        IQueryable<Publicacion> query = service.Buscar(f.Modelo, f.MarcaId, f.AnioDesde, f.AnioHasta, f.PrecioMin, f.PrecioMax, f.KmMax, f.TipoId, f.TransmisionId, f.CombustibleId);
        if (!string.IsNullOrWhiteSpace(f.Ubicacion)) query = query.Where(x => x.Ubicacion == f.Ubicacion);
        f.Resultados = await query.Include(x => x.Vehiculo).ThenInclude(x => x.Marca).Include(x => x.Fotografias)
            .OrderByDescending(x => x.FechaPublicacion).ToListAsync(ct);

        // Catálogos administrados
        f.Marcas = await db.Marcas.AsNoTracking().Where(x => x.Activa).OrderBy(x => x.Nombre).Select(x => new SelectListItem(x.Nombre, x.MarcaId.ToString())).ToListAsync(ct);
        f.Tipos = await db.TiposVehiculo.AsNoTracking().Where(x => x.Activo).OrderBy(x => x.Nombre).Select(x => new SelectListItem(x.Nombre, x.TipoVehiculoId.ToString())).ToListAsync(ct);
        f.Combustibles = await db.TiposCombustible.AsNoTracking().Where(x => x.Activo).OrderBy(x => x.Nombre).Select(x => new SelectListItem(x.Nombre, x.CombustibleId.ToString())).ToListAsync(ct);
        f.Transmisiones = await db.TiposTransmision.AsNoTracking().Where(x => x.Activo).OrderBy(x => x.Nombre).Select(x => new SelectListItem(x.Nombre, x.TransmisionId.ToString())).ToListAsync(ct);

        // Opciones tomadas de las publicaciones activas (siempre al día)
        var activas = db.Publicaciones.AsNoTracking().Where(x => x.Estado == "Activa");
        var modelosQuery = f.MarcaId.HasValue ? activas.Where(x => x.Vehiculo.MarcaId == f.MarcaId.Value) : activas;
        f.Modelos = (await modelosQuery.Select(x => x.Vehiculo.Modelo).Distinct().OrderBy(x => x).ToListAsync(ct))
            .Select(x => new SelectListItem(x, x)).ToList();
        f.Anios = (await activas.Select(x => x.Vehiculo.Anio).Distinct().OrderByDescending(x => x).ToListAsync(ct))
            .Select(x => new SelectListItem(x.ToString(), x.ToString())).ToList();
        f.Ubicaciones = (await activas.Where(x => x.Ubicacion != null && x.Ubicacion != "").Select(x => x.Ubicacion!).Distinct().OrderBy(x => x).ToListAsync(ct))
            .Select(x => new SelectListItem(x, x)).ToList();

        // Rangos fijos
        f.Kilometrajes = RangosKm.Select(x => new SelectListItem($"Hasta {x.ToString("N0", Cr)} km", x.ToString())).ToList();
        f.Precios = RangosPrecio.Select(x => new SelectListItem($"₡{x.ToString("N0", Cr)}", x.ToString(CultureInfo.InvariantCulture))).ToList();
        return f;
    }

    public async Task<IActionResult> Details(int id, CancellationToken ct)
    {
        var item = await db.Publicaciones.AsNoTracking().Include(x => x.Vehiculo).ThenInclude(x => x.Marca)
            .Include(x => x.Vehiculo.TipoVehiculo).Include(x => x.Vehiculo.Combustible).Include(x => x.Vehiculo.Transmision)
            .Include(x => x.Fotografias).Include(x => x.Usuario)
            .FirstOrDefaultAsync(x => x.PublicacionId == id && x.Estado == "Activa", ct);
        return item is null ? NotFound() : View(item);
    }

    [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
    public IActionResult Error() => View(new ErrorViewModel { RequestId = Activity.Current?.Id ?? HttpContext.TraceIdentifier });
}
