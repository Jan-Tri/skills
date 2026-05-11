# Proposal: Cognitive Infrastructure for Spatial AI in Residential Design

## Executive Summary

This proposal argues that preparing CAD files for machine learning is not merely a data engineering task — it is an act of **knowledge formalisation**. Every cleaning script, every layer rename, every directional vector injection is a decision about what a machine is allowed to know, and how it is permitted to reason. Done carelessly, this process trains a model to pattern-match on visual noise. Done rigorously, it builds the cognitive infrastructure from which genuine spatial intelligence can emerge.

The five-phase roadmap below is not a pipeline. It is a **reasoning architecture** — a structured sequence of epistemic decisions that progressively transform ambiguous human artefacts into a formal language a machine can think in.

---

## The Core Argument: Why "Cleaning" Is Really "Cognition Design"

A residential layout drawing contains two fundamentally different kinds of information:

1. **Communicative information** — dimensions, annotations, title blocks, hatching. This exists to communicate intent to a *human reader*. It is redundant for a machine that can calculate distance directly from geometry.
2. **Structural information** — site boundaries, building footprints, road hierarchies, spatial relationships. This is what actually encodes the design decision.

Most legacy `.dwg` files are dominated by communicative information. A model trained on raw files learns to associate visual presentation styles with outcomes — it learns the *symbols* of good design, not its *logic*. The cognitive infrastructure proposal here is to surgically separate these two information types before any model ever sees the data.

This separation is the foundational act. Everything else follows from it.

---

## Phase 1: Audit & Filtering — Establishing the Training Oracle

### Reasoning

A machine learning model learns by imitation. Its implicit assumption is: *"the examples I am given represent correct reasoning."* If the training set contains failed planning applications, abandoned schemes, or unprofitable layouts, the model will learn to reproduce failure with equal confidence.

The audit phase is therefore not data hygiene — it is **oracle definition**. The team is deciding, explicitly and deliberately, what the AI will consider "correct" spatial reasoning to be.

### Critical Decisions

- **What counts as success?** Planning approval, commercial yield, and build efficiency are not the same objective. A layout optimised for plot density may not be optimised for liveability metrics that affect planning consent. The team must choose a primary success signal before filtering, not after.
- **Bespoke exclusions are epistemically necessary.** Highly irregular sites are not noise — they are genuine edge cases. Excluding them from the training set means the model will not be expected to reason about them. This is a deliberate scoping decision that must be documented so that downstream users of the model understand its boundary conditions.

### Output

A curated corpus of approved, commercially validated, geometrically regular residential layouts — the model's ground truth for what constitutes sound spatial reasoning.

---

## Phase 2: Geometric Cleaning — Removing Representational Ambiguity

### Reasoning

Machine learning models are, at their lowest level, function approximators. They find patterns in numerical representations of data. Raw CAD geometry introduces three specific failure modes:

1. **Floating geometry** (open polylines) forces the model to infer closure, introducing ambiguity about whether a shape is a boundary or a decorative element.
2. **Z-axis drift** causes what should be a 2D spatial problem to bleed into a third dimension, multiplying the model's input space with meaningless variation.
3. **Nested blocks** create representational inconsistency — the same house type may be stored as a single entity in one file and as 47 decomposed line segments in another. The model cannot learn type-level patterns from entity-level inconsistency.

### The Principle

Every geometric cleaning operation enforces a **representational contract**: a guarantee that the same physical reality will be encoded the same way, every time, across all 1,000+ files. Without this contract, the model's learned representations are unstable — they encode file-authoring habits rather than spatial logic.

### Technical Consequence

A `Python/ezdxf` batch processing script that enforces this contract is not just a utility. It is a **formal specification** of the minimum geometric coherence required for spatial reasoning. Writing it forces the team to make explicit decisions they previously held only implicitly.

---

## Phase 3: Semantic Layer Standardisation — Building a Shared Ontology

### Reasoning

Language is the precondition for reasoning. A model cannot reason about the relationship between a building footprint and a road if those two entities are named `HOUSE_BLK`, `house blk`, `H-FOOTPRINT`, and `arch_bldg` across different files in the corpus. Semantic variation of this kind prevents the model from forming stable concept representations.

The layer standardisation schema — `AI_BOUNDARY`, `AI_NO_BUILD`, `AI_ROAD_SPINE`, `AI_FOOTPRINT_STANDARD` — is the team's **shared ontology**: a controlled vocabulary that imposes conceptual consistency across a heterogeneous dataset.

### Why Minimalism Matters

The schema is deliberately minimal. This is cognitively important. Every additional layer type is a concept the model must learn to distinguish. Concepts that do not contribute to the model's predictive task should not exist in the training representation. The principle is: *encode only what the model needs to reason about, and nothing else.*

The mapping from legacy layers to the AI schema also serves as a **knowledge transfer audit** — it forces the team to decide which distinctions drawn by human architects are meaningful to a machine reasoner. Some distinctions that matter to humans (e.g., stylistic variations in road kerb detail) are irrelevant to spatial placement logic. Others (e.g., the difference between a shared surface road and a spine road) directly affect dwelling orientation rules and must be preserved.

