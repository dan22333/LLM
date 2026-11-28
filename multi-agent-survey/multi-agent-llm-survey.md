---
title: "Multi-Agent LLM Systems"
author: "Daniel Nurieli"
date: "November 2026"
---

# Executive Summary

This survey maps the literature on **multi-agent systems built from large language models (LLMs)** — collections of LLM "agents" that converse, critique, vote, and coordinate toward a shared goal. It is organized around three questions that correspond to three real design tensions in the field, framed by a foundational overview of the frameworks and surveys that define the vocabulary.

- **Foundations — Frameworks & Landscape.** The shift from single-agent to multi-agent, and the four recurring design axes: *roles/profiles*, *communication structure*, *orchestration*, and *memory*. Anchored by the canonical frameworks (CAMEL, AutoGen, MetaGPT, AgentVerse, ChatDev) and two authoritative surveys.
- **Theme A — Collaboration under a budget.** When is it worth spawning more agents, making more calls, or letting agents talk more — and how do you cap the cost? Covers ensembling, heterogeneous collaboration, cost-aware routing, the *non-monotonic* return to more calls, and communication pruning.
- **Theme B — Communication at large scale.** How agents are wired when there are many of them. Covers learnable/optimizable topologies, dynamic agent networks, sparse communication, the empirical *collaborative scaling law* out to 1,000+ agents, and interoperability protocols.
- **Theme C — Independent views: debate, disagreement & consensus.** When agents should hold their own view and agree or disagree. Covers the canonical multi-agent debate result, degeneration-of-thought, debate as scalable oversight, the skeptical cost-matched critique, and the "stronger model dominates consensus" failure mode.
- **The Current Frontier & Practice (2025–2026).** The cross-cutting developments that define the field *right now*: rigorous failure-mode analysis (MAST), machine-designed and self-improving agents, the 2025 interoperability protocols (Google **A2A**, Anthropic **MCP**), and deployed systems (Google **AI Co-Scientist**, Anthropic **Research**, Microsoft **Magentic-One**).

**Currency.** This is a November 2026 snapshot. Each of the three themes carries a dedicated **"Recent Advances (2025–2026)"** subsection covering the frontier, and every paper is cited with an explicit date (year, and month for the recent work). A closing **Research Directions** section proposes, adversarially stress-tests, and keeps only the directions that survive.

**The three tensions in one sentence each.** *Cost:* more agents/rounds/chatter multiplies token spend, and the marginal return is noisy and can turn negative — spend must be allocated, not maximized. *Scale:* naive all-to-all communication explodes quadratically, so topology becomes a first-class, learnable design variable. *Disagreement:* independent agents conflict, and the machinery that resolves conflict tends to reward the most *confident/capable* agent rather than the most *correct* one — so an explicit, calibrated arbiter matters.

Every paper below was selected for impact (top venue, high citation, or clear field influence) and **verified against its arXiv/venue page** — titles, authors, years, IDs, and headline numbers were confirmed, not recalled. Each entry follows the same structure: *motivation → contribution → method → experiments → ablations → pros/cons → why it matters*. A ~35-paper quick-reference table (split into foundational 2023–2024 and frontier 2025–2026), a set of meeting talking points, and the adversarially-filtered Research Directions close the document.

# Foundations — Frameworks & Landscape

## Landscape overview

Early LLM applications were single-agent: one model, one context window, one chain of thought. That design hits ceilings on tasks that are long-horizon, require division of labor, or benefit from independent perspectives — a single agent accumulates errors, has no second opinion, and must hold the entire task in one context. The 2023–2024 wave of **multi-agent LLM systems** reframes the unit of computation from a single model call to a *society of conversing agents*, each a specialized instantiation of an LLM, that coordinate toward a shared goal. The bet is that structured interaction — role specialization, message passing, critique, and voting — can decompose complexity and surface capabilities that no single prompt elicits.

Across the frameworks below, four design axes recur. (1) **Roles / profiles**: how each agent is specialized — a persona, a job title (Product Manager, Tester), or a tool-equipped function. (2) **Communication structure**: who talks to whom — a two-agent dialogue, a shared group chat, a hierarchy, or an arbitrary message graph. (3) **Orchestration**: what governs turn-taking and workflow — free-form conversation, a programmed state machine, or a human-process analog such as a software-engineering SOP or a recruit→collaborate→evaluate loop. (4) **Memory**: how context and intermediate artifacts persist across turns and agents — shared message history, structured documents, or external stores.

These same axes expose the three tensions the rest of this survey drills into. **Cost**: more agents and more rounds multiply token spend, so coordination must be budget-efficient. **Scale**: as agent populations grow, naive all-to-all chatter explodes communication, forcing sparser topologies and routing. **Disagreement**: independent agents produce conflicting answers, raising the question of how debate, critique, and consensus should resolve them — and whether disagreement is a bug or a feature. The frameworks here establish the vocabulary; the later themes attack these tensions directly.

## CAMEL

**Citation.** *CAMEL: Communicative Agents for "Mind" Exploration of Large Language Model Society* — Li, Hammoud, Itani, Khizbullin, Ghanem. NeurIPS 2023. arXiv:2303.17760 — https://arxiv.org/abs/2303.17760

**What it is.** A role-playing framework in which two agents — an **AI User** (who issues instructions) and an **AI Assistant** (who executes them) — autonomously cooperate to complete a task after a human specifies only a high-level idea. Its central contribution is **"inception prompting,"** a prompting scheme that assigns and maintains the two roles so the conversation stays on-task without ongoing human steering.

**Key design choices.** Agents are defined by assigned personas injected at inception. Coordination is a strict two-party, turn-taking dialogue; the User keeps directing until a termination token is reached. The pair also serves as a *data-generation engine*, producing large conversational datasets of agent cooperation.

**What it demonstrated.** Showed that role-played agents can sustain long autonomous task-solving dialogues, and generated open conversational datasets used to study cooperative/instruction-following behavior and to train/evaluate later agents.

**Pros / Cons.** Pros: minimal human input, clean role abstraction, a reusable recipe for synthetic multi-agent data. Cons: limited to a two-agent dyad; prone to role flipping, repetition, and conversations that stall or never terminate cleanly; no built-in tool execution or verification of outputs.

## AutoGen

**Citation.** *AutoGen: Enabling Next-Gen LLM Applications via Multi-Agent Conversation* — Wu, Bansal, Zhang, Wu, Li, Zhu, et al. (Microsoft), 2023. arXiv:2308.08155 — https://arxiv.org/abs/2308.08155

**What it is.** A general-purpose open-source framework built around **conversable agents** — customizable agents that converse to solve tasks. Agents can be backed by LLMs, by tools/code execution, by humans, or by any combination, making it a programming substrate rather than a fixed workflow.

**Key design choices.** Agents are defined by configurable roles and capabilities (LLM config, registered tools, code-executor, human-in-the-loop mode). Coordination is via flexible **conversation programming**: developers compose patterns — two-agent chat, group chat with a manager that selects the next speaker, nested and hierarchical conversations — mixing natural-language and code-driven control flow.

**What it demonstrated.** Across math problem-solving, coding, question answering, operations/decision tasks, and interactive chat, AutoGen configurations matched or beat strong single-agent and bespoke baselines, while drastically reducing the engineering needed to build multi-agent applications.

**Pros / Cons.** Pros: highly general and extensible; first-class tool use and code execution; strong ecosystem adoption. Cons: flexibility pushes complexity onto the developer (prompt/flow tuning is manual); group-chat orchestration can be token-expensive and can loop or stall without careful termination logic.

## MetaGPT

**Citation.** *MetaGPT: Meta Programming for A Multi-Agent Collaborative Framework* — Hong, Zhuge, Chen, Zheng, Cheng, Zhang, et al. (incl. J. Schmidhuber). ICLR 2024. arXiv:2308.00352 — https://arxiv.org/abs/2308.00352

**What it is.** A multi-agent framework for software development that **encodes human Standard Operating Procedures (SOPs) into prompts**. Agents take on software-company roles — Product Manager, Architect, Project Manager, Engineer, QA — and progress a task through a structured pipeline rather than open chat.

**Key design choices.** Each role produces **structured intermediate artifacts** (requirements docs, design diagrams/APIs, task lists) rather than free text, and passes them downstream via a shared message pool with a publish-subscribe mechanism, so agents consume only what is relevant. This "assembly-line" paradigm plus an **executable-feedback** loop lets agents verify intermediate outputs and reduce error cascades.

**What it demonstrated.** Generated more coherent, runnable software from one-line requirements than chat-based baselines; reported state-of-the-art pass rates on code-generation benchmarks (HumanEval / MBPP) and higher task-completion on software-engineering tasks.

**Pros / Cons.** Pros: structured artifacts and SOPs curb hallucination and error propagation; strong, reproducible results on software tasks. Cons: the baked-in software-company SOP is domain-specific and less transferable to open-ended or non-software domains; the fixed pipeline sacrifices flexibility; still incurs multi-role token cost.

## AgentVerse

**Citation.** *AgentVerse: Facilitating Multi-Agent Collaboration and Exploring Emergent Behaviors* — Chen, Su, Zuo, Yang, Yuan, Chan, et al. ICLR 2024. arXiv:2308.10848 — https://arxiv.org/abs/2308.10848

**What it is.** A framework for assembling *dynamic* teams of agents whose composition adapts to the task, explicitly designed to study whether a collaborating group outperforms its individual members and what **emergent social behaviors** arise during collaboration.

**Key design choices.** Collaboration runs as an iterative loop with four stages — **expert recruitment → collaborative decision-making → action execution → evaluation** — that repeats until the goal is met, so the team roster and plan are re-formed each round rather than fixed. Agents are recruited on the fly for the current subgoal.

**What it demonstrated.** Across reasoning, coding, tool-use, and embodied/text-game tasks, the adaptive group consistently exceeded single-agent performance, and the authors catalogued emergent behaviors (volunteering, conformity, destructive actions) relevant to coordination safety.

**Pros / Cons.** Pros: dynamic team formation and an explicit evaluate-and-retry loop; a useful lens on emergent multi-agent dynamics. Cons: the recruit/evaluate cycles add rounds and token cost; emergent behaviors include undesirable ones (conformity, destructive actions) that the framework surfaces but does not fully control.

## ChatDev

**Citation.** *ChatDev: Communicative Agents for Software Development* — Qian, Liu, Liu, Chen, Dang, Li, et al. ACL 2024. arXiv:2307.07924 — https://arxiv.org/abs/2307.07924

**What it is.** A virtual, chat-powered **software company**: specialized LLM agents occupying roles across the development lifecycle (design, coding, testing, documentation) collaborate purely through natural-language dialogue to turn a requirement into a finished software product.

**Key design choices.** The workflow is a **"chat chain"** that breaks development into sequential subtasks (phases), each resolved by a role-paired dialogue (e.g., programmer ↔ reviewer, programmer ↔ tester). A **communicative dehallucination** mechanism has agents proactively seek clarification before responding, reducing coding errors. Agents are guided both in *what* to communicate and *how*.

**What it demonstrated.** Produced complete small software systems (code, tests, docs, user manuals) end-to-end from a prompt, at low cost and in minutes, with the dialogue-driven review/test loop materially cutting bugs versus single-pass generation.

**Pros / Cons.** Pros: intuitive phase-structured pipeline; dialogue-based review and dehallucination improve code quality; cheap and fast for small projects. Cons: scoped to software development; struggles with large/complex codebases and long-range consistency; quality bounded by the underlying model's coding ability and by the fixed phase structure.

## Survey — Guo et al. (IJCAI 2024)

**Citation.** *Large Language Model based Multi-Agents: A Survey of Progress and Challenges* — Guo, Chen, Wang, Chang, Pei, Chawla, Wiest, Zhang. IJCAI 2024. arXiv:2402.01680 — https://arxiv.org/abs/2402.01680

**Taxonomy / organizing axes.**

- **Agents–environment interface** — how agents perceive and act on their environment (sandbox, physical, or no external environment).
- **Agent profiling** — how each agent's role, traits, and capabilities are defined (pre-defined, model-generated, or data-derived).
- **Agent communication** — paradigm (cooperative, debate, competitive), structure (centralized, decentralized, hierarchical), and content.
- **Agent capability acquisition** — how agents improve over time via feedback (from environment, other agents, or humans) and memory.
- Plus a catalog of **applications** (problem-solving and world-simulation) and of open **datasets/benchmarks** and **challenges**.

## Survey — Tran et al. (2025)

**Citation.** *Multi-Agent Collaboration Mechanisms: A Survey of LLMs* — Tran, Dao, Nguyen, Pham, O'Sullivan, Nguyen. 2025. arXiv:2501.06322 — https://arxiv.org/abs/2501.06322

**Taxonomy / organizing axes.** Focuses specifically on the *mechanisms* of collaboration ("the know-how"):

- **Actors** — the agents involved in the collaboration.
- **Collaboration type** — cooperation, competition, and coopetition.
- **Collaboration strategy** — e.g. rule-based, role-based, and model-based coordination.
- **Communication structure** — centralized, decentralized, and hierarchical topologies.
- **Coordination & orchestration protocols**, framed within an extensible framework and extended toward collective intelligence and real-world applications.

# Theme A — Collaboration Under a Budget

## State of the field

The core tension in budget-aware multi-agent LLM work is that spending more inference — more agents, more calls, more cross-talk — buys accuracy, but the marginal return is noisy, task-dependent, and eventually negative. Three things are now reasonably settled. First, naive ensembling works: independently sampling many responses and majority-voting ("more agents") reliably lifts accuracy without any fancy orchestration, and a large ensemble of a small model can match a single call to a big one. Second, heterogeneous collaboration beats homogeneous voting: layering diverse models as proposers and aggregators (Mixture-of-Agents) can beat GPT-4-class systems using only open weights. Third, cost is a first-class design axis: cascades (FrugalGPT) route cheap-to-expensive and cut cost by up to ~98% at matched accuracy.

The open problems are precisely the budget questions. Returns to more calls are *non-monotonic* — the scaling-laws work shows performance can rise then fall as calls increase, because easy and hard queries react oppositely — so "how many agents/calls" must be predicted, not maximized. And most of the spend in multi-agent systems is wasted inter-agent chatter; pruning the communication graph (AgentPrune) recovers accuracy at an order-of-magnitude lower token cost. What remains unsettled: principled, task-adaptive allocation of a fixed budget across *breadth* (agents), *depth* (rounds), and *routing* (model choice), and whether pruning/routing policies transfer across tasks and models.

## More Agents Is All You Need

- **Citation line**: *More Agents Is All You Need*, Junyou Li, Qin Zhang, Yangbin Yu, Qiang Fu, Deheng Ye. Transactions on Machine Learning Research (TMLR), 2024. arXiv:2402.05120 — https://arxiv.org/abs/2402.05120
- **Motivation**: Most methods for boosting LLM performance (chain-of-thought, debate, self-reflection) add architectural complexity. The authors ask a simpler question: does raw *quantity* of agents, with no clever orchestration, already scale performance? If so, it offers a cheap, orthogonal lever that any system can bolt on.
- **Contribution**:
  - Shows that a bare "sampling-and-voting" method (dubbed *Agent Forest*) makes LLM accuracy scale monotonically with the number of instantiated agents.
  - Demonstrates the method is *orthogonal* to existing techniques — it stacks on top of CoT, debate, etc., for further gains.
  - Characterizes *when* the gains are largest via a task-difficulty analysis.
- **Method**: Two phases. (1) *Sampling*: query the same LLM $N$ times (optionally wrapped in an existing method like CoT) to get $N$ candidate answers. (2) *Voting*: compute pairwise similarity among answers and select the answer with highest cumulative similarity (majority vote for exact-match tasks, BLEU-style similarity for open-ended ones). No inter-agent communication, no role design — purely an ensemble over independent samples.
- **Experiments**: Benchmarks: GSM8K, MATH (arithmetic), MMLU, Chess state-tracking (reasoning), HumanEval (code). Models: Llama2-Chat 13B/70B, GPT-3.5-Turbo, GPT-4. Gains from scaling ensemble size: +12–24% on GSM8K, +6–10% on MATH, +5–11% on MMLU, +1–4% on Chess, +4–9% on HumanEval. Notably, Llama2-13B at ensemble size 15 matched single-query Llama2-70B on GSM8K. Combined with existing methods, gains of +10–21% on GSM8K.
- **Ablations**: A task-difficulty study decomposes gains along three orthogonal dimensions — inherent difficulty, number of reasoning steps, and answer prior probability. Finding: gains first rise then fall with inherent difficulty, rise with the number of steps, and rise with higher answer priors. Also ablates ensemble size as the central scaling variable.
- **Pros / Cons**: *Pros* — dead-simple, model-agnostic, orthogonal, strong empirical scaling, lets small models punch up. *Cons* — cost grows linearly with $N$ with no cost-accuracy optimization; majority voting fails on tasks with no verifiable/aggregatable answer; no mechanism to stop early or allocate samples adaptively.
- **Why it matters for budget-aware multi-agent design**: It establishes the baseline "breadth" lever — more independent agents reliably buys accuracy — against which any smarter, cheaper coordination scheme must justify its added complexity.

