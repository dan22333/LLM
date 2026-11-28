% Interpreting the Open Bio-Model Stack
% Daniel Nurieli — venture brief
% November 2026

**Prepared for:** Daniel Nurieli & co-founder (ML researcher) — opportunity deep-dive
**Date:** November 2026
**Scope:** The interpretability / steering / control layer built *on top of* open biology foundation models (proteins, DNA, structure). A follow-on to the bio section of the Startup Ideation Report.
**Status:** Working document — decision aid, not investment diligence. Verify every number before it goes in a pitch.

---

## TL;DR — the opportunity in one minute

**The opportunity.** Open biology foundation models — Boltz-2, ESM3, Evo2, and a crowd behind them — now predict protein structure, binding, and genome function about equally well. So *the model stops being the moat.* The scarce, valuable layer is the one built **on top**: tools that **explain** why a model made a prediction, **steer** it toward a property you want, and **flag** when it is confidently wrong. You can build that with code and public data — **no wet lab, no $100M training budget.**

**Why now.** Three things converged in 2025 and hold in 2026: (1) five-plus open AlphaFold3-class models turned the base layer into a commodity; (2) the interpretability method (sparse autoencoders) jumped from LLMs to biology and *demonstrably works* — a dozen 2025 papers show real, nameable biology comes out of these models; (3) the first two companies to try it (Goodfire, Reticular) proved it is fundable — but the lane is still nearly empty. **Proven, early, and uncrowded at the same time** is the rare window.

**The value to companies — a concrete example.** A pharma discovery team runs a protein model to design a drug candidate. Today it is a black box: it emits a sequence, they synthesize it (**~$10k–$50k and weeks each**), and most candidates fail on something the model never flagged — they aggregate, they are unstable, they do not bind. Your product sits *in front of* that spend: it (a) shows which internal features drive the design, (b) lets the scientist **steer** the design toward higher stability / binding / developability *before* synthesis, and (c) flags low-confidence outputs to skip. Fewer dead candidates per round = direct, quantifiable ROI on a budget line they already feel. (Three worked cases in §1.)

**The moat.** *Not* the sparse autoencoder — that is open-source and anyone can run it. The defensible asset is the **validated mapping** from "steer feature X" → "wet-lab property Y actually moves," captured in a curated feature→property library and a closed loop where customer usage generates proprietary validation data. **Biological judgment, not the model.**

**The bet.** Build the validated **steering + de-risking** layer on open protein models, sold to pharma discovery teams, in a modality Reticular underserves (**antibody developability or enzyme engineering**). Gate everything on willingness-to-pay: talk to 5–8 discovery leads before building. **[strong thesis; pricing unproven at scale — validate first.]**

---

## How to read this

You already reached the key insight on your own: when five open models all fold a protein about equally well, *folding a protein* stops being a moat and the value moves **up the stack** — to the layer that explains, controls, and de-risks those models. This document turns that instinct into a concrete, evidence-backed opportunity map. It covers:

1. **The opportunity** — the stack, why value migrates up, and the one open lane.
2. **The business physics** — how companies make money when the model itself is free (open-core).
3. **The moat** — what is actually defensible (hint: not the sparse autoencoder).
4. **The technical heart** — what "features" are, the kinds that exist, and the methods to find them.
5. **The two companies already here** — Goodfire and Reticular, torn down.
6. **Fastest money** — which model/domain signs paying customers soonest.
7. **Papers to read** — a curated list, each with the result it proves.
8. **Team** — five Israeli researchers to strengthen the team, with the role each should play.

Terms are explained in plain English the first time they appear, and claims are labelled **[strong]** / **[softer]** so you know what to lean on.

---

## 1. The opportunity

### The stack, in one picture

Biology foundation models now come in three layers, and the bottom one is commoditizing fast:

