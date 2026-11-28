% Three Software Bets on the Robot-Model Stack
% Daniel Nurieli — venture brief
% November 2026

**Prepared for:** Daniel Nurieli & co-founder (ML researcher) — opportunity deep-dive
**Date:** November 2026
**Scope:** Three software/data businesses that sit *on top of* open robot foundation models (VLAs) — the data layer, the adaptation layer, and the operations layer. A companion to the bio-interpretability brief: same logic (own the layer above the commoditizing model), different industry.
**Status:** Working document — decision aid, not investment diligence. Verify every number before it goes in a pitch.

---

## TL;DR — the opportunity in one minute

**The pattern (same as the bio brief).** A wave of **robot foundation models** — VLAs, *vision-language-action models* that map a camera image + a language instruction straight to robot motion — went open in 2024–2025 (π0, OpenVLA, Octo, NVIDIA GR00T, Hugging Face SmolVLA). As with bio models, when the *brain* is open and improving fast, the model stops being the moat and value moves to the layers around it: the **data** that trains it, the **adaptation** that makes it reliable for a real task, and the **operations** software that runs it in the field. All three are buildable by a small software team with public models and code — **no robot factory required.**

**Why now.** (1) Open VLAs exist and fine-tune cheaply — SmolVLA adapts in **~4 GPU-hours on ~50 demonstrations**. (2) The field is **data-starved**: all open robot datasets combined are only ~5,000 hours against a "100,000-year data gap" vs. LLMs, and teleoperation data costs **$60–170 per usable hour** — so every tool that improves data efficiency is immediately ROI-positive. (3) A humanoid/robotics capital wave is funding the *buyers* of these tools (Physical Intelligence ~$5.6B+, Skild $14B, Figure $39B) while the pick-and-shovel software layers stay thin.

**The three bets, in one line each.**

- **① Teleop-data QA & curation — "the Scale AI for robot *actions*."** Score, verify, and *relabel* robot demonstration data before it trains a policy. The sharp insight: scoring is already commoditized, but *correcting* bad data (not just deleting it) recovered **+16 points of task success from the same demos** — and nobody has productized that loop.
- **② Vertical fine-tuning-as-a-service.** Take an open VLA, fine-tune it into a reliable policy for *one* vertical (recommended wedge: **life-sciences lab automation**), and sell the adapted skill to companies in that vertical who can't automate the task today.
- **③ Fleet-ops & RaaS-enablement software — "MDM for robots."** The horizontal operations layer for companies that deploy robots they *didn't* build: monitoring, remote teleop-intervention, uptime/SLA reporting across mixed-vendor fleets.

**The moat, in all three cases.** Not the open model and not the commoditized primitive (the scorer, the fine-tuning script, the dashboard). It is the **proprietary data and validated judgment** that accrues from being in the loop: corrected-data provenance (①), an exclusive vertical demonstration dataset (②), and intervention/operations data across fleets (③).

**If you make us pick one:** **① teleop-data QA & curation** is the sharpest fit for a two-person software team — purely software, built on free public datasets, a demoable ROI number from public artifacts, and a clearly-empty whitespace (the *correction* loop). Reasoning in §5.

---

## How to read this

Each of the three ideas is written to the exact four questions you asked:

1. **The idea** — what the product actually is, in plain English.
2. **Value + a concrete example** — a specific before/after a buyer feels, quantified where possible.
3. **Competition / who's in the space** — real companies, funding, and dates; where the whitespace is.
4. **Go-to-market + MVP** — first paying customers and a concrete first product a small team can ship.

Terms are explained the first time they appear; claims are labelled **[strong]** (multiple/primary sources) / **[softer]** (single source, inference, or forward-looking) so you know what to lean on. §5 compares the three and recommends.

---

## The shared frame: three layers of the robot-model stack

Like the bio stack, robotics is unbundling into layers, and the model in the middle is commoditizing:

