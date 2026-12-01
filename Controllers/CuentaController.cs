using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Proyecto_Final.Data;
using Proyecto_Final.Models.Entities;
using Proyecto_Final.ViewModels;
namespace Proyecto_Final.Controllers;
public sealed class CuentaController(ApplicationDbContext db,PasswordHasher<Usuario> hasher):Controller
{
 [AllowAnonymous] public IActionResult Registro()=>View(new RegistroVM());
 [HttpPost,AllowAnonymous,ValidateAntiForgeryToken] public async Task<IActionResult> Registro(RegistroVM vm,CancellationToken ct){if(!ModelState.IsValid)return View(vm);var correo=vm.Correo.Trim().ToLowerInvariant();if(await db.Usuarios.AnyAsync(x=>x.Correo==correo,ct)){ModelState.AddModelError(nameof(vm.Correo),"Ese correo ya está registrado.");return View(vm);}var rol=await db.Roles.FirstOrDefaultAsync(x=>x.Nombre=="Usuario",ct);if(rol is null){ModelState.AddModelError(string.Empty,"No existe el rol Usuario en la base de datos.");return View(vm);}var u=new Usuario{NombreCompleto=vm.NombreCompleto.Trim(),Correo=correo,Telefono=vm.Telefono?.Trim(),Provincia=vm.Provincia?.Trim(),RolId=rol.RolId,Estado="Activo",FechaRegistro=DateTime.UtcNow};u.PasswordHash=hasher.HashPassword(u,vm.Password);await db.Usuarios.AddAsync(u,ct);await db.SaveChangesAsync(ct);await IniciarSesion(u);return RedirectToAction("Index","Home");}
 [AllowAnonymous] public IActionResult Login(string? returnUrl=null){ViewBag.ReturnUrl=returnUrl;return View(new LoginVM());}
 [HttpPost,AllowAnonymous,ValidateAntiForgeryToken] public async Task<IActionResult> Login(LoginVM vm,string? returnUrl=null,CancellationToken ct=default){ViewBag.ReturnUrl=returnUrl;if(!ModelState.IsValid)return View(vm);var correo=vm.Correo.Trim().ToLowerInvariant();var u=await db.Usuarios.Include(x=>x.Rol).FirstOrDefaultAsync(x=>x.Correo==correo,ct);if(u is null||u.Estado!="Activo"||hasher.VerifyHashedPassword(u,u.PasswordHash,vm.Password)==PasswordVerificationResult.Failed){ModelState.AddModelError(string.Empty,"Correo o contraseña incorrectos, o la cuenta está inactiva.");return View(vm);}await IniciarSesion(u,vm.Recordarme);if(Url.IsLocalUrl(returnUrl))return Redirect(returnUrl!);return RedirectToAction("Index","Home");}
 [Authorize] public async Task<IActionResult> Perfil(CancellationToken ct){var id=int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);var u=await db.Usuarios.AsNoTracking().FirstAsync(x=>x.UsuarioId==id,ct);return View(new PerfilVM{NombreCompleto=u.NombreCompleto,Correo=u.Correo,Telefono=u.Telefono,Provincia=u.Provincia});}
 [HttpPost,Authorize,ValidateAntiForgeryToken] public async Task<IActionResult> Perfil(PerfilVM vm,CancellationToken ct){var id=int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);var u=await db.Usuarios.FirstAsync(x=>x.UsuarioId==id,ct);if(!ModelState.IsValid)return View(vm);if(await db.Usuarios.AnyAsync(x=>x.Correo==vm.Correo.Trim().ToLower()&&x.UsuarioId!=id,ct)){ModelState.AddModelError(nameof(vm.Correo),"El correo ya está en uso.");return View(vm);}u.NombreCompleto=vm.NombreCompleto.Trim();u.Correo=vm.Correo.Trim().ToLowerInvariant();u.Telefono=vm.Telefono?.Trim();u.Provincia=vm.Provincia?.Trim();if(!string.IsNullOrWhiteSpace(vm.NuevaPassword))u.PasswordHash=hasher.HashPassword(u,vm.NuevaPassword);await db.SaveChangesAsync(ct);return RedirectToAction(nameof(Perfil));}
 [HttpPost,Authorize,ValidateAntiForgeryToken] public async Task<IActionResult> Logout(){await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);return RedirectToAction("Index","Home");}
 private async Task IniciarSesion(Usuario u,bool recordar=false){var rol=await db.Roles.AsNoTracking().FirstAsync(x=>x.RolId==u.RolId);var claims=new[]{new Claim(ClaimTypes.NameIdentifier,u.UsuarioId.ToString()),new Claim(ClaimTypes.Name,u.NombreCompleto),new Claim(ClaimTypes.Email,u.Correo),new Claim(ClaimTypes.Role,rol.Nombre)};var identity=new ClaimsIdentity(claims,CookieAuthenticationDefaults.AuthenticationScheme);await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme,new ClaimsPrincipal(identity),new AuthenticationProperties{IsPersistent=recordar,ExpiresUtc=DateTimeOffset.UtcNow.AddHours(recordar?72:8)});}
}