- **The base models (commoditizing).** Large AI models that "read" biological sequences. The three the report named — plus a crowd behind them — are now open and commercially usable:
  - **Boltz-2** (MIT Jameel Clinic + Recursion, Jun 2025, **MIT license**) — predicts a protein's 3D **structure *and* binding affinity** (how tightly a candidate drug sticks to its target). ~1000× faster than physics simulation for virtual screening; ranked #1 on affinity at the CASP16 benchmark.
  - **ESM3** (EvolutionaryScale, 2024) — a protein **language model** that reasons over sequence, structure and function, and can *generate* novel proteins. Small open model is non-commercial; big model is paid API.
  - **Evo2** (Arc Institute + NVIDIA, 2025, **Apache-2.0**, fully open incl. training data) — a **DNA/genome** model operating at the nucleotide level across all domains of life; ships its own interpretability tools.
  - **…and a whole crowd:** Boltz-1, **Chai-1**, **OpenFold3** (Oct 2025), **Protenix-v1** (ByteDance, Feb 2026, claims to beat AlphaFold3), plus ESM-2, ColabFold, OpenFold. Five-plus open AlphaFold3-class models is not a desert — it is a commodity forming.

- **The interpretation/control layer (open, nascent — *this is the lane*).** Tools that open the black box: explain *why* a model made a prediction, steer it toward a desired property, and flag when it is confidently wrong. Two venture-backed companies and a wave of 2025 papers already live here (Sections 4–5).

- **The decision layer (the customer).** Pharma / biotech discovery teams, diagnostics labs, agri/bio firms who will *pay* for a model output only once they can trust and direct it.

### Why value migrates up — and why that's good for a two-person team

A software team cannot win the base-model race — that is the $0.5B–$40B capital arms race the report warned you off (Isomorphic ~$2.7B raised, zero human trials). But that race *commoditizing* is exactly what creates your opening: the base models are free inputs, and the scarce thing becomes **trust, control, and validation on top of them.** You build that with code and public data — not a wet lab. **[strong]**

> **The thesis in one line.** Own the interpretability / steering / de-risking layer on open bio models. Your inputs are public models and public data; your buyers are everyone *using* those models; your moat is validated biological judgment, not the model.

### What you'd actually sell — three concrete before/after cases

Abstract "interpretability" wins no customers. Here is the product in three concrete scenarios a buyer feels. Each shows the **value** and, specifically, **how steering improves the model's output.**

**Case 1 — Antibody developability (the fastest-money wedge).**
- *Before:* A team uses a protein model to propose 200 antibody variants against a target, ranks them by predicted affinity, and synthesizes the top 20 (**~$20k and ~6 weeks each**). Half aggregate or are unstable at manufacturing — the model never warned them. Money and time gone.
- *With the product:* The feature layer surfaces the directions for *aggregation-prone motifs* and *low thermostability*. The scientist **steers generation away from those features**, so the 20 candidates that reach the bench are pre-filtered for developability, and low-confidence designs are dropped before synthesis.
- *How steering improves the output:* instead of only "predict affinity," you **turn down the aggregation feature and turn up the stability feature during generation** — the model now emits sequences biased toward *manufacturable* antibodies. Same free model; strictly more useful output. This is the "interpretation → design" move.

**Case 2 — Enzyme engineering.**
- *Before:* Design an enzyme variant that stays active at high temperature. The model proposes mutations but can't tell you which ones trade away catalytic activity for stability — so you synthesize blindly and discover the trade-off on the bench.
- *With the product:* Linear probes **name** a "thermostability" feature and a "catalytic-site-integrity" feature. Steering lets the scientist **push thermostability up while watching the catalytic feature not collapse** — a dial with a gauge, not a guess. (Directly supported by the Steering-PLMs paper, which steered generation toward zinc-finger domains, and the enzyme-SAE/ESMC work.)

**Case 3 — Clinical variant de-risking (fallback market; the budget already exists).**
- *Before:* A diagnostics lab must call whether a patient's mutation is pathogenic. The model returns a score with no reason — not defensible to a clinician, a regulator, or a tumor board.
- *With the product:* feature attribution shows *why* ("this variant disrupts a binding-site feature"), turning an opaque number into an **explainable, auditable** call. Brandes' ESM1b catalog of variant effects across the whole human genome is proof this works at scale.

