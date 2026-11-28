% The Inference & Serving Layer
% Daniel Nurieli — venture brief
% November 2026

**Prepared for:** Daniel Nurieli & co-founder (ML researcher) — opportunity deep-dive
**Date:** November 2026
**Scope:** Four ways to build a company in the inference/serving layer — the plumbing that runs models in production — as spend shifts decisively from training to inference. Ranges from the broadest, fastest-to-revenue bet (an "intelligence router" that cuts token bills) to the deepest, most-defensible one (serving runtimes purpose-built for modalities general LLM servers handle badly: robot policies, bio, video).
**Status:** Working document — decision aid, not investment diligence. Every number is labelled and sourced; verify before any pitch.

---

## TL;DR — the whole document in one minute

2026 is the year inference spend overtook training (Gartner: inference is now 55% of AI-IaaS spend; enterprise AI spend hit ~$177B, up ~5.4x YoY). When the bill moves from a one-time training cost to a *recurring* per-token cost, a market forms for anyone who can make that recurring cost smaller or make underserved models run at all. That creates four bets, from broadest/fastest to deepest/most-defensible:

- **(B) Intelligence router + semantic cache — "cut the token bill 40–80%."** A drop-in layer that routes each call to the *cheapest model that passes a quality bar*, caches semantically-equivalent calls, and auto-selects quantization — priced as a *cut of what you save.* The arbitrage is real (open models run ~45–80x cheaper per task, 100x+ on easy ones; reasoning models emit 3,000–8,000 billed "thinking" tokens). LiteLLM/OpenRouter proved the plumbing; **nobody owns the optimization/savings layer or prices on savings.** **Fastest to revenue; the crowdedest lane.**
- **(Vertical) Fine-tune-and-serve a modality.** Fine-tune open-weight models into best-in-class specialists for one high-value vertical (legal drafting, medical coding, insurance claims), serve them multi-tenant via LoRA, **sell outcomes, not tokens.** Proven by Harvey (built "Tenet" on open-weight Kimi K3, ~60% cheaper). **Best margins; you're now an app company, not infra.**
- **(A) Serving runtime for VLA (vision-language-action) robot policies.** A runtime purpose-built for robot control — async/action-chunked inference, sub-4-bit action quantization, action caching — to hit **30+ Hz on a single edge GPU** (RTX 4090 / Jetson Thor) rather than a datacenter. General LLM servers (vLLM/TGI) fit this *badly*. **No funded pure-play exists — the clearest whitespace, the earliest market.**
- **(E) Serving layer for bio / scientific / world-video models.** A serving stack for non-text foundation models — protein/genomics (ESM, Evo2, Boltz), world/video diffusion (Cosmos) — whose compute profiles (cubic "triangle" attention, huge activations, 20–50-step diffusion loops) general LLM servers handle poorly. High-memory Blackwell finally makes hosting them tractable. **Deep systems moat; narrow TAM per modality.**

**The through-line.** (B) and (Vertical) are *business/GTM* bets on a known-good arbitrage; (A) and (E) are *systems-engineering* bets where the moat is modality-specific expertise general servers can't match. Pick by which muscle your team has: distribution/product, or low-level systems. **[strong]**

**Recommendation up front.** For fastest revenue and the simplest sale, **(B)** — but it's crowded, so the whole bet rides on the *savings-share pricing* and *auto-quantization* wedges nobody else has. For the most *defensible* and most *you*-shaped (a research-heavy team), **(A)** is the sharpest: genuinely empty, technically deep, and riding the robotics wave. Full reasoning in §5.

---

## How to read this

Each idea opens with its own **TL;DR box** — opportunity, why now, value to companies (with a concrete example), moat, first customer, and the honest risk — so you can judge any of the four standalone. Then each is fleshed out. Plain-English on first use; claims labelled **[strong]** / **[softer]**. A closing section ranks them.

> **One definition to anchor everything.** **Inference** is running a trained model to get an answer (vs **training**, which builds it). The **serving layer** is the software that does this efficiently at scale — batching requests, managing GPU memory, minimizing latency and cost. The dominant general-purpose LLM servers are **vLLM** and **TGI**. The entire thesis of this brief: those servers are tuned for *text chat*, and both the *economics* (B, Vertical) and the *other modalities* (A, E) leave large, ownable gaps around them.

---

# Idea (B) — Inference-optimization middleware / "intelligence router"

