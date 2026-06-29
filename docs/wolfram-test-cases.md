# Wolfram|Alpha Demo — Manual Test Cases (per service)

> How to use: open the app → tap the service tile → type the **Input** → press
> تشغيل / احسب → compare against **Expected**. ✅ = should succeed, ⚠️ = should fail
> *gracefully* (friendly message, no crash).
>
> Notes:
> - Type queries in **English**. The engine doesn't understand Arabic (tested).
> - Some answers are **live** (populations, orbital distance, weather, "overhead"
>   planes) so exact numbers drift — judge by shape, not the exact value.

---

## 1) Full Results — النتائج الكاملة (chat solve)

| # | Input | Expected | Pass criteria |
|---|-------|----------|---------------|
| 1.1 ✅ | `solve x^2 - 5x + 6 = 0` | Answer `x = 2, x = 3`; usually a step-by-step section | Answer bubble shows the two roots |
| 1.2 ✅ | `derivative of x^3` | Answer `3 x^2`; may show a plot image | Correct derivative shown |
| 1.3 ✅ | `integrate sin(x)` | Answer `-cos(x) + constant` | Correct antiderivative |
| 1.4 ✅ | `population of France` | "كما فُهِم" line + result ~**66–68 million** + plots | A population figure + at least one image |
| 1.5 ⚠️ | `asdfghjkl` | "تعذّر حل هذه المسألة…" (success:false) | Friendly error, maybe "did you mean" suggestions |
| 1.6 ⚠️ | `ما هي عاصمة فرنسا` (Arabic) | Graceful failure | Error message, **no crash** |

## 2) LLM API — واجهة الذكاء الاصطناعي

| # | Input | Expected | Pass criteria |
|---|-------|----------|---------------|
| 2.1 ✅ | `10 densest elemental metals` | Labeled text (`Query` / `Result` …) listing metals + an image link rendered below | Text block + at least one image |
| 2.2 ✅ | `integrate x^2` | Text incl. `x^3/3 + constant` and a plot image | Result text present |
| 2.3 ✅ | `speed of light` | `Result: … 299792458 m/s` (shape) | Correct constant shown |
| 2.4 ⚠️ | `أوجد جذر 16` (Arabic) | "could not understand" → friendly error | Error message, no crash |

## 3) Simple — الصورة المبسّطة (image)

| # | Input | Expected | Pass criteria |
|---|-------|----------|---------------|
| 3.1 ✅ | `plot sin(x) from -2pi to 2pi` | An image: heading + drawn sine curve + arc-length integral | Image renders (pinch-zoom works) |
| 3.2 ✅ | `France` | Image card with flag, capital, population, map | Image renders |
| 3.3 ✅ | `pie chart 30 40 30` | A rendered pie chart image | Image renders |
| 3.4 ⚠️ | `qwertyzxcv` | Friendly "couldn't render" (HTTP 501) | Error message, no broken-image icon |

## 4) Short Answers — إجابات قصيرة

| # | Input | Expected | Pass criteria |
|---|-------|----------|---------------|
| 4.1 ✅ | `capital of France` | `Paris, Île-de-France, France` | One short line |
| 4.2 ✅ | `distance from Los Angeles to New York` | `~3966 km` (straight-line, stable) | Distance in km/mi |
| 4.3 ✅ | `2+2` | `4` | Exact `4` |
| 4.4 ⚠️ | `tell me a story` | 501 → friendly error (no short result) | Error message, no crash |

## 5) Spoken Results — نتائج منطوقة

| # | Input | Expected | Pass criteria |
|---|-------|----------|---------------|
| 5.1 ✅ | `how far is Los Angeles from New York` | Full sentence: "The distance from … is about 3966 kilometers" | Sentence shown; **🔊 نطق** reads it aloud |
| 5.2 ✅ | `how tall is Mount Everest` | Sentence with the height (~8848 m / 29,000 ft) | Sentence + speech works |
| 5.3 ⚠️ | `ما هي عاصمة فرنسا` (Arabic) | "did not understand" → friendly error | Error message, no crash |

## 6) Query Recognizer — مُصنّف الطلبات

| # | Input | Expected | Pass criteria |
|---|-------|----------|---------------|
| 6.1 ✅ | `France` | chips: **مقبول** · المجال: `countries` · الثقة: `~70` · مسار الملخّص | accepted = true, domain shown |
| 6.2 ✅ | `derivative of x^2` | accepted = true (domain may be a math category) | accepted chip green |
| 6.3 ✅(neg) | `asdfghjkl` | **غير مقبول**, score `0` | accepted = false (this IS the correct result) |
| 6.4 ✅(neg) | `عاصمة فرنسا` (Arabic) | **غير مقبول**, score `0` | not-accepted shown gracefully |

## 7) Summary Boxes — صناديق الملخّص

| # | Input | Expected | Pass criteria |
|---|-------|----------|---------------|
| 7.1 ✅ | `France` | Fact card: capital Paris, population, area, GDP, largest cities + "Complete results »" | Card renders with facts |
| 7.2 ✅ | `gold` (element) | Element fact card (symbol, properties) | Card renders |
| 7.3 ✅ | `Tokyo` | City fact card | Card renders |
| 7.4 ⚠️ | `solve x^2=4` | "لا يوجد صندوق ملخّص…" (no summary path) | Friendly message (summary boxes exist only for entities, not computations) |

## 8) Instant Calculators — الحاسبات الفورية (RAID array preset)

| # | Input (form) | Expected | Pass criteria |
|---|--------------|----------|---------------|
| 8.1 ✅ | RAID 6, disks = 4 | Pods: Input info (RAID6, 4 drives), Results: **total capacity 1 TB**, equation, parameters | Capacity + equation pods shown |
| 8.2 ✅ | RAID 0, disks = 4 | Higher usable capacity than RAID 6 (no parity) | Capacity changes vs 8.1 |
| 8.3 ✅ | RAID 1, disks = 2 | Mirrored → ~half capacity | Recompute reflects mirroring |
| 8.4 ✅ (edge) | RAID 6, disks = 2 | RAID 6 needs ≥4 drives → Wolfram notes minimum/▲ or adjusts | Result or a sensible note, no crash |

---

## Cross-cutting cases (apply to all services)

| # | Scenario | Expected |
|---|----------|----------|
| X.1 | Press run with an **empty** field | Nothing happens / prompt to enter a query (no request) |
| X.2 | **No internet** | Friendly "unexpected error / connection" message, no crash |
| X.3 | **Bad AppID** (set a wrong key) | "تم رفض الطلب — تحقّق من صحة الـ AppID" |
| X.4 | **Arabic** input on any text service | Graceful "couldn't interpret (e.g. Arabic)" message |
| X.5 | Rapid double-tap run | Button disables while loading; one request at a time |

> Automated equivalents of the happy/error paths live in `test/` (run
> `fvm flutter test`) — this doc is for manual / device verification.
