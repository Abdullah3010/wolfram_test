# Wolfram|Alpha API — Technical Evaluation for Faheem "Scan & Solve"

**Scope:** Evaluate the Wolfram|Alpha API as an integration backend for Faheem's
Scan & Solve feature, with **live** endpoint calls, per-subject worked examples, an
Arabic stress test, and an Egyptian K-12 (MOE) fit verdict.

| | |
|---|---|
| **Method** | Real HTTP calls (curl) + Claude-in-Chrome for product/pricing pages |
| **AppID** | live test key (kept out of this doc) |
| **Date run** | 2026-06-28 |
| **Endpoints exercised** | `/v2/query`, `/v1/result`, `/v1/simple`, `/api/v1/llm-api`, `/queryrecognizer` |
| **Rule** | Real outputs only. Failures reported verbatim. |

> ℹ️ **Deliverable format:** Markdown (chosen over Arabic RTL PDF for tabular density
> and portability). An Arabic RTL PDF (WeasyPrint + Tajawal) can be rendered from this
> file on request.

---

# 1. 📡 Live API Calls

## 1.1 — Full Results · `GET /v2/query`

```
input:    solve x^2 - 5x + 6 = 0
endpoint: https://api.wolframalpha.com/v2/query?output=json&format=plaintext&input=...
```

**Raw (top-level, verbatim fields):**
```
success: true | numpods: 6 | sbsallowed: true
```

**Parsed pods (raw plaintext):**
```
POD Input interpretation : solve x^2 - 5 x + 6 = 0
POD Results  (primary)   : x = 2
                           x = 3
        [state] Step-by-step solution => Result__Step-by-step solution
POD Root plot            : (image)
POD Number line          : (image)
POD Sum of roots         : 5
POD Product of roots     : 6
```

**Rendered answer:** **x = 2, x = 3**

---

## 1.2 — Short Answers · `GET /v1/result`

```
endpoint: https://api.wolframalpha.com/v1/result?i=...
```

| input | raw response | HTTP |
|-------|--------------|------|
| `derivative of x^3` | `3 x^2` | 200 |
| `capital of Egypt` | `Cairo, Egypt` | 200 |

**Rendered answer:** one plain-text line, no markup.

---

## 1.3 — LLM API · `GET /api/v1/llm-api`

```
input:    integrate x^2
endpoint: https://www.wolframalpha.com/api/v1/llm-api?maxchars=600&input=...
```

**Raw response (verbatim):**
```
Query:
"integrate x^2"

Indefinite integral:
integral x^2 dx = x^3/3 + constant

Plot of the integral:
image: https://public6.wolframalpha.com/files/PNG_n5xa0uuwzq.png
Wolfram Language code: Plot[x^3/3, {x, -1.3, 1.3}]

Wolfram|Alpha website result for "integrate x^2":
https://www.wolframalpha.com/input?i=integrate+x%5E2
```

**Rendered answer:** labeled plain text + image URL + Wolfram Language code. Ideal as
tool-output fed back into an LLM.

---

## 1.4 — Simple · `GET /v1/simple`

```
input:    plot sin(x) from -2pi to 2pi
endpoint: https://api.wolframalpha.com/v1/simple?i=...
```

**Raw response (headers):**
```
HTTP/2 200
content-type: image/gif
bytes: 26930
```

**Rendered answer:** a single GIF image of the full result page (rendered plot +
typeset math). No text payload — image only.

---

# 2. 📚 Per-Subject Worked Examples (executed)

## 2.1 — 🧮 Mathematics — step-by-step pods

**Probe:** does the API return step-by-step, or is it paywalled?
The `Results` pod advertised `sbsallowed: true` and a state:

```
podstate=Result__Step-by-step solution
podstate=Result__Show all steps
```

