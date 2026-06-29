# Egyptian Curriculum Examples (الثانوية العامة)

> Ready-to-use examples per subject for the Wolfram demo app. **Type the query in
> English** (the engine doesn't understand Arabic). Each row gives the topic, the
> exact input, the best panel to use, and the **real result** (✓ = live-verified
> on 2026-06-28). Economic/live figures drift over time — treat them as "shape".
>
> Panel key: **Short** = Short Answers · **Full** = Full Results (shows steps/pods) ·
> **Simple** = rendered image · **Summary** = fact card · **LLM** = labeled text.

---

## ⚛️ الفيزياء — Physics

| الموضوع | Query (type this) | Panel | Result |
|---------|-------------------|-------|--------|
| الطاقة الحركية (Kinetic energy) | `kinetic energy of 2 kg at 3 m/s` | Short / Full | **9 joules** ✓ |
| قانون أوم (Ohm's law) | `10 volts / 5 ohms` | Short | **2 V/Ω = 2 amperes** ✓ |
| سرعة الإفلات (Escape velocity) | `escape velocity of Earth` | Short | **11180 m/s** ✓ |
| الموجات/البصريات (Wave frequency) | `frequency of 500 nm light` | Short | **600 THz** ✓ |
| تحويل الوحدات (Kinematics units) | `convert 100 km/h to m/s` | Short | **27.78 m/s** ✓ |
| الرسم البياني (Graphing) | `plot v = 9.8 t for t = 0 to 5` | Simple | velocity–time line graph (image) |

*Tip:* use **Full Results** for these to also see the formula + interpretation pods.

---

## 🧪 الكيمياء — Chemistry

| الموضوع | Query (type this) | Panel | Result |
|---------|-------------------|-------|--------|
| الكتلة المولية (Molar mass) | `molar mass of H2SO4` | Short | **98.07 g/mol** ✓ |
| وزن المعادلات (Balancing) | `balance Fe + O2 -> Fe2O3` | Full | **4 Fe + 3 O₂ ⟶ 2 Fe₂O₃** ✓ |
| التوزيع الإلكتروني (e⁻ config) | `electron configuration of iron` | Short | **1s² 2s² 2p⁶ 3s² 3p⁶ 4s² 3d⁶** ✓ |
| الأس الهيدروجيني (pH) | `pH of 0.01 M HCl` | Short | **2.00** ✓ |
| خواص العناصر (Element data) | `sodium` | Full / Summary | element card: symbol Na, mass 22.99, group 1, etc. ✓ |
| التركيب الجزيئي (Structure) | `caffeine` | Simple | molecular structure image |

---

## 🧬 الأحياء — Biology

| الموضوع | Query (type this) | Panel | Result |
|---------|-------------------|-------|--------|
| عدد الكروموسومات (Chromosomes) | `number of chromosomes in human` | Short | **46 chromosomes** ✓ |
| علم الوراثة (Genetics data) | `human chromosome 1` | Short / Full | "largest human chromosome…" ✓ |
| الفسيولوجيا (Physiology) | `resting heart rate of human` | Short | **60–100 bpm** ✓ |
| مؤشر كتلة الجسم (BMI) | `BMI 70 kg 1.75 m` | Short | **22.9** ✓ |
| التصنيف العلمي (Taxonomy) | `lion` | Full / Summary | **Panthera leo** + image + classification ✓ |
| الكيمياء الحيوية (Biochem) | `molar mass of glucose` | Short | **180.16 g/mol** ✓ |

---

## 📈 الاقتصاد — Economics

> Figures are live (observed 2026-06-28) and update over time.

| الموضوع | Query (type this) | Panel | Result |
|---------|-------------------|-------|--------|
| الناتج المحلي الإجمالي (GDP) | `GDP of Egypt` | Short / Summary | **$389.1 billion/yr** ✓ |
| نصيب الفرد (GDP per capita) | `GDP per capita Egypt` | Short | **$3338 /yr/person** ✓ |
| التضخم (Inflation) | `inflation rate of Egypt` | Short | **+28.27 %/yr** ✓ |
| البطالة (Unemployment) | `unemployment rate Egypt` | Short | **6.82 %** ✓ |
| النمو السكاني (Population growth) | `population growth rate Egypt` | Short | **1.59 %/yr** ✓ |
| الفائدة المركبة (Compound interest) | `compound interest 1000 at 5% for 3 years` | Full | finance formula (present/future value) ✓ |

*Tip:* `Egypt` in **Summary Boxes** gives a one-card economic snapshot (GDP, currency,
population, etc.) good for a quick classroom overview.

---

## 🎯 Challenge (complex) questions — one per subject

> More advanced, multi-step prompts. Use the **Full Results** panel (richest output).
> **Not pre-tested** — try them in the app.

| Subject | Complex question | Tests |
|---------|------------------|-------|
| ⚛️ Physics | `a projectile is launched at 30 m/s at an angle of 60 degrees, find the maximum height, time of flight, and range` | multi-output projectile kinematics |
| 🧪 Chemistry | `how many grams of oxygen are needed to completely burn 16 g of methane` | balancing + reaction stoichiometry (mole→mass) |
| 🧬 Biology | `compare heart rate, lifespan, and body temperature of an elephant and a mouse` | multi-entity, multi-attribute comparison |
| 📈 Economics | `compare GDP, inflation rate, and unemployment rate of Egypt and Saudi Arabia` | multi-country, multi-indicator comparison + charts |

---

## Notes for teachers/students
- **English only.** Arabic input returns a graceful "couldn't interpret" message —
  translate the question first (e.g. via the LLM panel concept, or type terse English).
- **Best panel by task:** quick number → *Short Answers*; full worked answer/steps →
  *Full Results*; a graph or structure → *Simple*; country/element/species snapshot →
  *Summary Boxes*; read-aloud → *Spoken*.
- A few phrasings (e.g. projectile range, simple-pendulum period) didn't return a
  clean short answer in testing — prefer explicit formula inputs like
  `kinetic energy of 2 kg at 3 m/s` which the engine handles reliably.
