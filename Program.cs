using Proyecto_Final.Services;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Proyecto_Final.Data;
using Proyecto_Final.Models.Entities;
using Proyecto_Final.Hubs;
using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
var builder = WebApplication.CreateBuilder(args);

var connectionString = builder.Configuration.GetConnectionString("BDVehiculo");
if (string.IsNullOrWhiteSpace(connectionString))
    throw new InvalidOperationException("Falta configurar ConnectionStrings__BDVehiculo en el entorno de ejecución.");

builder.Services.AddControllersWithViews();
builder.Services.AddSignalR(); // Notificaciones en tiempo real del catálogo
builder.Services.AddDbContext<ApplicationDbContext>(o => o.UseSqlServer(connectionString));
builder.Services.AddScoped<IPublicacionService, PublicacionService>();
builder.Services.AddScoped<PasswordHasher<Usuario>>();
builder.Services.AddAuthentication("Cookies").AddCookie("Cookies", o =>
{
    o.LoginPath = "/Cuenta/Login";
    o.AccessDeniedPath = "/Home/Index";
    o.Cookie.HttpOnly = true;
    o.Cookie.SecurePolicy = CookieSecurePolicy.Always;
    o.Cookie.SameSite = SameSiteMode.Lax;
    // Regla 7: en cada petición se verifica que la cuenta siga activa; si el admin la desactivó, se cierra la sesión.
    o.Events.OnValidatePrincipal = async ctx =>
    {
        if (!int.TryParse(ctx.Principal?.FindFirstValue(ClaimTypes.NameIdentifier), out var id)) return;
        var db = ctx.HttpContext.RequestServices.GetRequiredService<ApplicationDbContext>();
        var activo = await db.Usuarios.AsNoTracking().AnyAsync(u => u.UsuarioId == id && u.Estado == "Activo", ctx.HttpContext.RequestAborted);
        if (!activo)
        {
            ctx.RejectPrincipal();
            await ctx.HttpContext.SignOutAsync("Cookies");
        }
    };
});
builder.Services.AddAuthorization();

var app = builder.Build();
var uploadDirectory = Path.Combine(app.Environment.WebRootPath ?? Path.Combine(app.Environment.ContentRootPath, "wwwroot"), "uploads", "vehiculos");
try
{
    Directory.CreateDirectory(uploadDirectory);
    app.Logger.LogInformation("Directorio de fotografías listo: {UploadDirectory}", uploadDirectory);
}
catch (Exception ex) when (ex is IOException or UnauthorizedAccessException)
{
    // La aplicación puede servir el catálogo aunque el hosting no permita guardar archivos.
    app.Logger.LogError(ex, "No se pudo preparar el almacenamiento de fotografías. Revise permisos para {UploadDirectory}.", uploadDirectory);
}

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}
app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();
app.MapHub<PublicacionesHub>("/hubs/publicaciones");
app.MapControllerRoute(name: "default", pattern: "{controller=Home}/{action=Index}/{id?}");
app.Run();