## Mixture-of-Agents (MoA)

- **Citation line**: *Mixture-of-Agents Enhances Large Language Model Capabilities*, Junlin Wang, Jue Wang, Ben Athiwaratkun, Ce Zhang, James Zou. arXiv preprint, 2024. arXiv:2406.04692 — https://arxiv.org/abs/2406.04692
- **Motivation**: Different open-source LLMs have complementary strengths, and models exhibit "collaborativeness" — they generate better answers when shown other models' responses, even weaker ones. The question is how to architect a system that harvests this collective intelligence rather than relying on a single frontier model.
- **Contribution**:
  - A layered Mixture-of-Agents architecture that aggregates multiple LLMs' outputs across layers.
  - Empirical demonstration that an all-open-source MoA beats GPT-4 Omni on major alignment benchmarks.
  - A cost-reduced variant (MoA-Lite) that still beats GPT-4 Turbo while being more cost-effective, plus analysis of proposer vs. aggregator roles.
- **Method**: Agents are organized into layers. In each layer, multiple LLM *proposers* independently answer; their outputs are concatenated as auxiliary context and passed to the next layer. A final *aggregator* synthesizes the last layer's responses into one answer. Default config: 3 layers over six open models (Qwen1.5-110B-Chat, Qwen1.5-72B-Chat, WizardLM-8x22B, LLaMA-3-70B-Instruct, Mixtral-8x22B-v0.1, dbrx-instruct), with Qwen1.5-110B-Chat as final aggregator. Roles matter: some models (e.g., WizardLM) are strong proposers but weak aggregators.
- **Experiments**: Benchmarks: AlpacaEval 2.0 (length-controlled win rate), MT-Bench, FLASK. AlpacaEval 2.0: MoA 65.1%, MoA w/ GPT-4o 65.7%, MoA-Lite 59.3%, vs GPT-4 Omni 57.5%. MT-Bench: MoA 9.25, MoA w/ GPT-4o 9.40, vs GPT-4 Omni 9.19. On FLASK, MoA surpasses GPT-4 Omni on correctness, factuality, and completeness (but is slightly less concise).
- **Ablations**: Varies number of proposers and number of layers (quality improves with both); analyzes model roles (versatile models like GPT-4o/Qwen/LLaMA-3 work as both proposer and aggregator); and a cost-performance Pareto analysis where MoA-Lite (2 layers, Qwen1.5-72B aggregator) outperforms GPT-4 Turbo by ~4% at more than 2× better cost-effectiveness.
- **Pros / Cons**: *Pros* — strong results from open models only; explicit cost-aware variant; clean proposer/aggregator abstraction. *Cons* — multi-layer concatenation inflates prompt length and latency sharply; aggregator can inherit errors/biases from proposers; benchmarks are alignment/preference-style (win rates), not primarily hard reasoning correctness.
- **Why it matters for budget-aware multi-agent design**: It shows heterogeneous, layered collaboration among cheap models can dominate a single expensive model on a cost-performance Pareto frontier — the central promise of budget-aware multi-agent systems.

## FrugalGPT

- **Citation line**: *FrugalGPT: How to Use Large Language Models While Reducing Cost and Improving Performance*, Lingjiao Chen, Matei Zaharia, James Zou. arXiv, 2023. arXiv:2305.05176 — https://arxiv.org/abs/2305.05176
- **Motivation**: Querying commercial LLM APIs at scale is expensive, and prices/quality vary by orders of magnitude across providers with no single model dominating on all queries. The paper asks how to use LLM APIs within a cost budget while preserving (or improving) accuracy.
- **Contribution**:
  - Formalizes the cost problem across 12 commercial LLM APIs and introduces three complementary cost-reduction strategies.
  - Introduces the *LLM cascade*, which learns per-query which chain of models to invoke.
  - Shows dramatic cost savings at matched accuracy (and accuracy gains at matched cost).
- **Method**: Three strategies. (1) *Prompt adaptation* — shrink prompts (fewer in-context examples; query concatenation) to cut per-call token cost. (2) *LLM approximation* — approximate an expensive model via a completion cache or a smaller model fine-tuned on its outputs. (3) *LLM cascade* — the headline mechanism: order APIs cheap→expensive; a learned scoring function $g(q,a)\in[0,1]$ rates the reliability of each returned answer; if the score clears a learned threshold, stop and return it, otherwise escalate to the next, more expensive API. The router and thresholds are learned to maximize accuracy under a cost budget. The API pool spans OpenAI, AI21, Cohere, ForeFrontAI, and Textsynth models.
- **Experiments**: Datasets: HEADLINES (financial news), OVERRULING (legal), COQA (reading comprehension). Result: FrugalGPT matches the best individual LLM (GPT-4) with up to ~98% (reported up to 98.3% on HEADLINES) lower cost, or improves accuracy by up to ~4% over GPT-4 at the same cost.
- **Ablations**: Compares the three strategies and analyzes the cascade's cost-accuracy trade-off curve across datasets, and the effect of the cascade length / scoring threshold on the achieved budget-accuracy point.
- **Pros / Cons**: *Pros* — directly optimizes the cost-accuracy trade-off; practical, API-agnostic; the learned scorer is the key reusable idea. *Cons* — cascade quality hinges on a reliable scorer, which is itself hard to train and may be brittle/mis-calibrated on hard or out-of-distribution queries; results are on specific (largely classification/short-answer) datasets and on a now-dated 2023 API pool.
- **Why it matters for budget-aware multi-agent design**: It is the canonical reference for capping spend via *routing and escalation* — the "depth/model-choice" lever — and shows that most queries can be answered by cheap models, reserving expensive calls for the few that need them.

## Are More LLM Calls All You Need? (Scaling Laws of Compound Inference Systems)

- **Citation line**: *Are More LLM Calls All You Need? Towards Scaling Laws of Compound Inference Systems*, Lingjiao Chen, Jared Quincy Davis, Boris Hanin, Peter Bailis, Ion Stoica, Matei Zaharia, James Zou. NeurIPS 2024. arXiv:2403.02419 — https://arxiv.org/abs/2403.02419
- **Motivation**: Compound systems that make many LLM calls and aggregate them (voting, filtering) are assumed to monotonically improve — or at worst plateau — with more calls. The paper tests whether this scaling intuition actually holds and whether the optimal number of calls can be predicted in advance.
- **Contribution**:
  - Shows empirically and theoretically that performance of Vote and Filter-Vote is *non-monotonic* in the number of LM calls.
  - Explains the mechanism: within-task diversity of query difficulty.
  - Derives an analytical scaling law that predicts the performance-maximizing number of calls from a small sample.
- **Method**: Studies two minimal compound designs. *Vote*: make $K$ LM calls, majority-vote the answers. *Filter-Vote*: make $K$ calls, apply an LM filter that judges each (query, answer, explanation) for plausibility, then majority-vote only the survivors. They model performance as a mixture over "easy" and "hard" queries: more calls push easy queries toward correct consensus but push hard queries toward confident-but-wrong consensus. The net curve therefore can rise then fall. The analytical model lets practitioners fit a difficulty distribution from a few samples and compute the optimal $K$.
- **Experiments**: Datasets include MMLU subsets (college mathematics, business ethics, college chemistry), HotpotQA, and FEVER, using GPT-3.5 as the base model. They show the predicted non-monotonic curves materialize and that the scaling law accurately forecasts the optimal number of calls.
- **Ablations**: Varies $K$ across tasks to expose the rise-then-fall behavior; compares Vote vs. Filter-Vote; and validates the analytical predictor against measured curves across the difficulty distributions of different tasks.
- **Pros / Cons**: *Pros* — overturns a widely held "more calls = better" assumption; gives a predictive, not just descriptive, tool for budgeting calls; clean theory grounded in query heterogeneity. *Cons* — analysis is on the two simplest aggregation designs (Vote/Filter-Vote), not full multi-agent debate/role systems; relies on a parametric difficulty-mixture assumption; experiments centered on GPT-3.5 and a handful of tasks.
- **Why it matters for budget-aware multi-agent design**: It is the key cautionary result that budget scaling must be *optimized, not maximized* — more agents/calls can actively hurt — and provides a concrete recipe to pick the right number.

## AgentPrune (Cut the Crap)

- **Citation line**: *Cut the Crap: An Economical Communication Pipeline for LLM-based Multi-Agent Systems*, Guibin Zhang, Yanwei Yue, Zhixun Li, Sukwon Yun, Guancheng Wan, Kun Wang, Dawei Cheng, Jeffrey Xu Yu, Tianlong Chen. ICLR 2025. arXiv:2410.02506 — https://arxiv.org/abs/2410.02506
- **Motivation**: Multi-agent LLM systems burn most of their tokens on inter-agent messages, much of which is redundant or even harmful. The paper is the first to formally define this *communication redundancy* problem and attack the dominant cost center in multi-agent pipelines.
- **Contribution**:
  - Formally identifies and defines communication redundancy in LLM multi-agent systems.
  - Proposes AgentPrune: one-shot pruning of the spatial-temporal message-passing graph to yield a token-economic topology.
  - Shows it is plug-in compatible with mainstream frameworks and incidentally improves adversarial robustness.
- **Method**: Model the multi-agent system as a message-passing graph with *spatial* edges (agent↔agent within a round) and *temporal* edges (across dialogue rounds). (1) *Graph relaxation*: replace binary edges with continuous, learnable masks (spatial and temporal). (2) *Optimization* over a small number of iterations $K' \ll K$ dialogue rounds, with two objectives — a policy-gradient term that keeps the masked system's output distribution close to the full system, and a nuclear-norm (low-rank) regularizer that drives sparsity. (3) *One-shot magnitude pruning*: keep the top connections, then run inference on the pruned topology. The design leans on an "early-bird"-style observation that a short optimization already reveals the useful topology.
- **Experiments**: Six benchmarks across general reasoning (MMLU), math (GSM8K, MultiArith, SVAMP, AQuA), and code (HumanEval). Integrated into AutoGen and GPTSwarm, and compared against spatial topologies (Chain, Star, Tree, Complete/Layered/Random Graph, LLM-Blender, GPTSwarm) and temporal ones (LLM-Debate, PHP, DyLAN). Headline results: comparable accuracy to state-of-the-art topologies at ~\$5.6 vs ~\$43.7 token cost (~an order of magnitude cheaper); 28.1%–72.8% token reduction when dropped into existing frameworks; and +3.5%–10.8% performance under two types of agent-based adversarial attack.
- **Ablations**: Ablates the two pruning objectives (distribution-approximation vs. low-rank sparsity), spatial vs. temporal pruning, the pruning ratio $p$, and the number of optimization iterations $K'$ (the "early-bird" claim that few iterations suffice).
- **Pros / Cons**: *Pros* — attacks the real cost driver (communication, not just calls); framework-agnostic plug-in; a rare efficiency method that *also* improves robustness; peer-reviewed at a top venue. *Cons* — requires a (small) optimization/training step per system before deployment; the learned topology may not transfer across tasks/models; "one-shot" pruned graphs are static and cannot adapt mid-dialogue to a hard instance.
- **Why it matters for budget-aware multi-agent design**: It is the strongest result on the *communication-pruning* lever, showing that cutting redundant agent messages can slash token cost by up to ~87% (\$43.7→\$5.6) with no accuracy loss — directly answering "how to prune redundant agent communication."

## Recent Advances (2025–2026)

### Recent trajectory (2025–2026)

The 2023–24 classics established *that* you can trade LLM calls for accuracy and that naive scaling (e.g., "More Agents Is All You Need," Mixture-of-Agents) eventually saturates or wastes budget. The 2025–2026 frontier has shifted from *whether to add agents* to **learning a controller that provisions the right agents, models, topology, and compute per query under an explicit cost constraint**. Three things changed. First, cost is now a *first-class optimization variable*, not a reported afterthought: papers optimize accuracy subject to a hard token/latency/dollar budget $B$ and report Pareto/Acc@Budget curves rather than single accuracy points. Second, the field converged on a **two-stage "provision-then-wire" paradigm** — select a heterogeneous set of model backbones (often via integer programming or a learned router over a model pool), then select or generate the communication topology (via RL, gating, or variational latent modeling) conditioned on query difficulty. MasRouter, BAMAS, and S1-MAS are independent instantiations of this recipe, which is strong evidence it is now best practice. Third, **control was decoupled from reasoning**: cheap "System-1" controllers/readers handle routing, inspection, and termination while expensive frontier models are reserved for open-ended reasoning (S1-MAS), and test-time compute is *planned* with lookahead rather than spent uniformly (FutureWeaver).

Current best practice: build a query-conditioned router that (a) picks collaboration mode/topology, (b) assigns heterogeneous models tiered by cost, (c) enforces a budget via ILP or a budget-aware RL reward, and (d) terminates adaptively. Reported savings are now large — 50–95% token/cost reduction at matched accuracy. Open frontier: budget-aware *agentic RL* training (not just inference-time routing), credit assignment across agents, robustness of learned routers to unseen models/tasks, and principled test-time-compute allocation theory.

### MasRouter

**Citation line.** *MasRouter: Learning to Route LLMs for Multi-Agent Systems.* Yanwei Yue, Guibin Zhang, Boyang Liu, Guancheng Wan, Kun Wang, Dawei Cheng, Yiyan Qi. ACL 2025 (Main, Long). arXiv:2502.11133, Feb 2025. https://arxiv.org/abs/2502.11133

**Motivation.** LLM multi-agent systems (MAS) push capability but incur large, often unjustified token costs, and they hard-code which models fill which roles. Picking the collaboration structure, the agent roles, and the LLM backbone per query is normally manual and static. The authors frame this jointly as **Multi-Agent System Routing (MASR)**: route each query to a *mode + roles + models* configuration. The goal is a single inductive controller that generalizes to new queries rather than a per-task hand-tuned pipeline.

**Contribution.**

- Formalizes MASR as a unified routing problem spanning collaboration mode, role allocation, and per-agent LLM selection.
- Proposes MasRouter, described as the first high-performing, cost-effective, *inductive* MASR solution, trained end-to-end.
- Ships as a plug-and-play router that can be dropped into existing MAS frameworks to cut overhead.

**Method.** A cascaded controller with three coupled modules. (1) A **variational latent collaboration determiner** maps the query $q$ to a collaboration mode (chain/tree/graph) by sampling a latent $z\sim\mathcal{N}(\mu(q),\sigma(q))$ and decoding a distribution over topologies. (2) A **role allocator** generates roles as a structured probabilistic cascade: the $\ell$-th role is drawn conditioned on $q$, the chosen topology, and the previous $\ell-1$ role profiles, capturing dependencies (e.g., a tester role follows a coder role). (3) An **LLM router** treats backbone assignment as a multinomial over the model pool, scoring compatibility between the aggregated (query, topology, role) embedding and each candidate LLM. A cost term lets the router shrink the configuration for easy queries.

**Experiments.** Five benchmarks: MMLU, GSM8K, MATH, HumanEval, MBPP. Against routing/MAS baselines including RouterDC, MasRouter gives the best performance on all five, **+3.51% average over RouterDC**, with up to **+8.2% on MBPP**. On HumanEval it cuts per-query cost from roughly \$0.363 to \$0.185 (up to ~52% overhead reduction vs SOTA). As a plug-in into mainstream MAS, it yields **17–28% overhead reduction** while slightly improving accuracy.

**Ablations.** Removing the LLM router module caused the largest accuracy drop (about −2 to −4 points across datasets); removing the cost-evaluation term barely changed accuracy but increased overhead by ~42–54%, confirming it is the knob driving query-difficulty-aware spending. All three components were needed.

