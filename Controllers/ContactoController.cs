using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Proyecto_Final.Data;
using Proyecto_Final.Services;
using Proyecto_Final.ViewModels;
namespace Proyecto_Final.Controllers;
[Authorize]
public sealed class ContactoController(ApplicationDbContext db,IPublicacionService service):Controller
{
 [HttpPost,ValidateAntiForgeryToken] public async Task<IActionResult> Mensaje(MensajeVM vm,CancellationToken ct){if(!ModelState.IsValid)return RedirectToAction("Details","Home",new{id=vm.PublicacionId});var uid=int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);try{await service.EnviarMensajeAsync(vm.PublicacionId,uid,vm.Asunto,vm.Contenido,ct);TempData["Ok"]="Mensaje enviado.";}catch(InvalidOperationException ex){TempData["Error"]=ex.Message;}return RedirectToAction("Details","Home",new{id=vm.PublicacionId});}
 [HttpPost,ValidateAntiForgeryToken] public async Task<IActionResult> Reportar(ReporteVM vm,CancellationToken ct){if(!ModelState.IsValid)return RedirectToAction("Details","Home",new{id=vm.PublicacionId});var uid=int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);try{await service.ReportarAsync(vm.PublicacionId,uid,vm.Motivo,ct);TempData["Ok"]="Reporte enviado para revisión.";}catch(InvalidOperationException ex){TempData["Error"]=ex.Message;}return RedirectToAction("Details","Home",new{id=vm.PublicacionId});}
 public async Task<IActionResult> Bandeja(CancellationToken ct){var uid=int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);var rows=await db.MensajesContacto.AsNoTracking().Where(x=>x.UsuarioDestinatarioId==uid).Include(x=>x.Remitente).Include(x=>x.Publicacion).ThenInclude(x=>x.Vehiculo).OrderByDescending(x=>x.FechaEnvio).ToListAsync(ct);return View(rows);}
}