> **The throughline — what "steering improves the output" means, precisely.** A base model gives you *one* answer and no handle on it. Steering adds the handle: identify the feature that encodes the property you care about, then **amplify or suppress it during generation** so the output *moves toward* stability / binding / solubility — instead of re-rolling and hoping. The free model is the input; that controllable delta is the product. **[strong — demonstrated in the 2025 steering papers; the open work is making it reliable per modality.]**

---

## 2. The business physics: how anyone makes money when the model is free

This is the part that confuses most people, so internalize it: **open-sourcing a bio model is a go-to-market move, not charity.** It is called **open-core**, and revenue comes from four layers *around* the free model:

| Lever | How it works | Real example (2025–26) |
|---|---|---|
| **Bigger model behind an API** | Open the *small* model for adoption and credibility; charge for the *large* one. | EvolutionaryScale: ESM3-open (1.4B) free; 98B model + **Forge** platform paid. |
| **A separate paid design product** | The open model sets the standard; a *different* tool does the money task. | Chai Discovery: **Chai-1 free (Apache-2.0); Chai-2 is a paid annual subscription.** |
| **Pharma partnerships / licensing** | License the platform and co-develop drugs for upfront + milestone payments. | Chai signed **Lilly, Pfizer, Novartis, BMS, argenx**; raised **~$600M**. Noetik signed **GSK, $50M upfront** (Jan 2026). |
| **Proprietary data** | Weights are open; the *data* that trains and validates them is the moat. | Recursion, Basecamp Research (~$220M), Tahoe (Tahoe-100M atlas). |

Why give the model away at all? Because an open model becomes the **industry default** (Boltz is now *the* open AlphaFold3 alternative), and defaults own the ecosystem, the talent, and the upsell path. The model is the loss-leader; data, the bigger model, the design product, and partnerships are the P&L.

**What this means for you:** you do not need to own a model to monetize this stack. Your buyers are the labs *using* these free models, and your product sells alongside them — exactly the path Goodfire and Reticular are on (tooling + pharma contracts), not "train a competing foundation model." **[strong]**

---

## 3. The moat: it is not the sparse autoencoder

Be precise about what is defensible, because the obvious thing is already open.

**The generic layer (commoditizing — do NOT build a business on this).** The *method* of extracting interpretable features from a model is now textbook and public:

- `ElanaPearl/interPLM` — the InterPLM paper's code (SAEs on ESM-2).
- `johnyang101/reticular-sae` — Reticular's SAEFold (ICLR 2025 workshop).
- **Evo2 ships its own SAE interpretability tools.**

Anyone can run a sparse autoencoder and get 10,000 anonymous "features." That is no longer a company.

**The expert / validation layer (defensible — build HERE).** Turning raw features into something a bench scientist trusts and acts on:

1. **Curated feature libraries** — "feature #4,812 = *this specific catalytic motif*," validated against ground-truth biology, not just "feature #4,812 lights up here."
2. **Validated steering→assay mappings** — proof that steering feature X *actually* produces wet-lab property Y, with experimental backing. (This is the part that *does* quietly touch experimental data — which is precisely why it is defensible and why data-rich incumbents have an edge.)
3. **A product a scientist uses without an ML PhD** — Reticular's "as easy as prompting ChatGPT," Goodfire's Ember UI.

> **Moat ladder (weakest → strongest):** raw SAE features → named/annotated features → features validated against public ground truth → features validated against *your own* experimental data → a closed loop where customer usage generates proprietary validation data. The further down you get, the harder you are to copy.

---

## 4. The technical heart: what features exist, and how to find them

Your co-founder is the ML researcher, but you both need a shared vocabulary here, because *this is the product*.

### What is a "feature"?

A foundation model stores concepts as directions in a high-dimensional activation space, but they are **polysemantic** — one neuron fires for many unrelated things, so you cannot read it directly. A **feature** is a *disentangled, monosemantic* direction: a single interpretable concept ("this is a zinc-binding site," "this is an alpha-helix"). Interpretability is the craft of pulling these clean features out of the model's tangled internals.

### The methods to find them (the toolbox)

