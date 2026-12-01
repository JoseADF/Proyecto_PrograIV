using Microsoft.AspNetCore.SignalR;
namespace Proyecto_Final.Hubs;

// Hub de SignalR: el servidor avisa a los clientes cuando una publicación se crea, edita, cambia de estado o se elimina.
public sealed class PublicacionesHub : Hub
{
    public const string EventoActualizacion = "PublicacionesActualizadas";
}