- **The models (commoditizing fast).** Open VLAs you can build on without training your own:
  - **π0 / π0.5 / π0.6** (Physical Intelligence) — generalist VLA (vision-language backbone + a *flow-matching* action head that generates smooth motion), **open-sourced** and explicitly designed to be fine-tuned to new tasks. PI has raised **$1.1B+** and is reportedly raising at **~$20B** (Oct 2026).
  - **OpenVLA / Octo** — fully open manipulation models; 2025 recipes give **25–50× faster fine-tuning**.
  - **NVIDIA Isaac GR00T** (N1→N1.7) — released for commercial fine-tuning and deployment.
  - **Hugging Face SmolVLA-450M** — the key enabler for a *small* team: fine-tunes in **~4 hours on a single GPU with ~50 demonstrations**, runs on consumer hardware. Collapses a task policy from a research project to a consulting engagement. **[strong]**

- **The surrounding software/data layers (thin — *this is where you build*).** Data QA (①), vertical adaptation (②), fleet operations (③). All three are code-and-data businesses, not hardware businesses.

- **The buyers.** VLA labs, robotics startups, automakers' humanoid teams (data & adaptation tools); and warehouses, hospitals, labs, 3PLs deploying robots (operations tools).

> **The thesis in one line.** In robotics as in bio, don't race the model — own a software layer the model-users depend on. Your inputs are open models and public data; your moat is the proprietary data and validated judgment you accumulate by being in the loop.

---

## ① Teleop-data QA & curation — "the Scale AI for robot actions"

### The idea

A software layer (plus optional managed service) that ingests raw robot **demonstration data** — *teleoperation* trajectories (a human puppeteering the robot), egocentric/handheld video, and simulator rollouts — and **scores, flags, curates, relabels, and filters** it before it is used to train a VLA. The unit of data is a synchronized **episode**: RGB-D video + the robot's joint/end-effector states + the action sequence + the language instruction. The job is deciding which episodes — and which *timesteps within* an episode — help the policy versus poison it.

**Why it's a real pain.** VLAs learn by *imitation* — they faithfully copy whatever is in the data, mistakes included. The raw teleop firehose is noisy and unlabeled at capture:

- **Failed / sloppy executions** — dropped objects, missed grasps, collisions, operator over-correction. Google's SayCan kept only **12,000 of 276,000 rollouts.** **[strong]**
- **Jerky motion** — jitter, idle segments, inefficient paths; the robot learns to imitate operator tremor.
- **Inconsistent framing / sensor faults** — blur, bad lighting, camera dropout, timestamps drifting across streams.
- **Instruction–trajectory mismatch (the silent killer)** — the language label says one thing ("pick") while the arm did another ("place"). Execution looks clean, so surface QA never flags it, but the language→action mapping gets corrupted. **[strong]**

**The non-obvious, load-bearing insight.** Automated *scores* turn out to be weakly correlated with what actually helps a policy. In published tests, the correlation between a detector's ranking and downstream policy success was roughly **zero (Spearman −0.14)**; naïve "smoothness" scoring ranked *defective* demos as *better* and, when used to curate, *lowered* success (27% vs. 36% uncurated). **So scoring is a commoditized, partly-solved triage step — the valuable, unbuilt layer is the human-in-the-loop *verification and relabeling* loop that turns scores into correct keep / fix / drop decisions.** **[strong]**

### Value + a concrete example

**The quantified case** — a real-robot dataset with 30% of instruction labels corrupted (clean trajectories, *wrong language*):

- **Train on raw data:** 73.8% task success.
- **Filter out the flagged demos** (the blunt instrument): 78.8% — a modest +5 points, and you *throw away data you paid to collect.*
- **Correct / relabel the mismatches instead of deleting:** **90.0% — a +16.2-point swing from the same demonstrations, no new data collected.** **[strong]**