| Method | What it does | Plain-English take |
|---|---|---|
| **Sparse Autoencoder (SAE)** | Trains a wide, sparsity-constrained layer to reconstruct the model's internal activations, forcing each learned unit toward one concept. | The workhorse. Turns ~thousands of tangled dimensions into ~10⁴–10⁵ mostly-monosemantic features. |
| **Matryoshka SAE** | Nested SAEs where small feature groups must reconstruct the input independently, giving hierarchical (coarse→fine) features. | Reticular's choice — gives *organized* features, not a flat soup. Better for steering. |
| **AbsTopK / bidirectional SAEs** | Lets features encode a property in *both* directions (present vs suppressed), not just "on." | A 2025 refinement that catches features vanilla SAEs miss. |
| **Linear probing** | Trains a simple linear classifier on features to test "does this feature predict thermostability / localization?" | How you *name* and *validate* a feature against known biology. Cheap, decisive. |
| **Steering / activation editing** | Turn a feature up or down during generation to control the output. | Where interpretation becomes *design* — the high-value move. |
| **Activation patching / circuits** | Swap activations between inputs to prove a feature *causes* a behavior. | Causal evidence, not just correlation — what regulators/pharma will want. |

### The design knobs that decide whether features are any good

The 2025 "Mechanistic Interpretability → Mechanistic Biology" paper (Columbia) studied exactly this. Three knobs dominate:

- **Layer selection** — which layer of the model you read (Evo2 work used layer 26). Different layers hold different biology.
- **Expansion factor** — how many features vs. input dimensions; too few and features stay tangled, too many and they fragment.
- **Sparsity** — how many features may fire at once; the lever that trades monosemanticity against reconstruction quality.

**This is your R&D surface.** The recipe is public; getting *biologically meaningful, validated* features out of it for a specific modality is the expertise you sell. **[strong]**

### The feature taxonomy — what has actually been found (proof the biology is in there)

| Model type | Features discovered | Source |
|---|---|---|
| **Protein LM (ESM-2)** | Binding sites, structural motifs, functional domains; thermostability & subcellular-localization determinants; generic vs. family-specific features — **thousands**, incl. patterns across evolutionarily distant families not in any annotation DB. | InterPLM (Nature Methods 2025); AlQuraishi lab (ICML 2025); PNAS 2025 |
| **Protein LM (steering)** | Transmembrane regions, binding sites, specialized motifs; **steered generation toward zinc-finger domains.** | Interpreting & Steering PLMs via SAEs (2025) |
| **Structure model (ESMFold)** | First-ever SAE interpretability of a *structure predictor* (not just a sequence LM). | Reticular SAEFold (ICLR 2025 workshop) |
| **DNA/genome (Evo2)** | Exon–intron boundaries (transferred to a woolly-mammoth genome), transcription-factor binding sites, open reading frames, tRNA/rRNA, prophage regions, α-helix/β-sheet structure read *off raw DNA*. | Arc Institute × Goodfire |

The striking pattern: these models learned real, nameable biology **without being told it exists** — which is exactly why an interpretability layer has something valuable to surface.

---

## 5. The two companies already in this lane

### Goodfire — the horizontal interpretability company

- **What they do.** General-purpose mechanistic interpretability. Flagship platform **Ember** gives programmable access to a model's internal features ("decode the neurons, then steer them").
- **Funding.** **$50M Series A (April 2025), ~$200M valuation**, led by Menlo Ventures — and notably **Anthropic's first-ever investment in another company.** Public benefit corporation, SF.
- **Bio angle.** Partnered with **Arc Institute to interpret Evo2** — a general interp company reaching *into* biology because that is where differentiated value sits. They supplied the SAE work that extracted exon boundaries, TF-binding sites, and DNA-read protein structure.
- **Read.** Proof that "interpretability as a company" is fundable at venture scale. **Bull:** credibility, Anthropic halo, horizontal reach. **Bear:** horizontal focus means bio is one of many verticals — they are not a biology-native product, which leaves room for a focused player.

### Reticular — the vertical bio pure-play (this *is* your idea, already a company)

