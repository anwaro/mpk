/* global L, alltramstrop */

// Mapy przystanków na OpenStreetMap (Leaflet) - zamiast Google Maps.
// alltramstrop: [[idElementu, x (szerokość), y (długość)], ...]
var KRAKOW = [50.0614, 19.9366];

function initMaps() {
    for (var i = 0; i < alltramstrop.length; i++) {
        var el = document.getElementById(alltramstrop[i][0]);
        if (!el) {
            continue;
        }
        var lat = parseFloat(alltramstrop[i][1]);
        var lng = parseFloat(alltramstrop[i][2]);
        // W bazie część przystanków nie ma współrzędnych (0, 0) - wtedy pokazujemy Kraków bez znacznika
        var hasCoords = lat && lng;

        var mapa = L.map(el).setView(hasCoords ? [lat, lng] : KRAKOW, hasCoords ? 17 : 12);
        L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
            maxZoom: 19,
            attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        }).addTo(mapa);

        if (hasCoords) {
            L.marker([lat, lng], {title: 'przystanek'}).addTo(mapa);
        }
    }
}
