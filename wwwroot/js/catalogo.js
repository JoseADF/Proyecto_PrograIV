// Catálogo de vehículos: filtros por listas desplegables + actualización en tiempo real con SignalR.
(function () {
    const contenedor = document.getElementById('catalogo');
    if (!contenedor) return;
    const urlParcial = contenedor.dataset.url;
    const badge = document.getElementById('estado-tiempo-real');

    function filtrosActuales() {
        const form = document.getElementById('form-filtros');
        const params = new URLSearchParams();
        if (form) {
            for (const [k, v] of new FormData(form)) if (v !== '') params.append(k, v);
        }
        return params;
    }

    let peticion = 0;
    async function recargar(params, actualizarUrl) {
        const id = ++peticion;
        // Si el usuario está escribiendo en un campo, se le devuelve el foco tras refrescar
        const activo = document.activeElement;
        const campoActivo = activo && contenedor.contains(activo) && activo.tagName === 'INPUT' ? activo.name : null;
        contenedor.style.opacity = '0.6';
        try {
            const resp = await fetch(urlParcial + '?' + params.toString(), { headers: { 'X-Requested-With': 'XMLHttpRequest' }, cache: 'no-store' });
            if (!resp.ok) throw new Error(resp.status);
            const html = await resp.text();
            if (id !== peticion) return; // llegó una respuesta más nueva
            contenedor.innerHTML = html;
            if (campoActivo) {
                const campo = contenedor.querySelector('[name="' + campoActivo + '"]');
                if (campo) { campo.focus(); const n = campo.value.length; campo.setSelectionRange(n, n); }
            }
            if (actualizarUrl) history.replaceState(null, '', location.pathname + (params.toString() ? '?' + params : ''));
        } catch (e) {
            console.error('No se pudo actualizar el catálogo', e);
        } finally {
            if (id === peticion) contenedor.style.opacity = '';
        }
    }

    // Al escoger cualquier opción se filtra al instante (sin botón Buscar)
    contenedor.addEventListener('change', (e) => {
        if (!e.target.matches('#form-filtros select')) return;
        const params = filtrosActuales();
        recargar(params, true);
    });

    // Modelo: búsqueda parcial mientras se escribe (espera 400 ms entre teclas)
    let tecleo;
    contenedor.addEventListener('input', (e) => {
        if (e.target.name !== 'Modelo') return;
        clearTimeout(tecleo);
        tecleo = setTimeout(() => recargar(filtrosActuales(), true), 400);
    });
    contenedor.addEventListener('submit', (e) => {
        if (e.target.id !== 'form-filtros') return;
        e.preventDefault();
        clearTimeout(tecleo);
        recargar(filtrosActuales(), true);
    });

    contenedor.addEventListener('click', (e) => {
        if (e.target.id !== 'limpiar-filtros') return;
        e.preventDefault();
        recargar(new URLSearchParams(), true);
    });

    // Tiempo real: el servidor avisa cuando alguien publica, edita, vende o elimina un vehículo
    if (!window.signalR) return;
    const ponerEstado = (texto, clase) => { if (badge) { badge.textContent = texto; badge.className = 'badge ' + clase; } };
    const conexion = new signalR.HubConnectionBuilder()
        .withUrl('/hubs/publicaciones')
        .withAutomaticReconnect()
        .build();

    let espera;
    conexion.on('PublicacionesActualizadas', () => {
        clearTimeout(espera); // agrupa varios avisos seguidos en una sola recarga
        espera = setTimeout(() => recargar(filtrosActuales(), false), 300);
    });
    conexion.onreconnecting(() => ponerEstado('Reconectando…', 'bg-warning text-dark'));
    conexion.onreconnected(() => { ponerEstado('En vivo', 'bg-success'); recargar(filtrosActuales(), false); });
    conexion.onclose(() => ponerEstado('Sin conexión', 'bg-danger'));

    conexion.start()
        .then(() => ponerEstado('En vivo', 'bg-success'))
        .catch((err) => { console.error(err); ponerEstado('Sin conexión', 'bg-danger'); });
})();