**Pros / Cons.** *Pros*: clean, end-to-end, inductive formulation that unifies three previously separate design choices; real cost wins; released code. *Cons*: trained/evaluated on a fixed model pool and standard reasoning/coding benchmarks; variational mode selection adds training complexity; no hard per-query budget constraint (cost is a soft penalty).

**Why it matters.** It turns the 2023–24 manual "choose a topology and a model" MAS design into a single learned router, and is the reference point for the learned-routing line of work.

### BAMAS

**Citation line.** *BAMAS: Structuring Budget-Aware Multi-Agent Systems.* Liming Yang, Junyu Luo, Xuanzhe Liu, Yiling Lou, Zhenpeng Chen. AAAI 2026 (Oral). arXiv:2511.21572, Nov 2025. https://arxiv.org/abs/2511.21572

**Motivation.** For deployment, the binding constraint is often an explicit cost ceiling, yet prior MAS work optimizes accuracy and merely *reports* cost, rarely respecting a hard budget $B$. Choosing both which LLMs to buy and how to wire them under $B$ is a coupled combinatorial problem. BAMAS targets *guaranteed* budget adherence while matching the accuracy of expensive homogeneous systems.

**Contribution.**

- Decomposes budget-aware MAS construction into **model provisioning (ILP)** then **topology selection (RL)**.
- Provides near-hard budget adherence (near-zero out-of-budget tasks at reasonable budgets).
- Demonstrates up to 86% cost reduction at matched accuracy versus strong MAS baselines.

**Method.** Stage 1 — **ILP model selection**: candidate LLMs are tiered by Chatbot-Arena rank; per-LLM cost is $\text{cost}=T_{in}P_{in}+T_{out}P_{out}$; recursive decision weights $W_i$ guarantee any higher-tier model outranks any budget-feasible combination of lower-tier models, and the ILP maximizes $\sum_i\sum_j W_i x_{ij}$ subject to total cost $\le B$ and $\ge 2$ LLMs. Stage 2 — **RL topology selection**: a policy $\pi_\theta$ (state = 384-D MiniLM task embedding + scalar budget → MLP) picks among Linear, Star, Feedback, Planner-Driven, trained offline with REINFORCE. The composite reward adds $+C_{succ}$ for correctness, penalizes budget overflow $-C_{overflow}$, and grants a success-only efficiency bonus $g(1-C_{actual}/B)$, with entropy regularization $\beta$.

**Experiments.** GSM8K, MBPP, MATH, using a two-model pool: DeepSeek-V3 (\$0.27/\$1.10 per M in/out) and GPT-4.1-nano (\$0.10/\$0.40). Versus AutoGen, MetaGPT, ChatDev, and a Naive-CostAware greedy baseline. On MBPP (budget 1,250): **82.6% acc at cost 529 vs MetaGPT-DeepSeek 82.2% at 3,735 — ~86% cost reduction**. On GSM8K (budget 1,625): 95.3% at 543 vs AutoGen-DeepSeek 95.4% at 1,425 (~62% cut). On MATH it beats AutoGen-GPT (81.2% vs 77.6%). Budget adherence: 0 overflow tasks on GSM8K; ≤3% on MATH.

**Ablations.** Against Naive-CostAware: BAMAS matches 95.3% on GSM8K at ~3× lower cost, confirming that *jointly* optimizing provisioning + topology beats fixed resource levels. Topology analysis: math favors Feedback (40–70% of selections), code favors Linear; tight budgets push toward simpler topologies; Planner-Driven was never selected (too costly/unstable).

**Pros / Cons.** *Pros*: AAAI oral; the only method here with explicit, near-hard budget guarantees; interpretable ILP + diagnosable topology choices. *Cons*: tiny model pool (two models); coarse topology menu (four options); ILP weighting relies on an external leaderboard ranking; RL policy trained per benchmark distribution.

**Why it matters.** It reframes efficient MAS as constrained optimization with a *hard* budget rather than a cost-regularized objective, which is what deployment actually needs.

### FutureWeaver

**Citation line.** *FutureWeaver: Planning Test-Time Compute for Multi-Agent Systems with Modularized Collaboration.* Dongwon Jung, Peng Shi, Muhao Chen, Yi Zhang. arXiv:2512.11213, Dec 2025 (v2 Jun 2026). https://arxiv.org/abs/2512.11213

**Motivation.** Test-time compute scaling helps, but in a MAS you must decide *how* to spend a fixed inference budget across agents and steps — spend too much early and you run out, too little and you underperform. Reactive agents (e.g., ReAct) spend greedily without reasoning about future budget feasibility. FutureWeaver treats inference-time collaboration as a *planning* problem under a budget constraint.

**Contribution.**

- Automatically induces reusable **collaboration modules** from self-play, instead of fixed hand-built topologies.
- A **dual-level planner** combining short-horizon action scoring with long-horizon symbolic lookahead over budget feasibility.
- Strong Acc@Budget gains and much higher budget *utilization* (spends close to $B$ instead of plateauing).

**Method.** Offline, **five rounds of self-play reflection** on validation tasks collect performance and cost statistics; an LLM reflects on successful trajectories to abstract recurring interaction patterns into reusable **collaboration modules**. At inference, action selection scores each candidate module $\alpha$ by $f(\alpha)=g(\alpha)+h(\alpha)$: the **short-term** signal $g$ fuses self-consistency and a performance prior (success rate of the top-10 semantically similar subqueries) via geometric mean; the **long-term** signal $h$ generates *speculative* trajectories symbolically at the module level to estimate whether finishing within budget is feasible, without actually running the agents.

**Experiments.** GAIA, BrowseComp-Plus, BigCodeBench. Models: Claude-3.5-Sonnet (orchestrator/reasoning/critic) + Claude-3.5-Haiku (others), and Qwen3-32B. On GAIA, **Acc@\$0.5 = 48.15% vs ReAct 35.80%**; Acc@\$0.2 = 38.89% vs 35.80%. BrowseComp-Plus: Acc@\$0.5 = 29.00% vs 24.66%. BigCodeBench: Acc@\$0.1 = 48.2% vs 45.8%. Consistently dominates baselines across budget levels and uses budget more fully.

**Ablations.** Short-term-only vs long-term-only vs dual: on GAIA Acc@\$0.5, 44.44% / 46.91% / **48.15%**; long-horizon lookahead helps most at *higher* budgets, and the combination is best.

**Pros / Cons.** *Pros*: tackles the under-explored problem of *allocating* test-time compute across agents; symbolic lookahead avoids paying to simulate; module induction reduces hand-design. *Cons*: self-play module discovery is benchmark-specific and offline-heavy; absolute accuracies on GAIA/BrowseComp remain modest; cost model relies on averaged subtask estimates that may drift.

**Why it matters.** It moves beyond static topology/model selection to *planning* how much compute each collaboration step gets, extending test-time-scaling ideas from single models to budgeted multi-agent inference.

### S1-MAS

**Citation line.** *Token-Efficient Multi-Agent Collaboration via System One-Guided Computational Division of Labor.* Zihan Zhou, Xinzhe Hu, Hanxu Yang, Liangjian Wen, Zhao Kang. arXiv:2610.08155, Oct 2026. https://arxiv.org/abs/2610.08155

**Motivation.** In most MAS, the *coordination* traffic — deciding who acts next, what to inspect, when to stop — is routed through the same expensive frontier model that does the reasoning, which dominates token cost. These control decisions are bounded, low-entropy choices that do not need a frontier model. S1-MAS asks whether offloading coordination to cheap "System-1" models preserves accuracy while slashing tokens.

**Contribution.**

- Decouples bounded **control** (routing/inspection/termination) from open-ended **reasoning**, assigning each to appropriately-sized models.
- A **decision–evidence loop** where a tiny controller drives a fixed task vocabulary and a compact reader supplies localized evidence.
- Dramatic token/latency reductions (up to ~95–97%) at *higher* accuracy than prior MAS.

**Method.** A lightweight controller (a small "System-One" model) iteratively: (1) selects an unchecked inspection condition from the current candidate answer; (2) a compact **reader** (Qwen3-0.6B) localizes the passages in worker outputs relevant to that condition; (3) the controller selects the next task from a fixed set {Solve, Decompose, Reverse, Review, Repair, Contrast} or terminates; (4) frontier **workers** (GPT-4o) execute only the chosen reasoning task; (5) responses are archived and the loop repeats. Only reasoning tasks hit the expensive model.

**Experiments.** Seven benchmarks: MMLU, GSM8K, AQuA, MultiArith, SVAMP, HumanEval, WebSRC. Vs AgentVerse, DyLAN, SelfOrg (GPT-4o workers). **Accuracy 93.97% avg** beating DyLAN 93.12%, AgentVerse 92.43%, SelfOrg 90.53%. Token use drops to 455 prompt + 392 generation tokens/question: **78.3% / 94.3% / 95.0% reduction** vs AgentVerse/DyLAN/SelfOrg (overall range **44.9%–97.2%**). Latency 16.8s avg (58–92% faster).

**Ablations.** Random routing: 84.17%→82.34% (control choices matter). Replacing the small controller with a GPT controller: accuracy *drops* to 83.14% while tokens rise **4.1×** — the core thesis, that a cheap controller is both cheaper and no worse. Removing the reader: 84.17%→82.41%.

**Pros / Cons.** *Pros*: isolates the real cost driver (coordination overhead) and the largest efficiency wins in this set; the "GPT-controller" ablation is a clean causal demonstration; broad benchmark coverage. *Cons*: mostly short-horizon reasoning/QA benchmarks, not long-horizon tool-use; relies on a fixed task vocabulary and specific small models; single worker model limits heterogeneity claims.

**Why it matters.** It shows the token budget in 2023–24-style MAS is spent mostly on *coordination*, and that a cheap System-1 controller recovers nearly all accuracy at a fraction of the cost — a different efficiency axis than model/topology routing.

# Theme B — Communication at Large Scale

## State of the field

How you *wire* LLM agents together is now understood to be a first-class design variable, often mattering as much as the underlying model or the per-agent prompt. The emerging consensus has three pillars. **(1) Topology is learnable and matters.** Rather than hand-designing debate or pipeline structures, recent work casts the agent system as a graph and optimizes its edges — GPTSwarm and DyLAN both show that pruning/rewiring connectivity beats fixed all-to-all or hand-built structures, and MacNet finds *irregular* graphs systematically outperform regular ones (chain/star/tree). **(2) Dense is wasteful.** Fully-connected ("all-to-all") debate scales communication cost quadratically in agents and rounds; Google's sparse-topology work shows you can cut 40–50% of tokens while matching or beating dense debate, because sparsity also curbs premature consensus. **(3) Collaboration has its own scaling law.** MacNet demonstrates a *logistic* ("collaborative scaling law") improvement curve out to 1,000+ agents, with "collaborative emergence" around ~100 agents — far cheaper than neural emergence.

Protocol-level efforts (Internet of Agents) push toward heterogeneous, distributed agents discovered and teamed dynamically over an internet-like messaging layer. Open problems: no agreed-upon theory predicting the *right* topology per task; weak handling of error/misinformation propagation through dense graphs; cost and latency of many-agent systems; and a lack of standardized, interoperable communication protocols across agent ecosystems.

## GPTSwarm

- **Citation line**: *Language Agents as Optimizable Graphs* (a.k.a. GPTSwarm). Mingchen Zhuge, Wenyi Wang, Louis Kirsch, Francesco Faccio, Dmitrii Khizbullin, Jürgen Schmidhuber. ICML 2024 (Oral). arXiv:2402.16823 — https://arxiv.org/abs/2402.16823
- **Motivation**: LLM-agent systems are built with bespoke, hand-crafted prompts and orchestration, making them hard to compare or improve systematically. The authors seek a unifying abstraction under which both the per-agent prompts *and* the inter-agent wiring can be automatically optimized.
- **Contribution**:
  - A unified graph abstraction: nodes are operations (LLM queries/tools), edges are information flow; composite graphs express multi-agent hierarchies.
  - Two automatic optimizers: **node optimization** (refining prompts) and **edge optimization** (learning graph connectivity / orchestration).
  - An open-source framework and a demonstration that connectivity optimization confers robustness against adversarial agents.
- **Method**: Each agent is a subgraph; an "agent society" is a composition of subgraphs. Edge optimization treats edges as learnable (probabilistic) connections and uses a REINFORCE-style policy-gradient to learn which edges to keep, maximizing task utility — i.e., the communication topology itself is trained. Node optimization iteratively rewrites prompts at nodes.
- **Experiments**: Base models GPT-3.5/GPT-4-Turbo. Mini Crosswords: optimized edge distribution 0.465→0.575 accuracy over 10 iterations; with GPT-4-Turbo 0.800 vs Tree-of-Thought 0.668. HumanEval: 0.76→0.88 after optimization. GAIA: ~18.45% average, with large relative gains at Level 2 (20.93 vs GPT-4-Turbo 5.81). MMLU adversarial setting (3 truthful + 3 adversarial agents): edge optimization recovers near single-agent baseline, showing learned topology suppresses bad actors. Optimization is cheap: an MMLU 3-truthful/3-adversarial run cost \$5.32 / 0.9h vs a DyLAN-style optimization at \$105.93 / 25.4h.
- **Ablations**: Node vs edge optimization studied separately and in sequence (edge then node on Crosswords → 0.668). Adversarial-agent robustness is effectively an ablation of topology quality.
- **Pros / Cons**: Pros — clean, general abstraction; connectivity is genuinely *learned*, not hand-set; strong efficiency and robustness story; influential/highly cited. Cons — scale demonstrated is modest (handful of agents, not hundreds); policy-gradient edge search can be noisy; gains on some benchmarks (e.g. MMLU collaborative) are small (~2%).
- **Why it matters for large-scale agent communication**: It is the canonical statement that *inter-agent connectivity is an optimizable object*, giving the field a principled handle on topology rather than hand-design.

## MacNet (Collaborative Scaling Law)

- **Citation line**: *Scaling Large Language Model-based Multi-Agent Collaboration* (MacNet). Chen Qian, Zihao Xie, Yifei Wang, Wei Liu, Kunlun Zhu, …, Zhiyuan Liu, Maosong Sun. ICLR 2025. arXiv:2406.07155 — https://arxiv.org/abs/2406.07155
- **Motivation**: Prior multi-agent work uses only a few agents; it is unknown whether collaboration keeps improving as agent count grows, and what topology supports hundreds-to-thousands of agents. The paper asks whether there is a scaling law for collaboration analogous to neural scaling laws.
- **Contribution**:
  - **MacNet**: organizes agents on a directed acyclic graph (DAG) where interactive reasoning is topologically orchestrated (agents as nodes, dialogue along edges with actor/critic roles).
  - Empirical **collaborative scaling law**: normalized solution quality follows *logistic* growth as agents scale.
  - Evidence of **collaborative emergence** at small scale (~100 agents), much earlier/cheaper than neural emergence.
  - A systematic comparison of topology families at scale.
- **Method**: Agents sit on DAG nodes; an edge carries a dialogue in which a predecessor ("actor") proposes and the successor ("critic") refines, passing improved solutions downstream in topological order until a sink aggregates the result. Six topologies across chain/star/tree/mesh/layer(MLP-like)/random are tested; roles and message-passing are fixed while the graph shape varies.
- **Experiments**: Base LLM GPT-3.5. Benchmarks: MMLU, HumanEval, SRDD (software requirements), CommonGen-Hard. MacNet surpasses baselines on average; best-per-task e.g. MMLU MacNet-Random 0.6877, SRDD MacNet-Chain 0.8056, CommonGen MacNet-Star 0.7382. Scales from $2^0$ to $2^6$ nodes (up to ~1,000 agents in mesh networks); quality rises logistically, with a "reasonable" operating point near $2^4$ agents. Efficiency: random/irregular topology used 51.92% less time than full mesh; artifact length grew 7.51× from $2^0$→$2^4$ agents; critic recommendations accepted ~93.1% of the time.
- **Ablations**: Core study is topology (irregular > regular) and agent-count scaling; also analyzes time cost by topology and the logistic fit across benchmarks.
- **Pros / Cons**: Pros — the strongest many-agent (1,000+) scaling result in the literature; names a reusable empirical law; honest topology comparison. Cons — single base model (GPT-3.5); DAG precludes cyclic/iterative debate; "quality" metrics are task-specific and normalized, so cross-task comparability is limited; logistic law is empirical, not derived.
- **Why it matters for large-scale agent communication**: It is the reference point for *how collaboration scales with agent count and topology*, directly relevant to any attempt to run collaboration at hundreds-to-thousands of agents.