Curation beating collection shows up repeatedly: **CUPID** (CoRL 2025) matched state-of-the-art using only **~33% of the data** and improved a real Franka-arm policy by **38 points** by dropping brittle demos; a curated **236-hour** AgiBot subset *outperformed the ~2,000-hour Open X-Embodiment dataset by ~30%.* **[strong]**

**Why the economics bite.** Teleop data is expensive and scarce. Collection fell from **~$340/hr (early 2024) to <$136/hr (late 2025)**, but the fully-loaded cost per *accepted* trajectory-hour is still **$62–167**. All open-source robot datasets combined total only **~5,000 hours** against what Ken Goldberg calls a **"100,000-year data gap"** versus LLMs. When each usable hour costs that much and bad hours silently cap your policy's ceiling, a tool that recovers +16 points *or* lets you train on a third of the data is directly ROI-positive — you buy fewer hours, or get more from the ones you bought. **[strong]**

### Competition / who's in the space

- **Data *collection* (crowded, capital-intensive, mostly not curation).** **Scale AI** launched a robotics data program (Sep 2025), delivered **150,000+ hours in 2025**, and was valued at **$29B** in Meta's June 2025 deal. A long tail of funded collectors: **Encord** ($110M Series C, Feb 2026), XDOF ($70M), Mecka (~$68M), Micro1 ($35M), others. VLA labs (Physical Intelligence, Skild, Dyna) collect their own.
- **Data *curation / QA* (thin — the real competitive set).** **Voxel51 / FiftyOne** is the closest incumbent ($46M raised; launched a *Physical AI Workbench* Nov 2025 with episode playback and an open-source scorer). Tellingly, **they publicly argue "scores are triage, not gates" and admit the verification loop is "largely unclaimed"** — they own visualization + scoring but have *not* built the relabeling/decision workflow. **Pebblous** publishes the instruction-mismatch research but has no scaled product. The strongest methods (CUPID, SCIZOR, DataMIL, OpenGVL) are **academic papers and GitHub repos — nobody has packaged them into a queryable, human-in-the-loop product.** **[strong]**
- **The substrate.** Open datasets and formats are your free raw material and distribution: **Open X-Embodiment** (1.4M trajectories), **DROID** (76K trajectories), **AgiBot World** (1M+), and **LeRobot on Hugging Face** — now the de-facto format with **80,000+ datasets** by late 2026.

> **Whitespace [strong].** Everyone is *collecting* (well-funded) and the *scoring* primitives are commoditized and open-source. The **verification/relabeling loop** — scores stored alongside episodes, one click from a flag to synchronized playback, reversible tag-not-delete triage, and *correction* workflows (especially instruction-label fixing, which yields the biggest gains) — is explicitly described as nearly empty. That is the wedge.

### Go-to-market + MVP

**First paying customers (sharpest → broadest):** (1) **mid-tier VLA startups & academic-spinout labs** that hold hundreds–thousands of hours, can't afford to waste them, and lack Physical-Intelligence-scale data infra; (2) **automakers'/enterprises' humanoid teams** ingesting third-party teleop who need audit/QA before trusting it; (3) **the data-collection vendors themselves** (Scale, XDOF, Mecka) who need to *certify accepted-hour quality* to their buyers — sell them QA as a recurring certification layer.

**The wedge [strong]:** own the **instruction–trajectory correctness + relabeling loop**, because it's invisible to every action-only scorer competitors ship *and* it produces the single biggest documented gain (+16 points) without buying new data. Lead with *correction*, not *filtering*.

**Concrete 2-person MVP (no robots, built on free public data):**
1. **Input:** any LeRobot/HF dataset or RLDS/HDF5 (DROID, LIBERO, AgiBot subsets are free).
2. **Scorers:** reuse open methods (jerk/smoothness, actuator saturation, idle detection, blur, timestamp desync) — the commoditized part.
3. **The differentiator:** a **VLM-judge** that checks *does the trajectory actually match the instruction?* and *did the task succeed?* — surfacing the instruction-mismatch and silent-failure episodes nobody else catches.
4. **The product:** a web app where scores live *next to* synchronized video+action playback, one click flag→clip, with **tag / relabel / keep-drop** actions that emit a cleaned, versioned dataset + a provenance report ("removed 35% harmful demos, relabeled 12% of instructions → projected +X points").
5. **Deck proof point:** reproduce the public result — take a LIBERO/DROID slice, inject labeled corruptions, train a small OpenVLA policy on raw vs. curated, show the **73.8% → 90.0%**-style delta. An honest ROI number from public artifacts.

