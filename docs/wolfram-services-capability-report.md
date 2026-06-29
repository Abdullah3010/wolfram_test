# Wolfram|Alpha Services — Capability Report (Non-Technical)

> **Audience:** product managers and educators — *not* developers.
> No code, no technical mechanics — just what each service *does* for a user.
>
> **How this was judged:** Each service's documentation and its example outputs
> were read in the browser, and the live services were exercised with real
> questions to see what actually comes back. Claims are based on observed
> behavior. Anything inferred rather than directly seen is **flagged as
> _(inferred)_**.
>
> Compiled: 2026-06-25

---

## ⚠️ One finding that applies to ALL eight services: Arabic is not supported

This was tested directly, not assumed. When given Arabic, the engine behind every
service replies that it cannot understand the input, and one service returned the
explicit message: **"Wolfram|Alpha does not yet support Arabic or Persian."**

What was tested and what happened:

| Input tried | Result |
|-------------|--------|
| "ما هي عاصمة فرنسا" (Arabic: *what is the capital of France*) | Not understood / rejected |
| "أوجد جذر 16" (Arabic words + a Western digit) | Not understood / rejected |
| "٢+٢" (Arabic-Indic numerals) | Not understood / rejected |
| "capital of France" (English, control) | ✅ Worked → *Paris* |
| "2+2" (Western digits, control) | ✅ Worked → *4* |

**Bottom line:** All eight services share the same underlying "brain," and that
brain understands English (plus a handful of European languages) but **not
Arabic** — neither Arabic words nor Arabic-Indic numerals (٠١٢٣…). Only purely
language-neutral math written in Western digits and symbols (e.g. `2+2`) works
regardless. Because this is an engine-level limit, the per-service answers to
"Can it accept Arabic input?" below are all **No**, with small differences only in
*how* each one fails. This is repeated under each service so the profiles stand
alone.

---

# Per-Service Profiles

---

## 1. Full Results — "The complete answer sheet"

**In one line:** Gives you everything Wolfram|Alpha knows about a question — the
full, rich result you'd see on the Wolfram|Alpha website, broken into labeled
sections.

### 1. ✅ What it CAN do
- Answer almost any factual or computational question and return a **complete set
  of result sections** ("did you mean," input interpretation, the main answer,
  alternate forms, related facts, plots, tables, and more).
- Solve and visualize math (equations, calculus, statistics), look up real-world
  data (countries, chemistry, weather, finance, nutrition, astronomy), do unit
  and currency conversions, and compute step-by-step where available.
- Offer **disambiguation** — when a word is ambiguous (e.g. "mercury": planet,
  element, or car?), it can present the choices and let the asker pick.
- Tailor answers to a location or unit system (metric vs. US units).

### 2. 🚫 What it can NOT do
- It is not a conversational chatbot — it answers one self-contained question at a
  time and does not "remember" previous questions.
- It does not write essays or opinions; it returns facts and computations.
- Coverage of some specialized/premium topics is limited unless extra access is
  granted.
- No Arabic (see below).

### 3. 🌍 Can it accept Arabic input?
**No.** Tested directly: an Arabic question returned no result and the engine's own
message, *"Wolfram|Alpha does not yet support Arabic or Persian."* English works;
language-neutral math in Western digits works.

### 4. 💬 Sample interactions
- *"Population of France"* → an interpreted heading, the current population figure,
  plus extra context like historical trend, rank, and related demographics.