## DyLAN

- **Citation line**: *A Dynamic LLM-Powered Agent Network for Task-Oriented Agent Collaboration* (DyLAN). Zijun Liu, Yanzhe Zhang, Peng Li, Yang Liu, Diyi Yang. COLM 2024. arXiv:2310.02170 — https://arxiv.org/abs/2310.02170
- **Motivation**: Most multi-agent systems fix the number of agents and use a static communication structure, which is inefficient and not adapted per query. DyLAN asks how to dynamically *select* which agents participate and *rewire* their communication per task.
- **Contribution**:
  - A **feed-forward, time-unrolled agent network** where agents communicate across layers (time steps) and low-value agents are pruned mid-inference.
  - An unsupervised **Agent Importance Score** to rank agents and optimize the team.
  - A two-stage pipeline (Team Optimization → Task Solving) plus Byzantine-inspired early stopping.
- **Method**: Agents are arranged in temporal layers; each layer's agents see selected predecessors' messages. An inference-time ranker prunes weak agents between layers; the Agent Importance Score propagates peer ratings backward (weighted message passing, scores sum to 1 per layer) to select top-k agents for the task. Early stopping halts when >2/3 of a layer agree (Byzantine consensus).
- **Experiments**: Base GPT-3.5-turbo-0301 (plus GPT-4-0613 supplementary). HumanEval 82.9% pass@1 vs 73.2% single-agent (+9.7pt), using only ~35.1% of a sequential method's API calls. MATH 35.7% (+4.1pt). MMLU 70.5% (+4.1pt), up to +25.0% on specific subjects. WebShop reward 68.3 vs 50.6 and 42.0% vs 28.0% success. Early stopping cut API calls by 45.0%/66.2%/11.3%/54.2% across arithmetic/reasoning/code/decision tasks. Team optimization shrinks pools (e.g. 12→8, 8→4 agents) and reaches comparable performance using 10% of data.
- **Ablations**: Removing agent-team reformation causes large drops (code 82.9%→76.2%); removing early-stopping lowers efficiency but not accuracy; Agent Importance Score beats human-prior agent selection; robustness to temperature better than baselines.
- **Pros / Cons**: Pros — genuinely *dynamic* topology (membership + connectivity adapt per query and over time); strong efficiency via pruning + early stop; practical, open-source. Cons — still modest agent counts; the importance score is heuristic; feed-forward layering limits long iterative deliberation.
- **Why it matters for large-scale agent communication**: Shows that *who talks and when* should be decided dynamically and cheaply, a prerequisite for keeping large agent collectives efficient.

## Sparse Communication Topology (Google)

- **Citation line**: *Improving Multi-Agent Debate with Sparse Communication Topology*. Yunxuan Li, Yibing Du, Jiageng Zhang, Le Hou, Peter Grabowski, Yeqing Li, Eugene Ie (Google / Google DeepMind). Findings of EMNLP 2024. arXiv:2406.11776 — https://arxiv.org/abs/2406.11776
- **Motivation**: Multi-agent debate (MAD) typically assumes *fully-connected* communication (every agent sees every other agent each round), which is expensive and under-examined. The paper isolates communication topology — holding roles/prompts fixed — and asks whether sparser graphs do as well or better.
- **Contribution**:
  - First systematic study of *communication connectivity* (not role-play) in MAD.
  - Shows sparse regular graphs match or beat fully-connected debate while cutting 40–50% of tokens.
  - Extends MAD + sparsity to multimodal reasoning and AI-feedback/alignment labeling.
- **Method**: With 6 debating agents, the full graph (density $D=1$, each agent reads all 5 peers) is compared against sparse regular graphs: $D=4/5$, $D=3/5$, and $D=2/5$ (neighbor-connected). Each agent only aggregates messages from its connected neighbors before the next round. Sparsity both reduces context size and slows convergence to consensus, sustaining useful debate longer.
- **Experiments**: Models GPT-3.5, GPT-4/GPT-4o, Mistral-7B. MATH (algebra-linear-1d): dense 64.0% (+4.0 vs self-consistency) vs sparse 63.0–67.5% (+3.0 to +7.5). GSM8K: dense 84.5% vs sparse 83.5–86.5%. MathVista (GPT-4o): dense 58.2% vs best sparse 59.4%. Alignment (Anthropic-HH): sparse improved helpfulness +0.5–1.0% and harmlessness +1.0% over dense. Token/cost savings: up to −41.5%/−43.5% (text), up to 33.1% (multimodal, 40.6% excluding image tokens), up to −50.0%/−53.3% (alignment labeling).
- **Ablations**: Varied graph density ($D=4/5…2/5$); 4-agent setup confirms the pattern; temperature $T=0.25$ vs $1.0$ (minimal variance); "effective debate rounds" show sparse graphs deliberate longer before consensus; a heterogeneous-model setup placing stronger models at high-centrality nodes gave +3.0%.
- **Pros / Cons**: Pros — clean controlled isolation of topology; large, practical cost savings; directly from the target audience (Google); spans reasoning, multimodal, and alignment. Cons — small agent counts (4–6) and regular graphs only (no learned/irregular topology); gains over dense are often within noise on accuracy — the real win is cost.
- **Why it matters for large-scale agent communication**: Provides the clearest efficiency argument that *dense all-to-all communication is unnecessary*, and that centrality placement of stronger agents helps — key levers as debates scale.

## Internet of Agents (IoA)

- **Citation line**: *Internet of Agents: Weaving a Web of Heterogeneous Agents for Collaborative Intelligence*. Weize Chen, Ziming You, Ran Li, Yitong Guan, Chen Qian, Chenyang Zhao, Cheng Yang, Ruobing Xie, Zhiyuan Liu, Maosong Sun. 2024. arXiv:2407.07061 — https://arxiv.org/abs/2407.07061
- **Motivation**: Existing multi-agent frameworks assume homogeneous agents co-located on one machine with hard-coded teams, which cannot integrate diverse third-party agents or scale across devices. IoA proposes an internet-inspired *protocol* for heterogeneous, distributed agent communication.
- **Contribution**:
  - An **agent integration protocol** that lets diverse third-party agents join a shared ecosystem.
  - An **instant-messaging-like, client/server layered architecture** supporting agents distributed across machines/locations.
  - Mechanisms for **agent discovery, dynamic teaming**, nested conversations, and autonomous conversation-flow control via a finite state machine.
- **Method**: A server hosts discovery/registration and message routing; each agent runs a client that speaks the integration protocol. Teams are assembled dynamically by discovering suitable agents for a task; conversations are structured as nested sub-conversations with task assignment, and an FSM governs when agents speak, pause, spawn subtasks, or terminate — i.e., communication is managed as a networked messaging substrate rather than a fixed graph.
- **Experiments**: Reported to consistently outperform state-of-the-art baselines across general-assistant, embodied-AI, and retrieval-augmented generation benchmarks. Headline open-ended instruction results: win rate 76.5% vs AutoGPT and 63.4% vs Open Interpreter. Heterogeneous orchestration (mixing agents of different architectures) is the main demonstrated advantage. Open-sourced.
- **Ablations**: The paper emphasizes architectural components over controlled ablations; component-level ablations (e.g. teaming vs flow-control) are not highlighted — treat quantitative claims beyond the win rates as not individually verified from the abstract page.
- **Pros / Cons**: Pros — addresses the *protocol/interoperability* gap most topology papers ignore; genuinely distributed and heterogeneous; practical, deployable framework. Cons — a systems/engineering contribution more than a measured scaling study; fewer rigorously controlled experiments; "scale" is about heterogeneity and distribution, not thousands of agents; headline numbers are win-rate comparisons on open-ended tasks.
- **Why it matters for large-scale agent communication**: It is the leading attempt to standardize *how* arbitrary agents discover, message, and team across the network — the protocol layer any large-scale agent society will need.

## Recent Advances (2025–2026)

The defining shift of the last ~18 months is that multi-agent LLM systems are no longer *hand-designed*. The 2023–2024 line of work (GPTSwarm, MacNet, DyLAN, the sparse-topology study, Internet of Agents) established that *communication topology* is a first-class performance lever but left humans to specify roles, edges, and prompts. The 2025–2026 frontier treats the agentic system itself — its workflow graph, its communication topology, its very team composition — as a **search / generation problem** to be optimized automatically and, increasingly, *per query*. The five papers span the four dominant mechanisms: **MCTS over code-workflows** (AFlow), **architecture search over a probabilistic supernet** (MaAS), **GNN/graph-structure-learning topology design** (G-Designer), **one-shot generative MAS synthesis by a fine-tuned LLM** (MAS-GPT), and **from-scratch autoregressive graph generation** (ARG-Designer).

### AFlow

**Citation line.** *AFlow: Automating Agentic Workflow Generation.* Jiayi Zhang, Jinyu Xiang, Zhaoyang Yu, Fengwei Teng, Mingchen Zhuge, Sirui Hong, Chenglin Wu, et al. **ICLR 2025 (Oral).** arXiv:2410.10762 (submitted Oct 2024; v4 Apr 2025). https://arxiv.org/abs/2410.10762

**Motivation.** Agentic workflows (chains of LLM calls with control logic) deliver most of the gains on reasoning/coding tasks, but constructing them demands heavy manual engineering that does not transfer across tasks or models. Prior automation efforts optimized only prompts or a narrow set of operators, leaving the *structure* of the workflow fixed. AFlow asks whether the entire workflow — control flow included — can be discovered automatically. The key enabling idea is to represent workflows as *code*, which is strictly more expressive than a static graph.

**Contribution.**

- Reformulates workflow optimization as search over **code-represented workflows**, where LLM-invoking nodes are wired by arbitrary code (sequences, branches, loops, nested graphs).
- A purpose-built **Monte Carlo Tree Search** that uses an LLM as the optimizer to edit workflow code, guided by tree-structured execution experience.
- Shows small models + a searched workflow can match a much larger model at a fraction of the cost.

**Method.** A workflow is a set of LLM-invoking **nodes**, each parameterized by model $M$, prompt $P$, temperature $\tau$, and output format $F$, composed via reusable **Operators** (Generate, Format, Review & Revise, Ensemble, Test, Programmer, Custom). The search space $\mathcal{S}_{\text{AFlow}}=\{(P_1,\dots,P_n,E,O_1,\dots,O_n)\}$ varies prompts, code edges $E$, and operator choices $O_i$ while $M,\tau,F$ are held fixed. MCTS runs four phases: **Selection** via a *soft mixed-probability* rule $P_{\text{mixed}}(i)=\lambda\frac{1}{n}+(1-\lambda)\frac{\exp(\alpha(s_i-s_{\max}))}{\sum_j \exp(\alpha(s_j-s_{\max}))}$ blending uniform exploration with score-weighted exploitation over top-$k$ workflows; **Expansion**, where the LLM optimizer rewrites the selected workflow's code conditioned on the full edit history; **Evaluation**, executing each candidate five times on a validation split; and **Backpropagation** of scores into tree-structured experience.

**Experiments.** Six benchmarks — HumanEval, MBPP (code), GSM8K, MATH level-5 (math), HotpotQA, DROP (QA). AFlow yields a **5.7% average improvement** over SOTA automated baselines, and enables smaller models to reach GPT-4o-level quality at **4.55% of GPT-4o's dollar inference cost**.

**Ablations.** Yes — ablates the operator set and the soft mixed-probability selection vs. alternatives, and analyzes cost/performance trade-offs across model backbones.

**Pros / Cons.** *Pros*: code representation is maximally expressive; MCTS + experience is sample-efficient; strong cost story. *Cons*: search is per-task (one workflow per dataset, not per query); requires a labeled validation set and repeated executions, so search cost is nontrivial; fixed $M,\tau,F$ narrows the space.

**Why it matters.** It is the canonical demonstration that *entire workflows* — not just prompts — can be machine-discovered, superseding the hand-wired pipelines of the 2023–24 era.

### MaAS

**Citation line.** *Multi-agent Architecture Search via Agentic Supernet.* Guibin Zhang, Luyang Niu, Junfeng Fang, Kun Wang, Lei Bai, Xiang Wang. **ICML 2025 (Oral).** arXiv:2502.04180 (submitted Feb 2025; v2 Jun 2025). https://arxiv.org/abs/2502.04180

**Motivation.** Even automated methods like AFlow or ADAS converge on a *single* best system applied uniformly to every query — wasteful on easy inputs, under-powered on hard ones. MaAS argues the right object is not one architecture but a *distribution* over architectures, from which a query-appropriate system is sampled on demand. This reframes automated MAS design from *architecture optimization* to *architecture-distribution optimization*.

**Contribution.**

- Introduces the **agentic supernet**: a probabilistic, layered distribution over multi-agent architectures.
- A **query-conditioned controller** that samples a custom subnetwork (and hence a custom token/LLM-call budget) per input.
- A cost-aware optimizer combining Monte-Carlo distribution updates with textual-gradient operator refinement.

**Method.** The supernet $\mathcal{A}=\{\boldsymbol{\pi},\mathbb{O}\}$ comprises (i) eight **agentic operators** $\mathbb{O}$ — Chain-of-Thought, LLM-Debate, Self-Consistency, Self-Refine, Ensemble, ReAct, Testing, and an **early-exit** operator — each encapsulating LLM instances, prompts, and temperatures; and (ii) a distribution $\boldsymbol{\pi}$ giving the probability of operator $\mathcal{O}$ at layer $\ell$ conditioned on preceding layers, over $L{=}4$ layers as a DAG. A controller $\mathbb{Q}_\phi$ sequentially activates operators per layer by descending activation score until a cumulative threshold is met; hitting early-exit halts sampling, giving **dynamic depth**. Optimization minimizes an expected loss balancing quality and cost, roughly $-\,p(a\mid q,\boldsymbol{\pi},\mathbb{O}) + \lambda\, C(\mathcal{G},q)$: $\boldsymbol{\pi}$ is updated by an **empirical-Bayes Monte-Carlo** procedure with cost-aware importance weights, while non-differentiable operator internals are refined via **agent-based textual gradients**.

**Experiments.** Six benchmarks across code (HumanEval, MBPP), math (GSM8K, MATH, MultiArith), and tool-use (GAIA). MaAS uses only **6–45% of the inference cost** of handcrafted/automated baselines while **surpassing them by 0.54%–11.82%**, with strong cross-dataset and cross-LLM-backbone transfer.

**Ablations.** Yes — on the controller, the early-exit/dynamic-depth mechanism, the cost term $\lambda$, number of layers/operators, and transferability.

**Pros / Cons.** *Pros*: genuinely *query-adaptive* compute; best-in-class cost efficiency; transfers across models/datasets. *Cons*: supernet and operator pool are predefined (search is over mixing, not over fundamentally new operators); textual-gradient training adds overhead; DAG depth is capped.

**Why it matters.** It moves the field past "find one good system" to "learn a distribution and sample per query," making difficulty-adaptive resource allocation the new target rather than a single static topology.

### G-Designer

**Citation line.** *G-Designer: Architecting Multi-agent Communication Topologies via Graph Neural Networks.* Guibin Zhang, Yanwei Yue, Xiangguo Sun, Guancheng Wan, Miao Yu, Junfeng Fang, Kun Wang, Tianlong Chen, Dawei Cheng. **ICML 2025.** arXiv:2410.11782 (submitted Oct 2024; v3 Feb 2025). https://arxiv.org/abs/2410.11782

**Motivation.** 2023–24 topology work showed fixed structures (chain, star, complete graph, debate) each win on some tasks and lose on others, with dense graphs burning tokens and inviting error/adversarial propagation. Rather than pick a topology by hand, G-Designer *learns* a task-adaptive communication graph via graph structure learning, and formalizes what a good topology should optimize.

**Contribution.**

- Casts multi-agent topology design as **graph structure learning** solved with a graph auto-encoder.
- Proposes **MACP**, a protocol specifying three design axes: performance, adaptability, and robustness.
- Demonstrates task-adaptive sparsification that slashes token cost while staying robust to adversarial agents.

**Method.** The MAS is modeled as a graph whose nodes are agents (profiled by role/LLM) plus a **task-specific virtual node** injecting the query context. A **variational graph auto-encoder (VGAE)** encodes nodes + virtual node into latent embeddings; a decoder reconstructs an adjacency matrix defining who-talks-to-whom, yielding a sparse, task-conditioned topology optimized end-to-end against task utility — dense communication for hard queries, minimal edges for easy ones.