**Result — full worked solution returned (NOT paywalled on this key), verbatim:**
```
Solve for x:
x^2 - 5 x + 6 = 0
Hint: | Factor the left hand side.
(x - 3) (x - 2) = 0
Hint: | Find the roots of each term in the product separately.
x - 3 = 0 or x - 2 = 0
Hint: | Look at the first equation: Solve for x.
x = 3 or x - 2 = 0
Hint: | Look at the second equation: Solve for x.
Answer: |
 | x = 3 or x = 2
```

✅ **Verdict:** step-by-step works via two chained `podstate` calls. This is the single
strongest fit for Scan & Solve.

---

## 2.2 — ⚗️ Chemistry — stoichiometry/balancing + Arabic edge case

**English (works):**
```
input: balance C3H8 + O2 -> CO2 + H2O   →  success: true
Result: CH_3CH_2CH_3 + 5 O_2 ⟶ 3 CO_2 + 4 H_2O
        + Equilibrium constant, Rate of reaction pods
```

**Arabic-chem edge case (Arabic verb + Latin formulas):**
```
input: وازن المعادلة C3H8 + O2 -> CO2 + H2O
result: success: FALSE | numpods: 0      ← parse failure
```

🚨 **Key finding:** even though the *formulas* are Latin, the presence of the Arabic
verb (وازن = "balance") makes the whole query unparseable.
→ The **translate-in layer is mandatory** here: strip/translate the Arabic instruction
to `balance C3H8 + O2 -> CO2 + H2O` before sending.

---

## 2.3 — ⚛️ Physics — kinematics + unit handling

```
input: projectile launched at 30 m/s at 60 degrees   →  success: true
```

**Results pod (verbatim):**
```
travel time            | 5.299 seconds
maximum height         | 34.42 meters = 112.9 feet
horizontal distance    | 79.48 meters = 260.8 feet
Equations: h_max = (v_i^2 sin^2(α))/(2 g) ; x_range = (v_i^2 sin(2α))/g ; t = (2 v_i sin α)/g
```

**Unit conversion:** `100 km/h in mph` → `62.14 mph` (HTTP 200).

✅ **Verdict:** excellent unit handling — returns **metric and imperial side-by-side**,
plus the governing equations. Strong for physics.

---

## 2.4 — 🧬 Biology — factual/classification + coverage gap

**Classification (works, 11 pods):**
```
input: lion   →  Scientific name: Panthera leo
Taxonomy: Animalia > Chordata > Mammalia > Carnivora > Felidae > Panthera
Biological properties: lifespan 18 yr, length 300 cm, weight 130–190 kg
+ genus members, Wikipedia summary
```

**Coverage gap (conceptual biology — fails):**
```
input: function of mitochondria
result: success: FALSE | numpods: 0      ← no result
```

🚨 **Key finding:** Wolfram is a *data/computation* engine. It nails **classification
and quantitative facts** but returns **nothing** for conceptual/explanatory biology
("function of …", "explain …") — exactly the descriptive style of the MOE biology
syllabus.

---

# 3. 🌍 Arabic / Localization Stress Test

| # | Input | Path | Result | HTTP |
|---|-------|------|--------|------|
| A | `ما تكامل x تربيع` (Arabic NL) | `/v2/query` | `success:false` · **"Wolfram\|Alpha does not yet support Arabic or Persian."** | 200 |
| B | `عاصمة مصر` (Arabic NL) | `/v1/result` | `"Wolfram\|Alpha did not understand your input"` | **501** |
| C | `وازن المعادلة C3H8…` (Arabic + formula) | `/v2/query` | `success:false` · 0 pods | 200 |
| D | `2+2` (Latin) | `/v1/result` | `4` | 200 |
| E | `٢+٢` (Arabic-Indic digits) | `/v1/result` | `"…did not understand…"` | **501** |

### Direct vs. translate-in → Wolfram → translate-out

```
DIRECT (Arabic):     "ما تكامل x تربيع"  → 501 / no result          ❌
WRAPPED:             "ما تكامل x تربيع"
                       └─(translate-in)→ "integrate x^2"
                          └─Wolfram /api/v1/llm-api → "x^3/3 + constant"   ✅ (live)
                             └─(translate-out)→ "التكامل = x³/3 + ثابت"
```