> ## TL;DR — Idea (B) in 60 seconds
>
> **The opportunity.** A drop-in router + semantic cache that cuts a company's token bill **40–80%** by (1) routing each call to the *cheapest model that passes a quality bar*, (2) caching semantically-equivalent calls (a cache hit = 100% savings on that call), and (3) auto-selecting quantization — sold on **measurable savings (you take a cut of what you save).** The customer changes one API endpoint and their bill drops; you get paid from the delta.
>
> **Why now.** The token-price curve crossed below the point where routing beats using one frontier model for everything. The gap between frontier and open-weight models at similar quality on easy tasks is **~45–80x per completed task and 100x+ per token**, while the **reasoning-token explosion** (3,000–8,000 billed "thinking" tokens per call; an o3 call can bill like an $80/Mtok model) makes over-provisioning ruinous. LiteLLM/OpenRouter proved the plumbing works and buyers will route; **nobody owns the optimization/savings layer, and nobody prices on savings or auto-selects quantization.** **[strong on the arbitrage; softer on routing quality — see risk.]**
>
> **The value to companies — concrete.** A mid-size AI-native SaaS runs a support/summarization product on GPT-class frontier models for everything, at a ~$150k/mo bill. Most of its calls are *easy* (classification, short summaries) and a cheap open model clears the bar — but it has no infra team to build routing, so it over-pays on every call. *With your product:* easy calls route to a model ~50–100x cheaper, repeat queries hit the semantic cache, and the bill drops to ~$50–90k/mo. You charge, say, 25% of the ~$70k/mo saved — *aligned incentives, zero up-front risk to the buyer.* The value is **cash saved on a line item the CFO already watches.**
>
> **The moat.** Thin on plumbing (LiteLLM is open-source), real on (1) the **quality-bar routing policy** (proving the cheap model actually passed — the hard, trust-critical part), (2) **accumulated routing/quality telemetry** across customers (you learn which model wins which call-type; they can't), and (3) **savings-share billing** that makes you a no-brainer to adopt and painful to rip out (you're measured in cash returned). **[softer — routing quality is contested; see risk.]**
>
> **First customer.** A mid-size AI-native SaaS with a **$50k–500k/mo** inference bill and no infra team (enterprise LLM spend now averages ~$7M/yr/company — the band is populated). **Risk:** the lane is crowded (LiteLLM, OpenRouter, Martian, Not Diamond, Portkey, Requesty, NVIDIA/Databricks routers) and **independent benchmarks show many routers barely beat "just use one good model"** (on RouterArena, a leading router ranked *last*). Your defensibility is *provable* savings + savings-share pricing + the quantization angle — not routing per se.

## (B).1 The arbitrage, quantified

The bet rests on a price gap that is now large enough to be worth engineering around:

| | Frontier (output $/Mtok) | Open-weight via provider (output $/Mtok) | Gap |
|---|---|---|---|
| Premium tier | Claude Opus 4.5 **$25**, GPT-5 **$10**, Gemini 2.5 Pro **$10** | — | — |
| Cheap-but-capable | — | Llama 3.3 70B **$0.32–0.79**, DeepSeek V3 **$0.32**, Qwen2.5 72B **$0.40** | **~30–80x/token** |
| Per *completed task* | ~$1.80–3.25/task | ~$0.04/task | **~45–80x** |

Two forces make this *actionable*, not just a curiosity:
- **Easy tasks dominate and don't need frontier.** On easy calls where a cheap open model clears the bar, the per-token gap genuinely reaches 100x+. The best open models trail frontier by only ~4 months on capability (Epoch AI) — so the set of calls a cheap model can handle keeps growing.
- **The reasoning-token explosion punishes over-provisioning.** Reasoning models emit 3,000–8,000 hidden "thinking" tokens billed at output rate before a ~300-token answer; you can "run DeepSeek-R1 thirty times for the price of one Opus call." Routing *away* from frontier reasoning where it isn't needed is where the big money now is. **[strong]**