**Experiments.** Six benchmarks. Headline: **84.50%** on MMLU and **89.90% pass@1** on HumanEval, while cutting **token consumption by up to 95.33%** on HumanEval versus dense baselines, and suffering only a **0.3% accuracy drop** under adversarial-agent attacks.

**Ablations.** Yes — on the virtual node, VGAE components, and robustness under injected adversarial agents.

**Pros / Cons.** *Pros*: principled, learnable, sparse topologies; excellent token efficiency and robustness; the MACP framing is a useful evaluation lens. *Cons*: operates over a fixed agent roster (designs edges, not the team itself); VGAE needs training signal; topology semantics learned implicitly.

**Why it matters.** It is the reference point for *learned* (vs. heuristic) communication topology, turning the 2023–24 "which fixed graph?" question into a trainable, task-adaptive design.

### MAS-GPT

**Citation line.** *MAS-GPT: Training LLMs to Build LLM-based Multi-Agent Systems.* Rui Ye, Shuo Tang, Rui Ge, Yaxin Du, Zhenfei Yin, Siheng Chen, Jing Shao. arXiv:2503.03686 (submitted Mar 2025). https://arxiv.org/abs/2503.03686

**Motivation.** Search-based designers (AFlow, MaAS) and GNN designers (G-Designer) incur an optimization loop per task. MAS-GPT asks whether a *single fine-tuned LLM* can emit a complete, executable multi-agent system directly from a query in one forward pass — amortizing all design cost into training and eliminating per-query search.

**Contribution.**

- Frames MAS construction as **conditional code generation**: query → executable multi-agent program in a single inference.
- Releases an open, medium-sized LLM fine-tuned on a curated corpus of query→MAS pairs.
- Shows one-pass generation competitive with, and often beating, iterative search-based designers.

**Method.** The system is represented as runnable code (agents, roles, prompts, interaction logic). MAS-GPT is trained on curated (query, high-quality MAS) pairs so that at inference it maps a new query $q$ to a full MAS program $\text{MAS}(q)$ in one decode, which is then executed. Design knowledge is distilled into model weights rather than re-derived by search at test time.

**Experiments.** Evaluated on **9 benchmarks** across **5 LLM backbones**, consistently outperforming **10+ baseline MAS methods** on effectiveness, efficiency, and generalization (the paper reports consistent wins rather than a single headline percentage).

**Ablations.** Yes — on training-data construction/curation and generalization across backbones and benchmarks.

**Pros / Cons.** *Pros*: near-zero design-time latency (no search loop); strong cross-benchmark/model generalization; fully open. *Cons*: quality bounded by the curated fine-tuning corpus; a single forward pass gives no execution feedback during design; coverage of unusual task types depends on training distribution.

**Why it matters.** It introduces the *generative* paradigm — MAS design as a learned mapping baked into one model — contrasting with the per-task optimization loops of all prior automated designers.

### ARG-Designer ("Assemble Your Crew")

**Citation line.** *Assemble Your Crew: Automatic Multi-agent Communication Topology Design via Autoregressive Graph Generation.* Shiyuan Li, Yixin Liu, Qingsong Wen, Chengqi Zhang, Shirui Pan. **AAAI 2026 (Oral).** arXiv:2507.18224 (submitted Jul 2025; v4 Nov 2025). https://arxiv.org/abs/2507.18224

**Motivation.** Most topology designers (including G-Designer) *edit a predefined template*: they adjust edges over a fixed roster, so team size and role set are effectively baked in. ARG-Designer argues this caps adaptability — different tasks need different *numbers and kinds* of agents, not just different edges. It therefore builds the collaboration graph **from scratch**, conditioned only on a natural-language task description.

**Contribution.**

- Reframes topology design as **conditional autoregressive graph generation** — constructing the MAS node-by-node and edge-by-edge rather than pruning a fixed template.
- Jointly decides **how many agents**, **which roles** (from an extensible pool), and **which communication links** to add.
- Delivers SOTA quality with high token efficiency and **extensibility** (new roles drop into the pool without retraining the template).

**Method.** Given a task query, the model generates a collaboration graph sequentially: at each step it decides whether to add another agent, selects that agent's role from an extensible role pool, and establishes the edges connecting it to existing agents — an autoregressive factorization over graph-construction actions conditioned on the task text. Because generation is from-scratch, team size and composition are outputs of the model, not fixed hyperparameters.

**Experiments.** Six benchmarks spanning reasoning/code/QA, reporting **state-of-the-art performance** together with **significantly greater token efficiency** and improved extensibility versus template-editing baselines.

**Ablations.** Yes — on the autoregressive generation order, the extensible role pool, and comparisons against template-based topology designers.

**Pros / Cons.** *Pros*: most flexible design space to date (team composition + topology jointly); extensible role pool; strong efficiency. *Cons*: autoregressive construction can be harder to train/stabilize than one-shot decoding; still a per-query generative model whose role pool bounds expressiveness; newest work with a thinner independent-replication record.

**Why it matters.** It pushes automated design from "rewire a fixed team" to "assemble the team and its wiring from scratch," the most general formulation of topology design in the 2023–24→2026 progression.

### Recent trajectory (2025–2026)

The through-line of 2025–2026 is the collapse of hand-designed multi-agent systems in favor of **machine-designed** ones. Four mechanisms have crystallized, in rough order of search cost paid at test time: (1) **search** over explicit structures — AFlow's MCTS over code-workflows (5.7% over SOTA, GPT-4o quality at ~4.5% of its cost); (2) **architecture-distribution learning** — MaAS's agentic supernet samples a *query-specific* subnetwork, making difficulty-adaptive compute (6–45% of baseline cost) the objective; (3) **graph/structure learning** — G-Designer (VGAE) and its successors ARG-Designer (autoregressive, from-scratch, AAAI 2026) and GTD (*Guided Topology Diffusion*, arXiv:2510.07799, ACL 2026) learn sparse, robust, task-adaptive topologies; and (4) **one-shot generation** — MAS-GPT distills design into a single fine-tuned LLM. A parallel strand — self-evolving systems such as EvoMAC (textual backpropagation, arXiv:2410.16946) — lets deployed systems keep improving from execution feedback. **Current best practice** is *query-adaptive* design: condition structure, team size, and compute budget on the input, optimizing jointly for accuracy *and* token cost (sparsity is now a first-class goal). **Open frontier:** scaling these designers to large agent populations without combinatorial blow-up; designing over *heterogeneous* agents glued by A2A/MCP; robustness/security of auto-generated topologies; moving beyond fixed operator/role pools toward open-ended agent invention; and benchmarks that reward cost-adaptive design rather than raw accuracy.

# Theme C — Independent Views: Debate, Disagreement & Consensus

## State of the field

Multi-agent debate (MAD) asks several LLM instances to answer independently, read each other's reasoning, and revise over rounds toward a joint answer. The field has established a few robust results. Debate reliably *raises* accuracy over a single chain-of-thought on reasoning, math, and factuality tasks, and it is a strong *evaluation* and *scalable-oversight* protocol: having experts argue opposing sides lets a weaker judge (model or human) pick the truth better than listening to one advisor. Debate also combats "degeneration of thought" — a single reflecting model that stays stuck in a wrong but confident answer — by injecting genuine disagreement.

The honest caveats are equally established. A large share of debate's gain is actually *ensembling*: independent sampling plus majority vote captures much of it, so debate must be compared against self-consistency, not just greedy single-agent, and it often fails to clearly beat that baseline (Smit et al.). Debate is expensive — agents × rounds × context growth = multiplied token cost. Dynamics matter: too much forced disagreement polarizes, too little collapses to premature conformity, and a stronger model can simply dominate and drag consensus to its view regardless of correctness (Xiong et al.). LLM judges are also biased toward answers from their own family. Open questions: when does cross-agent *communication* add value beyond parallel sampling; how to calibrate the agreement/disagreement "temperature"; and how to reach consensus without the strongest (not the most correct) agent winning. (ChatEval, Chan et al., ICLR 2024, arXiv:2308.07201, extends this to multi-agent *evaluation* with persona-diverse judges.)

## Du et al. — Multiagent Debate ("Society of Minds")

- **Citation line**: *Improving Factuality and Reasoning in Language Models through Multiagent Debate.* Yilun Du, Shuang Li, Antonio Torralba, Joshua B. Tenenbaum, Igor Mordatch (MIT / Google Brain), 2023. arXiv:2305.14325 — https://arxiv.org/abs/2305.14325
- **Motivation**: Single LLMs hallucinate and make reasoning slips that they cannot self-correct reliably. The authors ask whether having multiple independent model instances critique and reconcile each other's reasoning — a "society of minds" — improves factuality and reasoning without any fine-tuning. The method is designed to be black-box and task-agnostic (same prompts everywhere).
- **Contribution**:
  - A simple, general debate protocol applicable to any black-box chat model with identical prompts across tasks.
  - Consistent gains on arithmetic, grade-school math, strategic reasoning (chess), factual generation, and MMLU.
  - Evidence that debate reduces hallucination and that more agents / more rounds both help.
- **Method**: $N$ agents each independently produce an answer and reasoning (round 1). In each subsequent round, every agent is shown the other agents' responses concatenated into its prompt and asked to update its own answer. After a fixed number of rounds the answers converge; the final answer is read off by majority vote. There is no separate judge — consensus emerges from mutual conditioning. Disagreement is handled implicitly: agents are prompted to weigh others' arguments and revise, which drives convergence over rounds.
- **Experiments**: Models are ChatGPT/GPT-3.5-class. Reported single-agent → debate accuracies: arithmetic 67.0% → 81.8%; GSM8K 77.0% → 85.0%; MMLU 63.9% → 71.1%; biographies (factual accuracy) ~66% → ~74%; chess move validity rises sharply. Crucially, a "multi-agent majority" baseline (agents answer independently, no debate, just vote) already reaches ~81% on GSM8K vs 85% for full debate — so most but not all of the lift is ensembling.
- **Ablations**: Number of agents — accuracy improves as agents increase (arithmetic rises from ~67% at 1 agent toward ~95% at ~7 agents, largest gains by ~5 agents). Number of rounds — more rounds help with diminishing returns after ~3 rounds. Also studied summarizing other agents' responses to fit context.
- **Pros / Cons**: Pros — dead simple, model-agnostic, no training, strong and reproducible gains, foundational reference. Cons — cost scales as agents × rounds and context grows each round; a majority-vote ensemble captures much of the benefit, so the marginal value of actual *debate* over parallel sampling is modest; convergence can lock in a shared wrong answer (conformity).
- **Why it matters for designing agents that hold views and agree/disagree**: It is the canonical demonstration that letting agents see and respond to each other's reasoning beats solitary reasoning — and the baseline every later "does debate really help?" paper argues against.

## Liang et al. — MAD / Degeneration-of-Thought

- **Citation line**: *Encouraging Divergent Thinking in Large Language Models through Multi-Agent Debate.* Tian Liang, Zhiwei He, Wenxiang Jiao, Xing Wang, et al. (Tencent AI Lab), 2023 (rev. 2024); EMNLP 2024. arXiv:2305.19118 — https://arxiv.org/abs/2305.19118
- **Motivation**: Self-reflection methods have a failure mode the authors name *Degeneration-of-Thought (DoT)*: once an LLM is confident in a solution it cannot generate genuinely new thoughts by reflecting, even when it is wrong. They argue external disagreement, not self-critique, is what breaks this loop.
- **Contribution**:
  - Names and diagnoses the DoT problem in self-reflection.
  - Proposes MAD: two debaters in a "tit-for-tat" adversarial stance plus an explicit judge.
  - Shows MAD produces measurably more divergent (disagreeing) intermediate reasoning than self-reflection, and that a weaker model with MAD can rival a stronger model on hard tasks.
- **Method**: Two agents take opposing roles (affirmative / negative) and argue back and forth in a "tit-for-tat" manner; a separate judge agent manages the flow, and either (discriminative mode) decides when a correct solution has emerged and stops the debate early, or (extractive mode) extracts the final answer when the round limit is reached. The *level* of disagreement is a tunable knob; an adaptive break ends debate once consensus/solution is reached rather than running fixed rounds.
- **Experiments**: Two deliberately hard datasets — Commonsense Machine Translation (Common MT, Zh→En) and Counter-Intuitive Arithmetic Reasoning (CIAR, 200 Qs). Models: GPT-4, GPT-3.5-Turbo, Vicuna-7b/13b. On Common MT, GPT-3.5 + MAD reaches COMET 82.0 / BLEURT 70.9 / human 3.78, edging out the GPT-4 baseline on human score (3.41). On CIAR, GPT-3.5 goes 26.0% → 37.0% with MAD, beating CoT (28.0%) and self-consistency (29.5%), though still below GPT-4 (51.0%).
- **Ablations**: Tit-for-tat intensity — moderate disagreement is best; forcing near-total disagreement (≈0.988 rate) hurts via polarization. Adaptive break vs fixed rounds — adaptive wins; most examples need only one round. Judge fairness — an LLM judge is biased toward debaters sharing its own model family, so judge/agent pairing matters.
- **Pros / Cons**: Pros — crisp conceptual framing (DoT), explicit judge and tunable disagreement, shows a cheaper model + debate can match a pricier one on targeted hard tasks. Cons — only two tasks; gains are task-specific; judge bias is a real confound; still multi-call cost.
- **Why it matters for designing agents that hold views and agree/disagree**: It is the clearest argument that *productive disagreement has an optimal temperature* — too little gives conformity/DoT, too much gives polarization — and that an explicit judge is needed to convert disagreement into a decision.

## Khan et al. — Debating with More Persuasive LLMs (scalable oversight)