- *"Plot sin(x) from -2π to 2π"* → the interpreted formula, a drawn graph of the
  wave, and an extra computed property (e.g. the curve's arc length).
- *"Caffeine vs. aspirin"* → side-by-side chemical and molecular comparison with
  structures and properties.

### 5. 🖼️ Can it generate images?
**Yes — the most of any service.** Produces graphs/plots, drawn diagrams,
chemical structures, number lines, and beautifully **typeset mathematics** (proper
fraction/integral notation), each delivered as its own picture inside the result.

---

## 2. LLM API — "Wolfram for chatbots"

**In one line:** A tidy, compact version of the answer designed to be read by an AI
assistant (like ChatGPT) and woven into a conversation.

### 1. ✅ What it CAN do
- Take the same broad question-answering power and return it as **clean, compact
  text** that an AI model can easily quote or reason over.
- Keep responses short on request (length is adjustable) so they fit inside an AI
  conversation.
- Include **links to relevant pictures** (plots, number lines, periodic-table
  views) so a chatbot can show them.
- Hand back the exact "computer-readable" form of a formula, which an AI can reuse.

### 2. 🚫 What it can NOT do
- It's a behind-the-scenes helper for an AI, **not a polished display for end
  users** — the raw text is plain and utilitarian.
- It doesn't hold a conversation by itself; the AI around it does that.
- No Arabic (see below).

### 3. 🌍 Can it accept Arabic input?
**No.** Tested directly: an Arabic question returned *"Wolfram|Alpha could not
understand…"*. English and language-neutral math work.

### 4. 💬 Sample interactions
- *"10 densest elemental metals"* → a short labeled summary naming the metals with
  their densities, plus a link to a periodic-table image.
- *"Integrate x²"* → the answer (x³/3 + constant) in words, plus a link to a plot
  of the result.
- *"Distance from Earth to the Moon"* → a one-line figure an assistant can drop
  straight into its reply.

### 5. 🖼️ Can it generate images?
**Indirectly — yes.** It doesn't show pictures itself, but it **supplies links to
the images** Wolfram generated (graphs, number lines, diagrams) so the surrounding
app/assistant can display them.

---

## 3. Simple API — "A snapshot of the whole answer"

**In one line:** Returns one ready-made picture of the complete answer page — no
assembly required.

### 1. ✅ What it CAN do
- Turn a plain question into a **single image that looks like the Wolfram|Alpha
  results page**, including the heading, the answer, plots, and typeset math all in
  one.
- Let you tweak the look (background color, text color, font size, width, layout
  style) so it fits a page or app.
- Great for dropping a rich answer into a website, slide, or worksheet with almost
  no effort.

### 2. 🚫 What it can NOT do
- The result is a **flat picture** — you can't click into it, expand sections, or
  copy the text out of it.
- No follow-up choices/disambiguation; it just renders the best single answer.
- No Arabic (see below).

### 3. 🌍 Can it accept Arabic input?
**No.** Same shared engine. An Arabic question yields an error rather than an image
_(inferred from the identical engine-level rejection seen in the other services;
the visual services return nothing usable for unsupported input)_.

### 4. 💬 Sample interactions
- *"What airplanes are flying overhead?"* → a tidy image listing nearby aircraft
  with details.
- *"Plot sin(x) from -2π to 2π"* → an image showing the interpreted formula, the
  drawn sine curve, and an extra computed property.
- *"High temperature today"* → an image card with today's forecast figure.

### 5. 🖼️ Can it generate images?
**Yes — by definition.** Its entire output *is* an image, and that image includes
plots, graphs, and typeset math when relevant.

---

## 4. Short Answers — "Just the answer, in one line"

**In one line:** Gives the single most important fact as one short sentence of
plain text.

### 1. ✅ What it CAN do
- Return a **brief, direct answer** to a factual or computational question — ideal
  for chatbots, text messages, smartwatches, or tiny screens.
- Strip away all the extra context and just say the result.

### 2. 🚫 What it can NOT do
- No detail, no explanation, no pictures — just the headline fact.
- If a question has no neatly short answer, it declines rather than rambling.
- No Arabic (see below).

### 3. 🌍 Can it accept Arabic input?
**No.** Tested directly: Arabic returned "did not understand your input"; the
English version of the same question worked.

### 4. 💬 Sample interactions
- *"How far is Los Angeles from New York?"* → "3966 kilometers."
- *"Capital of France"* → "Paris, Île-de-France, France."
- *"Square root of 144"* → "12."

### 5. 🖼️ Can it generate images?
**No.** Text only.

---

## 5. Spoken Results — "An answer you can read aloud"

**In one line:** Phrases the answer as a natural, full spoken sentence, built for
voice assistants.

### 1. ✅ What it CAN do
- Return the answer as a **complete, conversational sentence** that sounds right
  when spoken by a text-to-speech voice (e.g. in a car, on a speaker, or to a
  visually impaired user).
- Add the friendly framing a person expects to *hear* (not just a bare number).

### 2. 🚫 What it can NOT do
- It hands back **sentence text, not an audio file** — your device still does the
  actual talking.
- No detail, tables, or pictures — it's optimized for listening, so it stays brief.
- No Arabic (see below).

### 3. 🌍 Can it accept Arabic input?
**No.** Tested directly: Arabic returned "did not understand your input." (And even
if it understood, the spoken phrasing comes back in English.)

### 4. 💬 Sample interactions
- *"How far is Los Angeles from New York?"* → "The distance from the center of New
  York City to the center of Los Angeles is about 3966 kilometers."
- *"Distance from Earth to the Moon"* → "The distance from Earth to the Moon … is
  about 403,184 kilometers."
- *"How tall is Mount Everest?"* → a spoken sentence giving the height in a natural
  phrasing.

### 5. 🖼️ Can it generate images?
**No.** It produces speakable text only.

---

## 6. Fast Query Recognizer — "Can Wolfram even answer this?"

**In one line:** A super-fast gatekeeper that judges whether a question is the kind
Wolfram|Alpha can handle — *before* you ask for the full answer.

### 1. ✅ What it CAN do
- **Instantly classify** a question: is it likely answerable, what topic area does
  it fall into (e.g. "countries"), and how confident is the system?
- Help a search box or app **decide whether to show a Wolfram answer** alongside
  other results — without paying the cost of a full lookup.
- It runs in a tiny fraction of a second.

### 2. 🚫 What it can NOT do
- It does **not** give the actual answer — only a yes/no-ish verdict, a topic
  label, and a confidence score.
- It's a triage tool, not an information source on its own.
- No Arabic (see below).

### 3. 🌍 Can it accept Arabic input?
**No.** Tested directly: for Arabic it reported "not accepted" with a zero
confidence score — i.e. it correctly says "I can't handle this."

### 4. 💬 Sample interactions
- *"France"* → verdict: yes, can answer; topic: countries; high confidence.
- *"asdfghjkl"* (gibberish) → verdict: no, not answerable.
- *"عاصمة فرنسا"* (Arabic) → verdict: not accepted, zero confidence.

### 5. 🖼️ Can it generate images?
**No.** It returns a judgment, not content.

---

## 7. Summary Boxes — "A quick info card about a topic"

**In one line:** Delivers a compact, at-a-glance "fact card" about a known
entity — like a mini encyclopedia box with a picture and key facts.

### 1. ✅ What it CAN do
- Provide a **pre-built summary card** for a recognized subject (a country, an
  element, a person, etc.) with the most important properties, a small image, and
  links to explore further.
- Deliver it almost instantly because the card is prepared in advance.
- Let the look be **fully styled** to match your site/app's design.

### 2. 🚫 What it can NOT do
- It only works for **topics that have a prepared card** — it isn't a general
  question-answerer or calculator.
- You first have to identify the topic (via the recognizer above) before fetching
  its card.
- No Arabic (see below).

### 3. 🌍 Can it accept Arabic input?
**No.** Because finding the right card depends on the recognizer, and that step
rejects Arabic (tested), Arabic topics can't be looked up _(inferred from the
recognizer's confirmed Arabic rejection)_.

### 4. 💬 Sample interactions
- *"France"* → a card showing the flag/thumbnail, capital, population, currency,
  and links to dig deeper.
- *"Gold"* (element) → a card with the element's symbol, key physical properties,
  and an illustrative image.
- *"Albert Einstein"* → a card with birth/death, field, and notable facts
  _(inferred — same card format, not individually tested)_.

### 5. 🖼️ Can it generate images?
**Yes — a small one.** Each card includes a thumbnail/illustrative image (e.g. a
flag or element icon) alongside the text facts.

---

## 8. Instant Calculators — "Fill-in-the-blank calculators"

**In one line:** Turns Wolfram's formulas into **interactive forms** — the user
types values into fields and gets a computed result, like a built-in calculator
for any subject.

### 1. ✅ What it CAN do
- Offer **form-based calculators** across many domains (math, physics, chemistry,
  engineering, finance, health, and more): the user picks a formula, fills in the
  known values, and gets the answer.
- Let users change inputs and **recompute** to explore "what if" scenarios.
- Build on the full engine, so results can include the same rich output (figures,
  and where relevant, plots/typeset math).

### 2. 🚫 What it can NOT do
- It's organized around **predefined formulas/calculators**, not free-form
  questions — you work within the available calculator templates.
- Setting up the right formula and its options takes a couple of steps.
- No Arabic (see below).

### 3. 🌍 Can it accept Arabic input?
**No.** Identifying the formula relies on the same recognizer that rejects Arabic
(tested), so Arabic prompts won't find a calculator _(inferred from the confirmed
engine-level rejection)_.