---

## Phase 4: Data Enrichment & Vector Tagging — Encoding Tacit Knowledge

### Reasoning

This is the most cognitively significant phase of the pipeline, and the most commonly underestimated.

Experienced residential layout designers carry a large body of tacit knowledge — rules of thumb, regulatory constraints, and spatial intuitions that they have never needed to make explicit because they apply them automatically. The 21-metre back-to-back separation rule is one example. Others include: minimum garden depths, corner plot orientation conventions, parking court geometry constraints relative to dwelling access.

This tacit knowledge does not exist anywhere in the raw CAD files. It exists only in the minds of practitioners. The enrichment phase is the process of **externalising and formalising tacit knowledge** so that it can be encoded into the training data.

### Why Directional Vectors Are a Cognitive Primitive

The front/rear elevation vector injected into each house block is not a convenience annotation. It is the machine's equivalent of understanding which way a house *faces*. Without it, the model can measure the distance between two building polygons, but cannot determine whether that distance is a back-to-back relationship (regulated) or a front-to-front relationship (different constraint regime).

The vector transforms a passive distance measurement into an **oriented spatial relationship** — a richer cognitive primitive that makes the 21m rule learnable. This is the difference between a model that memorises distance thresholds and a model that understands why those thresholds exist.

### Attribute Embedding as Concept Grounding

Attaching metadata (`Typology`, `GIA`, `Parking_Allocated`) to block entities grounds abstract spatial arrangements in real-world performance attributes. This allows the model to learn not just *where* things are placed, but *what kinds of things* are placed in what configurations — and ultimately, which configurations of which types produce commercially successful outcomes.

---

## Phase 5: Graph Conversion — Constructing the Machine's Reasoning Medium

### Reasoning

A `.dwg` file is fundamentally a list of geometric entities. It has no native representation of *relationships*. A human designer understands that House A and House B are in a back-to-back relationship because they possess spatial cognition — they can mentally project the rear gardens, estimate the distance, and apply the rule. A raw coordinate list cannot do this.

Graph Neural Networks and Reinforcement Learning models do not operate on lists. They operate on **relational structures** — networks of entities connected by typed, weighted relationships. The graph conversion phase is therefore not a format change. It is a **paradigm shift in the representational substrate**: from geometry-as-list to geometry-as-relationship-network.

### Nodes as Grounded Concepts

Each node in the spatial graph is an enriched entity: a house block carrying its typology, area, orientation vector, and site coordinates. Nodes are not raw geometry — they are the **conceptual atoms** of the model's reasoning. The model learns to predict layout quality by learning which configurations of node types and edge relationships co-occur with high-performing outcomes.

### Edges as Explicit Spatial Logic

The edges encode the spatial rules directly into the data structure. An edge stating *"House A is 22.5m from House B, rear elevation to rear elevation"* is not merely descriptive — it is a **formalised instance of the 21m rule being satisfied**. Across thousands of such edges in the training corpus, the model learns the statistical signature of compliance versus non-compliance, without ever being given the rule in natural language.

This is the key cognitive insight: **rules don't need to be programmed into the model if they are consistently encoded in the training data's relational structure.** The model induces the rule from evidence.

---

## Validation: The 50-File Proof of Concept

The Python validation script against 50 files is not merely a technical feasibility test. It is an **epistemological checkpoint** — a test of whether the team's formal definitions of geometric cleanliness and semantic consistency are internally coherent and practically applicable.

If the script fails, it reveals one of three failure modes:
1. **Geometric edge cases** — the cleaning rules were under-specified.
2. **Ontological gaps** — the layer schema fails to cover cases present in the corpus.
3. **Pipeline architecture errors** — the tools chosen cannot handle the file format variants in the dataset.

Each failure mode has a different remediation path. Identifying which one has occurred on 50 files is vastly cheaper than discovering it on 1,000.

A passing validation script is proof that the cognitive infrastructure has been successfully specified. It is the foundation on which model training, architecture selection, and UI tooling can be built with confidence.

---

## Summary: The Five Epistemic Acts

| Phase | Technical Name | Cognitive Function |
|---|---|---|
| 1 | Audit & Filtering | Define the oracle — what does "correct" mean? |
| 2 | Geometric Cleaning | Enforce representational contracts — eliminate ambiguity |
| 3 | Layer Standardisation | Build a shared ontology — make concepts stable |
| 4 | Data Enrichment | Externalise tacit knowledge — make implicit rules learnable |
| 5 | Graph Conversion | Construct the reasoning medium — make relationships first-class |

Each phase is a precondition for the next. Skipping or underfunding any phase does not accelerate the project — it defers a crisis to a later, more expensive stage of development.

The investment being proposed is not in data engineering. It is in the **cognitive architecture of a spatial reasoning system**. That distinction should govern how the team is resourced, how the work is scoped, and how its outputs are evaluated.

---

*Prepared for the Digital Innovation team. Next steps: UI/UX wireframing for the architect's dashboard (Revit/AutoCAD plugin layer), and technical stack specification for the procedural generation engine.*
