# Архитектура

```mermaid
flowchart TD
    TG["Telegram bot (Rust / teloxide)"] --> API
    DC["Discord bot (Go / discordgo)"] --> API
    API["core-api (Elixir)<br/>нормализация, кэш, DETS-сессии"] --> WG["WG Blitz API<br/>(api.wotblitz.eu, application_id)"]
    API --> WN8["wn8-calc (Fortran)<br/>формула WN8"]
    API --> ADV["tank-advisor (Prolog)<br/>контры/тактика"]
    API --> R["renderers/* (22 языка)<br/>общий контракт: 4 числа -> PPM"]
    R --> PNG["ppm2png.sh (netpbm)"]
    PNG --> TG
    PNG --> DC
```

## Кто за что отвечает

- **Боты** (`bots/telegram`, `bots/discord`) — только парсинг команд и доставка
  ответа пользователю. Никакой бизнес-логики внутри.
- **core-api** (`services/core-api`) — единственная точка, которая знает про
  WG Blitz API, кэш и сессии. Дальше раздаёт задачи по подпроцессам.
- **wn8-calc** (`services/wn8-calc`) — чистая функция: статы + expected-значения
  танка -> число WN8. Формула зашита, база expected-значений — нет (см. ниже).
- **tank-advisor** (`services/tank-advisor`) — база фактов + правила про то, что
  кого контрит и что решает на разных уровнях.
- **renderers/*** (22 языка) — рисуют одну и ту же PPM-картинку по одному и
  тому же контракту (`docs/render-spec.md`). core-api выбирает, каким языком
  рисовать — можно конкретным (`--lang=cobol`), можно случайным (фича "какой
  язык нарисует твою карточку сегодня").

## WG Blitz API

Регионы бьются на разные домены с разными application_id:

| Регион | Домен |
|---|---|
| EU | api.wotblitz.eu |
| NA | api.wotblitz.com |
| ASIA | api.wotblitz.asia |
| RU | инфраструктура Lesta Games (developers.lesta.ru), не Wargaming |

Ключевые эндпоинты: `/wotb/account/list/` (ник -> account_id),
`/wotb/account/info/` (общая статистика), `/wotb/tanks/stats/`
(статистика по технике). Все требуют `application_id` — получить на
developers.wargaming.net (EU/NA/ASIA) или developers.lesta.ru (RU).

Из песочницы, где собирался этот репозиторий, нет сети до этих доменов —
поэтому `fetch_and_compute`/`fetchAndCompute` в ботах оставлены как явные
точки расширения с TODO, а не притворяются работающими.

## WN8: формула есть, базы танков — нет

WN8 считается не по сырым средним, а по отношению к "ожидаемым" (expected)
значениям конкретного танка — эти expected-значения публикуются отдельным
датасетом (историческое название — expected values JSON, ведётся
сообществом, периодически пересчитывается по мере переоценки техники).
`wn8-calc` реализует формулу; подтягивание актуального датасета танков —
следующий шаг (roadmap ниже).

## Почему не Docker Compose на все 27 языков

Гонять 27 рантаймов в одном docker-compose ради демо — это не инфраструктура,
а инсталлятор. В репозитории — Dockerfile'ы только для двух вечно живых
процессов (боты), а core-api/wn8-calc/tank-advisor/рендереры запускаются
нативно на хосте, где стоят нужные тулчейны. Полная контейнеризация —
в roadmap, когда появится реальная необходимость (например, деплой на сервер
без разбора, что где ставить).

## Roadmap

- [ ] Реальный HTTP-клиент к WG Blitz API в core-api (сейчас — точка расширения)
- [ ] Подтягивание актуального expected-values датасета для wn8-calc
- [ ] Docker для core-api + рендереров одним образом
- [ ] Больше правил в tank-advisor (сейчас — минимальная демо-база фактов)
