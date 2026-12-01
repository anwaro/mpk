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
W dumpie brakuje funkcji, z których korzysta kod, więc nie działają:

| Funkcja | Gdzie używana |
|---|---|
| `szukaj_polaczenia`, `pokaz_rozklad_na_przystanku_danej_lini_czas` | Szukaj połączenia |
| `szukaj_kierowcy` | Złóż skargę |
| `czas_przystanki` | Dodawanie/edycja trasy linii |
| `usun_linie` | Usuwanie linii |
| `usun_skarge` | Usuwanie skargi |

Mapa Google nie ładuje się (brak klucza API).
