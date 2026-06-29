# Wolfram|Alpha API Suite — Flutter Demo

A Flutter app that demonstrates **all eight Wolfram|Alpha API services**, each on its
own screen, reached from a home grid of service tiles. Arabic-first (RTL) UI; queries
are entered in English (the engine doesn't understand Arabic — see *Language* below).

> Background research lives in [`docs/`](docs/):
> [API research](docs/wolfram-api-research.md) ·
> [capability report](docs/wolfram-services-capability-report.md).

---

## The eight services (home tile → screen)

| # | Tile | Service / endpoint | What the screen does |
|---|------|--------------------|----------------------|
| 1 | النتائج الكاملة | Full Results · `/v2/query` | Chat-style "solve": answer + step-by-step + plot images |
| 2 | واجهة الذكاء الاصطناعي | LLM API · `/api/v1/llm-api` | Compact labeled text + inline images |
| 3 | الصورة المبسّطة | Simple · `/v1/simple` | One rendered result image (plots, typeset math) |
| 4 | إجابات قصيرة | Short Answers · `/v1/result` | One short line of text |
| 5 | نتائج منطوقة | Spoken Results · `/v1/spoken` | A sentence + a 🔊 speak button (device TTS) |
| 6 | مُصنّف الطلبات | Query Recognizer · `/queryrecognizer/query.jsp` | accepted? · topic · confidence chips |
| 7 | صناديق الملخّص | Summary Boxes · recognizer → `/summaryboxes/v1/query` | A styled HTML fact card |
| 8 | الحاسبات الفورية | Instant Calculators · recognizer → `/v2/query` + assumptions | Interactive RAID-array calculator |

Each service method in [`lib/services/wolfram_api.dart`](lib/services/wolfram_api.dart)
(and the Full Results client in
[`lib/services/wolfram_service.dart`](lib/services/wolfram_service.dart)) is commented
with the documented endpoint it maps to.

---

## Setup

This project pins Flutter **3.35.3** via [FVM](https://fvm.app) (`.fvmrc`). Use
`fvm flutter …` (or your own matching SDK).

```bash
fvm flutter pub get
fvm flutter run            # pick a device, e.g. an iOS simulator or Android emulator
```

### AppID

One AppID drives every service. Get a free one at
<https://developer.wolframalpha.com> ("Get an AppID"). The free tier allows
**2,000 non-commercial calls/month** shared across the services.

Provide it either way:

- Edit `lib/config.dart` → `wolframAppId` (current default is a **test key**), **or**
- Keep it out of source with a build flag:
  ```bash
  fvm flutter run --dart-define=WOLFRAM_APP_ID=your_appid
  ```

> ⚠ A mobile app that calls Wolfram directly embeds the AppID in the build. For
> production, proxy the calls through a backend so the key is never shipped.

---

## Language support

Wolfram|Alpha understands **English** (and language-neutral math like `2+2`).
**Arabic is not supported** by the engine — Arabic input returns a 501, which every
screen surfaces as a friendly Arabic "couldn't interpret" message. The UI is Arabic;
type queries in English. (Details in the
[capability report](docs/wolfram-services-capability-report.md).)

---

## Project layout

```
lib/
  config.dart                  # AppID + base URL per service
  main.dart                    # app entry (RTL), home = service grid
  models/
    solve_result.dart          # Full Results "solve" result
    service_models.dart        # ServiceInfo, Pod, Recognizer/Summary results
  services/
    wolfram_service.dart       # Full Results client (+ step-by-step)
    solve_pipeline.dart        # query → Full Results → SolveResult
    wolfram_api.dart           # the other 7 services
  widgets/
    service_scaffold.dart      # reusable input+run+result scaffold; PodsView
  screens/
    home_screen.dart           # grid of 8 service tiles
    full_results_screen.dart   # Panel 1 (chat solve)
    service_screens.dart       # Panels 2–8
    result_widgets.dart        # renders a SolveResult
test/
  widget_test.dart             # home-screen smoke test
```

## Dependencies

- `http` — API calls
- `flutter_widget_from_html` — render the Summary Box HTML card
- `flutter_tts` — speak the Spoken Results sentence

## Notes

- **Step-by-step** (Full Results) is a second API call, made only when the first
  response advertises an available step-by-step pod state.
- **Instant Calculators** ships the documented **RAID array** calculator as a working
  preset; other calculators follow the same pattern (only the assumption tokens change).