**Business model:** seat/usage SaaS for the workbench + per-accepted-hour certification for data vendors.
**Risk to name honestly [softer]:** Voxel51 is one release away (they have the playback + scoring and understand the gap), and HF/LeRobot could fold basic scoring into the hub for free. Defensibility must come from the **correction/relabeling IP + VLM-judge quality + vendor-certification distribution**, not from scoring, which is already commoditized.

---

## ② Vertical fine-tuning-as-a-service

### The idea

Take an open VLA and run a managed service that (a) collects **vertical-specific demonstration data**, (b) fine-tunes the model into a reliable policy for *one narrow vertical*, and (c) delivers that policy plus evaluation and monitoring to customers already in that vertical. You sell **adapted intelligence**, not a general robot.

**Why vertical beats general right now [strong].** Generalist robot models still miss production reliability bars; the commercial winners are narrow. Dyna's **DYNA-1** hit **99.4% success folding 850+ napkins over a 24-hour unattended run** *because* it was specialized. Chef Robotics' CEO is explicit that *"you can only get the data by deploying in the field"* and that a vertical data flywheel — not a general model — is the moat. A vertical focus lets you (1) bound the task so 95–99% reliability is achievable, (2) amortize one data-collection rig across many near-identical sites, and (3) sell a concrete ROI, not a demo.

### Which vertical is sharpest

| Criterion | Food prep | Electronics assembly | **Lab automation (wet labs)** |
|---|---|---|---|
| Environment structure | Medium (deformable foods) | High (fixtured, mm tolerances) | **High (standard labware, scripted protocols)** |
| Labor pain / willingness-to-pay | Severe (~80% turnover) | High but already automated | **Acute & measured (>80% of scientists pipette ≥1 hr/day; expensive PhD labor)** |
| Data availability | Hard (no sim/internet data) | Moderate but IP-sensitive | **Best (protocols already digitized)** |
| Competitive crowding | Chef Robotics' multi-year data lead | Skild already at Foxconn | **Thin — incumbents sell hardware, not VLA adaptation** |

**Recommendation: lab automation as the wedge, food prep as the fast-follow. [softer]** Lab automation uniquely combines a *structured, fixtured* environment (where a fine-tuned VLA can actually hit reliability), *expensive, clearly-measured* labor pain, and *pre-digitized* protocols that make data collection tractable — with buyers (biotech, pharma, CROs) who already purchase automation and run validation. The hard part of lab automation today is exactly the **"edge" manipulation liquid handlers *can't* do** — decapping odd tubes, loading instruments, handling non-standard labware — which is a perfect VLA-fit gap. Electronics assembly is the worst wedge (sub-mm force control; Skild already owns it at Foxconn); food prep is attractive on pain but Chef Robotics has a 100M-serving data lead.

### Value + a concrete example

**Scenario (lab-automation wedge).** A mid-size CRO (contract research org) runs antibody screening. Technicians spend hours daily on manual sample prep and instrument tending around a liquid handler — decapping assorted tubes, loading plates into a centrifuge and plate reader, reformatting non-standard labware. Off-the-shelf lab robots (Opentrons, Hamilton) do *scripted liquid transfers* but can't generalize to the varied grasping around them, so the CRO pays people to bridge those gaps.

**What the fine-tuned policy delivers.** A SmolVLA/π0-based policy, fine-tuned on **~50–200 demonstrations of *that lab's* decap→load→transfer→read loop**, running on a low-cost arm as a tending cell, targeting unattended overnight operation at 95–99%+ success (the band specialized VLAs already demonstrate).

