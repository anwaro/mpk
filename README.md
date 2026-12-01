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

Mapy przystanków używają OpenStreetMap (Leaflet). Przystanki w bazie nie mają
współrzędnych (`x = y = 0`), więc mapa pokazuje Kraków bez znacznika.
