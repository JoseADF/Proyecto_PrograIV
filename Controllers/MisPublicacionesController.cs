using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;
using Proyecto_Final.Data;
using Proyecto_Final.Models.Entities;
using Proyecto_Final.Services;
using Proyecto_Final.ViewModels;
namespace Proyecto_Final.Controllers;
[Authorize]
public sealed class MisPublicacionesController(ApplicationDbContext db,IPublicacionService service):Controller
{
 private int UsuarioId=>int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
 public async Task<IActionResult> Index(CancellationToken ct){var items=await db.Publicaciones.AsNoTracking().Where(x=>x.UsuarioId==UsuarioId).Include(x=>x.Vehiculo).ThenInclude(x=>x.Marca).Include(x=>x.Fotografias).OrderByDescending(x=>x.FechaPublicacion).ToListAsync(ct);return View(items);}
 public async Task<IActionResult> Create(CancellationToken ct){var vm=new PublicacionFormVM();await CargarListas(vm,ct);return View(vm);}
 [HttpPost,ValidateAntiForgeryToken] public async Task<IActionResult> Create(PublicacionFormVM vm,CancellationToken ct){if(!ModelState.IsValid){await CargarListas(vm,ct);return View(vm);}try{var id=await service.CrearAsync(vm,UsuarioId,ct);return RedirectToAction(nameof(Details),new{id});}catch(InvalidOperationException ex){ModelState.AddModelError(string.Empty,ex.Message);await CargarListas(vm,ct);return View(vm);}}
 public async Task<IActionResult> Details(int id,CancellationToken ct){var p=await db.Publicaciones.AsNoTracking().Include(x=>x.Vehiculo).ThenInclude(x=>x.Marca).Include(x=>x.Fotografias).FirstOrDefaultAsync(x=>x.PublicacionId==id&&x.UsuarioId==UsuarioId,ct);return p is null?NotFound():View(p);}
 public async Task<IActionResult> Edit(int id,CancellationToken ct){var p=await db.Publicaciones.AsNoTracking().Include(x=>x.Vehiculo).Include(x=>x.Fotografias).FirstOrDefaultAsync(x=>x.PublicacionId==id&&x.UsuarioId==UsuarioId,ct);if(p is null)return NotFound();var vm=new PublicacionFormVM{PublicacionId=id,MarcaId=p.Vehiculo.MarcaId,TipoVehiculoId=p.Vehiculo.TipoVehiculoId,CombustibleId=p.Vehiculo.CombustibleId,TransmisionId=p.Vehiculo.TransmisionId,Modelo=p.Vehiculo.Modelo,Anio=p.Vehiculo.Anio,Kilometraje=p.Vehiculo.Kilometraje,Color=p.Vehiculo.Color,CaracteristicasAdicionales=p.Vehiculo.CaracteristicasAdicionales,Precio=p.Precio,Descripcion=p.Descripcion,Ubicacion=p.Ubicacion,FotosExistentes=p.Fotografias.OrderBy(x=>x.Orden).ToList()};await CargarListas(vm,ct);return View(vm);}
 [HttpPost,ValidateAntiForgeryToken] public async Task<IActionResult> Edit(PublicacionFormVM vm,CancellationToken ct){if(!ModelState.IsValid){await CargarListas(vm,ct);return View(vm);}try{await service.ActualizarAsync(vm,UsuarioId,ct);return RedirectToAction(nameof(Details),new{id=vm.PublicacionId});}catch(InvalidOperationException ex){ModelState.AddModelError(string.Empty,ex.Message);await CargarListas(vm,ct);return View(vm);}catch(UnauthorizedAccessException){return Forbid();}}
 [HttpPost,ValidateAntiForgeryToken] public async Task<IActionResult> CambiarEstado(int id,string estado,CancellationToken ct){try{await service.CambiarEstadoAsync(id,estado,UsuarioId,ct:ct);}catch(InvalidOperationException ex){TempData["Error"]=ex.Message;}return RedirectToAction(nameof(Details),new{id});}
 public async Task<IActionResult> Delete(int id,CancellationToken ct){var p=await db.Publicaciones.AsNoTracking().Include(x=>x.Vehiculo).ThenInclude(x=>x.Marca).FirstOrDefaultAsync(x=>x.PublicacionId==id&&x.UsuarioId==UsuarioId,ct);return p is null?NotFound():View(p);}
 [HttpPost,ActionName("Delete"),ValidateAntiForgeryToken] public async Task<IActionResult> DeleteConfirmed(int id,CancellationToken ct){try{await service.EliminarAsync(id,UsuarioId,ct:ct);return RedirectToAction(nameof(Index));}catch(UnauthorizedAccessException){return Forbid();}}
 [HttpPost,ValidateAntiForgeryToken] public async Task<IActionResult> MarcarPrincipal(int publicacionId,int fotoId,CancellationToken ct){try{await service.MarcarFotoPrincipalAsync(publicacionId,fotoId,UsuarioId,ct);}catch(InvalidOperationException ex){TempData["Error"]=ex.Message;}return RedirectToAction(nameof(Details),new{id=publicacionId});}
 [HttpPost,ValidateAntiForgeryToken] public async Task<IActionResult> EliminarFoto(int publicacionId,int fotoId,CancellationToken ct){try{await service.EliminarFotoAsync(publicacionId,fotoId,UsuarioId,ct);}catch(InvalidOperationException ex){TempData["Error"]=ex.Message;}return RedirectToAction(nameof(Details),new{id=publicacionId});}
 private static readonly string[] Provincias=["San José","Alajuela","Cartago","Heredia","Guanacaste","Puntarenas","Limón"];
 private static readonly string[] ColoresBase=["Blanco","Negro","Gris","Plateado","Rojo","Azul","Verde","Amarillo","Anaranjado","Café","Beige","Dorado","Vino","Morado"];
 // Lista con el valor actual incluido aunque no esté en las opciones (datos antiguos)
 private static List<SelectListItem> Opciones(IEnumerable<string> valores,string? actual){var lista=valores.ToList();if(!string.IsNullOrWhiteSpace(actual)&&!lista.Contains(actual))lista.Insert(0,actual);return lista.Select(x=>new SelectListItem(x,x)).ToList();}
 private async Task CargarListas(PublicacionFormVM vm,CancellationToken ct){vm.Anios=Enumerable.Range(1950,DateTime.Now.Year+1-1950+1).Reverse().Select(x=>new SelectListItem(x.ToString(),x.ToString())).ToList();vm.Ubicaciones=Opciones(Provincias,vm.Ubicacion);vm.Colores=Opciones(ColoresBase,vm.Color);vm.Marcas=await db.Marcas.AsNoTracking().Where(x=>x.Activa).OrderBy(x=>x.Nombre).Select(x=>new SelectListItem(x.Nombre,x.MarcaId.ToString())).ToListAsync(ct);vm.Tipos=await db.TiposVehiculo.AsNoTracking().Where(x=>x.Activo).OrderBy(x=>x.Nombre).Select(x=>new SelectListItem(x.Nombre,x.TipoVehiculoId.ToString())).ToListAsync(ct);vm.Combustibles=await db.TiposCombustible.AsNoTracking().Where(x=>x.Activo).OrderBy(x=>x.Nombre).Select(x=>new SelectListItem(x.Nombre,x.CombustibleId.ToString())).ToListAsync(ct);vm.Transmisiones=await db.TiposTransmision.AsNoTracking().Where(x=>x.Activo).OrderBy(x=>x.Nombre).Select(x=>new SelectListItem(x.Nombre,x.TransmisionId.ToString())).ToListAsync(ct);}
}