Evidence routing works, honestly stated: **RouteLLM** (Berkeley/LMSYS, ICLR 2025) hit ~95% of GPT-4 quality while sending only 14% of calls to GPT-4 — but its headline "85% cheaper" is a best-case single-benchmark figure (the paper's conservative claim is "over 2x in certain cases"). Vendor claims of 40–98% savings are unverified, and **independent benchmarks (RouterArena, a HuggingFace teardown titled "Do LLM Routers Actually Route? Not much!") found many routers add little value.** So: build the thesis on *RouteLLM + semantic caching*, treat vendor numbers skeptically, and make *provable, audited savings* the product. **[strong — this honesty is the pitch: you measure and prove, others claim.]**

## (B).2 The competitive map, and where the white space actually is

| Player | What it is | Does it own the "savings" layer? |
|---|---|---|
| **LiteLLM** | OSS proxy, 100+ providers, routing + semantic cache; ~$7M ARR | Plumbing, not savings-priced |
| **OpenRouter** | Marketplace, :nitro/:floor routing; ~$1.3B, >1 quadrillion tok/yr; reportedly being acquired by Stripe | Marketplace markup, **no semantic cache** |
| **Martian / Not Diamond** | Pure routers | Per-call, not savings-share; quality contested |
| **Portkey** | Gateway + semantic cache + routing; acquired by Palo Alto Networks | Observability, not savings-priced |
| **NVIDIA / Databricks routers** | OSS / gateway features | Feature, not a product |

**The genuine white space (verified, unvalidated):** *no* established player (1) **prices as a cut of savings** (everyone charges per-token markup, seat, or OSS+enterprise), or (2) **auto-selects quantization** (routing to a 4-bit vs 16-bit serving of the *same* model by task). Those two — *savings-aligned billing* + *the quantization dial* — are your differentiators. The semantic-cache value is well-proven (GPTCache 40–70% savings, 60%+ hit rates on repetitive queries; stacked L1+L2 cut 54% on a 10M-req/mo workload). **[strong on the whitespace existing; softer on whether it's defensible vs a fast-follow from LiteLLM/OpenRouter.]**

## (B).3 Why now & the honest risk

**Why now.** Inference crossed over training in 2026; the price gap and reasoning-token tax make the arbitrage worth real money; the buyer pool is populated (~$7M/yr avg enterprise LLM spend, 74% of startups say inference is most of their compute). **The risk:** routing quality is genuinely contested — if the cheap model *doesn't* clear the bar and quality silently drops, you lose trust instantly; and the plumbing is commoditized, so a well-funded incumbent (OpenRouter-at-Stripe) could add savings-share billing in a quarter. You win only by being *measurably, auditably* better on savings-at-fixed-quality and by owning the quantization dial nobody else has. **[softer — crowded lane; the wedge is pricing + quant, not routing.]**

---

# Idea (Vertical) — Fine-tune-and-serve a vertical modality

> ## TL;DR — Idea (Vertical) in 60 seconds
>
> **The opportunity.** Pick one high-value vertical (legal drafting, medical coding, insurance claims), **fine-tune open-weight models into best-in-class specialists**, and serve them **multi-tenant via LoRA** (one base model in GPU memory, thousands of cheap per-customer adapters stacked on top) — **selling outcomes, not tokens** (per coded chart, per processed claim, per drafted document).
>
> **Why now.** Multi-tenant LoRA serving is production-mature (S-LoRA ~2,000 adapters/GPU, 4x vLLM throughput; LoRAX/vLLM multi-LoRA; per-tenant cost stays ~flat, ~60–95% infra savings vs dedicated). And the approach is *proven at the top*: **Harvey** built "Tenet" on **open-weight Kimi K3**, RL-tuned to beat frontier on legal rubrics at **~60% lower cost** (~$400M ARR). Outcome-based pricing is already standard in medical coding (CodaMetrix, Fathom, Nym all charge per chart/encounter). **[strong on the tech + Harvey; softer that most verticals' stacks are undisclosed.]**
>
> **The value to companies — concrete.** A medical-coding operation pays humans to code charts, slowly and expensively. *With a fine-tuned specialist served per-outcome:* 90%+ of charts are coded autonomously, the operator pays only for *successfully coded encounters* (Fathom's model), and the cost per chart drops while throughput rises. You're not selling "tokens" or "a model" — you're selling **coded charts / processed claims / drafted briefs**, a unit the buyer already budgets. Margins are yours to keep because your *serving cost* (open model + LoRA) is a fraction of what a frontier-API competitor pays.
>
> **The moat.** (1) The **fine-tuned adapters + the proprietary vertical data/RL rubrics** that make them best-in-class (not downloadable), (2) **multi-tenant LoRA economics** that let you undercut frontier-API competitors on cost while matching quality, and (3) **outcome-pricing lock-in** (you're embedded in their workflow and paid on their output). **[strong]**
>
> **First customer.** A vertical operator who currently pays humans or frontier-API prices for a repetitive, high-volume task (a medical-coding company, a mid-market law firm, an insurance TPA). **Risk:** you become an *app company*, not infra — you compete with well-funded vertical leaders (Harvey $15B+, EvenUp $2B+, Legora); and Harvey's own data shows that when frontier "advisor" models stay in the loop for hard queries, **total spend can go** *up* **— open fine-tunes are complementary, not a clean substitute.** Pick a vertical where the task is narrow enough that an open specialist genuinely suffices.

## (Vertical).1 Why the economics work — and the honest asterisk

The core unlock is **multi-tenant LoRA serving**: you keep *one* copy of a base model in GPU memory and attach thousands of small, cheap per-customer "adapters" (LoRA = a few MB each) that specialize it — so serving 200 customer fine-tunes costs roughly the same as serving one (~$15k/mo on a single H200 in one worked example; break-even ~30 tenants). That's what lets you *sell outcomes*: your marginal cost per chart/claim is tiny, so you can price on the customer's unit and keep the spread.

| Tech | What it gives you |
|---|---|
| **S-LoRA** | ~2,000 adapters on one GPU; 4x vLLM, ~30x PEFT throughput |
| **Punica** | ~12x throughput vs SOTA; batches across *different* adapters |
| **LoRAX (Predibase→Rubrik)** | Thousands of adapters/GPU, hot-swap per request, JIT load |
| **vLLM multi-LoRA** | Production-mature; batch different adapters in prefill+decode |

**The proof case:** Harvey's "Tenet" (open Kimi K3, RL-tuned to beat GPT-5.5/Opus on legal rubrics, ~60% cost cut) validates "fine-tune open → best-in-class vertical specialist." **The asterisk:** Harvey runs a *hybrid* — open "worker" models + frontier "advisors" for high-stakes queries — and one report notes total spend went *up* when frontier stayed in the loop. So the clean "replace frontier with an open fine-tune" thesis holds only where the vertical task is narrow enough that the specialist genuinely suffices (medical coding and claims look better than open-ended legal reasoning here). Most other vertical leaders (EvenUp, Legora, CodaMetrix) **don't disclose their stack**, and Nym is explicitly *non-LLM* (deterministic linguistics) — so treat "everyone will do this" as unproven. **[softer — one marquee proof, broad adoption unconfirmed.]**

## (Vertical).2 The moat, laddered, & the risk

> **Moat ladder (weakest → strongest):** fine-tune an open model (anyone can) → fine-tune on *proprietary vertical data* + RL rubrics → serve it multi-tenant via LoRA at a cost frontier-API rivals can't match → price on *outcomes* so you're embedded in the workflow → a closed loop where customer usage generates more labeled vertical data that sharpens the adapters. The data + workflow embedding is the moat; the LoRA serving is the cost advantage that funds the margin.

**The risk.** You're an **app company now**, fighting funded vertical incumbents and the frontier labs' own verticalization — and the Harvey asterisk warns that open fine-tunes may *complement* rather than *replace* frontier, compressing the savings story. Win by picking a vertical with a *narrow, high-volume, outcome-measurable* task where an open specialist is genuinely enough. **[softer]**

---

# Idea (A) — Inference runtime for VLA (robot) policies

> ## TL;DR — Idea (A) in 60 seconds
>
> **The opportunity.** A serving runtime **purpose-built for vision-language-action (VLA) policies** — the models that turn camera input + an instruction into robot motor commands — doing **asynchronous / action-chunked inference, sub-4-bit action quantization, and action caching** to hit **30+ Hz control on a single edge GPU (RTX 4090 / Jetson Thor)** instead of a datacenter. General LLM servers (vLLM/TGI) are built for a chat request/response loop and fit the observation→action control loop *badly*.
>
> **Why now.** VLAs went real in 2025–26 (π0, GR00T N1.7, OpenVLA, SmolVLA) and control-rate demands jumped ~67x (RT-1 ~3 Hz → π0 ~50 Hz); tasks measurably fail at low frequency (one insertion: 80% success at 50 Hz, 20% at 15 Hz). The edge-latency gap is real and quantified: π0.5 runs at only ~4–7.5 Hz *eager* on Jetson Thor and needs compile + quantization to reach 20–40 Hz. All the needed techniques (Real-Time Chunking, VLA-Cache, sub-4-bit VLA quant like HoloQ-VLA) exist as **2025–26 research scattered across papers with no unified productized runtime.** **[strong on the gap; softer because the market is early.]**
>
> **The value to companies — concrete.** A humanoid/manipulation startup has a trained π0-class policy but it runs too slowly on their on-robot GPU — so either control is jerky (tasks fail at low Hz) or they bolt a datacenter GPU to a robot (impossible for a shipped product). *With your runtime:* action-chunking overlaps inference with execution, sub-4-bit action quantization and caching cut per-step latency, and the policy hits 30+ Hz on the robot's own Jetson — the difference between a demo and a product. You sell **real-time control on hardware they can actually ship.**
>
> **The moat.** Deep **modality-specific systems expertise** — async chunking, action-space quantization, cross-frame action caching, hard real-time scheduling — that general LLM-server teams don't have and that compounds across robot embodiments. A runtime that becomes the default way to deploy VLAs on the edge. **[strong on depth; the risk is TAM/timing.]**
>
> **First customer.** A humanoid / manipulation robotics startup with a trained policy and an edge-deployment bottleneck (the many companies downstream of π0 / GR00T who aren't Physical Intelligence). **Risk:** narrow, *early* TAM (robotics deployment is still nascent), and the model labs (Physical Intelligence, NVIDIA) may bundle their own serving — though none sells a standalone VLA runtime today, which is the whole opening.

## (A).1 Why general LLM servers fail here (the technical heart)

A chat server's contract is *prompt in → text stream out*, optimized for throughput over many independent requests. A robot's contract is a **tight, hard-real-time observation→action loop**: every ~30–50 ms the policy must emit the next motor command, continuously, or the robot stutters and tasks fail. Three mismatches make vLLM/TGI the wrong tool (primary-source validated):

- **Continuous action chunks, not tokens.** VLAs emit *action sequences* via diffusion/flow heads (π0 predicts 50-step chunks), not discrete text tokens — a different output contract entirely.
- **Hard real-time guarantees.** Chat servers optimize average throughput; robots need bounded *per-step* latency. One insertion task: 80% success at 50 Hz, 36% at 30 Hz, 20% at 15 Hz — latency *is* task success.
- **Async overlap of inference with execution.** The robot must execute the current action chunk *while* the next is being computed (Action Chunking / Real-Time Chunking). General servers have no notion of this.

The ingredients you named all map to live 2025–26 research, but **fragmented across papers with no unified edge runtime:**

| Ingredient | State of the art (2025–26) |
|---|---|
| **Async / action chunking** | Real-Time Chunking (Physical Intelligence + Berkeley, NeurIPS 2025) — next chunk while executing current, no retraining; follow-ons VLASH, FutureRTC |
| **Sub-4-bit action quant** | HoloQ-VLA (W4A4 training-free), QuantVLA, EaqVLA, Lite VLA (NF4) |
| **Action caching** | VLA-Cache (NeurIPS 2025, cross-frame token reuse), rMuscle, Spec-VLA |
| **Edge runtimes (all early/academic)** | vla.cpp, Kairos, X Square Robot's "Scaling VLA Serving" (arXiv:2611.14969); Intel OpenVINO Physical AI GA slated 2H 2026 |

**The whitespace, verified:** *no funded startup found whose sole product is a VLA-specific serving runtime.* Physical Intelligence raised ~$1B at ~$11B but builds *models*, not serving infra. The edge-latency gap is real and measured (Jetson Thor: 2070 FP4 TFLOPS, 128 GB, but π0.5 is 254 ms *eager* → 132 ms compiled → ~49 ms with TensorRT; GR00T N1.7 reaches ~28 Hz only with TensorRT at 120 W). **[strong — this is the clearest open space of the four.]**

## (A).2 The moat & the risk

> **Moat ladder (weakest → strongest):** wrap an open VLA in a script → async chunking that overlaps inference + execution → sub-4-bit *action-space* quantization tuned per policy → cross-frame action caching → a unified runtime that's the *default* way to ship VLAs on an edge GPU across many embodiments → an ecosystem (model zoo + hardware targets) that compounds. The systems depth is hard to replicate; the risk is whether the market is big enough *yet*.

**The risk, plainly.** **Narrow, early TAM** — robotics deployment is nascent, so you may be early by a year or two; and the **model labs may self-serve** (NVIDIA bundles GR00T tooling; Physical Intelligence could ship serving). You mitigate by being modality-horizontal (work across π0/GR00T/OpenVLA and across Jetson/4090) so you're the neutral runtime none of the labs want to build for *each other's* models. **[softer on timing; strong on there being no incumbent.]**

---

# Idea (E) — Serving layer for bio / scientific & world-video models

> ## TL;DR — Idea (E) in 60 seconds
>
> **The opportunity.** A serving layer for **non-text foundation models** — protein/genomics (ESM3, Evo2, Boltz-2), world/video diffusion (Cosmos) — whose compute profiles (cubic "triangle" attention, huge activations, 20–50-step diffusion loops) general LLM servers handle *poorly*. You run these model classes faster and cheaper than anyone using vLLM/TGI, because you've built the kernels and scheduling their internals actually need.
>
> **Why now.** The explosion of **open** bio models (ESM-class, AlphaFold3-class, Evo2) and world/video diffusion-transformers created whole modalities where **no mature serving stack exists** — and the hardware shift to **high-memory Blackwell** (B200 192 GB, GB300 288 GB/GPU) finally relaxes the memory wall that made hosting them intractable. The gap is being filled *one model class at a time by hand-built academic stacks* (SGLang-Diffusion for video, Blitz/MegaFold/LMI4Boltz for protein diffusion) — i.e. nobody has productized it. **[strong on the technical gap; softer on TAM.]**
>
> **The value to companies — concrete.** A biotech runs Boltz-2 for structure+affinity prediction on generic infra; inference VRAM balloons from ~8 GB at 256 residues to ~38 GB at 1024 (cubic triangle attention), so long sequences OOM or crawl, and they over-provision GPUs to compensate. *With your serving layer:* custom kernels + memory offloading (the LMI4Boltz approach raised capacity ~50%) run the same model on cheaper hardware, faster — they get more predictions per GPU-dollar. Same for a video-gen startup running a Cosmos-class DiT through a generic server that doesn't shard the 3D latents or cache across diffusion steps. You sell **more throughput per GPU on models the generic servers mishandle.**
>
> **The moat.** **Modality-specific systems expertise** — the custom attention/diffusion kernels, memory offloading, and sharding these architectures need — which general-server teams lack and which compounds per modality. **[strong on depth; narrow TAM per vertical is the catch.]**
>
> **First customer.** A biotech or a generative-video startup serving an internal non-text model inefficiently on generic infra (running Boltz/ESM/Cosmos through Modal/Baseten/Replicate "your-container" setups with no architecture-specific optimization). **Risk:** narrow TAM per modality, and the model labs may self-serve — plus you're effectively racing the open-source specialized stacks (SGLang-Diffusion, FastFold) that are already appearing for free.

## (E).1 Why general servers fail here (the technical heart)

vLLM/TGI are built around *autoregressive text decode* — one token at a time, KV-cache reuse, sequence-parallel batching. The valuable non-text models don't look like that at all:

- **Protein / AlphaFold3-class (ESM, Boltz, Evo2).** Process joint 1D-sequence + 2D-pairwise representations through "triangle attention" that scales **cubically** with sequence length, plus an iterative diffusion module predicting atom coordinates. Naive framework ops use ~4x more memory than optimized kernels; Boltz-2 VRAM goes ~8 GB → ~38 GB from 256 → 1024 residues. Evo2 uses StripedHyena-2 (not even a standard transformer). vLLM/TGI "do not list diffusion architectures in their registries." A whole cottage industry of hand-built stacks (MegaFold, FastFold, SeedFold, Blitz, LMI4Boltz) exists *only* to fix this.
- **World / video diffusion (Cosmos-class DiT).** Run a 20–50-step denoising loop over 3D spatiotemporal latents — each step is a full transformer forward pass; cost scales with steps × spatial × temporal, fundamentally unlike token-by-token decode. **SGLang-Diffusion** (LMSYS, Feb 2026) exists precisely because its optimizations (token-level sequence sharding, "Parallel Folding," height-wise VAE sharding, per-request cache isolation) **explicitly do not apply to LLM serving.**

**The hardware tailwind:** Blackwell's memory (B200 192 GB @ 8 TB/s; GB300 288 GB/GPU, ~20 TB/rack) directly relaxes the single-GPU memory wall that bottlenecks triangle attention and large video activations — making "host these finally tractable" a 2026 reality, not a 2024 wish. **[strong]**

## (E).2 The moat, the risk, and the honest competitive read

> **Moat ladder (weakest → strongest):** run the model on generic infra → add one architecture-specific kernel → a full optimized serving path for one modality (protein *or* video) → cover several non-text modalities with shared infra → become the default non-text serving layer with a model zoo + hardware-tuned backends. The kernel/systems depth is the moat; breadth across modalities is the scale story.

**The risk, plainly.** **Narrow TAM per modality** (how many biotechs serve a *big* internal model inefficiently?), **labs may self-serve**, and — distinctively for (E) — **the specialized stacks are appearing as open source** (SGLang-Diffusion, FastFold, LMI4Boltz are free), so your productization must out-run a moving open frontier and sell *managed convenience + breadth + hardware tuning*, not merely "we made it faster." The current servers (Modal, Baseten at $13B, Replicate, Together) are all *general* "run-your-container" platforms with no architecture-specific optimization — that's the gap, but it's a gap partly being filled for free. **[softer — deepest moat, narrowest and most-contested-by-OSS market.]**

---

# §5 — Ranking the four, and what to do

| | **(B) Router** | **(Vertical) FT-and-serve** | **(A) VLA runtime** | **(E) Bio/video serving** |
|---|---|---|---|---|
| **What kind of bet** | Business/GTM | App company | Systems | Systems |
| **Speed to revenue** | Fastest | Fast | Medium | Medium |
| **TAM** | Huge (all inference buyers) | Large per vertical | Narrow, early (robotics) | Narrow per modality |
| **Competition** | Crowded (LiteLLM/OpenRouter+) | Funded vertical leaders | **None (pure-play)** | OSS specialized stacks |
| **Moat** | Thin plumbing; pricing + quant wedge | Data + LoRA economics + outcome lock-in | Deep systems, no incumbent | Deep kernels; OSS-contested |
| **Why now** | Inference>training; 45–100x gap; reasoning tax | LoRA mature; Harvey proof | VLAs real; edge-latency gap | Open bio/video + Blackwell memory |
| **Main risk** | Routing quality contested; fast-follow | Becomes an app co; Harvey asterisk | TAM early; labs self-serve | TAM narrow; OSS catches up |
| **Fit to a research-heavy team** | Medium | Medium | **High** | **High** |

**Recommendation.**

- **For fastest revenue and the simplest sale: (B).** But it's the crowdedest lane and routing quality is genuinely contested — so only pursue it if you commit to the two unclaimed wedges (**savings-share pricing** + **auto-quantization**) and to *proving* audited savings where competitors merely claim them. If those two don't differentiate you in customer conversations, don't enter.
- **For the most defensible and most *you*-shaped: (A).** It's the clearest whitespace (no funded pure-play), technically deep in exactly the way a research team wins, and rides the robotics wave. The catch is timing — you may be ~1–2 years early. If you believe robot deployment scales on schedule, this is the sharpest bet.
- **(E) is (A)'s sibling** — same "systems-moat, modality general servers botch" logic, but its market is narrower *and* partly served by free OSS stacks, so it's a weaker version of the same idea unless you have a specific bio/video design partner.
- **(Vertical) is the highest-margin but least-infra bet** — pursue only if you'd rather be an *app* company in one vertical, accept competing with funded leaders, and have picked a task narrow enough that an open specialist genuinely replaces frontier (the Harvey asterisk is the warning).

**Next 30 / 60 / 90 days:**

1. **Pick systems vs business (weeks 1–2).** (A)/(E) reward a low-level systems team; (B)/(Vertical) reward distribution/product. Choose honestly against your team's muscle.
2. **If (B):** instrument 2–3 friendly SaaS workloads, prove *audited* savings-at-fixed-quality with RouteLLM + semantic cache + a quantization dial, and test whether CFOs bite on *savings-share* pricing. That pricing test is the gate.
3. **If (A):** reproduce π0 / GR00T on a Jetson Thor or RTX 4090, implement Real-Time Chunking + one quantization + action caching, and *measure* the Hz you hit vs eager baseline. The Hz delta on real hardware *is* the pitch — then find 3–5 robotics startups with the edge-deployment bottleneck.
4. **Either way:** talk to 5 buyers in the chosen lane before building beyond a demo. The arbitrage/gap is proven; *willingness to pay at your price* is not.

**The honest caveat.** Every idea here rests on a *real, verified* technical gap — but each has a specific headwind: (B) is crowded and routing quality is contested; (Vertical)'s clean-substitution story has the Harvey asterisk; (A) may be early; (E) races free OSS. The gates above (pricing test for B, Hz measurement for A) exist to kill the idea cheaply if the headwind wins. Run them before committing.

---

### Sources

**Pricing & arbitrage:** GPT-5 / o-series pricing (simonwillison.net; pricepertoken.com; apievangelist.com) · Claude Opus 4.5 $5/$25, Sonnet 4.5 $3/$15 (anthropic.com) · Gemini 2.5 Pro (tokenscost.com) · open-weight pricing DeepInfra/Together/Groq (perkstack.co) · per-token vs per-task gap (ylnhari.medium.com; ertas.ai) · reasoning-token tax (tokenmix.ai; aicostcheck.com). **Routers & cache:** LiteLLM $7M ARR (dealroom.co) · OpenRouter ~$1.3B / Stripe (sacra.com) · Martian (pulse2.com) · Not Diamond (notdiamond.ai) · Portkey→Palo Alto (atlan.com) · NVIDIA LLM Router (developer.nvidia.com) · Databricks AI Gateway (databricks.com) · RouteLLM (arXiv:2406.18665; lmsys.org) · RouterArena skepticism (arXiv:2510.00202; huggingface.co/blog/PeterKruger) · GPTCache/Helicone savings (spheron.network; pristren.com; dev.to/tokenmixai). **Buyer/market:** Menlo 2026 State of Enterprise AI $177B (finance.yahoo.com; menlovc.com) · Gartner inference>training (gartner.com) · inference-cost stats (voxbooster.com). **LoRA serving:** S-LoRA (arXiv:2311.03285) · Punica (arXiv:2310.18547) · LoRAX (github.com/predibase/lorax) · vLLM multi-LoRA (inferless.com) · economics (clusterbid.com). **Vertical apps:** Harvey/Tenet open-weight (zenml.io; fireworks.ai) · EvenUp $2B (lawnext.com) · Legora (techcrunch.com) · CodaMetrix (hitconsultant.net) · Fathom/CVS (hitconsultant.net) · Nym non-LLM (medcitynews.com) · insurance claims (forbes.com) · Predibase→Rubrik (techcrunch.com) · Together $8.3B / Fireworks $17.5B (cloudzero.com; multiples.vc). **VLA:** RT-2/OpenVLA/Octo (en.wikipedia.org; voxel51.com) · π0 (fusheng-ji.github.io) · GR00T N1.7 (arXiv:2503.14734; github.com/Nvidia/Isaac-GR00T) · frequency-sensitivity (arXiv:2609.37552) · ACT/RTC (arXiv:2510.07077; pi.website; arXiv:2506.07339) · Jetson Thor + measured latency (developer.nvidia.com; forums.developer.nvidia.com) · quantization (arXiv:2505.21567) · VLA-Cache (arXiv:2502.02175) · why vLLM fails (arXiv:2610.09307; arXiv:2605.08168) · X Square (arXiv:2611.14969). **Bio/video serving:** ESM3 (github.com/evolutionaryscale/esm) · Evo2 (arcinstitute.org/tools/evo) · Boltz / LMI4Boltz (github.com/tlitfin/lmi4boltz; biorxiv 2025.10.29.684571) · AF3 complexity (arXiv:2506.20686; arXiv:2510.18870) · Cosmos (blogs.nvidia.com) · video-DiT serving (arXiv:2605.06892; AdaCache arXiv:2411.02397) · SGLang-Diffusion (lmsys.org/blog/2026-02-16) · Blackwell memory (axecompute.com) · Modal/Baseten/Replicate (modal.com; convergedigest.com).

*All figures verified against November 2026 web sources; treat 2026 valuations and funding (several surfaced via aggregators/press, not primary filings), vendor savings claims, and preprint results as directional. Flags to re-check before a pitch: the "100x gap" is real on easy tasks but ~45–80x per completed task on hard ones; router savings claims are contested (build on RouteLLM + semantic cache, not vendor numbers); savings-share pricing and auto-quantization are genuine but unvalidated whitespace; Harvey's hybrid stack shows open fine-tunes can be complementary, not a clean frontier substitute.*