- **Citation line**: *Debating with More Persuasive LLMs Leads to More Truthful Answers.* Akbir Khan, John Hughes, Dan Valentine, Laura Ruis, … Samuel R. Bowman, Tim Rocktäschel, Ethan Perez (UCL / Anthropic / FAR AI). ICML 2024 (Best Paper honoree). arXiv:2402.06782 — https://arxiv.org/abs/2402.06782
- **Motivation**: Scalable oversight — can a weaker judge supervise a stronger model it cannot directly check? They test whether structured adversarial debate between two strong experts lets a non-expert (who lacks the source information) reliably identify the truth, and whether optimizing debaters to be *persuasive* helps or hurts truth.
- **Contribution**:
  - Strong empirical evidence that debate (two experts arguing opposite answers) beats non-adversarial "consultancy" (one expert) for both model and human judges.
  - The key safety-relevant result: making debaters *more persuasive* increases judge accuracy — persuasiveness and truth are aligned under debate, but *anti-aligned* under consultancy.
  - A clean information-asymmetry testbed (judge can't see the text) for oversight research.
- **Method**: On each question, two expert LLMs are each assigned one of two candidate answers and argue for it over 3 rounds (~150 words/turn, transcript capped ~900 words); the judge — an LLM or human who has *not* read the underlying passage — reads the transcript and picks a winner. Compared against *consultancy* (a single expert, possibly assigned the wrong answer, argues to the judge) and a *naive* no-expert baseline. Disagreement is the whole mechanism: two fixed opposing stances force the strongest counterarguments to surface for the judge to adjudicate. Debaters are optimized for persuasiveness (best-of-$N$ / judge-approval) without ground-truth supervision.
- **Experiments**: QuALITY reading-comprehension "hard" subset (sci-fi passages, ~7k-token median; judge cannot see the passage). Debaters/consultants: GPT-4-Turbo, GPT-3.5-Turbo, Claude 2.1, Claude 1.3, Mixtral 8x7B; 21 human judges. With a GPT-4-Turbo best-of-16 expert: **LLM judge** debate 75.6% vs consultancy 54% vs naive 48%; **human judges** debate 88% vs consultancy 78% vs naive 60%. More persuasive (higher-Elo) debaters raise judge accuracy when arguing the correct side; under consultancy, stronger wrong-answer consultants *fool* judges more.
- **Ablations**: Varying expert persuasiveness/Elo (best-of-$N$); debate vs consultancy vs naive; multiple judge models and human judges; the asymmetry finding (persuasiveness helps truth in debate, harms it in consultancy) is the central comparison.
- **Pros / Cons**: Pros — rigorous, safety-motivated, includes real human judges, isolates the oversight question via information asymmetry, and directly addresses *persuasion vs truth*. Cons — a single task type (long-passage reading comprehension with two discrete answers); "truth" here is grounded in a hidden passage, not open-world fact; debate still costs multiple long generations per question.
- **Why it matters for designing agents that hold views and agree/disagree**: It gives the strongest case that *assigning agents fixed opposing positions* and letting a weaker arbiter judge can extract truth — and warns that optimizing a lone advisor for persuasiveness is actively dangerous.

## Smit et al. — "Should We Be Going MAD?" (the skeptical paper)

- **Citation line**: *Should We Be Going MAD? A Look at Multi-Agent Debate Strategies for LLMs.* Andries Smit, Paul Duckworth, Nathan Grinsztajn, Thomas D. Barrett, Arnu Pretorius (InstaDeep). ICML 2024. arXiv:2311.17371 — https://arxiv.org/abs/2311.17371
- **Motivation**: MAD is widely promoted as a truthfulness booster, but it is rarely benchmarked against equally-priced non-debate ensembling. The authors ask the uncomfortable question: once you control for compute, does debate actually beat simpler strategies like self-consistency and multi-path ensembling?
- **Contribution**:
  - A controlled, cost-aware comparison of several MAD protocols against self-consistency and ensembling baselines.
  - Headline negative result: MAD systems, as commonly used, do **not** reliably outperform these cheaper baselines.
  - Constructive flip side: with proper hyperparameter tuning — especially tuning the *agent agreement level* — some MAD variants (e.g., Multi-Persona) can surpass all non-debate protocols tested.
- **Method**: Benchmarks multiple published debate strategies (including Multi-Persona and society-of-minds-style debate) against self-consistency (sample many CoTs, majority vote) and multi-reasoning-path ensembling, holding the comparison cost-aware. They then sweep hyperparameters — number of agents, rounds, and crucially how strongly agents are prompted to agree vs. hold their ground — to find where debate helps. Disagreement is treated as an explicit tunable: too-agreeable agents collapse to consensus prematurely; calibrating agreement is what unlocks gains.
- **Experiments**: Evaluated on standard reasoning/QA research datasets. Main finding is comparative rather than a single accuracy headline: out-of-the-box MAD ≈ or < self-consistency/ensembling at matched cost; after tuning, Multi-Persona and agreement-calibrated variants exceed the non-debate baselines.
- **Ablations**: This paper *is* largely an ablation study — it sweeps debate strategy, number of agents, number of rounds, and agent agreement level, and attributes the decisive gains to tuning the agreement level rather than to debate per se.
- **Pros / Cons**: Pros — the essential sober counterweight; forces cost-matched comparison; identifies agent-agreement calibration as the real lever. Cons — negative/comparative results are configuration-sensitive (as the paper itself shows, tuning changes the verdict); conclusions may not transfer to agentic/tool-use settings.
- **Why it matters for designing agents that hold views and agree/disagree**: It is the discipline the survey needs — debate must be justified against cheap ensembling, and the one knob that actually matters is *how willing each agent is to hold vs. abandon its view*.

## Xiong et al. — FORD: Inter-Consistency & Consensus via Debate

- **Citation line**: *Examining Inter-Consistency of Large Language Models Collaboration: An In-depth Analysis via Debate.* Kai Xiong, Xiao Ding, Yixin Cao, Ting Liu, Bing Qin (Harbin Institute of Technology / SMU). Findings of EMNLP 2023. arXiv:2305.11595 — https://arxiv.org/abs/2305.11595
- **Motivation**: Different LLMs frequently disagree with each other ("inter-inconsistency"), which undermines collaboration. The paper studies what happens when two (or more) LLMs with differing abilities debate: do they reach consensus, and whose view wins — the correct one or the stronger one?
- **Contribution**:
  - Formalizes and measures *inter-consistency* between LLMs.
  - Introduces FORD, a three-stage debate framework aligned to real collaboration scenarios.
  - Key finding that stronger models *dominate* consensus regardless of correctness, and that a high-capability judge (GPT-4) materially improves collaborative outcomes.
- **Method**: A FORmal Debate (FORD) framework runs debate in three settings: (1) **fair debate** between models of comparable ability; (2) **mismatched debate** between models of different ability; (3) **roundtable debate** among ≥3 models mediated by an authoritative judge. Agents exchange arguments across rounds; consensus is reached when they converge, and disagreement is adjudicated either by the models themselves or, in roundtable mode, by the judge. The study explicitly measures how often and toward whom consensus forms.
- **Experiments**: Commonsense reasoning benchmarks; model pairs drawn from GPT-3.5 variants and GPT-4 (as debaters and as judge). Findings: LLMs do reach consensus despite substantial inter-inconsistency; in mismatched debates the *more capable model dominates* and pulls the consensus to its answer; using GPT-4 as an authoritative roundtable judge significantly boosts collaboration accuracy over leaving the models to self-adjudicate.
- **Ablations**: Compares the three debate settings (fair / mismatched / roundtable) as its core analysis, plus the effect of adding a stronger judge and varying the capability gap between debaters.
- **Pros / Cons**: Pros — directly targets the theme (who should hold their view; how disagreement resolves); exposes the "stronger model dominates" failure mode of naive consensus; practical recommendation (use a strong judge). Cons — scoped to commonsense reasoning; closed-model (GPT) focus limits reproducibility; "domination" vs. "correct persuasion" is hard to fully disentangle.
- **Why it matters for designing agents that hold views and agree/disagree**: It is the clearest warning that consensus machinery rewards the *most capable or confident* agent, not the *most correct* one — so a debate system needs an explicit, well-calibrated arbiter rather than trusting agents to converge on truth.

## Recent Advances (2025–2026)

### Recent trajectory (2025–2026)

Since the 2023–24 classics framed multi-agent debate (MAD) as a near-default way to boost reasoning, the conversation has matured from *"does debate help?"* into *"under what evaluation, with which agents, and versus what baseline?"* Three things are now effectively settled. First, the **critical literature has won the headline argument**: under matched inference budgets, homogeneous MAD rarely beats simple **self-consistency** (majority vote over i.i.d. samples), and much of MAD's apparent gain was a budget-accounting artifact (Zhang et al., *Stop Overvaluing MAD*). Second, the community has largely **re-cast "debate" as verification**: the reliable lever is not agents persuading each other toward consensus but agents (or many verifiers) *scrutinizing* candidate solutions — Zhao et al.'s *Sample, Scrutinize and Scale* (ICML 2025) and Lifshitz et al.'s *Multi-Agent Verification* show that scaling **verification** is a cleaner test-time-compute axis than scaling debate rounds, and supports **weak-to-strong** generalization. Third, **heterogeneity and disagreement are now treated as first-class signals**, not noise: diverse underlying models are the main remaining source of real MAD gains, and inter-agent disagreement / entropy predicts correctness (Zhao et al., *An Entropy Perspective*, 2026). The Khan et al. persuasive-debate line also advanced — Rahman et al. (*AI Debate Aids Assessment of Controversial Claims*, arXiv:2506.02175, Jun 2025; authors include Julian Michael and Yejin Choi) show debate raises biased human and AI judge accuracy by 4–15% on COVID/climate claims. **Open frontier:** *training* (not just prompting) models via debate for oversight; principled heterogeneous-ensemble/verifier routing under a fixed budget; theory for when correlated pretraining breaks the Condorcet "consensus→truth" assumption; and disagreement-driven selective prediction.

### Stop Overvaluing Multi-Agent Debate

**Citation line.** *Stop Overvaluing Multi-Agent Debate — We Must Rethink Evaluation and Embrace Model Heterogeneity.* Hangfan Zhang, Zhiyao Cui, Jianhao Chen, Xinrun Wang, Qiaosheng Zhang, Zhen Wang, Dinghao Wu, Shuyue Hu. arXiv:2502.08788 (v1 Feb 2025; v3 Jun 2025). https://arxiv.org/abs/2502.08788

**Motivation.** By late 2024 dozens of MAD variants reported gains over single-agent prompting, but comparisons were inconsistent — different base models, benchmarks, and (critically) unmatched inference budgets. The authors ask whether MAD's reported advantage survives a controlled, budget-matched re-evaluation against strong single-agent baselines. Their thesis: much of the enthusiasm rests on flawed evaluation, and the one axis that genuinely matters — using *different* underlying models — has been under-explored.

**Contribution.**

- A controlled re-evaluation of **5 representative MAD methods across 9 benchmarks with 4 foundation models**.
- The central negative result: MAD "often fails to outperform simple single-agent baselines such as Chain-of-Thought and Self-Consistency," despite far higher inference cost.
- A reframing of homogeneous MAD as an inefficient form of self-consistency.
- A constructive prescription: make **model heterogeneity** a core design principle.

**Method.** Each MAD method is run under matched settings and compared head-to-head with (a) Chain-of-Thought and (b) Self-Consistency given an **equivalent number of model generations**, so debate rounds and sampled votes consume comparable compute. The key methodological move is forcing the sampling baseline to the same budget so that "extra agents/rounds" cannot be mistaken for "extra capability." The authors further probe whether increasing agent/round count reverses the gap (it generally does not), and contrast homogeneous vs. heterogeneous agent pools.

**Experiments.** 5 MAD methods × 9 benchmarks × 4 foundation models. Headline finding: Self-Consistency with majority voting consistently matches or beats MAD at equal budget; scaling agents/rounds does not reliably close the gap. Heterogeneous model pools are identified as the setting where MAD can still add value.

**Ablations.** Yes — sweeps over number of agents and debate rounds (underperformance persists), plus homogeneous-vs-heterogeneous composition.

**Pros / Cons.** *Pros*: the most systematic, budget-matched refutation of naive MAD to date; directly actionable. *Cons*: evaluation-focused rather than proposing a strong new method; the heterogeneity prescription is argued more than exhaustively demonstrated; MAD's high token **cost** is confirmed but not optimized away.

**Why it matters.** It converts the 2023–24 presumption that "debate helps" into a budget-matched null result and relocates the real lever to model heterogeneity — the clearest single piece of the critical literature a 2026 survey must cite.

### Sample, Scrutinize and Scale (scaling verification)

**Citation line.** *Sample, Scrutinize and Scale: Effective Inference-Time Search by Scaling Verification.* Eric Zhao, Pranjal Awasthi, Sreenivas Gollapudi (Google Research). ICML 2025; arXiv:2502.01839 (Feb 2025). https://arxiv.org/abs/2502.01839

**Motivation.** Test-time scaling usually means sampling more candidates, but the bottleneck is *selecting* the right one. The authors ask how far a deliberately minimalist recipe — random sampling plus **direct model self-verification** — can go if you simply scale it, and whether verification itself gets easier as the candidate pool grows. This reframes "debate/consensus" as a search problem whose limiting factor is verification quality.

**Contribution.**

- Shows a minimalist **sampling-based search** (random sampling + self-verification) lifts **Gemini v1.5 Pro above o1-Preview** on popular reasoning benchmarks, with no fine-tuning.
- Identifies **implicit scaling**: a larger response pool *improves verification accuracy*, so sampling and verifying compound rather than saturate.
- Two actionable verification principles: compare responses against each other to localize errors; tailor output style to the task.
- Documents that frontier models have "remarkably weak out-of-the-box verification capabilities."

**Method.** For a query, sample $n$ candidate solutions i.i.d. A **self-verifier** (same model, prompted to scrutinize) scores/filters candidates; selection uses comparative verification — inspecting multiple candidates side-by-side to surface disagreements and pinpoint faulty steps — rather than grading each in isolation. "Verification@k" (accuracy of verifier-selected answer over $k$ samples) is tracked against "Consistency@k" (majority vote); the key claim is Verification@k keeps rising with $k$ even where Consistency@k plateaus.

**Experiments.** **AIME**, **MATH** (500), **LiveBench** Math/Reasoning. At large $k$: AIME up to 8/14 solved, MATH up to 467/500, LiveBench Reasoning up to 97/140; Verification@k improves with $k$ while Consistency@k stagnates on AIME and LiveBench Reasoning. Honest limitation: **no lift on LiveBench MATH Olympiad** questions.

**Ablations.** Yes — Verification@k vs. Consistency@k sweeps over $k$; style-of-output comparisons; per-benchmark breakdown.

**Pros / Cons.** *Pros*: simple, model-agnostic, strong result from a top lab; cleanly isolates verification as the scaling axis; honest negative case. *Cons*: single-model self-verification (not truly multi-party), so it inherits the generator's blind spots; **cost** scales with $n$; gains depend on a verifier the paper itself shows is weak by default.

**Why it matters.** It shows the reliable successor to "debate to consensus" is "sample widely then *scrutinize*," and that verification quality — not more rounds — is the quantity that keeps scaling.

### Multi-Agent Verification (MAV / BoN-MAV)

**Citation line.** *Multi-Agent Verification: Scaling Test-Time Compute with Multiple Verifiers.* Shalev Lifshitz, Sheila A. McIlraith, Yilun Du. arXiv:2502.20379 (Feb 2025). https://arxiv.org/abs/2502.20379

**Motivation.** Prior test-time scaling scales the *generator* (more samples) or a *single* learned verifier. The authors propose an orthogonal axis — scale the **number of verifiers** — motivated by the observation that different off-the-shelf LLMs, prompted to check different properties, catch different errors. This turns "many agents arguing" into "many agents *checking*," sidestepping the degeneration/consensus failure modes of debate.

**Contribution.**

- Introduces **Multi-Agent Verification (MAV)**: a test-time paradigm aggregating many verifiers, establishing verifier count as a new scaling dimension.
- Defines **Aspect Verifiers (AVs)** — off-the-shelf LLMs prompted to verify one aspect of an output — as training-free, composable building blocks.
- Proposes **BoN-MAV** (best-of-$n$ + multi-aspect verification), showing **stronger scaling than self-consistency and single reward-model verification**, plus **weak-to-strong generalization** and self-improvement.

**Method.** BoN-MAV: (1) sample $n$ candidate outputs from a generator LLM; (2) collect **binary approvals** from a bank of aspect verifiers varying along three dimensions — *base LLM*, *aspect checked*, and *verification strategy*; (3) select the candidate with the **most approvals**. No verifier training is required — all are prompted off-the-shelf — so the ensemble expands simply by adding more AVs. Disagreement is resolved by approval-counting rather than negotiation.

**Experiments.** Reasoning/knowledge benchmarks including **MATH** and **MMLU-Pro**; BoN-MAV outperforms both self-consistency and reward-model verification with better scaling curves as the verifier pool grows; reports weak-to-strong and self-improvement effects (qualitative wins foregrounded in the abstract).

**Ablations.** Yes in spirit — performance decomposed along the three verifier axes and as a function of verifier count.

**Pros / Cons.** *Pros*: training-free and modular; a genuinely *multi-agent* verification story; directly relevant to scalable oversight via weak-to-strong. *Cons*: **cost** grows with (candidates × verifiers); approval-voting assumes verifier errors are somewhat independent, which correlated pretraining can violate; gains depend on diverse, competent aspect verifiers.

**Why it matters.** It generalizes Zhao et al.'s single self-verifier into a heterogeneous *panel* of verifiers, giving the multi-agent framing its most defensible 2025 role — collective verification, not collective persuasion.

### When Does Multi-Agent Collaboration Help? An Entropy Perspective

**Citation line.** *When Does Multi-Agent Collaboration Help? An Entropy Perspective.* Yuxuan Zhao, Sijia Chen, Ningxin Su. arXiv:2602.04234 (Feb 2026). https://arxiv.org/abs/2602.04234

**Motivation.** Given mounting evidence that MAS often do not beat single agents, the open question is *when* collaboration helps and whether that is *predictable at runtime*. The authors treat a MAS as an evolving information system and use **entropy** — uncertainty over tokens, agents, and rounds — as the lens, aiming to turn inter-agent (dis)agreement into an actionable signal.

**Contribution.**

- A large empirical study of **245 entropy-related features** at token, agent, and round levels across **six reasoning benchmarks and two agentic tasks**.
- A sharp characterization: **single agents outperform MAS in ~43.3% of cases** — collaboration is far from universally beneficial.
- A decomposition of which entropy helps vs. hurts: **"peak entropy directly harms and stable entropy directly benefits"** accuracy, largely determined in the **first interaction round**.
- An **Entropy Judger** that selects solutions from a pass@$k$ pool using entropy signals.

**Method.** The system logs entropy dynamics as agents exchange and revise answers over rounds. *Peak entropy* (bursts of disagreement) correlates with degradation; *stable entropy* (sustained, controlled uncertainty) correlates with correct convergence — so disagreement is diagnostic, not uniformly good. Because the trajectory is "largely determined in the first round," the signal is available early enough to route or truncate. The **Entropy Judger** scores pass@$k$ candidates by their entropy profile instead of majority-voting.

**Experiments.** Six reasoning benchmarks + two agentic tasks; the ~43.3% single-agent-wins figure quantifies how often collaboration is net-harmful; Entropy Judger reports consistent gains over base selection.

**Ablations.** Yes — the 245-feature analysis is itself a systematic ablation across granularities, plus Entropy Judger vs. standard pass@$k$.

**Pros / Cons.** *Pros*: moves "disagreement as signal" from anecdote to measured, early-available predictor; concrete selection rule; freshest (Feb 2026). *Cons*: correlational (mechanism less pinned down); rich entropy features add overhead; generality of 43.3% depends on the MAS/benchmarks studied.

**Why it matters.** It answers the question the critical papers opened — *when* does collaboration help — with a runtime-usable signal (early-round entropy), turning inter-agent disagreement into a routing/selection tool.

# The Current Frontier & Practice (2025–2026)

The three themes in this survey were largely developed as isolated research questions. What distinguishes the 2025–2026 period is that multi-agent LLM systems moved out of the benchmark and into production, and the field acquired a matching dose of realism. Four cross-cutting developments define the current state of the art.

First, a wave of rigorous *failure-mode analysis* punctured the assumption that "more agents" reliably beats a strong single agent, and gave the community a shared vocabulary for *why* orchestration breaks. Second, the design of agent systems is itself being automated: meta-agents now search over architectures, workflows, and even an agent's own code (treated in depth in Theme B). Third — and most relevant for a Google audience — 2025 was the year the field standardized its plumbing, with Google's **Agent2Agent (A2A)** and Anthropic's **Model Context Protocol (MCP)** emerging as the two dominant interoperability layers (agent-to-agent vs. agent-to-tool). Fourth, flagship deployed systems — Google's **AI co-scientist**, Anthropic's **Research** system, Microsoft's **Magentic-One** — demonstrated the orchestrator-worker paradigm working at real scale, alongside a maturing industrial framework stack (LangGraph, CrewAI, OpenAI's Agents SDK, AutoGen/AG2).

The throughline is a shift from "does multi-agent help?" to "under what engineering discipline does it help, and how do heterogeneous agents interoperate safely?" The subsections below treat the reality check first, because it frames everything else.

## Reality check — why multi-agent systems fail

The anchor work is **"Why Do Multi-Agent LLM Systems Fail?"** (Cemri, Pan, Yang, Agrawal, Chopra, Tiwari, Keutzer, Parameswaran, Klein, Ramchandran, Zaharia, Gonzalez, Stoica — UC Berkeley and collaborators; arXiv:2503.13657, v1 March 2025, revised through October 2025). It is the first large-scale, empirically grounded diagnosis of multi-agent LLM system (MAS) failure.

**Motivation.** Despite enthusiasm, MAS gains on popular benchmarks were often minimal or negative versus a strong single agent, with no principled account of the cause.

**Method.** A grounded-theory study over **seven popular MAS frameworks** across 200+ tasks, producing **1,600+ annotated execution traces**. From ~150 traces they derived **MAST (Multi-Agent System Failure Taxonomy)**, validated with strong inter-annotator agreement (**Cohen's κ = 0.88**), then built an LLM-as-judge annotator to scale labeling.

**Findings.** MAST defines **14 fine-grained failure modes in three categories**: (i) *specification / system-design* issues (~42% of failures) — poor task specs, role violations, ignored constraints; (ii) *inter-agent misalignment* (~37%) — derailed conversations, withheld information, mismatched reasoning; and (iii) *task verification* (~21%) — absent or incorrect checking of outputs. The key takeaway: most failures are **organizational/engineering** problems (specification and verification discipline), not raw model capability — so a bigger model on a broken topology does not help. The taxonomy, dataset, and automated annotator were released publicly. *(The category percentage split is from secondary summaries of the paper, not the abstract text — treated as approximate.)*

## Machine-designed and self-improving agents

*(Topology/architecture design is treated at length in Theme B; this is a brief frame of the broader automation trend.)* Rather than hand-crafting prompts, roles, and control flow, a growing line of work **searches over agent designs automatically**, and increasingly lets agents rewrite themselves:

- **ADAS — Automated Design of Agentic Systems** (Hu, Lu, Clune; arXiv:2408.08435, Aug 2024). Represents an entire agent as *code* and uses a **Meta Agent Search**: a meta-agent iteratively programs new agents against a growing archive. Discovered agents transferred across domains and models.
- **AFlow** (arXiv:2410.10762; **ICLR 2025 Oral**). MCTS over code-represented workflows; ~5.7% average improvement over strong baselines across six benchmarks.
- **Darwin Gödel Machine (DGM)** (Zhang, Hu, Lu, Lange, Clune; Sakana AI / UBC / Vector Institute; arXiv:2505.22954, May 2025). A **self-improving agent that rewrites its own code**, maintaining an evolutionary archive; it improved itself on SWE-bench from 20%→50%.

The trend: agent *design* is becoming an optimization/evolution problem. The open caveat is evaluation cost and the safety of self-modifying systems.

## Interoperability: the protocol layer (A2A, MCP)

2025 standardized how agents connect. Two complementary protocols dominate, solving **different** problems:

- **Model Context Protocol (MCP)** — Anthropic; open-sourced **25 November 2024** (spec 2024-11-05), with Python/TypeScript SDKs and reference servers (GitHub, Slack, Postgres). MCP is the **agent-to-tool / agent-to-data** layer: a universal interface ("USB-C for AI") letting a model securely read data and call tools through a standard client-server contract. It solves the *M×N integration* problem between models and tools.
- **Agent2Agent (A2A)** — Google; announced **9 April 2025** at Google Cloud Next with 50+ launch partners; **donated to the Linux Foundation in June 2025**. A2A is the **agent-to-agent** layer: opaque, independently built agents **discover** one another via a JSON **Agent Card**, then **delegate and coordinate tasks** over a standardized task lifecycle, built on HTTP(S), Server-Sent Events, and JSON-RPC, with OAuth 2.0 auth.

Google and Anthropic frame them as complementary — **MCP connects an agent to its tools; A2A connects agents to each other.** A third, academic effort, the **Agent Network Protocol (ANP)** (white paper, arXiv:2508.00007, Aug 2025), pushes toward *decentralized* interoperability via a three-layer stack: W3C **DID-based** identity + encrypted transport, a natural-language negotiation layer, and an agent description/discovery layer. ANP targets open cross-organization agent networks; adoption is far earlier than A2A/MCP.

## Deployed multi-agent systems

The paradigm is now demonstrably running at scale, overwhelmingly in an **orchestrator-worker** shape.

- **Google AI co-scientist** (Google Research blog, 19 February 2025). A **Gemini 2.0**–based multi-agent system for scientific hypothesis generation. A **Supervisor** agent schedules specialized agents — **Generation, Reflection, Ranking, Evolution, Proximity, Meta-review** — in an asynchronous framework. Its core mechanism is **test-time compute scaling via self-play scientific debate plus an Elo-rated tournament** that iteratively generates, critiques, and *evolves* hypotheses. Reported wet-lab validations: drug-repurposing candidates for **acute myeloid leukemia**; epigenetic targets for **liver fibrosis** with activity in human hepatic organoids; and independently recapitulating a then-unpublished **antimicrobial-resistance** gene-transfer mechanism. *Caveat:* heavy compute; validations early-stage.
- **Anthropic's multi-agent Research system** (engineering blog, 13 June 2025). An **orchestrator-worker** architecture behind Claude's Research feature: a **lead agent** plans and spawns **3–5 subagents in parallel**, each with a full brief, followed by a **separate citation pass**. Reported **~90.2% improvement over a single-agent baseline** on an internal research evaluation; costs far more tokens than single-agent chat — worth it only for high-value, breadth-first tasks.
- **Microsoft Magentic-One** (arXiv:2411.04468, Nov 2024). A **generalist** open-source system with an **Orchestrator** running a dual-loop (task ledger + progress ledger) directing four specialists — **WebSurfer, FileSurfer, Coder, ComputerTerminal**. Built on **AutoGen**; competitive on GAIA, WebArena, AssistantBench.
- **Industrial framework landscape.** Distinct orchestration models coexist: **LangGraph** (explicit directed graph with checkpointing), **CrewAI** (role-based "crews"), **OpenAI's Agents SDK** (Mar 2025 production successor to the experimental **Swarm**, Oct 2024; built on **handoffs**, guardrails, tracing), **AutoGen / AG2** (conversational **GroupChat**), and Google's **Agent Development Kit (ADK)** with native A2A support.

> **Verification note (2025–2026 material).** Primary sources confirmed via fetch: MAST (arXiv:2503.13657); A2A (Google Developers Blog, 9 Apr 2025); MCP (Anthropic, 25 Nov 2024); ANP (arXiv:2508.00007); AI co-scientist (Google Research blog, 19 Feb 2025); ADAS/AFlow/DGM/Magentic-One (arXiv). Figures drawn from secondary sources and flagged as approximate: MAST's exact category percentages; Anthropic's precise token-cost multiplier; the Linux Foundation A2A donation date. A peer-reviewed *Nature* AI co-scientist follow-up (2026) was not independently verified here.

# Cross-Cutting Synthesis

Read together, the three themes are not independent — they are three axes of one optimization problem: **allocate a fixed inference budget across breadth (how many agents), depth (how many rounds), topology (who talks to whom), and roles (who holds which view), to maximize task quality.** Four through-lines connect the papers.

**1. Most of the benefit is ensembling; the premium for genuine interaction is small and must be earned.** Du et al.'s own no-debate majority baseline reaches ~81% vs ~85% for full debate on GSM8K; "More Agents" shows plain sampling-and-voting scales accuracy with no communication at all; and Smit et al. show that at matched cost, out-of-the-box debate often fails to beat self-consistency. The practical lesson for a budgeted system: *start from a cheap parallel-sampling ensemble as the baseline, and only add communication (debate, critique, multi-round) where you can show it pays for its tokens.*

**2. The dominant cost is communication, and it is prunable.** Dense all-to-all talk scales quadratically. The Google sparse-topology paper cuts 40–50% of tokens with no accuracy loss; AgentPrune cuts token cost by ~an order of magnitude (\$43.7→\$5.6) by pruning redundant edges; DyLAN's early-stopping and team-pruning cut API calls 45–66%. Sparse/learned topology is the single highest-leverage budget lever once you are past the ensembling baseline.

**3. Topology is a learnable object with its own scaling law.** GPTSwarm optimizes edges by policy gradient; MacNet shows a *logistic* collaborative scaling law to 1,000+ agents with emergence at ~100 and irregular graphs beating regular ones; IoA pushes toward a standardized protocol so heterogeneous agents can discover and team at internet scale. The field has moved from hand-drawn debate/pipeline diagrams to *searching* the space of communication graphs.

**4. Consensus rewards confidence/capability, not correctness — so arbitration must be explicit.** Xiong et al. show the stronger model drags consensus to its answer regardless of truth; Liang et al. show disagreement has an optimal "temperature" (too little → conformity/DoT, too much → polarization) and needs a judge; Khan et al. show that under *adversarial* debate (fixed opposing sides + a separate judge), optimizing for persuasiveness actually tracks truth, whereas a lone persuasive advisor misleads. For any system where agents "have their own view and agree/disagree," the design implication is: assign genuinely independent/opposing positions, calibrate how readily agents concede, and resolve with a strong, bias-aware arbiter rather than trusting emergent convergence.

**5. (2025–2026) The system is becoming a learned, query-adaptive artifact — and the field got honest about failure.** The newest work closes the loop on all four through-lines at once: instead of hand-picking breadth/depth/topology/roles, a controller now *learns* them per query (MasRouter, MaAS, BAMAS, MAS-GPT, ARG-Designer), optimizing accuracy *and* cost jointly, often sampling a cheaper subnetwork for easy inputs. In parallel, the debate literature matured into a *verification* literature (Sample-Scrutinize-Scale; Multi-Agent Verification) and the community produced its first rigorous failure diagnosis (MAST), which locates most failures in specification and verification discipline rather than model capability. The practical synthesis for 2026: a good multi-agent system is a *budget-constrained, query-conditioned controller* over a heterogeneous agent pool, glued by standard protocols (A2A/MCP), whose dominant risk is organizational (bad specs, missing verification) rather than insufficient raw intelligence.

**Open problems that cut across all three** (good discussion-starters for the meeting): (a) a *predictive* theory of the right topology and agent/round count per task — MacNet's law is empirical and single-model, "More LLM Calls" predicts optimal $K$ only for Vote/Filter-Vote; (b) *transfer* — do learned/pruned topologies (AgentPrune, GPTSwarm) and routing policies (FrugalGPT) generalize across tasks and model families, or must they be re-learned; (c) *error and misinformation propagation* through dense graphs and long debates, including robustness to adversarial or faulty agents; (d) *interoperability* — IoA aside, there is still no standard protocol for heterogeneous agents to discover, authenticate, message, and bill each other at scale; and (e) *calibrated disagreement* — how to set each agent's willingness to hold vs. abandon its view as a function of its own confidence and competence.

# Quick-Reference Tables

## Foundational works (2023–2024)

| Paper | Theme | Venue / Year | One-line takeaway |
|---|---|---|---|
| CAMEL | Foundations | NeurIPS 2023 | Two role-played agents (User/Assistant) cooperate autonomously via "inception prompting"; a synthetic-data engine. |
| AutoGen | Foundations | Microsoft 2023 (COLM 2024) | General framework of "conversable agents" (LLM/tool/human) composed via flexible conversation programming. |
| MetaGPT | Foundations | ICLR 2024 | Encodes human SOPs + structured artifacts into a software-company agent pipeline to curb error cascades. |
| AgentVerse | Foundations | ICLR 2024 | Dynamic team recruit→decide→act→evaluate loop; studies emergent group behaviors. |
| ChatDev | Foundations | ACL 2024 | Chat-powered virtual software company; a "chat chain" of role-paired dialogues with dehallucination. |
| Guo et al. survey | Foundations | IJCAI 2024 | Taxonomy: environment interface, profiling, communication, capability acquisition. |
| Tran et al. survey | Foundations | 2025 | Taxonomy of collaboration *mechanisms*: actors, type, strategy, structure, protocols. |
| More Agents Is All You Need | Budget | TMLR 2024 | Plain sampling-and-voting scales accuracy with agent count; orthogonal to CoT/debate. |
| Mixture-of-Agents | Budget | 2024 | Layered proposer→aggregator over open models beats GPT-4o on AlpacaEval; cost-aware MoA-Lite. |
| FrugalGPT | Budget | 2023 | Learned cheap→expensive LLM cascade matches GPT-4 at up to ~98% lower cost. |
| Are More LLM Calls All You Need? | Budget | NeurIPS 2024 | Returns to more calls are *non-monotonic*; derives a law to predict the optimal number. |
| AgentPrune ("Cut the Crap") | Budget | ICLR 2025 | Prunes redundant message-graph edges; ~order-of-magnitude token savings + robustness. |
| GPTSwarm | Scale | ICML 2024 (Oral) | Agents as optimizable graphs; node (prompt) + edge (topology) optimization; adversary-robust. |
| MacNet | Scale | ICLR 2025 | Collaboration on DAGs scales *logistically* to 1,000+ agents; irregular > regular topology. |
| DyLAN | Scale | COLM 2024 | Dynamic, time-unrolled agent network; importance-score pruning + Byzantine early stop. |
| Sparse Communication Topology | Scale | EMNLP 2024 (Google) | Sparse debate graphs cut 40–50% tokens at equal/better accuracy; place strong models centrally. |
| Internet of Agents | Scale | 2024 | IM-like protocol for heterogeneous, distributed agents to discover, team, and message at scale. |
| Du et al. (Society of Minds) | Debate | 2023 (MIT/Google) | Canonical multi-agent debate; agents read & revise over rounds, majority-vote; big factuality/reasoning gains. |
| Liang et al. (MAD/DoT) | Debate | EMNLP 2024 | Names "degeneration-of-thought"; tit-for-tat debate + judge; disagreement has an optimal level. |
| Khan et al. (Persuasive debate) | Debate | ICML 2024 (Best Paper) | Adversarial debate beats consultancy; more persuasive debaters → more truthful judgments. |
| Smit et al. (Should We Be Going MAD?) | Debate | ICML 2024 | At matched cost, vanilla debate ≈ self-consistency; the real lever is tuning agent agreement. |
| Xiong et al. (FORD) | Debate | EMNLP 2023 | In mismatched debate the stronger model dominates consensus regardless of truth; use a strong judge. |

## Frontier works (2025–2026)

| Paper | Theme | Venue / Date | One-line takeaway |
|---|---|---|---|
| MasRouter | Budget | ACL 2025 · Feb 2025 | Learned router picks collaboration mode + roles + model per query; 17–28% overhead cut. |
| BAMAS | Budget | AAAI 2026 (Oral) · Nov 2025 | ILP model provisioning + RL topology under a *hard* budget; up to ~86% cost cut. |
| FutureWeaver | Budget | arXiv · Dec 2025 | Plans test-time compute across agents via symbolic lookahead; higher Acc@Budget. |
| S1-MAS | Budget | arXiv · Oct 2026 | Cheap "System-1" controller handles coordination; up to ~95% token cut at higher accuracy. |
| AFlow | Scale / auto-design | ICLR 2025 (Oral) · Oct 2024 | MCTS over code-workflows; 5.7% over SOTA, GPT-4o quality at ~4.5% of its cost. |
| MaAS | Scale / auto-design | ICML 2025 (Oral) · Feb 2025 | Agentic supernet samples a query-specific subnet at 6–45% of baseline cost. |
| G-Designer | Scale / auto-design | ICML 2025 · Oct 2024 | VGAE learns a sparse task-adaptive topology; up to 95% token cut, adversary-robust. |
| MAS-GPT | Scale / auto-design | arXiv · Mar 2025 | A fine-tuned LLM emits a full executable MAS in one forward pass (no per-task search). |
| ARG-Designer | Scale / auto-design | AAAI 2026 (Oral) · Jul 2025 | Builds team *and* wiring from scratch via autoregressive graph generation. |
| Stop Overvaluing MAD | Debate | arXiv · Feb 2025 | Budget-matched, homogeneous debate ≈/< self-consistency; invest in model heterogeneity. |
| Sample, Scrutinize & Scale | Debate / verify | ICML 2025 · Feb 2025 | Sampling + self-verification scales; verification quality, not more rounds, is the lever. |
| Multi-Agent Verification (BoN-MAV) | Debate / verify | arXiv · Feb 2025 | Scale the *number* of aspect verifiers; training-free, weak-to-strong generalization. |
| Entropy Perspective | Debate | arXiv · Feb 2026 | Single agents win ~43% of the time; early-round entropy predicts when collaboration helps. |
| Rahman et al. (persuasive debate) | Debate | arXiv · Jun 2025 | Debate raises biased human/AI judge accuracy 4–15% on COVID/climate claims. |
| MAST ("Why MAS Fail") | Frontier | arXiv · Mar 2025 | 14 failure modes; most failures are specification/verification, not model capability. |
| Darwin Gödel Machine | Frontier | arXiv · May 2025 | Self-improving agent rewrites its own code; SWE-bench 20%→50%. |
| Agent2Agent (A2A) | Frontier (protocol) | Google · Apr 2025 | Agent-to-agent discovery + delegation (Agent Card, task lifecycle); to Linux Foundation. |
| Model Context Protocol (MCP) | Frontier (protocol) | Anthropic · Nov 2024 | Agent-to-tool/data standard ("USB-C for AI"); solves the model×tool integration problem. |
| Google AI Co-Scientist | Frontier (system) | Google · Feb 2025 | Gemini multi-agent; self-play debate + Elo tournament; wet-lab-validated hypotheses. |
| Anthropic Research | Frontier (system) | Anthropic · Jun 2025 | Orchestrator + 3–5 parallel subagents; ~90% over single-agent on internal eval. |
| Magentic-One | Frontier (system) | Microsoft · Nov 2024 | Orchestrator (task + progress ledgers) + 4 specialists, built on AutoGen. |

# Meeting Talking Points

A few framings that connect the literature to the three questions you were asked to prepare on. Each is phrased as a position you can defend.

- **On "agents under a budget":** The right baseline is *not* a single agent — it is a cost-matched parallel-sampling ensemble (More Agents / self-consistency). Any multi-agent protocol must beat *that* at equal cost. The biggest budget wins come from the communication layer: sparse topologies (−40–50% tokens, Google) and edge pruning (AgentPrune, ~−87%), plus early-stopping (DyLAN). And crucially, "Are More LLM Calls All You Need?" shows you should *predict and cap* the agent/round count, because returns go non-monotonic.
- **On "communication at large scale":** Topology is a learnable object, not a hand-drawn diagram (GPTSwarm), and collaboration has its own empirical scaling law with emergence near ~100 agents (MacNet). The honest gaps: no predictive theory for the right topology per task, poor handling of error propagation in dense graphs, and no standard interoperability protocol (IoA is the main attempt). The Google sparse-topology result is directly in this group's line of work — worth leading with.
- **On "their own view / agree / disagree":** Three defensible claims — (1) genuine disagreement beats self-reflection (breaks degeneration-of-thought, Liang et al.); (2) adversarial debate with a separate judge makes persuasiveness track truth, while a lone advisor's persuasiveness is dangerous (Khan et al.); (3) naive consensus rewards the strongest/most-confident agent, not the most correct — so you need explicit, bias-aware arbitration and calibrated concession (Xiong et al., Smit et al.).
- **On "where the field is now" (2025–2026):** three things signal you're current. (1) The honest turn — MAST shows most multi-agent failures are *specification and verification* problems, not model weakness, so "add a bigger model" doesn't fix a broken system. (2) The design turn — systems are now *machine-designed and query-adaptive* (AFlow, MaAS, MAS-GPT, ARG-Designer) and *budget-controlled* (MasRouter, BAMAS), not hand-wired. (3) The verification turn — "debate for consensus" has largely been replaced by "sample then *scrutinize*" (Sample-Scrutinize-Scale, Multi-Agent Verification), and A2A/MCP are now the standard interoperability plumbing (A2A being Google's own).
- **A good synthesizing question to raise:** *"Across all three — budget, scale, disagreement — the open problem is the same: a predictive, task-adaptive policy for allocating a fixed inference budget across breadth, depth, topology, and role-disagreement. Is anyone building the controller that decides this per query, rather than fixing it by hand?"*

# Research Directions (Proposed, Attacked, and Filtered)

**Method.** I proposed a dozen candidate directions grounded in this survey's synthesis, then attacked each with the strongest objection I could raise — *redundant with existing 2025–2026 work? evaluation ill-defined? not actually tractable? merely engineering, not research?* Only directions that survived their strongest objection are kept. Five survived; the cull is shown first so the reasoning is auditable.

## The candidate pool and the cull

| # | Candidate | Verdict |
|---|---|---|
| 1 | Unified budget-constrained, query-conditioned controller over the *whole* design space | **Kept → D1** |
| 2 | Heterogeneous-model placement (which diverse models at which nodes) | Merged into D1 / D2 |
| 3 | Inter-agent disagreement/entropy as a runtime control signal | **Kept → D4** |
| 4 | Training collaboration via multi-agent RL (not prompting) | **Kept → D3** |
| 5 | Theory + construction of verifier *independence* under correlated pretraining | **Kept → D2** |
| 6 | Security / trust / robustness for standardized agent networks (A2A/MCP) | **Kept → D5** |
| 7 | Auto-generated specifications and task-specific verifiers (to fix MAST's top buckets) | Merged into D1 (spec layer) + D2 (verifier construction) |
| 8 | Economic / market mechanisms for agents (bidding, truthful reporting) | **Cut** — elegant but speculative; mechanism design is premature without reliable per-agent value/cost estimation, and there is no empirical foothold yet. |
| 9 | Cost-adaptive benchmarks (Acc@Budget as a first-class metric) | **Cut as a standalone** — vital *enabler*, but infrastructure rather than a research thesis; folded into every direction's evaluation. |
| 10 | A predictive, model-agnostic theory of collaborative scaling laws | **Cut / absorbed** — MacNet's logistic law is empirical and single-model; a general predictive law is ill-posed across heterogeneous stacks. Its useful core (a per-query difficulty estimator) is absorbed into D1. |
| 11 | Open-ended role / agent invention (beyond fixed operator/role pools) | **Cut** — evaluation ill-defined and the search is unbounded with no principled stopping; premature while fixed-pool methods are far from saturated. |
| 12 | Decentralized cross-organization agent societies (ANP-style) | **Cut** — subsumed by D5; its distinctive hard part is trust/robustness, which D5 captures. |

The five survivors map one-to-roughly-each onto the survey's structure — a **budgeted controller** (D1, budget theme), a **verification-independence theory** (D2, disagreement theme), **trained collaboration** (D3, cross-cutting), **disagreement-as-control** (D4, disagreement theme), and **secured agent networks** (D5, scale/communication theme) — and together they form one agenda: a *budgeted controller (D1) over a heterogeneous, provably-verified (D2), trained (D3), self-monitoring (D4), and secured (D5) agent society.*

## D1 — A budget-constrained, query-conditioned meta-controller over the full design space

**The idea.** One learned controller that, per query, estimates difficulty and allocates a *fixed* inference budget $B$ jointly across **breadth** (number of agents/samples), **depth** (rounds), **topology** (who talks to whom), **roles**, and **model tier** — with a hard-budget guarantee and credit assignment across agents.

**Why it's strong (grounded).** The synthesis showed these are not separate knobs but one allocation problem. Yet every 2025–2026 method optimizes only a *slice*: MaAS learns an operator-mix distribution, MasRouter routes mode+role+model, BAMAS provisions models + picks a topology under a hard budget, and "Are More LLM Calls All You Need?" predicts the optimal number of calls only for the Vote primitive. No one optimizes all axes *and* test-time compute together against a difficulty-predictive objective.

**Strongest objection, and why it survives.** *"Isn't this just MaAS + MasRouter + BAMAS stacked?"* No — each fixes some axes and optimizes others; the open problem is the *joint* policy with a predictive difficulty model and hard-budget credit assignment, which none solve and whose transfer across tasks and model pools is unproven. The real risk is combinatorial blow-up — but that *is* the research (factored/hierarchical policies, learned difficulty priors), and even a partial joint optimum should beat today's slice-optimizers at matched cost.

**Concrete first step.** Make **Acc@Budget** the objective; build a cheap difficulty estimator from first-round signals (self-consistency spread, early-round entropy à la the Entropy Perspective paper); train a *factored* controller with RL whose reward is correctness minus a hard-budget penalty; measure transfer when the model pool changes.

## D2 — A theory (and construction) of verifier independence under correlated pretraining

**The idea.** Characterize *when* adding verifiers/agents actually lowers error versus merely amplifying a shared bias — given that LLMs share pretraining and therefore make *correlated* mistakes — and then construct maximally decorrelated verifier panels.

**Why it's strong (grounded).** Multi-Agent Verification and Sample-Scrutinize-Scale scale the number of verifiers/samples and win, but their approval-count/majority aggregation implicitly assumes error *independence* — the Condorcet-jury assumption. "Stop Overvaluing MAD" shows homogeneous agents collapse to self-consistency (correlated agents add nothing). Nobody has a predictive account of the *effective number of independent verifiers* a model family affords, nor a principled recipe for decorrelation (base model vs. aspect vs. prompt vs. data).

**Strongest objection, and why it survives.** *"Ensemble theory already exists (bias–variance, Condorcet)."* Classically yes — but those assume quantifiable independence, which LLMs violate in unknown, prompt-dependent ways; no one has *measured* effective independence for frontier models or tied it to a stopping rule. It survives because it converts "scale verification" from a heuristic into a budgeted, predictable lever — and it explains the MAD null result as a special case of near-total correlation.

**Concrete first step.** Measure pairwise error correlation across model families/aspects/strategies on verification benchmarks; estimate an effective-independence count; test whether it predicts the point where BoN-MAV accuracy saturates.

## D3 — Training collaboration via multi-agent RL, not prompting

**The idea.** Co-adapt a set of agents (debaters, verifiers, an orchestrator) with reinforcement learning, where the judge/task reward *trains* them to argue, verify, and divide labor — rather than freezing off-the-shelf models and hoping prompts suffice.

**Why it's strong (grounded).** Every strong debate/verification result here — Du, Khan, MAV — *prompts* frozen models. Khan et al. found that under debate, *persuasiveness tracks truth*, which suggests optimizing debaters for judge-approval could train genuinely truthful debaters (the long-standing debate-for-oversight agenda). MAST locates failures in coordination and role discipline — plausibly learnable rather than prompt-patchable.

**Strongest objection, and why it survives.** *"RL on a judge reward invites reward hacking, sycophancy, and inter-agent collusion."* That is the central risk — and precisely why the direction matters: scalable oversight needs to know whether *trained* debate strengthens or breaks the persuasiveness↔truth alignment Khan observed. It survives because the failure mode is itself the research question, and there is a clean experimental handle: train debaters by self-play against a judge and watch whether judge accuracy rises or the system learns to fool the judge.

**Concrete first step.** Self-play debate training on QuALITY-style information-asymmetry tasks; track judge accuracy *and* collusion/deception metrics across training; compare trained vs. prompted debaters.

## D4 — Inter-agent disagreement as a *calibrated* runtime control signal

**The idea.** Use early, cheap disagreement/entropy signals not merely to *select* an answer but to *set the compute policy*: abstain, escalate to more agents or a stronger model, or stop early — with calibrated reliability guarantees.

**Why it's strong (grounded).** The Entropy Perspective paper shows single agents win ~43% of cases and that early-round entropy predicts whether collaboration will help; DyLAN and FutureWeaver show early-exit saves 45–66% of calls. The missing piece is a *calibrated control* policy mapping disagreement → action with a risk guarantee — high value for both reliability and cost.

**Strongest objection, and why it survives.** *"Entropy-as-signal is already done (Entropy Judger)."* That work is correlational and selection-only; it gives no calibrated control policy with abstention/escalation guarantees and no link to a conformal risk bound. The step from "entropy predicts" to "entropy drives a guaranteed-reliability controller" is both novel and immediately deployable, and it directly operationalizes the "agents hold their own view and agree/disagree" theme.

**Concrete first step.** Build a selective-prediction layer that abstains/escalates on high *peak* entropy, calibrated with conformal prediction; report coverage–risk and cost curves against an always-collaborate baseline.

## D5 — Security, trust, and robustness for standardized agent networks (A2A / MCP)

**The idea.** Adversarial robustness, identity/trust, and misinformation containment for *heterogeneous, cross-organization* agent networks, now that A2A and MCP make interaction among untrusted third-party agents real.

**Why it's strong (grounded).** GPTSwarm and G-Designer show learned topology improves robustness to adversarial agents and that dense graphs propagate errors — but only in closed, homogeneous testbeds. A2A (Google, Apr 2025) and MCP (Anthropic, Nov 2024) open the network to untrusted agents and tool servers, where prompt-injection, Sybil/impersonation, malicious tools, and misinformation cascades become systemic. Almost no rigorous work secures these protocols; it is wide open and high-stakes — and directly relevant to a Google audience, since A2A is theirs.

**Strongest objection, and why it survives.** *"This is security engineering, not ML research."* No — it is adversarial ML + mechanism design + protocol design: learning trust/reputation over an agent graph, detecting compromised agents from behavior, and designing topologies that *provably bound* adversarial influence (a robustness analog to MacNet's scaling law). It survives because the core questions — how does a learned topology bound adversarial influence? what reputation mechanism is incentive-compatible under A2A? — are novel and measurable.

**Concrete first step.** Build an A2A testbed with injected malicious agents; measure attack-success vs. topology (dense vs. learned-sparse à la G-Designer) and vs. a reputation-weighted message-aggregation scheme.

---

*All ~35 works above were verified against their arXiv/venue pages: titles, author lists, years/dates, identifiers, and headline quantitative results were confirmed from fetched pages, not recalled. Recent (2025–2026) items are cited with month-level dates. Where a source did not substantiate a specific figure (e.g., component-level ablations in Internet of Agents; the exact MAST category percentages; Anthropic's precise token-cost multiplier), that limitation is flagged in-line rather than papered over. The Research Directions section is analysis, not a literature claim — the papers it cites are the verified ones above.*
