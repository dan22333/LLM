% World Models: Evaluation & Vertical Simulation
% Daniel Nurieli — venture brief
% November 2026

**Prepared for:** Daniel Nurieli & co-founder (ML researcher) — opportunity deep-dive
**Date:** November 2026
**Scope:** Two startup bets built *around* the world-model wave rather than inside the base-model arms race: (A) a hosted evaluation / red-teaming product for anyone shipping a world / robotics / AV model, and (B) a vertical robotics simulator whose moat is proprietary, locked-up interaction data in one narrow embodiment.
**Status:** Working document — decision aid, not investment diligence. Every number is labelled and sourced; verify before it goes in a pitch.

---

## TL;DR — the whole document in one minute

World models — AI systems that *simulate* an environment (predict the next frame, obey physics, respond to actions) — had their commercial coming-out in 2025–26: NVIDIA Cosmos, Google Genie 3, Fei-Fei Li's World Labs (Marble, GA Nov 2025), Decart's Oasis, Wayve GAIA-2. That creates two very different company-shaped openings, and they sit at opposite ends of the risk spectrum:

- **Idea A — world-model evaluation as a service ("PhyWorldBench-as-a-service").** Every vendor above grades its own model with its own metrics; the *independent, continuously-updated, CI-integrated* scorer that tells an AV or humanoid team "your model's physics drifts after 18 seconds and ignores 12% of your commanded actions" **does not exist as a product.** The benchmarks exist (PhyWorldBench, WorldProbe, WorldOdysseyBench + a dozen more) but they are static academic artifacts. Software-only, no robots, fast to pilot. **This is the sharper near-term wedge.**
- **Idea B — vertical robotics sim on proprietary data.** Pick one narrow embodiment (warehouse picking, orchard robots, one surgical tool) and build the best *corner-case* world model for it, trained on data you own and competitors can't get. Bigger prize, heavier lift: you need a data-acquisition flywheel, not just code. The moat is the data, not the simulator.

**The through-line.** In both bets you are *not* training a frontier world model — that is the $1B+ race (World Labs raised $1B; Skild $1.4B at >$14B; Physical Intelligence ~$5.6B→>$11B). You are selling the **trust-and-control layer** (Idea A) or **owning one vertical's data** (Idea B). Same move as the bio brief: when the base model commoditizes, value migrates to validation and proprietary data. **[strong]**

**Recommendation up front.** Start with **Idea A** — it signs a paying pilot without you owning a single robot, and the whitespace is real as of Nov 2026. Treat **Idea B** as the higher-ceiling second act, entered only once you've picked an embodiment where you can actually lock up data. Full reasoning in §7.

---

## How to read this

Each idea below opens with its own **TL;DR box** — the opportunity, why now, the value to a buyer (with a concrete before/after), the moat, the first customer, and the honest risk — so you can evaluate either bet standalone. Then each is fleshed out: the market, who's already near it, what you'd actually sell, and how it's defended. Terms are explained in plain English the first time they appear. Claims are labelled **[strong]** (lean on it) / **[softer]** (directional, verify). A closing section picks between the two.

> **One definition to anchor everything.** A **world model** is a model that learns the *dynamics* of an environment — given the current state and an action, it predicts the next state (usually as video/latent frames). A good one is *physically consistent* (objects don't pass through walls), *temporally stable* (it doesn't "drift" into nonsense over time), and *action-faithful* (when you command "turn left," it turns left). Those three properties — consistency, drift, action-faithfulness — are exactly what Idea A scores and what Idea B must nail for one vertical.

---

# Idea A — World-model evaluation & red-teaming SaaS

