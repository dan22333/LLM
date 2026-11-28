% The Commercial Interpretability Layer
% Daniel Nurieli — venture brief
% November 2026

**Prepared for:** Daniel Nurieli & co-founder (ML researcher) — opportunity deep-dive
**Date:** November 2026
**Scope:** Four ways to build a *company* out of mechanistic interpretability (MI) — opening the black box with sparse autoencoders, feature extraction, and steering — rather than a research lab. Ranges from the biggest-budget market (enterprise debugging) to the sharpest wedge (finance model-risk). A sibling to the bio-interpretability brief; here the target models are LLMs and financial models, not proteins.
**Status:** Working document — decision aid, not investment diligence. Claims are labelled and sourced; verify before any pitch.

---

## TL;DR — the whole document in one minute

There is a real, funded market for *watching* what LLMs do in production — the "LLM observability" category (Langfuse, Arize, Fiddler, LangSmith, Braintrust, Datadog), estimated at **~$2.69B in 2026** and projected to **$9.26B by 2030**. These tools answer **"what happened"** (the model hallucinated, leaked PII, regressed). Almost none of them answer **"why"** at the level of the model's internal features — that is **mechanistic interpretability**, and it currently lives in dedicated labs (Goodfire, which raised $150M at a $1.25B valuation in Feb 2026; the nonprofit Transluce), not in the observability stack buyers already own.

That gap defines four plays, from safest to sharpest:

- **(a) Enterprise model debugging / observability — direct.** The segment *with the money*, but crowded with behavioral incumbents racing on features. MI depth is a *differentiator* here, not yet its own category. **Hardest to win head-on.**
- **(b) Mechanistic debugging sold *into* those incumbents (OEM, not direct).** Build the feature-extraction + steering engine and *license* it to Arize / Fiddler / Langfuse as the "why" behind their "what." You're explicitly a feature, not a dashboard. **Fastest path to leverage; acquisition-shaped exit.**
- **(c) Regulated / high-stakes AI verification.** Independent, feature-level attestations that a *prohibited factor* (race, gender) isn't driving a credit / insurance / hiring / medical decision. A hard regulatory calendar (EU AI Act) creates budget — but the deadline just slipped to **Dec 2027**, and cheaper XAI (SHAP/LIME) may satisfy the legal bar. **Highest-conviction *if* the regulation bites as written.**
- **(d) Interpretability for finance models.** Apply SAE/feature tools to proprietary trading/forecasting models to surface *economically meaningful* latent factors (risk aversion, regime signals) for risk and compliance — making a black box inspectable to a Chief Risk Officer **without exposing the alpha.** Smallest TAM, sharpest wedge, and it aligns directly with your own LLM-as-world-simulator thesis. **The most *you*-shaped bet.**

**The through-line.** In every version, the moat is **not** the sparse autoencoder (open-source, anyone can run it). It is the **validated mapping** from "feature X" → "real, named, defensible meaning Y," plus — for (c)/(d) — the **third-party independence and regulator/CRO trust** that a model vendor structurally can't offer. Same lesson as the bio brief: judgment and validation, not the method. **[strong]**

**Recommendation up front.** If you want the biggest market, (b) is the smartest *entry* (leverage without competing for the dashboard). If you want the bet most aligned with your existing thesis and team, (d) is the one — and it's the natural validation layer for your LLM-as-world-simulator work. Full reasoning in §5.

---

## How to read this

Each idea opens with its own **TL;DR box** — opportunity, why now, value to companies (with a concrete example), moat, first customer, and the honest risk — so you can judge any of the four standalone. Then each is fleshed out. Plain-English on first use; claims labelled **[strong]** / **[softer]**. A closing section ranks them.