### 4. 💬 Sample interactions
- *"RAID array"* → a calculator form to choose the RAID level and number of disks,
  returning usable capacity and fault tolerance.
- *"Body Mass Index"* → fields for height and weight that compute BMI and its
  category _(inferred — representative of the calculator format)_.
- *"Doppler shift"* → fields for source frequency and speed that compute the
  observed frequency _(inferred)_.

### 5. 🖼️ Can it generate images?
**Sometimes _(inferred)_.** The interface is an interactive form; the computed
results draw on the full engine, so they can include plots or typeset math when the
formula warrants it.

---

# Final Synthesis

## 1. 🖼️ Which services can generate images?

| Service | Image type produced | Example use |
|---------|---------------------|-------------|
| **Full Results** | Graphs/plots, drawn diagrams, chemical structures, number lines, typeset math — each as its own picture | A worksheet showing a function's graph plus its equation in proper notation |
| **Simple** | One combined picture of the entire answer page (includes any plots & typeset math) | Dropping a complete, formatted answer straight into a slide or web page |
| **LLM** | *Links* to images (plots, number lines, periodic tables) — not shown directly | A chatbot that adds "here's the graph" with a picture beneath its text answer |
| **Summary Boxes** | A small thumbnail/illustrative image inside a fact card (e.g. flag, element icon) | An encyclopedia-style info card in a sidebar |
| **Instant Calculators** | Result visuals (plots/typeset math) *when the formula warrants_ — _(inferred)_ | A physics calculator that also plots the resulting curve |
| Short Answers | — (none) | Text-only |
| Spoken Results | — (none) | Audio/voice-only |
| Fast Query Recognizer | — (none) | Verdict only |

