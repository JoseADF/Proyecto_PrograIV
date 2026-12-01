// Refresca en vivo cualquier bloque marcado con data-tiempo-real cuando cambia una publicación.
(function () {
    const bloques = document.querySelectorAll('[data-tiempo-real]');
    if (!bloques.length || !window.signalR) return;

    async function refrescar() {
        try {
            const resp = await fetch(location.href, { cache: 'no-store' });
            if (!resp.ok) return;
            const doc = new DOMParser().parseFromString(await resp.text(), 'text/html');
            bloques.forEach(b => {
                const nuevo = doc.querySelector('[data-tiempo-real="' + b.dataset.tiempoReal + '"]');
                if (nuevo) b.innerHTML = nuevo.innerHTML;
            });
        } catch (e) { console.error('No se pudo refrescar', e); }
    }

    const conexion = new signalR.HubConnectionBuilder().withUrl('/hubs/publicaciones').withAutomaticReconnect().build();
    let espera;
    conexion.on('PublicacionesActualizadas', () => { clearTimeout(espera); espera = setTimeout(refrescar, 300); });
    conexion.onreconnected(refrescar);
    conexion.start().catch(console.error);
})();