> **Two definitions to anchor everything.** **Behavioral / observability tools** watch a model's *inputs and outputs* — they log prompts and responses, score quality, flag drift and PII. They never look *inside* the model. **Mechanistic interpretability (MI)** looks inside: it uses a **sparse autoencoder (SAE)** to pull a model's tangled internal activations apart into *features* — single, nameable concepts ("this is deception," "this is a Social-Security-number pattern," "this is risk-aversion") — which you can then *attribute* (why did it answer that?) or *steer* (turn the feature up/down to change behavior). The whole thesis of this brief: the behavioral market is big and real; the mechanistic "why" is the scarce, defensible layer sitting just above it.

---

# Idea (a) — Enterprise model debugging / observability (direct)

> ## TL;DR — Idea (a) in 60 seconds
>
> **The opportunity.** Sell a debugging/observability product to any company shipping LLM features — fintech, healthcare, SaaS — that answers *why* the model hallucinated, leaked PII, or regressed, not just *that* it did. The differentiator vs incumbents: **mechanistic depth** (feature-level root-cause and steering), not one more dashboard of traces and eval scores.
>
> **Why now.** The category is real and growing fast — **~$2.69B in 2026 → $9.26B by 2030 (36% CAGR)** — and Gartner projects explainable AI will drive **LLM-observability to 50% of GenAI deployments by 2028, up from ~15% in early 2026.** Datadog's GA entry (Jun 2024) signals the category is worth owning deeply. The incumbents are racing on *behavioral* features; the "why" layer is still open. **[strong on market; softer on whether MI is a product or a feature here.]**
>
> **The value to companies — concrete.** A fintech ships an LLM support agent. It occasionally emits a customer's account detail (a PII leak) or confidently invents a policy (a hallucination). *Today* the observability tool flags *that* it happened (the trace, the PII scanner) but not *why* — so the fix is prompt-whack-a-mole and re-test. *With a mechanistic layer:* you identify the internal *feature* that fires on the leak/hallucination, attribute which input triggered it, and **steer it down** — a targeted fix with evidence, not a guess. Faster root-cause = less time to a defensible fix on a bug that carries regulatory and reputational cost.
>
> **The moat.** Weak if you compete head-on (incumbents have distribution, traces, and are feature-racing). Real only if your **feature-extraction + steering engine** is genuinely hard to replicate and becomes the thing buyers switch *for*. This is why (b) — licensing that engine rather than building the dashboard — is often the smarter shape of the same insight.
>
> **First customer.** A regulated LLM shipper (fintech/healthcare) feeling hallucination/PII pain acutely enough to pay for depth. **Risk:** this is the crowded, well-funded segment (Arize $70M Series C; Braintrust $80M Series B @ $800M; Langfuse acquired by ClickHouse Jan 2026). Winning the *dashboard* head-on is the hard way; mechanistic depth may be a feature of this market rather than a separate product — which is the central strategic question (see 4.5 → idea b).

## (a).1 The market, and the honest framing

The observability category is genuinely large and funded. The incumbents and their recent signals:

| Player | What it does | Recent signal |
|---|---|---|
| **Arize (Phoenix)** | Eval, drift, embeddings analysis; open-source arm | **$70M Series C, Feb 2025** — largest-ever AI-observability round |
| **Braintrust** | Eval-first observability | **$80M Series B @ $800M post, Feb 2026** (a16z→ICONIQ; Datadog & Databricks on cap table) |
| **Langfuse** | Open-core tracing, OTel-native | **Acquired by ClickHouse, Jan 2026** |
| **Datadog LLM Observability** | Trace root-cause, hallucination evals, **PII scanner** | **GA Jun 2024** — incumbent distribution |
| **Fiddler** | Guardrails + *explainability* (feature-importance, counterfactuals) + EU-AI-Act positioning | Classic XAI, *not* SAE/circuits |
| **LangSmith / Helicone / WhyLabs / HoneyHive** | Trace/eval/cost/drift tooling | Feature-racing |

The crucial observation: **none of them ship mechanistic (SAE/feature-circuit) interpretability.** Fiddler's "explainability" is SHAP-style feature-*importance*, not internal features. So the *gap* is real — but it sits inside an already-crowded, well-capitalized market, which makes a head-on *direct* play the hard way in.