**Strongest image generators:** Full Results and Simple (real, rich pictures);
LLM surfaces image links; Summary Boxes adds a small image.

## 2. 🎓 Which services can generate interactive learning content for students?

Interactive = the student **changes something and the result updates**. Static =
one question gives one fixed result.

| Service | Interactive? | What makes it (or doesn't) |
|---------|--------------|----------------------------|
| **Instant Calculators** | ✅ **Genuinely interactive** | The student fills in / changes values in a form and recomputes — perfect for "what if I double the speed?" exploration. This is the standout. |
| **Full Results** | ◐ **Semi / explorable** | Rich and explorable (it can expand sections, offer "did you mean" choices, show step-by-step), but each look is a fixed snapshot — a developer must wire up the back-and-forth to make it feel live. |
| **Summary Boxes** | ◐ **Lightly interactive** | The fact card includes links to drill deeper into related topics — clickable exploration, but not manipulable. |
| **Simple** | ✗ Static | A single picture; nothing to click or change. |
| **Short Answers / Spoken / LLM / Query Recognizer** | ✗ Static | One question → one fixed text/verdict (the LLM's interactivity comes from the AI around it, not the service itself). |

**Most interactive for learning:** Instant Calculators, with Full Results as a
strong "explorable" runner-up.

## 3. 💡 How would these services help students?

**By subject**
- **Math:** Plot functions and see them graphed (Full Results / Simple); solve
  equations, derivatives, integrals; check answers instantly (Short Answers);
  read step-by-step reasoning where available (Full Results).
- **Physics & Engineering:** Plug numbers into formula calculators — projectile
  motion, Ohm's law, Doppler shift (Instant Calculators); convert units; look up
  physical constants (Full Results / LLM).
- **Chemistry:** Explore elements and compounds with structures and properties,
  and the periodic table (Full Results image; Summary Boxes card; LLM image link).
- **Geography / Social studies:** Quick country/economy/population facts as cards
  or short answers (Summary Boxes / Short Answers / Full Results).
- **Biology / Health:** Nutrition facts, BMI-style calculators, anatomy and
  organism data (Instant Calculators / Full Results).

**By learning activity**
- **Homework help / answer-checking:** Short Answers and the LLM service give fast,
  direct results to confirm work.
- **Concept visualization:** Full Results and Simple turn abstract ideas into
  graphs, diagrams, and properly typeset math.
- **Self-testing & "what-if" exploration:** Instant Calculators let students change
  inputs and immediately see how outputs respond — building intuition.
- **Open-ended exploration:** Summary Boxes and Full Results invite students to
  follow related links and discover connected facts.
- **Accessibility & on-the-go:** Spoken Results reads answers aloud (great for
  audio learners or visually impaired students); Short Answers fits phones,
  watches, and chat.
- **Smart routing:** Fast Query Recognizer can quietly decide *when* a learning
  app should surface a Wolfram answer, keeping the experience snappy.

**Important caveat for an Arabic-speaking audience:** none of these services
understand Arabic today. Arabic-speaking students would need to phrase questions in
English (math written with Western digits and symbols works regardless of
language). This is a real, tested limitation to plan around — for example, by
adding an Arabic→English translation step in front of any student-facing tool.

---

## Confidence & honesty notes

- **Directly observed (high confidence):** Arabic rejection across services; Simple
  produces a single image with a real plotted graph and typeset math; LLM returns
  labeled text plus image links; Short Answers and Spoken return brief
  text/sentences; Query Recognizer returns accept/reject + topic + confidence;
  Summary Boxes returns a fact card with a small image; Full Results returns many
  rich sections including pictures.
- **Inferred (flagged in-text):** That Simple/Instant Calculators/Summary Boxes
  reject Arabic the same way (they share the engine/recognizer that was tested to
  reject Arabic); some specific Summary Box / calculator examples not individually
  run; whether every calculator includes a plot.
- **Not claimed:** Exact image file types, technical mechanics, and pricing are
  deliberately omitted — this report is about user-facing capability only.
