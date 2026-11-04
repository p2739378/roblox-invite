# Moving Mayhem — agent handoff

Read PROJECT_INFO.txt, README.md and docs/ROADMAP.md before substantial edits.

## Source of truth
- Gameplay: src/MayhemServer.server.luau, src/MayhemClient.client.luau.
- Map baseline: world/scene.luau. It deliberately contains blank legacy Script.Source placeholders.
- Current placements: world/finalize.luau. New scenery belongs in world/extensions.luau.
- snapshots/ are immutable import baselines. Do not edit their embedded source or assume they update when src changes.
- dist/ is generated. Rebuild it after edits; do not hand-edit it.

## Working commands (Python >=3.10, no third-party Python dependencies)
Run from the repository root:
```sh
python3 tools/build.py
python3 tools/verify.py
python3 -m unittest discover -s tools -p 'test_*.py'
```
Or run bash cloud/setup.sh. These are packaging/integrity checks, not engine tests.

## Engineering rules
Keep rewards and important gameplay decisions server-authoritative. Preserve finite-number validation, proximity checks, duplicate reward prevention, holder cleanup, death/leave handling, and recovery confirmation.
Avoid broad rewrites without a concrete benefit. Keep desktop and touch input usable.
Do not add unverified Toolbox scripts. Keep carry routes clear when changing scenery.
If intentionally changing the first box/spawn, keep server layouts, world/finalize.luau and the placement integrity guard consistent.
Changes to generated numeric object IDs require careful reference preservation; prefer named-instance additions in world/extensions.luau.
Before changing map generation, retain the imported snapshots.

## Reporting and verification
Clearly distinguish: Python build checks, Luau static checks if available, Studio playtests, multiplayer tests, real-device tests.
Cloud cannot operate an offline PC's Studio. Do not claim runtime QA without a real engine session.
Studio QA fixtures are in qa/studio; they teleport/manipulate test characters and must not enter production gameplay.
Runtime-only changes from Studio must be brought back to text source and rebuilt to persist in Cloud.

## User boundaries
Communicate in Russian. Follow the current request. Do not resume archived quota-draining goals or recurring jobs.
Do not publish, change access, upload paid assets or spend Robux unless explicitly instructed.
Do not store credentials or account exports. No API keys are required for this package.