> **The strategic fork (this is the whole decision).** Is mechanistic depth a **feature** of the observability market, or a **separate product**? If it's a feature, you will be out-distributed by incumbents who bolt it on — so you should *be the engine they bolt on* (Idea b). If it's a separate product, you need a buyer who will purchase "the why" standalone — which is exactly the regulated/high-stakes buyer of Ideas (c)/(d). This brief's bet: **not a direct dashboard play.** **[strong]**

## (a).2 Why now, and the risk

**Why now.** Budget is materializing (the Gartner 50%-by-2028 call is explicitly *explainability-driven*), and Datadog validating the category means procurement exists. **The risk** is simply that this is where the money *and* the competition both are — distribution, not method, wins dashboards, and the incumbents have the distribution. Depth alone doesn't dislodge them; it gets acquired by them. That realization is the on-ramp to Idea (b).

---

# Idea (b) — Mechanistic debugging, sold into observability incumbents (OEM)

> ## TL;DR — Idea (b) in 60 seconds
>
> **The opportunity.** Don't compete for the dashboard — **be the interpretability engine inside everyone else's.** Build the feature-extraction + steering layer and *license* it to Arize / Fiddler / Langfuse / Datadog as the mechanistic "why" behind their behavioral "what." You sell to platforms, not end-users; your product is an API/SDK, not a UI.
>
> **Why now.** The behavioral market is real (**~$2.7B, 2026**) and racing on features, **but the incumbents have little-to-no in-house MI talent** — their "explainability" is SHAP/LIME feature-attribution, not SAEs or circuits. That's a classic build-vs-buy gap: they need differentiation, you have the one capability they can't quickly staff. Goodfire proved MI-as-infrastructure is fundable (Ember, "the first hosted MI API," Dec 2024; **$150M Series B @ $1.25B, Feb 2026**, with *Salesforce Ventures* in — an enterprise-software buyer treating interpretability as a procurement category). **[strong on the talent gap; softer on whether incumbents license vs build.]**
>
> **The value to companies — concrete.** Fiddler sells EU-AI-Act governance but can only show *feature-importance*. A regulated customer asks "prove the model isn't using a prohibited factor internally." Fiddler can't — SHAP shows correlation, not the internal mechanism. *With your engine embedded:* Fiddler ships a feature-level answer ("here's the internal feature, it doesn't encode the prohibited attribute") and wins the deal. You make their "what" into a "why" — their differentiation, your recurring license.
>
> **The moat.** Being the **interpretability engine multiple platforms embed** — the standard "why" layer, with accumulated, validated feature dictionaries no single platform will rebuild. Network-effect-ish: the more platforms embed you, the more validation data and the harder to displace.
>
> **First customer.** A Series-B observability vendor needing differentiation against Datadog/Arize. **Risk:** you are *explicitly a feature* — **acquisition is the likely exit**, and a well-funded incumbent may build MI in-house instead of licensing. You're betting they'd rather buy the capability than grow it — true for most, but not all, and not forever.

## (b).1 Why this is the smartest *entry* into the big market

Idea (a) said the dashboard is crowded and depth gets out-distributed. Idea (b) flips that from a threat into the business model: **sell the depth to the people with the distribution.** The structural facts support it:

- The incumbents' explainability is **XAI (SHAP/LIME), not MI** — a genuine capability gap, not just a feature they haven't prioritized. Staffing SAE/circuits talent is hard and slow (the same scarcity that let Goodfire raise $150M).
- Goodfire *already proved the shape* — Ember is a hosted MI API with named enterprise/partner users (Microsoft, Mayo Clinic, Arc Institute, Rakuten per secondary sources — confirm before quoting). The question isn't "is MI-as-infra fundable" (it is) but "who owns the *observability-embedded* slice," which is less contested than the horizontal one Goodfire took.
- **Salesforce Ventures backing Goodfire** is the tell that enterprise-software platforms see interpretability as something they'll *procure and embed*, not necessarily build.

## (b).2 The moat and the honest risk

