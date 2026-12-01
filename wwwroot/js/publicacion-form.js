// Formulario de publicación: vista previa de precio y kilometraje.
(function () {
    // Vista previa con separadores de miles
    const nf = new Intl.NumberFormat('es-CR', { maximumFractionDigits: 0 });
    document.querySelectorAll('[data-formato]').forEach(input => {
        const vista = document.querySelector('[data-vista-previa="' + input.name + '"]');
        const pintar = () => {
            if (!vista) return;
            const n = Number(input.value);
            vista.textContent = input.value === '' || isNaN(n) ? '' :
                (input.dataset.formato === 'colones' ? '₡' + nf.format(n) : nf.format(n) + ' km');
        };
        input.addEventListener('input', pintar);
        pintar();
    });
})();