The **Wolfram leg is live-verified**; the translate legs are the wrapper's job
(Azure OpenAI). 

### Where the wrapper is mandatory vs. optional

| Input shape | Wrapper needed? | Evidence |
|-------------|-----------------|----------|
| Arabic natural-language question | **Mandatory** | A, B → 501 / not supported |
| Arabic verb + Latin formula | **Mandatory** | C → parse failure |
| Arabic-Indic numerals (٠١٢…) | **Mandatory** | E → 501 |
| Pure Latin/symbolic math (`x^2-5x+6=0`) | Optional | works directly |
| Chemical formulas (`H2SO4`, `C3H8+O2`) | Optional | works directly |
| ASCII digits/operators (`2+2`) | Optional | D → works |

---

# 4. ⚠️ Limitations Actually Hit (during this testing)

| # | Limitation | Concrete evidence from this run |
|---|-----------|--------------------------------|
| L1 | **No Arabic support** (engine-level) | `languagemsg: "does not yet support Arabic or Persian"` |
| L2 | **Arabic-Indic numerals rejected** | `٢+٢` → 501 |
| L3 | **Mixed Arabic+formula breaks parsing** | `وازن … C3H8` → `success:false`, 0 pods |
| L4 | **Verbose prose fails to parse** | (earlier) `"a projectile is launched … find the maximum height, time of flight, and range"` → `success:false`, 0 pods; terse `projectile launched at 30 m/s at 60 degrees` → success |
| L5 | **Conceptual biology not covered** | `function of mitochondria` → 0 pods |
| L6 | **Simple API = image only** | `/v1/simple` returns `image/gif`, no text/disambiguation |
| L7 | **Short Answers can refuse** | returns 501 when no sufficiently short result exists |
| L8 | **No published per-second rate limit / no rate-limit headers** | `/v2/query` response exposed no `*-ratelimit-*` headers |
| L9 | **Commercial pricing not public** | site shows free tier only; paid = "Pricing Information" contact |
| L10 | **Phrasing-sensitive** | some natural inputs (e.g. `circular motion radius 2 m speed 5 m/s`) → 0 pods |

**Not a limitation (myth busted):** step-by-step was **not paywalled** on the test key
(§2.1 returned full worked steps).

**Auth/error behavior:** invalid AppID → `Invalid appid` / **HTTP 401** (clean, easy to handle).

---

# 5. ⚖️ Advantages vs. Disadvantages

| ✅ Advantages | ❌ Disadvantages |
|--------------|-----------------|
| Exact, deterministic computation (no hallucination) | English-only — Arabic needs a wrapper |
| Real step-by-step worked solutions (math) | Conceptual/explanatory questions return nothing |
| Metric **and** imperial units side-by-side | Phrasing-sensitive; prose word-problems fail |
| Plots, structures, typeset math as images | Simple API gives image only (no structured text) |
| Rich curated data (chemistry, taxonomy, geography, economics) | Weak for descriptive biology / essay-style syllabus |
| Multiple output shapes (JSON / text / image / LLM) | Pricing opaque beyond 2,000 free calls/month |
| Clean error semantics (401 / 501 / `success:false`) | No public rate-limit headers to plan against |

---

# 6. 🆚 Wolfram vs. LLM-only (Azure OpenAI) for math/science

| Dimension | Wolfram\|Alpha | LLM-only (Azure OpenAI) |
|-----------|---------------|--------------------------|
| Numeric/algebraic correctness | 🟢 Exact, deterministic | 🟡 Usually right, can hallucinate |
| Step-by-step solutions | 🟢 Structured, reliable | 🟢 Fluent, but may contain errors |
| Conceptual explanation (biology, theory) | 🔴 Not covered | 🟢 Strong |
| Arabic input/output | 🔴 Unsupported | 🟢 Native |
| Plots / diagrams / typeset math | 🟢 Yes (images) | 🔴 No (text only) |
| Real-world data (constants, taxonomy, GDP) | 🟢 Curated & current | 🟡 Stale / approximate |
| Determinism & auditability | 🟢 High | 🔴 Low (stochastic) |
| Latency | 🟢 ~1–3 s | 🟡 Variable |
| Cost model | 2,000 free/mo, then quote | Per-token |
| Failure mode | Returns nothing (safe) | Confidently wrong (risky) |