> ## TL;DR — Idea A in 60 seconds
>
> **The opportunity.** A hosted, continuously-updated product that scores *any* world / robotics / AV model on **physical consistency, temporal drift, and action-faithfulness** — plus adversarial "red-team" probes that try to break it — and wires those scores into the customer's CI so every model version gets a regression report. The academic benchmarks already define *how* to measure this; nobody has turned it into a commercial, CI-integrated, drift-tracking service. **You start where academia stopped.**
>
> **Why now.** (1) World models went commercial in 2025–26 (Cosmos, Genie 3, Marble, Oasis, GAIA-2) — there are now *buyers* with models to grade. (2) The benchmarks matured in the last 18 months — PhyWorldBench (Jul 2025), WorldProbe (Oct 2026), WorldOdysseyBench (Jun 2026) — but all are static, open, single-shot academic artifacts, not products. (3) The documented universal failure mode is **long-horizon drift** (Genie holds "a few minutes"; Decart's Oasis degrades; benchmarks report ~15% score decay short→long horizon) — a moving target that *demands* continuous, not one-off, evaluation. **[strong]**
>
> **The value to a buyer — concrete.** A mid-tier AV or humanoid company ships a new world-model checkpoint to generate training scenarios or to eval its robot policy. *Today* it trusts the model on vibes + a few cherry-picked clips, and discovers the model hallucinates physics in a corner case only after a policy trained on it fails on hardware (an expensive, slow, sometimes safety-relevant discovery). *With your product:* every checkpoint gets an automated scorecard — "physics-consistency 0.81 (−0.04 vs last build), action-faithfulness 94%, drift onset ~18s, 3 new red-team failures in pedestrian scenes" — gating the release like a test suite. It converts "we think the sim is good" into **defensible, versioned evidence** a safety team and a regulator can read.
>
> **The moat.** Not the metrics (those are published). The moat is (1) a **continuously-expanding private probe/scenario library** the customer can't replicate, (2) **CI integration + longitudinal drift history** that makes you the system of record (switching cost compounds every build), and (3) **third-party independence** — a vendor grading its own model has a conflict; you don't. **[strong on independence & lock-in; softer on how fast probes commoditize.]**
>
> **First customer.** A mid-tier AV or humanoid-robot company *without* a DeepMind-scale internal eval team — the ones who need defensible eval but can't build it. **Risk:** the regulatory hook for *generative world models* specifically isn't codified yet (today's AV rules target scenario simulation), and big labs eval in-house — so you must win on breadth + independence + CI, not on being the only ones who can measure.

## A.1 The opportunity, precisely

World models are now shipped by at least a dozen serious teams, and each one grades itself. That is the gap. Concretely, the people who need to *trust* a world model fall into three buyer pools:

- **AV / ADAS teams** using world models to generate training scenarios and to run closed-loop policy evaluation (Wayve, Waabi, and the long tail of OEMs and AV startups that license Cosmos).
- **Humanoid / manipulation robot teams** using world models to evaluate policies cheaply before hardware (1X's "Redwood" world model is explicitly this; Figure, Agility, Skild are Cosmos adopters).
- **Generative world/video platforms** (World Labs, Decart, Runway, Luma) who need to prove physical realism to *their* enterprise customers.

What they all lack is an **independent, standing scorer**. The benchmarks that define the measurement exist and are good — but a benchmark is a frozen PDF + dataset; a *product* is a hosted service that ingests your model, runs an ever-growing probe suite, tracks drift across versions, and fails your build in CI when a metric regresses. The distance between those two things is the company.

### The measurement landscape (proof the "how" is solved — the "product" isn't)

| Benchmark | What it measures | Origin / date |
|---|---|---|
| **PhyWorldBench** | Physical realism of text-to-video across 12 models / 12,600 videos; incl. an "Anti-Physics" category (prompts that *should* violate physics). | arXiv:2507.13428, Jul 2025 (ICLR 2026) |
| **WorldProbe** | Closed-loop long-horizon spatial exploration; an agent drives the camera online; up to 180s of probing; visual quality, memory, evolution fidelity. | arXiv:2610.39721, Oct 2026 |
| **WorldOdysseyBench** | Long-horizon stability of *interactive* (keyboard-controlled) world models; keystroke-level action-following, visual drift, memory. Reports ~14.6% mean score decay short→long. | Alibaba AMAP, arXiv:2606.31672, Jun 2026 |
| **Physics-IQ** | Predicts continuation from real initial frames vs ground truth; solids, fluids, optics, thermo, magnetism. | arXiv:2606.18943 |
| **WorldScore / WorldModelBench / VideoPhy-2 / PhyGenBench** | Unified world-gen quality; "judging video gen as world models"; action-centric physical commonsense; 27 physical laws across 4 domains. | ICCV/NeurIPS/ICML 2025 |

The field is *exploding* with academic benchmarks (WorldFailBench, WorldSimProbe, WorldArena, WorldExam all landed in 2026). That is the tell: lots of people agree this needs measuring, **and all of them stopped at a paper.** No commercial, continuously-updated, CI-integrated eval product surfaced in a Nov-2026 web sweep. **[strong — but "absence over web search" ≠ proof none exists in stealth.]**

## A.2 What you'd actually sell — the before/after

**Before (status quo at a mid-tier AV/robot team).** The team fine-tunes or licenses a world model, eyeballs a handful of generated clips, ships it into the training/eval pipeline. Physical glitches (a car clipping through a barrier, a commanded left-turn the model renders as straight) are found *downstream* — when a policy trained in the sim underperforms on real hardware, or when a reviewer spots it by luck. There is no version-over-version record, no number to show a safety officer, no systematic search for failure modes.

**With the product.** The model (or an API to it) is registered once. On every new checkpoint, your service:
1. Runs the **consistency / drift / action-faithfulness** suite and returns a scorecard with deltas vs the prior build.
2. Runs **red-team probes** — adversarially generated scenarios designed to elicit physics violations (the "Anti-Physics" and long-horizon-drift ideas, operationalized and kept private/fresh).
3. **Gates CI** — fails the build or flags a regression if a metric drops below a threshold, exactly like a unit-test suite.
4. Keeps a **longitudinal history** — "drift onset moved from 25s to 18s since v4; here's the scene class that regressed."

> **The core value in one line.** You convert "we believe our world model is physically sound" into **versioned, independent, auditable evidence** — the artifact a safety case, an enterprise customer, or eventually a regulator wants to see. A model vendor grading itself can't credibly produce that; a third party can. **[strong]**

## A.3 The moat, laddered

Metrics are public, so the defensibility is *not* in knowing how to score. It's in these, strongest last:

> **Moat ladder (weakest → strongest):** published metrics anyone can run → a curated, *continuously-expanded private probe library* → **CI integration + longitudinal drift history** (you become the system of record; switching means losing your regression baseline) → **cross-customer failure taxonomy** (you've seen how 20 world models break; no single customer has) → **third-party attestation standing** (independence + accumulated trust that a regulator or enterprise buyer recognizes).

The first rung is a weekend of work for a competitor. The last three compound: every customer build adds to your probe library and failure taxonomy, and the longitudinal history is the thing they can't take with them if they leave.

## A.4 Why now, and the honest risk

**Why now.** Buyers exist for the first time (world models went commercial in the last 18 months), the measurement science matured in parallel, and the dominant failure mode (drift) is inherently *continuous* — a one-time benchmark can't catch a regression three checkpoints later, which is precisely the wedge that turns a benchmark into a subscription.

**The risk, stated plainly.** (1) **No hard regulatory deadline yet** for *generative world models* — NHTSA's safety-case framework, UNECE's ADS rules, and ISO 34502 all target *scenario-based AV simulation*, not generative world models, so the compliance *pull* is adjacent and emerging, not codified. (2) **Big labs eval in-house** — DeepMind/NVIDIA/Tesla won't buy; your market is explicitly the mid-tier without an eval team. (3) **Probe commoditization** — you must out-run open benchmarks by keeping your private suite fresh and your CI/longitudinal lock-in sticky. Net: this is a real whitespace with a *soft* regulatory tailwind — win on breadth, independence, and integration, and watch the AV-sim rulemaking (it's the most likely source of a future hard deadline). **[softer on timing; strong on the gap existing today.]**

---

# Idea B — Vertical robotics sim on proprietary data

> ## TL;DR — Idea B in 60 seconds
>
> **The opportunity.** Instead of a general-purpose simulator, pick **one narrow embodiment** — warehouse picking, orchard harvesting, or one specific surgical tool — and build the **best corner-case world model on Earth for that one task**, trained on real interaction data you acquire and lock up. You are not competing with NVIDIA's Isaac Sim on breadth; you are beating everyone on the *long tail* of one domain, because you own the data that encodes that tail.
>
> **Why now.** (1) The robot-foundation-model wave made *real-world interaction data* the explicit moat — Generalist AI trained GEN-0 on **270,000 hours** of real manipulation; Physical Intelligence, Skild raised billions on data + policy, not sim. (2) NVIDIA Cosmos is deliberately positioning generic synthetic data as a *shared commodity layer* — which means the defensible edge is exactly what Cosmos *can't* give you: proprietary data from one real embodiment. (3) The sim-to-real gap remains the acknowledged bottleneck, and it's *worst* in the corner cases — the rare, messy, high-value failures a generic sim never saw. **[strong on the data-moat thesis; softer on which embodiment wins.]**
>
> **The value to a buyer — concrete.** A warehouse-robotics company's picker fails on the 2% of SKUs that are deformable, reflective, or tangled — the exact items a generic simulator renders wrong, so policies trained in it never learn them, so they fail on the floor (and a 2% miss rate on millions of picks is the whole P&L). *With your product:* a simulator tuned on *real failure data* from that embodiment reproduces those corner cases faithfully, so the customer can train and *validate* against them before deployment — turning a long-tail failure rate into a line-item improvement. You sell **fewer floor failures**, not "a simulator."
>
> **The moat.** The **data**, full stop — not the simulator code (Isaac/MuJoCo/Genesis are open). Specifically: a proprietary corpus of real interaction + *failure* data for one embodiment, plus a closed loop where every customer deployment feeds more corner cases back to you. This is the hardest moat to build and the hardest to copy. **[strong on durability; the lift is the catch.]**
>
> **First customer.** A vertical robotics operator in your chosen embodiment who already feels the corner-case failure rate as lost revenue (warehouse 3PL, large orchard operator, a surgical-robot OEM). **Risk:** narrow TAM per vertical; you need a genuine data-acquisition flywheel (not just code), and the incumbents who already *own* the robots (Intuitive in surgery, Symbotic/Covariant in warehouse) sit on deeper data than you can easily get.

## B.1 The opportunity, precisely

The robot-foundation-model gold rush has settled one thing: **the scarce asset is real-world interaction data, not the simulator.** The simulators are open and converging — NVIDIA open-sourced Isaac Sim 5.0 / Isaac Lab 2.2 (SIGGRAPH, Aug 2025) with MuJoCo↔OpenUSD interoperability; MuJoCo is the control-accuracy standard; Genesis claims ~430K env-steps/sec. Anyone can run them. What nobody can download is *your orchard's* real harvest-failure data, or *your warehouse's* deformable-SKU tangles.

So the bet is deliberately *narrow*: **don't build a better general simulator — build the only simulator that gets one embodiment's corner cases right, because you own the data that defines them.** Generic sim handles the easy 98%; the value is in the 2% long tail, and that tail is embodiment-specific and data-gated.

### Where the data moats already are (pick a lane the incumbent underserves)

| Embodiment | Who owns data today | The opening for you |
|---|---|---|
| **Warehouse picking** | Covariant (RFM-1; Amazon license is *non-exclusive* — Covariant kept other-customer rights), Symbotic ($2.25B FY25 rev, Walmart), Dexterity, Ambi Robotics ("millions of picks"). | The incumbents serve the biggest accounts; a corner-case sim for *deformable/reflective/tangled* SKUs sold to mid-size 3PLs the giants don't prioritize. |
| **Orchard / agriculture** | Carbon Robotics (LaserWeeder, $177M total, secretive new farm robot), Verdant (~$58M), Tortuga (strawberries/grapes). *Cautionary:* Monarch Tractor reportedly sold its core tech to Caterpillar and wound down despite a $133M round. | Highly seasonal, highly variable (lighting, occlusion, crop state) — a corner-case-rich domain where a tuned sim has real value and the field is less consolidated. |
| **Surgical (one tool)** | Intuitive Surgical — the deepest moat anywhere: 11,395 da Vinci + 1,041 Ion systems, **14M+ annotated procedure videos**, da Vinci 5 captures video + kinematics + force + EMR. CMR Surgical countering with portability + "open data" + an NVIDIA partnership. | Hardest to crack (Intuitive's data is unmatched) — only viable via a partnership with a challenger OEM (e.g. CMR) that *wants* to build a data moat it doesn't yet have. |

## B.2 What you'd actually sell — the before/after

**Before.** A warehouse-robotics operator trains its picking policy in a generic simulator. The sim renders rigid boxes beautifully and deformable/reflective/tangled items poorly — so the policy is strong on the easy 98% and brittle on the 2% that actually jams the line. Those failures are discovered on the floor, cost real throughput, and there's no faithful sim to reproduce and fix them in.

**With the product.** A simulator *tuned on real failure data* from that exact embodiment reproduces the corner cases — the specific deformations, reflections, and tangles that break the policy — so the customer trains and validates against them *before* deployment, and every new floor failure feeds back to sharpen the sim. The sale is **measurably fewer floor failures on the long-tail items**, a number the operator already tracks in lost throughput.

> **The through-line.** A generic sim gives you the average case for free. The product is the *corner case* — faithfully reproduced for one embodiment because you own the failure data that defines it. The open simulator is the input; the data-tuned long-tail fidelity is the moat. **[strong on the logic; the hard part is acquiring the first tranche of data before you have customers.]**

## B.3 The moat, laddered

> **Moat ladder (weakest → strongest):** open simulator + public assets → a sim *tuned* for one embodiment → tuned on a proprietary corpus of that embodiment's *real* interaction data → tuned on its *failure* data specifically (the rare corner cases) → a closed loop where every customer deployment streams new failures back, so your corner-case fidelity compounds and no entrant can catch up without the same deployed base.

The catch, stated honestly: the strong rungs require a **data-acquisition flywheel**, and you need the *first* tranche before you have customers producing it — via a design-partner operator who gives you data access in exchange for the tuned sim, or a challenger OEM (CMR-type) who wants a moat it lacks. This is why Idea B is the heavier lift and the second act.

## B.4 Why now, and the honest risk

**Why now.** Billions of dollars just validated that *data*, not sim, is the robot moat (Generalist's 270K hours; Skild $1.4B; Physical Intelligence ~$5.6B→>$11B), and NVIDIA is actively commoditizing *generic* synthetic data — which pushes all the defensible value into *proprietary, embodiment-specific* data, exactly your thesis.

**The risk.** (1) **Narrow TAM per vertical** — one embodiment may be too small; you may need a repeatable playbook to go embodiment-by-embodiment. (2) **Incumbents own more data** — Intuitive, Symbotic, Covariant already sit on deeper corpora; you must pick a lane they *underserve* or partner with a challenger. (3) **Flywheel cold-start** — no data, no sim fidelity, no customers, no data; you must break that loop with a design partner. Choose the embodiment where you can realistically get the first data, not the one with the biggest TAM on paper. **[softer — embodiment choice is the whole game.]**

---

# §7 — Which bet, and why

| | **Idea A — Eval SaaS** | **Idea B — Vertical sim** |
|---|---|---|
| **Capital to first pilot** | Low — software only, no hardware, no data to acquire | High — needs a proprietary data tranche before the product is good |
| **Whitespace today** | Strong — no commercial CI-integrated world-model eval product found (Nov 2026) | Medium — simulators open; the moat (data) is contested by funded incumbents |
| **Moat** | Lock-in + independence + cross-customer failure taxonomy (compounds, but softer early) | Proprietary embodiment data (hardest to build *and* to copy — strongest if achieved) |
| **Speed to revenue** | Faster — a paid pilot needs only the customer's model + your suite | Slower — gated on a design partner and a data flywheel |
| **Ceiling** | Medium-high — a horizontal tooling/attestation layer across all world-model buyers | High — own one vertical's data and you own that vertical |
| **Main risk** | Soft regulatory pull; labs eval in-house; probe commoditization | Narrow TAM; data cold-start; data-richer incumbents |

**Recommendation.** **Lead with Idea A.** It signs a paying pilot without you owning a robot or a dataset, the whitespace is real as of Nov 2026, and the "drift is continuous → eval must be a subscription" logic is genuinely product-shaped rather than paper-shaped. Build it for the mid-tier AV/humanoid buyer who needs defensible eval and can't staff a DeepMind-scale team. **[strong, gated on §A.4's demand check with 5–8 such teams.]**

Treat **Idea B as the second act** — the higher-ceiling bet you earn the right to make once (a) Idea A has put you inside real robot/AV teams (a priceless source of embodiment choice and design partners) and (b) you've found the one embodiment where you can actually lock up data. Idea A can *feed* Idea B: the cross-customer failure taxonomy you build grading world models is exactly the knowledge you'd need to know which vertical's corner cases are worth owning. **[softer — a sequencing judgment, not a certainty.]**

**Next 30 / 60 / 90 days (for Idea A):**

1. **Validate demand (weeks 1–4).** Talk to 5–8 mid-tier AV / humanoid teams. One question: *"If an independent service scored every world-model checkpoint for physics-consistency, drift, and action-faithfulness and gated your CI, would you pay for it — and what would make it defensible enough to show your safety team?"* Kill or sharpen on the answers.
2. **Reproduce the frontier (weeks 2–6).** Stand up PhyWorldBench / WorldProbe / WorldOdysseyBench on 2–3 public world models (Cosmos, a Genie-class open model) and produce one real scorecard + one drift curve. That artifact *is* your pitch.
3. **Design the wedge metric (weeks 4–8).** Pick the one score buyers react to hardest (drift onset? action-faithfulness %?) and the red-team probe class that most reliably breaks models — that's your demo.
4. **Watch the rulemaking (ongoing).** Track NHTSA safety-case / UNECE ADS / ISO 34502 movement; the first hard deadline that names simulation validation is your tailwind — be the product that already exists when it lands.

**The honest caveat.** Idea A's whitespace is real but its regulatory tailwind is *soft* today — this is a "sell on engineering value + independence now, ride the compliance wave later" play, not a "deadline forces budget" play like the EU-AI-Act interpretability bet. If mid-tier teams won't pay for *better/independent eval today*, the thesis fails at step 1 — so run step 1 before building anything.

---

### Sources

**Benchmarks:** PhyWorldBench (arXiv:2507.13428) · WorldProbe (arXiv:2610.39721; github.com/Untitled-W/WorldProbe) · WorldOdysseyBench/WorldRoamBench (arXiv:2606.31672, Alibaba AMAP) · Physics-IQ (arXiv:2606.18943) · WorldScore (arXiv:2504.00983; haoyi-duan.github.io/WorldScore) · WorldModelBench (NeurIPS 2025 D&B) · VideoPhy-2 (arXiv:2503.06800) · PhyGenBench (ICML 2025) · WorldFailBench (arXiv:2610.33565) · WorldSimProbe (arXiv:2608.09298) · physical-consistency / red-team (arXiv:2606.22363; arXiv:2606.23892). **Commercial world models:** NVIDIA Cosmos / Cosmos 3 (nvidianews.nvidia.com) · Genie 3 (deepmind.google/blog/genie-3) · World Labs / Marble (techcrunch.com, Nov 12 2025) · Decart Oasis 3, $300M @ $4B (dealroom.co) · Wayve GAIA-2 (wayve.ai/thinking/gaia-2) · 1X Redwood world model (1x.tech) · Waabi World. **Regulation:** NHTSA AV framework / safety case (blog.pebblous.ai) · UNECE GRVA ADS (unece.org) · ISO 34502 / 21448 SOTIF. **AV-sim incumbents:** Applied Intuition $15B→~$30B (tsginvest.com) · Foretellix · Parallel Domain (cbinsights.com). **Robotics data moats:** Isaac Sim 5.0 / Isaac Lab (arXiv:2511.04831) · Covariant/Amazon, Symbotic $2.25B FY25 · Carbon Robotics $177M (geekwire.com) · Monarch→Caterpillar · Intuitive Surgical 14M+ videos (finance.yahoo.com) · CMR Surgical + NVIDIA (citeline.com) · Physical Intelligence ~$5.6B (valueaddvc.com) · Skild $1.4B (therobotreport.com) · Generalist GEN-0 270K hrs, $3B (finance.yahoo.com).

*All figures verified against November 2026 web sources; treat 2026 valuations, preprint benchmarks, and early-stage claims as directional. Flags to re-check before a pitch: WorldOdysseyBench vs WorldRoamBench final title; AV-sim market size (estimates span ~$1.2B–$5.2B); Applied Intuition's ~$30B round closing; Monarch Tractor's current status.*
