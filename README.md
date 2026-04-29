# Niche

Niche is a local-first Zig web app that applies **niche construction ecology** to career role design. Instead of treating friction at work as a personal flaw, it helps a knowledge worker map their local role habitat: tasks, stakeholders, rituals, rewards, interruptions, visibility gaps, and low-risk environmental experiments.

The app turns those inputs into:

- a selection-pressure report,
- niche breadth and resilience scores,
- an affordance gap diagnosis,
- a ranked keystone intervention,
- an ecological inheritance plan, and
- a non-blaming manager conversation brief.

## Why this exists

Most career tools optimize the worker: resume, skills, job matching, compensation, or generic coaching. Niche models the **local work environment** as something the worker can partly redesign through small reversible changes: intake boundaries, visible prevention ledgers, office hours, templates, handoff rituals, dashboards, and responsibility swaps.

## Install

Requires Zig 0.14+.

```bash
zig build
./zig-out/bin/niche --help
```

## Usage

Start the local web app:

```bash
./zig-out/bin/niche --serve 8080
# open http://127.0.0.1:8080
```

Print a deterministic sample analysis as JSON:

```bash
./zig-out/bin/niche --sample
```

Run tests:

```bash
zig build test --summary all
```

## Web app endpoints

- `GET /` — interactive role-habitat dashboard with adaptive-landscape visualization.
- `GET /health` — service health JSON.
- `GET /api/sample` — sample niche analysis JSON.
- `POST /api/analyze` — currently returns the deterministic sample analysis; intended extension point for browser-submitted role profiles.

## Core model

The pure Zig library computes:

- **Selection pressure** from interruptions, invisibility, unrewarded work, low energy, and low authority.
- **Niche breadth** from viable energizing tasks minus brittle hidden high-importance work and single-stakeholder dependency.
- **Stakeholder dependency risk** from influence × dependency concentration.
- **Keystone intervention score** from leverage, reversibility, safety, persistence, support, authority, and feedback speed.
- **Ecological inheritance guidance** that turns a beneficial experiment into a template, ritual, visible board, or stable expectation.

## Privacy stance

Niche is designed for private self-reflection and negotiation preparation. It does not scrape Slack, calendars, HR tools, or employer systems, and the demo web server runs locally.

## Example output

```json
{
  "pressure_index": 0.501,
  "niche_breadth": 0.420,
  "primary_pressure": "Invisible maintenance pressure",
  "top_intervention": "visible prevention ledger",
  "intervention_risk": "low",
  "feedback_window": "one-week experiment"
}
```

## Tournament slot

Built for the mandatory tournament slot:

- Language: Zig
- Form factor: web_app
- Spec: `~/specs/090-niche-niche-construction-career-role-design.md`
