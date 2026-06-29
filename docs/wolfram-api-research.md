# Wolfram|Alpha API Suite — Research Reference

> **Phase 1 deliverable.** Read-only research compiled from the official Wolfram|Alpha
> API documentation. Each non-obvious claim cites its source URL. Items that the docs
> do **not** state explicitly are flagged as **⚠️ Uncertain** rather than guessed.
>
> Primary hub: <https://products.wolframalpha.com/api>
> Compiled: 2026-06-25
>
> **Live-verified 2026-06-25** against a real AppID (kept secret — never committed).
> All eight services returned HTTP 200 with the response shapes below. Verification
> notes are marked **✅ Live-verified** inline.

---

## 0. Cross-cutting facts (apply to all services)

| Topic | Detail | Source |
|-------|--------|--------|
| **Authentication** | Every service uses an **AppID** passed as the `appid` URL query parameter (e.g. `appid=DEMO`). You register a Wolfram ID, sign in to the Developer Portal, click **"Get an AppID"**, and each application gets its own unique AppID. | Each service's "Getting Started" section, e.g. <https://products.wolframalpha.com/simple-api/documentation> |
| **Developer Portal** | AppIDs are created at <https://developer.wolframalpha.com> ("Get API Access" on the hub). | <https://products.wolframalpha.com/api> |
| **Free tier** | "Immediate free access for up to **2,000 non-commercial API calls per month**." | <https://products.wolframalpha.com/api> |
| **Commercial pricing** | **Quote-based / not publicly published.** The hub's "Pricing Information" link points to a contact form (`/contact-us/purchase`); docs only say "flexible commercial licensing with low monthly plans available." Custom solutions (startups, high volume, on-premise "Wolfram\|Alpha Appliance") are "Contact Us." **⚠️ No per-call dollar figures are published in the docs.** | <https://products.wolframalpha.com/api>, `/contact-us/purchase` |
| **Per-second rate limit** | **⚠️ Not stated** in any of the public documentation pages reviewed. Only the 2,000/month non-commercial quota is published. | — |
| **Transport** | All services are HTTP **GET**, REST-style. URLs documented with `http://` host `api.wolframalpha.com` (or `www.wolframalpha.com` for a few); HTTPS works and is recommended. | service docs |
| **URL encoding** | All query input must be URL-encoded (spaces → `%20` or `+`, `?` → `%3F`, etc.). | <https://products.wolframalpha.com/api/documentation> |
| **Restricted topics** | "Certain subjects may be restricted by default"; extra topic access requires contacting Wolfram. | all service docs |
| **Common AppID errors** | `Error 1` = invalid AppID; `Error 2` = missing AppID. | service docs |

---

## 1. Full Results API

