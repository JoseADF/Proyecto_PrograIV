using System.Diagnostics;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Proyecto_Final.Data;
using Proyecto_Final.Models;
using Proyecto_Final.Models.Entities;
using Proyecto_Final.Services;
namespace Proyecto_Final.Controllers;
public sealed class HomeController(ApplicationDbContext db, IPublicacionService service) : Controller
{
    public async Task<IActionResult> Index(string? modelo, int? marcaId, int? anioDesde, int? anioHasta, decimal? precioMin, decimal? precioMax, int? kmMax, int? tipoId, int? transmisionId, int? combustibleId, CancellationToken ct)
    {
        ViewBag.Marcas = await db.Marcas.AsNoTracking().Where(x => x.Activa).OrderBy(x => x.Nombre).ToListAsync(ct);
        ViewBag.Tipos = await db.TiposVehiculo.AsNoTracking().Where(x => x.Activo).OrderBy(x => x.Nombre).ToListAsync(ct);
        ViewBag.Combustibles = await db.TiposCombustible.AsNoTracking().Where(x => x.Activo).OrderBy(x => x.Nombre).ToListAsync(ct);
        ViewBag.Transmisiones = await db.TiposTransmision.AsNoTracking().Where(x => x.Activo).OrderBy(x => x.Nombre).ToListAsync(ct);
        IQueryable<Publicacion> query = service.Buscar(modelo, marcaId, anioDesde, anioHasta, precioMin, precioMax, kmMax, tipoId, transmisionId, combustibleId);
        query = query.Include(x => x.Vehiculo).ThenInclude(x => x.Marca).Include(x => x.Fotografias);
        return View(await query.OrderByDescending(x => x.FechaPublicacion).ToListAsync(ct));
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