> **Moat ladder (weakest → strongest):** a raw SAE anyone can run → a *reliable* hosted feature-extraction + steering API → **validated feature dictionaries** (named, trustworthy features, not anonymous ones) → *embedded in multiple platforms* so you're the de-facto "why" standard → a closed loop where every platform's usage enriches your dictionaries. The embed + accumulated validation is what an incumbent can't cheaply rebuild.

**The risk, plainly.** You are a feature, so (1) **acquisition is the most likely exit** — fine if that's the goal, a ceiling if it isn't; and (2) **build-vs-buy can flip** — a Datadog-scale player might staff MI in-house rather than license. You mitigate by being embedded in *several* platforms fast (so buying you beats building, for all of them) and by owning the validation-data flywheel. **[softer — this is a bet on incumbent behavior.]**

---

# Idea (c) — Regulated / high-stakes AI verification

> ## TL;DR — Idea (c) in 60 seconds
>
> **The opportunity.** Independent, **mechanistic** model-behavior *attestations* for high-risk deployments — credit, insurance, medical triage, hiring. Not post-hoc hand-waving: **feature-level evidence** that a *prohibited factor* (race, gender, age) isn't driving the decision, produced by a neutral third party the way a financial auditor attests books.
>
> **Why now.** A hard regulatory calendar is creating budget. **EU AI Act Article 50** (transparency: chatbots, deepfakes, synthetic media) **is in force from Aug 2, 2026.** The high-risk / **Annex III + Article 13** interpretability obligations arrive **Dec 2, 2027** (deferred from an earlier date by the Digital Omnibus package). US pressure is parallel: **SR 11-7** model-risk guidance (now revised as **SR 26-2**, Apr 2026), fair-lending (ECOA), and **NYC Local Law 144** (annual independent bias audit of hiring tools, enforced since Jul 2023). **[strong on the calendar existing; softer on whether it mandates *mechanistic* depth.]**
>
> **The value to companies — concrete.** An EU-exposed insurtech must show a regulator its pricing model doesn't use a protected attribute. *Today* it files SHAP charts showing the attribute has "low importance" — a correlational argument a regulator can poke. *With a mechanistic attestation:* an independent third party certifies, at the feature level, that the internal mechanism driving the decision doesn't encode the prohibited factor — evidence, not a correlation. The value is **passing audit / avoiding fines / shipping in the EU at all**, on a deadline that creates a budget line.
>
> **The moat.** Being a **third party** (model vendors have a structural conflict — they can't credibly attest their own models) plus **accumulated regulator trust** — the same moat a Big-Four auditor has. Hard to build, very hard to copy once built.
>
> **First customer.** EU-exposed fintech / insurtech compliance teams staring down the 2027 deadline. **Risk:** (1) **the regulation keeps slipping** (the high-risk regime already deferred once, to Dec 2027); (2) **Article 13 requires "sufficient transparency," not mechanistic interpretability** — a cheaper XAI (SHAP/LIME) answer may legally suffice, and a mature audit ecosystem (Holistic AI, Credo AI, Warden AI) already sells exactly that. You're betting feature-level evidence becomes the *defensible* standard, not just the *available* one.

## (c).1 The regulatory engine, stated precisely

This is the one idea with a **hard deadline creating budget** — but you must be exact about what the law actually demands, because the gap between "transparency" and "mechanistic interpretability" is the whole risk.

| Instrument | Date | What it requires | MI-relevant? |
|---|---|---|---|
| **EU AI Act Art. 50** | In force **Aug 2, 2026** | Transparency for chatbots, deepfakes, synthetic media, emotion recognition | Disclosure, not internals |
| **EU AI Act Art. 13 + Annex III (high-risk)** | **Dec 2, 2027** (deferred) | Enough info for a deployer to *interpret output and use the system properly* | "Sufficient transparency" — **not** an SAE/circuit mandate |
| **SR 11-7 → SR 26-2** | 11-7 since 2011; revised **Apr 2026** | Conceptual soundness, ongoing monitoring, "effective challenge" of models (incl. AI/ML) | Model-risk hook; verify SR 26-2 scope |
| **NYC Local Law 144** | Enforced **Jul 2023** | **Annual independent bias audit** of hiring tools; disparate-impact testing | Independent-audit hook |
| **ECOA / fair lending (US)** | In force | Adverse-action + no prohibited factors in credit | "Prove factor X isn't driving it" hook |

## (c).2 The bet, the moat, and the two-sided risk

**The bet.** That as high-risk enforcement arrives, "we ran SHAP and the protected attribute had low importance" stops being good enough for the highest-stakes decisions, and **feature-level, independent evidence** becomes the defensible standard — and that being a *neutral third party* beats a model vendor's self-attestation (which carries an obvious conflict).

> **Moat ladder (weakest → strongest):** run SAEs on a client model → produce a feature-level attestation → do it as an *independent third party* (vendors structurally can't) → accumulate *regulator-recognized* trust and a track record → become the name a regulator expects to see on the attestation. Independence + accumulated trust is the auditor's moat, and it compounds.

**The risk, both sides.** Down: the deadline **slipped once already** and could again; and **the legal bar may be satisfiable with cheaper XAI**, where a crowded assurance market (Holistic AI, Credo AI, Fairly AI, BNH.AI, Warden AI) already competes. Up: a deferral *extends* rather than removes the requirement (more runway to build trust before the deadline bites), and the trend is unambiguously toward *more* AI accountability, not less. This is a **conviction bet on regulation biting as written** — size it to your read of that. **[softer by nature; the single biggest factual headwind is Art. 13 ≠ MI mandate.]**

---

# Idea (d) — Interpretability for finance models

> ## TL;DR — Idea (d) in 60 seconds
>
> **The opportunity.** Apply SAE/feature tools to proprietary trading and forecasting models to surface **economically meaningful latent factors** — risk aversion, regime signals, sentiment, timing — for a fund's risk and compliance functions. The product makes a black-box model **inspectable to a Chief Risk Officer (CRO) or model-risk team without exposing the alpha** (the actual trading edge). You sell *inspectability*, not the strategy.
>
> **Why now.** 2025–26 research shows this *works*: a "**Financial Brain Scan of the LLM**" (arXiv:2508.21285) trains an SAE on a model's residual stream and recovers features aligned with **recognizable economic concepts — positivity, risk aversion, attention to wealth** — and even *steers* the model more/less risk-averse without degrading performance. A Barclays paper (arXiv:2505.24650) is billed as the *first* finance application of MI — confirming the playbook is emerging but **not yet in production.** Regulators increasingly demand model-risk transparency (SR 11-7 / SR 26-2 explicitly sweep in AI/ML). **[strong on the research; softer on willingness-to-pay.]**
>
> **The value to companies — concrete.** A quant fund's model-risk (MRM) function must satisfy SR-11-7-style "effective challenge" on a black-box forecasting model — but the PM won't expose the strategy to a validator. *Today* that's a standoff: either the model stays opaque (compliance risk) or the alpha leaks (commercial risk). *With your product:* the CRO sees the model's *economically meaningful latent factors* (it's loading on a risk-aversion regime signal, not a spurious correlation) — a validation that satisfies MRM **without revealing the trades.** The value is **passing model-risk review while protecting the edge** — a problem both sides currently can't solve at once.
>
> **The moat.** A library of **validated financial feature dictionaries** (feature → named economic factor) plus the **trust to sit next to a proprietary model** — the same independence-and-judgment moat as the bio brief, in finance. Funds won't hand their alpha to just anyone.
>
> **First customer.** A quant fund or bank MRM function under SR-11-7 / SR-26-2 scrutiny. **Risk:** funds build in-house; "explaining" alpha can *destroy* it (if you can name the factor, so can a competitor); adoption is **nascent** (explicitly *not yet in production* per 2025 surveys). Smallest TAM of the four — but the sharpest wedge and the most aligned with your own thesis.

## (d).1 Why this is the most *you*-shaped bet

This idea sits directly on top of your existing project — **LLM-as-world-simulator for generating alpha.** Interpretability is how you'd *validate* that such a simulator learned **real market structure** (genuine economic factors) rather than **spurious correlations** (curve-fit noise that will blow up out of sample). So (d) is not a detour from your thesis; it's the verification layer the thesis needs anyway. If you build the simulator, you build this to trust it — and others with the same problem become customers. **[strong — this is the strategic reason to prefer (d).]**

The research backing is fresh and specific:

- **"A Financial Brain Scan of the LLM" (arXiv:2508.21285)** — SAE on the residual stream recovers *positivity, risk aversion, attention to wealth*; decomposes economic forecasts into sentiment/technical/timing concepts; steers risk-aversion up/down without degrading performance. This is the proof that SAE features on financial models map to *recognizable economic concepts.* (Caveat: it's an LLM doing economic forecasting, not yet a proprietary quant alpha model — validates the concept, not yet the exact application.)
- **"Beyond the Black Box: Interpretability of LLMs in Finance" (arXiv:2505.24650, Barclays)** — the first finance-domain MI application; dissects activations/circuits for bias and hallucination to meet regulatory transparency needs. Confirms both the demand *and* that it's pre-production.

## (d).2 The moat and the honest risk

> **Moat ladder (weakest → strongest):** run an SAE on a financial model → anonymous features → features *named* as economic factors → a *validated* feature→factor dictionary → the *trust and independence* to sit beside a fund's proprietary model without leaking it → a closed loop where usage across funds enriches the dictionary. The dictionary + trust is what a new entrant can't download.

**The risk, plainly.** (1) **Funds build in-house** — quant shops have the talent; you must be meaningfully better or more trusted-as-neutral. (2) **Explaining alpha can destroy it** — the product must surface *risk/compliance-relevant* structure (regime, risk-aversion) without revealing the *tradeable* edge; getting that line right is the core design problem. (3) **Nascent adoption** — 2025 surveys say it's *not yet in production*, so you're early (good for moat, bad for near-term revenue). Validate willingness-to-pay with 3–5 MRM/CRO functions before committing. **[softer — early market, real but unproven demand.]**

---

# §5 — Ranking the four, and what to do

| | **(a) Direct observability** | **(b) OEM into incumbents** | **(c) Regulated verification** | **(d) Finance interpretability** |
|---|---|---|---|---|
| **Market size** | Biggest (~$2.7B→$9.3B) | Big (sells into the same) | Medium, deadline-driven | Smallest |
| **Competition** | Crowded, well-funded | Light (talent gap) | Crowded XAI assurance | Nearly empty |
| **Moat** | Weak head-on | Embed + dictionaries | Independence + regulator trust | Dictionary + alpha-safe trust |
| **Why now** | Gartner 50%-by-2028 | Incumbents lack MI talent | EU AI Act (Dec 2027) | SR-11-7; 2025 research proof |
| **Main risk** | Out-distributed by incumbents | You're a feature → acquired | Reg slips; XAI suffices | Funds self-build; alpha leak |
| **Exit shape** | Hard to win standalone | Acquisition | Standalone (trust asset) | Standalone, niche |
| **Fit to your thesis** | Low | Low | Medium | **High** |

**Recommendation.**

- **For the biggest market with the least head-on competition: (b).** It turns Idea (a)'s crowded-dashboard problem into a business — sell depth to the people who own distribution. Fastest leverage; accept that the likely exit is acquisition. Goodfire already proved MI-as-infrastructure is fundable; the observability-embedded slice is less contested than the horizontal one.
- **For the bet most aligned with you: (d).** Smallest TAM, but the sharpest wedge, the emptiest field, and — decisively — **the validation layer your own LLM-as-world-simulator thesis already requires.** If you're building the simulator, you need (d) to trust it; that makes (d) a capability you'd build anyway and can sell to others with the same problem.
- **(c) is the high-variance option** — real deadline-driven budget, but gated on the regulation biting *mechanistically* (not just as cheap XAI) and not slipping again. Pursue it only if you develop conviction the EU high-risk regime holds as written.
- **Avoid (a) as a standalone dashboard play** — it's where the money *and* the competition both are, and depth alone loses to distribution.

**Next 30 / 60 / 90 days:**

1. **Pick the fork (weeks 1–3).** Decide: leverage into the big market **(b)** or align with your thesis **(d)**. They need different first conversations.
2. **If (b):** talk to 3–5 Series-B observability vendors (Arize/Fiddler/Langfuse-tier) — *"would you license a feature-level 'why' engine to differentiate against Datadog, and what would you pay?"* Reproduce an Ember-style feature-extraction + steering demo on an open LLM as proof.
3. **If (d):** talk to 3–5 quant-fund / bank MRM or CRO functions — *"would you pay to make a black-box model inspectable for model-risk review without exposing the strategy?"* Reproduce the arXiv:2508.21285 "financial brain scan" on a public forecasting model as proof, and design the *alpha-safe* boundary (what you surface vs what you hide).
4. **Either way, watch the regulation (ongoing).** EU AI Act Art. 13 (Dec 2027) and SR 26-2 scope determine whether (c) ever becomes the biggest of the four — be ready to pivot into it if the mechanistic bar gets written in.

**The honest caveat.** Across all four, the method (SAEs) is open and the *willingness to pay* is the unproven variable — Goodfire's raise proves *investors* believe, not that *enterprises buy at scale* yet. Treat the demand conversations in step 2/3 as the gate before building. And on (c)/(d) specifically, the two biggest factual headwinds are real: **Article 13 is "transparency," not a mechanistic mandate**, and **SHAP/LIME are regulator-accepted substitutes** — your entire pitch must argue why *feature-level* evidence is worth the premium over them.

---

### Sources

**Observability market & incumbents:** market ~$2.69B 2026 → $9.26B 2030 (confident-ai.com, Business Research Company — single-source, treat as soft) · Gartner 50%-by-2028, explainability-driven (digit.fyi; cxotoday.com) · Arize $70M Series C (arize.com) · Braintrust $36M A / $80M B @ $800M (forbes.com; chatforest.com) · Langfuse→ClickHouse Jan 2026 (digitalapplied.com) · Datadog LLM Observability GA + PII scanner (datadoghq.com) · Fiddler XAI + EU-AI-Act positioning (fiddler.ai). **MI-as-infrastructure:** Goodfire $50M A (Apr 2025, Anthropic's first startup investment) + $150M B @ $1.25B (Feb 2026, Salesforce Ventures) + Ember Dec 2024 (prnewswire.com; siliconangle.com; goodfire.com; research.contrary.com) · Transluce (nonprofit, Steinhardt/Schwettmann; transluce.org; manifund.org). **Regulation:** EU AI Act Art. 50 Aug 2 2026 (artificialintelligenceact.eu) · Art. 13 + Annex III high-risk deferred to Dec 2 2027 via Digital Omnibus (usercentrics.com; fontvera.eu) · SR 11-7 → SR 26-2 Apr 2026 (glacis.io; bespokementis.com) · NYC Local Law 144 (warden-ai.com) · XAI assurance ecosystem: Holistic AI, Credo AI, Fairly AI, BNH.AI, Warden AI; SHAP/LIME (glacis.io; dataiku.com). **Finance interpretability:** "A Financial Brain Scan of the LLM" (arXiv:2508.21285; SSRN 5412277) · "Beyond the Black Box: Interpretability of LLMs in Finance," Barclays (arXiv:2505.24650) · SR 11-7 MRM context.

*All figures verified against November 2026 web sources; treat market figures (single-analyst-source), early-stage valuations, and preprint claims as directional. Flags to re-check before a pitch: the ~$2.7B figure is the **2026 market size, not a 2028 projection**; SR 11-7 may be **superseded by SR 26-2** — verify scope; Goodfire's named-customer list comes from secondary sources — confirm against a primary source; Article 13 requires **"sufficient transparency," not mechanistic interpretability** — the central legal nuance for Ideas (c)/(d).*