**ROI (illustrative) [softer].** Displacing ~1.5 technician-FTEs at a loaded ~$90k/yr ≈ **~$135k/yr** in labor, plus unlocked after-hours throughput. The kitchen comparator sanity-checks the payback: cooking robots at ~$18/hr loaded cost **pay back in under 3 years**, with operators reporting **~$360k saved over 2 years (~90% ROI).** Price it as **RaaS/subscription** so the customer avoids capex.

### Competition / who's in the space

- **Foundation-model labs (sell the general brain — they *enable* you):** **Physical Intelligence** (π0 open-sourced; $1.1B+ raised), **Skild AI** ($1.4B Series C Jan 2026, ~$14B; already doing **cable insertion at Foxconn**), **Figure** ($1B+ Series C, $39B; Helix VLA), Google DeepMind **Gemini Robotics**, **NVIDIA GR00T**.
- **Vertical robot-product companies (sell a *full proprietary robot/RaaS*, not adaptation):** **Chef Robotics** ($43M Series A, 100M+ servings, explicit data-flywheel moat — the incumbent to study), **Dyna Robotics** ($120M Series A; DYNA-1), **Miso Robotics** (Flippy), **Dexterity** ($95M at $1.65B), **Nimble** ($106M at $1B). In labs: **Opentrons** ($40M Series E), **Automata** ($45M), **Multiply Labs** ($75M) — all sell **hardware platforms, not VLA fine-tuning.** **Covariant** was absorbed by Amazon (Aug 2024) — a cautionary tale on go-it-alone model companies.

> **Whitespace [strong → softer].** Every well-funded player is either a horizontal model lab selling a *general* brain or a vertical company selling a *full proprietary robot*. Almost no one sells **"bring your arm (or our reference cell) and we deliver a validated vertical policy + eval + monitoring on top of open VLAs."** The gap is a **hardware-light vertical-specialist** that owns the proprietary vertical dataset. Caveat: Chef/Dyna prove the *data* is the moat, so a software-first play must lock exclusive data rights early.

### Go-to-market + MVP

**First customers:** 3–5 design-partner wet labs / CROs / biotech automation teams with a *specific* repetitive task their liquid handler can't do. They already buy automation and run validation, which shortens the "will they buy a robot?" question.

