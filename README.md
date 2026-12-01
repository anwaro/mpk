# MPK – rozkład jazdy tramwajów (projekt z 2016)

Aplikacja PHP (własne MVC) + PostgreSQL (logika w funkcjach PL/pgSQL).

## Demo (Docker)

```bash
docker compose up -d --build
```

- Strona: http://localhost:8080/bazy/
- Panel admina: http://localhost:8080/bazy/admin/login — `admin` / `root`

Baza ładuje się z `database/dump.sql` przy pierwszym starcie
(reset: `docker compose down -v`).

## Ograniczenia demo

Kod działa tylko na PHP 5.6 (obraz oparty o archiwalnego Debiana Stretch).

Mapy przystanków używają OpenStreetMap (Leaflet). Oryginalny dump nie ma
współrzędnych (`x = y = 0`) - uzupełnia je `database/03-coordinates.sql`
(dane © współtwórcy OpenStreetMap, ODbL). Historyczne nazwy przystanków są
dopasowane do obecnych (np. Dworzec Główny → Teatr Słowackiego), a przystanki
na zlikwidowanej trasie do Walcowni - do dzisiejszych przystanków autobusowych.
