using Proyecto_Final.Services;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Proyecto_Final.Data;
using Proyecto_Final.Models.Entities;
var builder=WebApplication.CreateBuilder(args);
builder.Services.AddControllersWithViews();
builder.Services.AddDbContext<ApplicationDbContext>(o=>o.UseSqlServer(builder.Configuration.GetConnectionString("BDVehiculo")));
builder.Services.AddScoped<IPublicacionService,PublicacionService>();
            builder.Services.AddScoped<PasswordHasher<Usuario>>();
builder.Services.AddAuthentication("Cookies").AddCookie("Cookies",o=>{o.LoginPath="/Cuenta/Login";o.AccessDeniedPath="/Home/Index";});
builder.Services.AddAuthorization();
var app=builder.Build();
if(!app.Environment.IsDevelopment()){app.UseExceptionHandler("/Home/Error");app.UseHsts();}
app.UseHttpsRedirection();app.UseStaticFiles();app.UseRouting();app.UseAuthentication();app.UseAuthorization();
app.MapControllerRoute(name:"default",pattern:"{controller=Home}/{action=Index}/{id?}");
app.Run();