- **Purpose:** Full programmatic access to *all* Wolfram|Alpha capabilities — every pod, plus disambiguation, drilldown, assumptions, and asynchronous result delivery. The most powerful and configurable API; the others are simplifications of it. (<https://products.wolframalpha.com/api/documentation>)
- **Endpoint / method:** `GET http://api.wolframalpha.com/v2/query`
- **Auth:** `appid` query param.
- **Response formats:** **XML** (default) or **JSON** via `output=json`. Individual pod content can be `plaintext`, `image`, `imagemap`, `mathml`, `minput`, `moutput`, `cell`, `sound`, `wav` (set via `format=`).

### Required parameters
| Param | Meaning |
|-------|---------|
| `input` | URL-encoded query string |
| `appid` | Your AppID |

### Key optional parameters (grouped)
| Group | Params (with defaults) |
|-------|------------------------|
| **Output** | `format` (default `plaintext,image`; values `image,imagemap,plaintext,minput,moutput,cell,mathml,sound,wav`), `output` (`xml` default, or `json`) |
| **Pod selection** | `includepodid`, `excludepodid` (cannot mix both), `podtitle` (supports `*` wildcard), `podindex` (e.g. `5,12,13`), `scanner` (e.g. `Numeric`, `Data`) |
| **Location** | `location` (e.g. `"Boston, MA"`), `latlong` (`40.42,-3.71`), `ip` — mutually evaluated in order location → latlong → ip; default = caller IP |
| **Size** | `width` (def 500), `maxwidth` (def 500), `plotwidth` (def 200), `mag` magnification (def 1.0) |
| **Timeouts** | `scantimeout` (3.0s), `podtimeout` (4.0s), `formattimeout` (8.0s), `parsetimeout` (5.0s), `totaltimeout` (20.0s) |
| **Async** | `async` (`true`/`false`/number of seconds; def `false`) — returns pods incrementally with re-fetchable URLs |
| **Interpretation** | `assumption` (disambiguation token), `podstate` (expand a pod, e.g. "More digits"), `reinterpret` (def false), `translation` (def false), `ignorecase` (def false), `units` (`metric`/`nonmetric`), `sig` (anti-misuse signature) |

- **Example request:**
  `http://api.wolframalpha.com/v2/query?appid=DEMO&input=population%20of%20france&output=json`
- **Response shape:** A `queryresult` element/object with `success`, `error`, `numpods`, and an array of `pods`. Each pod has a `title`, `id`, `scanner`, and one or more `subpods` (each with `plaintext` and/or an `img` `{src,width,height,alt}`). May also include `assumptions`, `warnings`, `sources`.
- **Gotchas:**
  - Cannot mix `includepodid` and `excludepodid`.
  - `podindex` is unstable — pod ordering changes over time; prefer pod IDs.
  - `width`/sizes are approximate.
  - `sound`/`wav` formats only return audio for queries whose natural output *is* audio (no TTS of text).
  - Some topics restricted by default.

---

## 2. LLM API

- **Purpose:** Results "built for use specifically with large language models and chat products" — a compact, token-economical, plain-text summary intended to be fed back into an LLM/tool-use loop. (<https://products.wolframalpha.com/llm-api/documentation>)
- **Endpoint / method:** `GET https://www.wolframalpha.com/api/v1/llm-api`
- **Auth:** `appid` query param **or** `Authorization: Bearer <AppID>` header. (<https://products.wolframalpha.com/llm-api/documentation>)
- **Response format:** **Plain text** organized into labeled sections — `Query:`, `Input interpretation:`, `Result:`, `Properties`, and **image URLs** plus a link to the full Wolfram|Alpha website result. Optimized for LLM consumption, not display. (Not JSON.)

### Parameters
| Param | Req? | Meaning / default |
|-------|------|-------------------|
| `input` | ✅ | URL-encoded query |
| `appid` | ✅ | AppID (or Bearer header) |
| `maxchars` | optional | Max characters in the response. **Default 6800.** |
| `units` | optional | `metric` / `imperial` |
| `assumption` | optional | Disambiguation token (same idea as Full Results) |
| `location` / `latlong` / `ip` / `timezone` / `countrycode` / `currency` / `languagecode` | optional | Localization context |
| `width` / `maxwidth` / `plotwidth` / `mag` | optional | Output/image sizing |
| `scantimeout` / `formattimeout` / `parsetimeout` / `totaltimeout` | optional | Timeout controls |

- **Example request:**
  `https://www.wolframalpha.com/api/v1/llm-api?input=10+densest+elemental+metals&appid=DEMO`
- **Response excerpt:** `Query: "10 densest elemental metals" | Input interpretation: 10 densest metallic elements | by mass density | Result: 1 | hassium | 41 g/cm^3 …`
- **Gotchas:**
  - Returns **HTTP 501** for input it can't interpret (misspelled / unintelligible).
  - For math, exponent notation should use Wolfram Language form (e.g. backtick/`6*10^14`) rather than `6e14`. (<https://products.wolframalpha.com/llm-api/documentation>)
  - Content may be truncated to honor `maxchars`.

---

## 3. Simple API

- **Purpose:** "Immediately get simple images of complete Wolfram|Alpha result pages." Built on the Full Results engine but returns a single rendered **image** of the whole result page — minimal coding. (<https://products.wolframalpha.com/simple-api/documentation>)
- **Endpoint / method:** `GET http://api.wolframalpha.com/v1/simple`
- **Auth:** `appid` query param.
- **Response format:** A single **static image**. **✅ Live-verified: `Content-Type: image/gif`** (a "What is 2+2?" query returned a 30,851-byte `image/gif`; `document.contentType` was `image/gif`). Render the raw image bytes directly.

### Parameters
| Param | Req? | Allowed / default |
|-------|------|-------------------|
| `appid` | ✅ | AppID |
| `i` | ✅ | URL-encoded query |
| `layout` | optional | `divider` (default) or `labelbar` |
| `background` | optional | HTML name / hex RGB / decimal RGB / `+alpha` / `transparent`/`clear`. Default `white` |
| `foreground` | optional | `black` (default) or `white` |
| `fontsize` | optional | points, default `14` (oversized text auto-hyphenates) |
| `width` | optional | pixels, default `500` |
| `units` | optional | `metric` / `imperial` (default location-based) |
| `timeout` | optional | seconds, default `5` |

- **Example request:**
  `http://api.wolframalpha.com/v1/simple?appid=DEMO&i=What+airplanes+are+flying+overhead%3F&layout=labelbar`
- **Gotchas:** No disambiguation / drilldown / async (single static image only). `HTTP 501` = uninterpretable/restricted input; `HTTP 400` = missing `i` parameter. Actual output dimensions may vary slightly from `width`.

---

## 4. Short Answers API

- **Purpose:** "Get short textual answers quickly" — a single plain-text line, ideal for bots, SMS, small screens. (<https://products.wolframalpha.com/short-answers-api/documentation>)
- **Endpoint / method:** `GET http://api.wolframalpha.com/v1/result`
- **Auth:** `appid` query param.
- **Response format:** **Plain text** (one short line). Taken directly from the Result pod.

### Parameters
| Param | Req? | Allowed / default |
|-------|------|-------------------|
| `appid` | ✅ | AppID |
| `i` | ✅ | URL-encoded query |
| `units` | optional | `metric` / `imperial` |
| `timeout` | optional | seconds, default `5` |

- **Example request:**
  `http://api.wolframalpha.com/v1/result?appid=DEMO&i=How+far+is+Los+Angeles+from+New+York%3F&units=metric`
  → `3966 kilometers`
- **Gotchas:** `HTTP 501` if input can't be interpreted **or no sufficiently short result exists**; `HTTP 400` if `i` is missing.

---

## 5. Spoken Results API

- **Purpose:** "Results optimized for conversational audio delivery" — phrased as a full sentence for text-to-speech (voice assistants, cars, watches). (<https://products.wolframalpha.com/spoken-results-api/documentation>)
- **Endpoint / method:** `GET http://api.wolframalpha.com/v1/spoken`
- **Auth:** `appid` query param.
- **Response format:** **Plain text in full-sentence form** suitable for a TTS engine. (Returns the sentence text, *not* an audio file — your app feeds it to TTS.)

### Parameters
| Param | Req? | Allowed / default |
|-------|------|-------------------|
| `appid` | ✅ | AppID |
| `i` | ✅ | URL-encoded query |
| `units` | optional | `metric` / `imperial` |
| `timeout` | optional | seconds, default `5` |

- **Example request:**
  `http://api.wolframalpha.com/v1/spoken?appid=DEMO&i=How+far+is+Los+Angeles+from+New+York%3F`
  → `"The distance from the center of New York City, New York to the center of Los Angeles, California is about 3966 kilometers"`
- **Gotchas:** `HTTP 501` (uninterpretable / no short result), `HTTP 400` (missing `i`), `Error 1` (invalid appid), `Error 2` (missing appid).

---

## 6. Fast Query Recognizer API

- **Purpose:** "Quickly classify queries and recognize ones that are likely to be handled by Wolfram|Alpha" — a fast triage step (runs typically <10 ms) so you can decide whether to make a full call. (<https://products.wolframalpha.com/query-recognizer/documentation>)
- **Endpoint / method:** `GET http://www.wolframalpha.com/queryrecognizer/query.jsp`
- **Auth:** `appid` query param.
- **Response format:** **XML** (default) or **JSON** via `output`.

### Parameters
| Param | Req? | Allowed / default |
|-------|------|-------------------|
| `appid` | ✅ | AppID |
| `mode` | ✅ | `Default` (unambiguous queries only; filters phone numbers, IPs, product codes) or `Voice` (fewer restrictions, optimized for spoken input) |
| `i` | ✅ | URL-encoded query |
| `output` | optional | `xml` (default) or `json` |

- **Example request:**
  `http://www.wolframalpha.com/queryrecognizer/query.jsp?appid=DEMO&mode=Default&i=France`
- **Response shape (XML):**
  ```xml
  <queryrecognizer version="0.2" ...>
    <query i="France" accepted="true" timing="2.18"
           domain="countries" resultsignificancescore="70">
      <summarybox path="countries/e/br/du/gh"/>
    </query>
  </queryrecognizer>
  ```
  Fields: `accepted` (bool), `timing` (ms), `domain` (category), `resultsignificancescore` (0–100 confidence), optional `summarybox path` (feeds the Summary Boxes API).
- **✅ Live-verified (JSON, `output=json`):** note that **`query` comes back as an array**, not an object:
  ```json
  {"version":"0.2","spellingCorrection":"on","buildnumber":"13495288",
   "query":[{"i":"France","accepted":"true","timing":"1.56","domain":"countries",
             "resultsignificancescore":"70",
             "summarybox":{"path":"countries/e/br/du/gh"}}]}
  ```
  So parse `result.query[0].summarybox.path`. (All fields are JSON **strings**, including the booleans/numbers.)
- **Gotchas:** `Default` mode rejects ambiguous input; `HTTP 400` without `i`. The returned `summarybox path` is the bridge to the Summary Boxes API.

---

## 7. Summary Boxes API

- **Purpose:** "Quickly deliver configurable, pre-generated summary boxes about specific entities, properties or computations" — pre-computed, fully styleable HTML boxes (runs typically <10 ms). (<https://products.wolframalpha.com/summary-boxes-api/documentation>)
- **Two-step flow:**
  1. **Get the path** from the Fast Query Recognizer: `GET http://www.wolframalpha.com/queryrecognizer/query.jsp?appid=…&mode=Default&i=…` → read `summarybox path`.
  2. **Fetch the box:** `GET http://www.wolframalpha.com/summaryboxes/v1/query`
- **Auth:** `appid` query param.
- **Response format:** **XHTML** fragment with semantic CSS classes (`wasb`, `wasb-prop`, `wasb-propval`, …) so you can style it. (The Query Recognizer step returns XML containing the `summarybox path`.)

### Parameters
| Endpoint | Param | Req? | Meaning |
|----------|-------|------|---------|
| queryrecognizer | `appid`, `mode`, `i` | ✅ | as in §6 (use to obtain `path`) |
| summaryboxes/v1/query | `appid` | ✅ | AppID |
| summaryboxes/v1/query | `path` | ✅ | Topic path from Query Recognizer, e.g. `countries/e/l5/vw/el` |

- **✅ Live-verified:** a real call returned a **~4.6 KB XHTML fragment whose root is `<div class="wasb">`**, containing `div`/`ul`/`li`/`span`/`a`/`img` with semantic classes: `wasb`, `wasb-title`, `wasb-thumb`, `wasb-thumbcol`, `wasb-maincol`, `wasb-propcol`, `wasb-prop`, `wasb-propval`, `wasb-nobullet`, `wasb-linkcol`, `wasb-coltitle`, `wasb-link`, `wasb-invlink`, `wasb-anno`, `wasb-linkmarker`, `wasb-complete`, `wasb-smallverticalspace`. **Styling is done by supplying your own CSS targeting these classes** — no separate style *query parameters* were observed. You inject the fragment into the DOM and style it.
- **Example request (real path from the recognizer):**
  `https://www.wolframalpha.com/summaryboxes/v1/query?appid=YOUR_APPID&path=countries/e/br/du/gh`
- **Gotchas:** Path must exist (else `404`); paths must come from the Query Recognizer first; subscription/access errors (`Error 13` = subscription expired) possible.

---

## 8. Instant Calculators API

- **Purpose:** "Web-deployable, form-based calculators across the full spectrum of Wolfram|Alpha domains" — generate an interactive form (fields/dropdowns) for a formula, let the user fill values, then compute. (<https://products.wolframalpha.com/instant-calculators-api/documentation>)
- **Two-step flow:**
  1. **Recognize the formula:** `GET http://www.wolframalpha.com/queryrecognizer/query.jsp?appid=…&mode=Default&i=<formula name>` → returns the `<formula>` with its `<variable>`/`<value>` definitions (used to build the form).
  2. **Compute:** `GET http://www.wolframalpha.com/api/v2/query` (the Full Results API) with `assumption` tokens carrying the user's input values.
- **Auth:** `appid` query param.
- **Response format:** **XML** (`<queryrecognizer>`, `<formula>`, `<variable>`, `<value>` for step 1; standard Full Results `<queryresult>`/`<pod>`/`<assumptions>` for step 2).

### Parameters
| Step | Param | Req? | Meaning |
|------|-------|------|---------|
| Recognize | `appid`, `mode`, `i` | ✅ | as §6; `i` = formula/calculator name |
| Compute | `appid`, `input` | ✅ | Full Results query |
| Compute | `assumption` (repeatable) | optional | Carries form values. Token prefixes: `FSelect_` (pick formula), `*FP.` (pulldown choice), `*F.` (text field value), `*FS-` (what to solve for), `*FVarOpt-` (include/exclude a variable) |

- **Example request (compute step):**
  `http://www.wolframalpha.com/api/v2/query?appid=DEMO&input=RAID+array&assumption=FSelect_**RAIDArray-&assumption=*FP.RAIDArray.RAIDLevel-_RAID6&assumption=*F.RAIDArray.disks-_4`
- **Gotchas:** Effectively a *pattern* over Query Recognizer + Full Results rather than a brand-new endpoint. Assumption-token syntax is fiddly and best discovered from step 1's response. `Error 1000` = missing `input`; standard AppID errors apply.

---

## 9. Master comparison table

| # | Service | Input type | Output type | Auth | Best for |
|---|---------|-----------|-------------|------|----------|
| 1 | **Full Results** | NL / math query | Structured pods → **XML / JSON** (text + images + audio) | AppID (`appid`) | Maximum power: full results, disambiguation, drilldown, async |
| 2 | **LLM** | NL query | **Plain text** (labeled) + image URLs | AppID (`appid`) or `Bearer` header | Feeding computation back into an LLM / chatbot tool loop |
| 3 | **Simple** | NL query (`i`) | **Image** (`image/gif`) of the full result page | AppID (`appid`) | Drop-in visual result with almost no parsing |
| 4 | **Short Answers** | NL query (`i`) | **Plain text** — one short line | AppID (`appid`) | Bots, SMS, tiny screens, quick facts |
| 5 | **Spoken Results** | NL query (`i`) | **Plain text** — full sentence for TTS | AppID (`appid`) | Voice assistants, screenless / audio UX |
| 6 | **Fast Query Recognizer** | NL query (`i`) | **XML / JSON** classification (accepted, domain, score, path) | AppID (`appid`) | Sub-10ms triage before a full call; search routing |
| 7 | **Summary Boxes** | Topic `path` (from #6) | **XHTML** summary box (semantic CSS classes) | AppID (`appid`) | Pre-generated entity/property summaries, fast & styleable |
| 8 | **Instant Calculators** | Formula name + form values | **XML** — form definition → computed pods | AppID (`appid`) | Embeddable form-based calculators across domains |

**Endpoints (GET):** 1 `api…/v2/query` · 2 `www…/api/v1/llm-api` · 3 `api…/v1/simple` · 4 `api…/v1/result` · 5 `api…/v1/spoken` · 6 `www…/queryrecognizer/query.jsp` · 7 `www…/summaryboxes/v1/query` · 8 `www…/queryrecognizer…` then `api…/v2/query`.
**Free tier for every row:** shares the **2,000 non-commercial calls/month** pool.

---

## 10. Open questions / uncertainties (not guessed)

**Still open:**
1. **Exact per-call commercial pricing** — not published; quote-based via contact form. (<https://products.wolframalpha.com/api>, `/contact-us/purchase`)
2. **Per-second / per-minute rate limits** — not stated in public docs; only the 2,000/month non-commercial quota is documented.
5. **Whether the 2,000/month quota is shared across all 8 APIs or per-AppID** — docs imply a single per-account/AppID quota; not explicitly broken down per service.

**Resolved by live testing (2026-06-25):**
3. ~~Simple API response MIME type~~ → **`image/gif`** (verified).
4. ~~Summary Boxes styling~~ → **XHTML `<div class="wasb">` fragment styled via your own CSS on `wasb-*` classes** (verified); no style query params.
- Bonus: **Query Recognizer JSON returns `query` as an array** with all-string field values (verified) — important for parsing.

---

## 11. Implications for the demo app (preview of Phase 2)

- **One AppID** drives all 8 services → store it once as a server-side secret (`WOLFRAM_APP_ID`), never in client code.
- **Mixed output types** require per-panel rendering: JSON/XML (Full Results, Query Recognizer, Instant Calculators), plain text (LLM, Short Answers, Spoken), image bytes (Simple), and HTML fragment (Summary Boxes).
- **Calls must be proxied server-side** — the AppID can't be exposed to the browser, and direct browser calls to `api.wolframalpha.com` would also hit CORS. A thin backend proxy is the natural design.
- **Two-step services** (Summary Boxes, Instant Calculators) need the Query Recognizer call chained first.
- **Audio:** Spoken Results returns *text for TTS*, not audio — the panel can optionally pipe it through the browser's `SpeechSynthesis` API to actually speak it.