- **What they do.** SAEs on protein models (ESM2 / ESMFold) to give pharma **precise control** over protein AI — pitch verbatim: *"reliable drug discovery without millions in wasted experiments."* Built **SAEFold**; use **Matryoshka SAEs** for hierarchical steering; frame steering a protein model as *"as easy as prompting ChatGPT."*
- **Backing.** **Y Combinator (F24)**, founders Nithin & John.
- **Read.** They cover all three of your business ideas at once: explanation (features back every design), steering (control toward desired properties), de-risking (avoid wasted experiments). **Bull:** earliest and most focused; right wedge. **Bear:** small, early, protein-only — leaves open *other modalities* (antibodies, enzymes, RNA, DNA) and the *validation-data* layer.

**The whitespace between them:** Goodfire is horizontal and not biology-native; Reticular is protein-only and pre-scale. A focused team can take a **specific modality Reticular underserves** (antibodies/enzymes/RNA) or own the **validated steering→assay data layer** neither has locked down.

---

## 6. Fastest money: which model / domain signs customers soonest

You asked the sharpest question — where does revenue come *first*? Here is the ranking, by speed-to-paying-pilot:

| Domain | Base models | Who pays, and why fast | Speed |
|---|---|---|---|
| **Protein / antibody discovery** | Boltz-2, ESM3, Chai | Pharma/biotech computational & antibody teams. ROI is **immediate and quantifiable** — every avoided synthesis saves ~$10k–$50k and weeks. Reticular already selling exactly this. Antibody engineering is the hottest, best-funded sub-area (Chai's pharma deals). | **Fastest** |
| **Clinical variant interpretation** | ESM1b, ProteinBERT, Evo2 | Diagnostics labs & genetics teams need to call "is this mutation pathogenic?" — interpretability = defensible, explainable calls. Real reimbursable market; longer regulatory tail. | Medium |
| **DNA / genome design & biosecurity** | Evo2 | Agri/bio, synthetic biology, biosecurity screening. Demand proven (Goodfire×Arc), but more research-stage buyers and longer cycles. | Medium–slow |
| **Virtual cell** | Noetik, Tahoe, GenBio | Biggest checks (**Noetik–GSK $50M**) but **data-gated** — you must build/own massive perturbation datasets first. A software-only layer *on top* is possible, but the core is a biotech-scale build. | Slowest to own |

**Recommendation.** Start where Reticular proved the ROI: **protein/antibody steering + de-risking sold to pharma discovery teams as a pilot on their *own* internal model.** The sales motion is short because the value is a line item they already feel (wasted wet-lab spend), and you can run a paid pilot without owning any data. Pick a **wedge Reticular underserves** — antibody developability or enzyme engineering is the sharpest — rather than head-on protein steering. Treat **virtual cell** as the long-term prize, entered as a *tooling layer*, not a from-scratch model. **[strong, but validate with 5 pharma discovery leads before committing.]**

---

## 7. Papers to read (each with the result it proves)

Read in this order — first four give you the whole field; the rest are depth.

| # | Paper | What it proves | Link |
|---|---|---|---|
| 1 | **InterPLM** — Discovering Interpretable Features in PLMs via SAEs (Nature Methods 2025) | SAEs pull **thousands** of named biological features (binding sites, motifs, domains) out of ESM-2, incl. cross-family patterns not in annotation DBs. The field's anchor result. | biorxiv 2024.11.14.623630 |
| 2 | **Interpreting & Steering PLMs through SAEs** (2025) | **Steering works** — turning SAE features on/off drives generation toward chosen targets (zinc-finger domains, transmembrane regions). Interpretation → design. | arXiv 2502.09135 |
| 3 | **From Mechanistic Interpretability to Mechanistic Biology** (AlQuraishi lab, ICML 2025) | How the knobs (layer, expansion, sparsity) decide feature quality; generic vs. family-specific features; thermostability/localization via linear probing. Your R&D playbook. | biorxiv 2025.02.06.636901 |
| 4 | **Arc × Goodfire — Evo2 mechanistic interpretability** | DNA model learns exon/intron boundaries, TF-binding sites, protein structure from raw nucleotides — the genome-side proof. | arcinstitute.org/tools/evo/evo-mech-interp |
| 5 | **Towards Interpretable Protein Structure Prediction with SAEs** (Reticular, ICLR 2025 workshop) | First SAE interpretability of a *structure* model (ESMFold); Matryoshka SAEs. See what Reticular actually built. | arXiv 2503.08764 |
| 6 | **SAEs uncover biologically interpretable features in PLM representations** (PNAS 2025) | Independent confirmation across labs — robustness, not one-off. | pnas.org/doi/10.1073/pnas.2506316122 |
| 7 | **SAEs for Low-N Protein Function Prediction and Design** (2025) | SAE features work even with *few* labeled examples — key for real drug programs with scarce data. | arXiv 2508.18567 |
| 8 | **AbsTopK: Rethinking SAEs for Bidirectional Features** (2025) | Method upgrade — bidirectional features catch signal vanilla SAEs miss. | arXiv 2510.00404 |
| 9 | **Interpretable enzyme function prediction via SAE features of ESMC** (2026) | Enzymes specifically — a candidate wedge modality. | arXiv 2606.12209 |
| 10 | **LLMs Meet Virtual Cell: A Survey** (2025) + **A world model of the virtual cell** (Cell 2026) | The virtual-cell frontier mapped — your long-term option. | arXiv 2510.07706; Cell 2026 |

---

## 8. Team: five Israeli researchers to strengthen the team

You have yourself + an ML researcher. The two gaps a buyer will probe are **(a) biology/protein domain depth** and **(b) senior interpretability credibility.** Below are five Israeli candidates, chosen to fill exactly those gaps, with the role each should play and how recruitable they realistically are.

> **Read first:** professors are almost never full-time co-founders — recruit them as **scientific advisors** (equity, board-of-advisors) and mine their **PhD students** for the recruitable technical co-founder. The two early-career PIs below (Brandes, Orenstein) are the realistic "add a strong scientist" options; the two interpretability stars (Geva, Belinkov) are advisor-grade credibility.

| Candidate | Where | What they bring | Best role | Recruitability |
|---|---|---|---|---|
| **Nadav Brandes** | Asst Prof, NYU (PhD, Hebrew University) | Created **ProteinBERT**; built the ESM1b catalog of disease-variant effects for the whole human genome. Bridges **protein/DNA language models + clinical genetics** — the exact ML-meets-biology profile you lack, and the de-risking/variant-interpretation angle. US-based (NYC). | **Scientific co-founder / lead advisor** — the single best fit for your bio gap. | Early-career PI, Israeli, already in the US. Realistic as advisor; possibly more if the thesis excites him. |
| **Mor Geva** | Asst Prof, Tel Aviv University + Google | Leading **mechanistic interpretability of LLMs** — mapping functional features/circuits inside models. The method authority. Teaches TAU's interpretability course (student pipeline). | **Interpretability advisor** + source of a recruitable PhD student. | Prof + Google — advisor-only, but her students are prime co-founder hires. |
| **Yonatan Belinkov** | Assoc Prof, Technion | **Interpretability, controllability & steering**; built **MIB** (a mechanistic-interpretability benchmark); stated interest in **biological language models**. Directly on your steering/control thesis. | **Interpretability + steering advisor**; strong student pipeline. | Advisor-grade; recruit a student from his group. |
| **Yaron Orenstein** | Assoc Prof, Bar-Ilan (joint CS + Life Sciences) | **Deep learning for DNA/RNA/protein**, specializing in **binding prediction** (protein–DNA/RNA) and **sequence design** — maps onto the *money task* (binding/affinity) and the Evo2/genome domain. | **Domain advisor** for the binding/genomic wedge; student pipeline for a bio-ML co-founder. | Advisor-grade; his lab is a good recruiting pool. |
| **Michal Linial** | Prof, Hebrew University | Senior PI behind **ProteinBERT**; decades in protein families/function and protein-LM pedigree (Brandes' PhD mentor). | **Senior scientific anchor / advisor** — gravitas for pharma and grant credibility. | Advisor-only (senior prof), but a credibility multiplier. |

**My recommendation for the add.** Prioritize **one bio-native scientist as a (co-)founder-level hire and one interpretability star as an advisor.** Concretely: pursue **Nadav Brandes** as scientific co-founder / lead advisor (fills the biology gap, US presence, clinical angle), and add **Mor Geva *or* Yonatan Belinkov** as interpretability advisor (credibility + a pipeline to recruit their PhD student as your hands-on technical co-founder). Orenstein and Linial are strong second-ring advisors to bring in once the wedge (binding vs. clinical vs. enzyme) is chosen. **[softer — these are fit judgments; confirm interest and availability directly.]**

> **How to approach:** lead with the specific technical thesis (a named wedge + the paper list above), not a vague "AI for bio" pitch — these are serious researchers who will engage with substance and tune out hype. Brandes and the two interpretability PIs are reachable by a crisp, paper-literate cold email.

---

## 9. Recommendation & next steps

**The bet.** Build the **validated steering + de-risking layer on open protein models, sold to pharma discovery teams**, starting in a modality Reticular underserves (antibody developability or enzyme engineering). Your moat is not the SAE — it is the curated, experimentally-validated feature→property library and the product a bench scientist actually uses.

**Next 30 / 60 / 90 days:**

1. **Validate demand (weeks 1–4).** Talk to 5–8 pharma/biotech discovery or antibody leads. One question: *"Would you pay for a tool that explains and steers your protein model and flags when it's wrong, to cut wasted synthesis?"* Kill or sharpen the wedge based on answers.
2. **Reproduce the frontier (weeks 2–6).** Have your ML co-founder stand up an SAE on ESM-2 using the InterPLM / reticular-sae repos, and reproduce feature discovery + one steering demo. This is your technical proof and your learning loop.
3. **Lock the team (weeks 2–8).** Cold-email Brandes (co-founder/advisor) and Geva or Belinkov (advisor) with the thesis + paper list. Ask each for one PhD student to meet.
4. **Pick the wedge and the validation plan (weeks 6–12).** Decide antibody vs. enzyme vs. clinical-variant; design how you'll generate/acquire the *validation data* that becomes the moat (a small CRO partnership or a public-dataset strategy).

**The honest caveat.** The science is real and the lane is thin (two companies), but "interpretability for bio" is young enough that willingness-to-pay is **unproven at scale** — Reticular's pilots are early, not a market. Treat step 1 (demand validation) as the gate before anything else. If pharma won't pay for *steering + de-risking today*, fall back to the clinical-variant-interpretation market, where the buyer and the budget already exist.

---

### Sources

Model licenses & landscape: Boltz-2 (biopharmatrend; boltz.com) · ESM3 (evolutionaryscale.ai) · Evo2 (github.com/arcinstitute/evo2) · open AF3-class landscape (purna.ai). Companies: Goodfire $50M Series A (techstartups; menlovc.com) · Goodfire×Arc on Evo2 (arcinstitute.org) · Reticular (ycombinator.com/companies/reticular; github.com/johnyang101/reticular-sae) · Chai open-core (research.contrary.com/company/chai-discovery) · Noetik–GSK & Tahoe (research.contrary.com/report/the-virtual-cell-revolution; forbes.com). Papers: InterPLM (nature.com/articles/s41592-025-02836-7; github.com/ElanaPearl/interPLM) · Steering PLMs (arXiv 2502.09135) · Mech-Interp→Mech-Biology (biorxiv 2025.02.06.636901) · PNAS 2025 (pnas.org/doi/10.1073/pnas.2506316122). Researchers: Brandes (med.nyu.edu/faculty/nadav-brandes; github.com/nadavbra/protein_bert) · Geva (TAU; github.com/mega002/llm-interp-tau) · Belinkov (belinkov.com; MIB arXiv 2504.13151) · Orenstein (cris.biu.ac.il) · Linial (Hebrew University; ProteinBERT).

*All figures verified against November 2026 web sources; treat 2026 valuations and early-stage pilot claims as directional.*