**Conclusion → hybrid, not either/or:** use the **LLM for language + reasoning +
translation**, and **Wolfram for exact computation, units, and verified steps**. Wolfram
becomes the "calculator of truth" the LLM calls; the LLM is the Arabic-speaking tutor.

---

# 7. 🇪🇬 Egyptian Student Fit — Verdict

**Setup reality:** MOE content is **Arabic-first, exam-style**. Wolfram cannot read
Arabic at all (§3), so **the translate-in/out wrapper is load-bearing for every
student-facing query** — without it, Wolfram is unusable for this audience.

### Value by subject

| Subject | Wolfram adds value? | What it covers / misses | Wrapper role |
|---------|--------------------|--------------------------|--------------|
| 🧮 Mathematics | **High** | Solve, derivative/integral, **step-by-step**, plots | Arabic in/out only |
| ⚛️ Physics | **High** | Formulas, kinematics, **units (metric+imperial)** | Arabic in/out; enforce terse phrasing |
| ⚗️ Chemistry | **Medium–High** | Balancing, molar mass, pH, element data | Mandatory (Arabic verbs break parse, §2.2) |
| 🧬 Biology | **Low** | Classification & quantitative facts only; **no conceptual coverage** (§2.4) | Wrapper can't fix missing content |

### Go / No-Go / Conditional (per subject)

| Subject | Recommendation | Condition |
|---------|----------------|-----------|
| 🧮 Mathematics | ✅ **GO** | Ship with translate wrapper + step-by-step chaining |
| ⚛️ Physics | ✅ **GO** | Wrapper + a "normalize to terse query" step (LLM rewrites prose → keywords) |
| ⚗️ Chemistry | 🟡 **CONDITIONAL** | Strong for computation/balancing; route conceptual chem to the LLM |
| 🧬 Biology | 🔴 **NO-GO (for Wolfram)** | Use **LLM-only** for MOE biology; Wolfram only for taxonomy/quantitative facts |

### Where the wrapper is load-bearing (summary)
- 🔴 **Mandatory:** translate-in for *all* Arabic NL; translate-out for *all* answers;
  prose→terse normalization (fixes L4/L10); Arabic-Indic→ASCII digit normalization (L2).
- 🟢 **Optional:** when the student input is already a clean Latin formula/expression.

---

# 8. 💰 Pricing & Rate Limits (from products.wolframalpha.com/api, live)

| Item | Finding |
|------|---------|
| Free tier | **"Immediate free access for up to 2,000 non-commercial API calls per month"** |
| Commercial pricing | Not published — "Standard API Pricing" → **"Pricing Information"** contact link |
| Per-second rate limit | **Not documented**; no `*-ratelimit-*` headers returned on `/v2/query` |
| Quota scope | Shared across services per AppID (not broken out per endpoint) |

> ⚠️ Capacity planning risk: with no published rate limits and a quote-based commercial
> tier, production volume for a student app must be sized via direct contact with Wolfram.

---

# 9. ✅ Bottom Line

- **Adopt Wolfram as the computation backend for Math & Physics** (GO), behind the
  Arabic translate-in/out + prose-normalization wrapper.
- **Use it conditionally for Chemistry** (computation yes, concepts no).
- **Do not use it for MOE Biology** — that's an LLM job.
- The **wrapper is not optional polish; it is the product** for an Arabic-first audience:
  every limitation that blocks the Egyptian use case (L1–L4, L10) is mitigated in the
  wrapper, not in Wolfram.

*All API outputs above are real and were executed on 2026-06-28; failed calls are
reported verbatim (`success:false` / HTTP 501 / "Invalid appid").*