**Sales motion:** land one high-value task as a **fixed-fee pilot** ("we'll automate *this* loop to ≥95% success in 8 weeks"), convert to a per-cell **RaaS subscription** (mirrors Chef's equity+equipment-debt model that spares customers capex), and expand site-to-site because tasks are near-identical across labs — one data rig amortizes across customers.

**Concrete MVP a small team can ship:**
1. **Data-collection kit:** a **UMI-style handheld gripper** for robot-free, in-the-wild demos — proven to lift collection from **35 → 111 demos/hr** vs. teleoperation, with recent work showing handheld-only data deploys on real robots.
2. **Fine-tuning pipeline:** SmolVLA-450M (or π0) via **LeRobot** — ~50 demos, ~4 GPU-hours per task.
3. **One reference cell:** a sub-$30k arm + wrist camera as a deployable tending unit.
4. **Eval + monitoring harness:** per-task success logging and drift alerts — the thing that turns a demo into a sellable SLA.

**The hard question — do you need hardware? [softer → strong]** You can't be *pure* software: the data moat and the reliability SLA both require touching the physical loop. But you need **not** be a robot OEM — stay **hardware-light**: own a **reference cell + the UMI data rig**, and **partner with arm makers** (LeRobot/SO-101 ecosystem, UR, or a GR00T hardware partner), as Dexterity partnered for its arms. The defensible asset is the **vertical demonstration dataset + fine-tuned policies + eval harness**, not the metal.
**Key risks [softer]:** foundation labs move down into verticals and commoditize fine-tuning; the real moat is proprietary data, so lock exclusive rights early; manipulation reliability on edge cases may fall short of 99% outside tightly-scoped tasks.

---

## ③ Fleet-ops & RaaS-enablement software — "MDM for robots"

### The idea

As robotics unbundles into hardware makers, model makers, and operators, a new buyer appears: the **deployer who did *not* vertically integrate** — a 3PL, hospital, facilities contractor, or manufacturer that buys robots + autonomy from several vendors and must run them as a reliable, SLA-backed service. Each vendor ships only a *single-vendor* console for its own machines, so the operator inherits a problem no hardware vendor solves. The product is a **horizontal "robot ops plane": one pane of glass across heterogeneous fleets.** Functions:

- **Fleet monitoring / observability** — health, battery, location, logs, telemetry across mixed ROS 2 / proprietary stacks.
- **Remote teleop-intervention routing** — low-latency video + control when a robot hits an exception ("robot stuck → route to an available human supervisor"). The operational heartbeat; autonomy is never 100%.
- **Mission / task orchestration** — dispatch work across vendors; coordinate shared doors/elevators/chargers between fleets that can't natively talk.
- **OTA updates, uptime/SLA reporting, safety-incident logging** — the artifacts an operator must hand its own client/insurer.
- **Fleet data pipeline back to training** — capture intervention/edge-case episodes and route them to model training (the data flywheel; the operator owns uniquely valuable in-situ data).

### Value + a concrete example

**Scenario — a facilities/3PL operator with a mixed fleet.** A contractor runs a 500k-sq-ft distribution center with (a) AMRs for transport, (b) a humanoid/mobile-manipulator pilot for induct/palletizing, and (c) autonomous scrubbers/security robots from a third vendor. Three vendor consoles, three alerting schemes, no unified uptime number to show the client.

**What the ops layer changes.**
- **Teleop-supervisor leverage is the core economic lever.** Remote operators cost **$25–40/hr fully loaded**; at a 1:1 ratio a robot carries **~$20k–33k/yr** of supervision — often *more than the robot's own lease*. The entire ROI case is pushing the **operator-to-robot ratio** from 1:1 → 1:4 → **1:8–1:12**, and good intervention-routing software (prioritize/queue exceptions, hand the right robot to the right idle operator) is *exactly* what raises that ratio. **[strong]**
- **Uptime becomes a contract instrument.** RaaS leaders sell on **99%+ guaranteed uptime** (Formic guarantees 99%+; its fleet logged 100,000 production hours in 2.5 years). A non-integrated operator can only make that promise to *its* client with cross-vendor uptime/SLA tooling.
- **Financial sketch (illustrative) [softer]:** 50 robots. At 1:3 supervision ≈ 17 operators ≈ $700k–1.1M/yr labor. Push to 1:8 via better ops software ≈ 6 operators ≈ $250k–400k/yr — a **~$400k–700k/yr swing on one site**, dwarfing any per-robot SaaS fee.

### Competition / who's in the space

- **True horizontal, multi-vendor fleet-ops platforms (the direct comps):** **Formant** — the canonical cloud-robotics/fleet-ops layer (observability, teleop, tasking, analytics); **$21M (Oct 2023, BMW i Ventures), ~$45M total**, acquired teleop startup Formation (2019). **InOrbit.AI** — "RobOps" orchestration; **$10M Series A (Sep 2025)**; launching open-source **OpenRobOps** (a flank to own the standard). **Transitive Robotics** — open-source full-stack framework; dev-tool positioning ("build your own, faster"), not turnkey ops.
- **Adjacent / could move in:** **Foxglove** — robotics observability + data platform; **$40M Series B (2025, Bessemer)**; owns the data/debug surface, not live ops.
- **Teleoperation specialists — the wedge function, and a graveyard:** **Phantom Auto** (remote driving) **shut down Mar 2024** after ~$95M raised — a caution that pure teleop is capital-hungry and early; **Ottopia** survived by pivoting teleop to **defense.** Teleop monetizes best paired to a vertical.
- **Single-vendor fleet tools (define the gap, don't fill it):** vendor-native managers (Locus, OTTO, MiR, Exotec), **Freedom Robotics** ($6.6M seed, independent), **Rapyuta Robotics** (huge raises but tied to its own warehouse stack).
- **Open standards — enabler *and* threat:** **Open-RMF** (free multi-fleet interoperability; federates vendor fleets, coordinates doors/lifts/chargers) and **VDA 5050** (JSON-over-MQTT AMR interface; v2.1.0 Jan 2025, now a default AMR RFP requirement) collapse your per-vendor integration cost — but if interop fully standardizes, the ops layer risks commoditization, and InOrbit's OpenRobOps could become the default control plane.

> **Whitespace [softer].** Most "horizontal" players are really dev frameworks (Transitive, Foxglove) or started single-vendor. Thin spots: (1) genuinely vendor-agnostic, **buy-not-build turnkey ops** with Samsara-grade UX (not a ROS toolkit); (2) **multi-vendor teleop-intervention routing as a product** — the commercial-fleet teleop seat Phantom's death and Ottopia's pivot left open; (3) the **uptime/SLA + safety-incident compliance** system-of-record for mixed fleets, which nobody owns.

### Go-to-market + MVP

**First customers:** multi-site **RaaS operators and facilities/3PL contractors** already running mixed AMR fleets who must report uptime to *their* clients — they feel the pain today and have budget tied to SLA penalties. Secondary: early humanoid/mobile-manipulator deployers who need the teleop-supervision economics to pencil.

**The wedge [softer]:** lead with **teleop-intervention routing + observability, bundled.** Observability alone is commoditizing; pure teleop alone is a graveyard. The defensible wedge is *"intervention routing that raises your operator-to-robot ratio,"* with monitoring as the on-ramp and uptime/SLA reporting as the stickiness. You get paid for a measurable number (ratio ↑, uptime ↑).

**Concrete MVP a small team can ship:**
1. **Connectors** — ingest ROS 2 telemetry + **VDA 5050** (MQTT/JSON) for AMRs, plus a thin agent for non-ROS robots (standards do the integration heavy-lifting).
2. **Unified fleet dashboard** — health, battery, location, alert feed across vendors.
3. **Exception queue + WebRTC teleop** — robot flags "stuck/low-confidence" → routed to the next idle operator with low-latency video/control; episode logged. *The paid core.*
4. **Uptime/SLA + safety-incident report** — auto-generated per-fleet, the artifact the operator hands its client.
5. **Data-export hook** — package intervention episodes for downstream model training (the flywheel upsell — and the bridge to idea ①).

**Standards angle:** VDA 5050 / ROS 2 / Open-RMF are *enablers* (cheap integration, free traffic coordination). The *threat* is commoditization if interop fully standardizes — so compete on the **proprietary surfaces standards don't cover**: teleop-routing intelligence, operator scheduling, SLA/billing, and the intervention→training dataset.

---

## ④ Which bet, and why

All three follow the same winning logic — own a software/data layer above an open, commoditizing model — but they differ sharply on how well they fit a **two-person software team with no hardware.**

| | ① Teleop-data QA | ② Vertical fine-tuning | ③ Fleet-ops / RaaS |
|---|---|---|---|
| **Hardware needed?** | **None** — public datasets | Hardware-light (reference cell + data rig) | Light (connects to others' robots) |
| **Software-team fit** | **Excellent** | Good, but touches the physical loop | Good, but ops-heavy & integration-grind |
| **Whitespace clarity** | **High** — correction loop explicitly empty | Medium — gap exists but data-moat risk | Medium — several funded horizontal players |
| **Demoable ROI from public data** | **Yes (73.8% → 90.0%)** | Needs a pilot to prove | Needs a live fleet to prove |
| **Main risk** | Voxel51 ships it; HF commoditizes scoring | Foundation labs move down into verticals | Standards commoditize; incumbents (Formant/InOrbit) |
| **Fastest to a demo** | **Fastest** | Medium | Slowest (needs a deploying customer) |

**Recommendation.** For your profile — a software/ML pair without a wet lab or a robot fleet — **① teleop-data QA & curation is the sharpest first bet.** It is pure software on free public data, it has a demoable ROI number from public artifacts (the 73.8% → 90.0% instruction-correction result), and its whitespace — the *correction/relabeling* loop, as opposed to commoditized scoring — is the most clearly-articulated gap of the three. **[strong]** It also composes with the others: the corrected-data product is exactly the flywheel that ② (vertical fine-tuning) and ③ (fleet-ops) both need, so ① is a natural platform wedge.

**If you'd rather own an end customer and a vertical** (closer to the bio brief's pharma-facing thesis), **② vertical fine-tuning in lab automation** is the better fit — it sells to a buyer with budget and an automation habit, and your bio network is an asset there. **③ fleet-ops** is the largest eventual market but the worst fit for two people with no deployment to instrument on day one; revisit it once you have a hardware/operator partner.

**Next step for any of the three:** the same gate as the bio brief — **talk to 5–8 target buyers before building.** For ①, that's VLA-lab data leads and a data-collection vendor; for ②, three CRO/biotech automation teams; for ③, two multi-vendor fleet operators. Build only after one says "yes, I'd pay for that today."

---

### Sources

**Models:** π0 open-source & Physical Intelligence funding (therobotreport.com; pi.website; sacra.com/c/physical-intelligence) · OpenVLA/Octo/GR00T fine-tuning (roboticscenter.ai) · SmolVLA-450M (pureai.com; huggingface.co/blog/lerobot-release-v040).
**① Data QA:** robot-data-quality stack (dev.to/harpreetsahota) · "scores are triage not gates" (voxel51.com/blog/robot-data-quality-scoring) · score_lerobot_episodes (huggingface.co/blog/robotdata) · instruction–trajectory mismatch + MMPF (blog.pebblous.ai; arXiv 2608.07895) · CUPID (arXiv 2506.19121) · data economics & 100k-year gap (read.corematter.com) · AgiBot World (arXiv 2503.06669) · Scale AI (sacra.com/c/scale-ai) · collectors (teahose.com/guides/robotics-training-data).
**② Vertical fine-tuning:** Chef Robotics $43M & data flywheel (prnewswire.com; roboticstomorrow.com; cognitiverevolution.ai) · DYNA-1 99.4% (thelettertwo.com; prnewswire.com Dyna $120M) · Skild at Foxconn (techcrunch.com; learn.rbtx.com) · Figure (en.wikipedia.org/wiki/Figure_AI) · Opentrons $40M / Multiply Labs / Automata (biospace.com; roboticsandautomationnews.com) · pipetting labor pain (opentrons.com; sptlabtech.com) · UMI data collection (alphaxiv.org/abs/2402.10329; arXiv 2607.25895) · Covariant→Amazon (en.wikipedia.org/wiki/Covariant_(company)).
**③ Fleet-ops:** Formant $21M + Formation acq. (therobotreport.com) · InOrbit $10M + OpenRobOps (roboticsandautomationnews.com) · Transitive make-vs-buy (transitiverobotics.com) · Foxglove $40M (therobotreport.com) · Phantom Auto shutdown (techcrunch.com) · Ottopia (tracxn.com) · teleop-economics & operator:robot ratio (robolist.ai; evlo.ai) · Formic 99% uptime (businesswire.com) · Open-RMF (therobotreport.com) · VDA 5050 (roboticsandautomationnews.com) · Collaborative Robotics $100M (therobotreport.com).

*All figures gathered from November 2026 web sources; treat 2026 valuations and early-stage pilot claims as directional. Verify any number before it goes in a pitch.*
