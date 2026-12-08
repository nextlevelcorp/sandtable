# Decision Log

## Accepted direction
| ID | Decision | Status | Notes |
|---|---|---|---|
| D-001 | Historical tactical strategy game with learning layer | Accepted | GDD |
| D-002 | WEGO planning then simultaneous resolution | Accepted | Battle spec |
| D-003 | Cannae is first vertical slice | Accepted | Other battles later |
| D-004 | Morale, flanking, rear attacks, encirclement, command delay and rout are core | Accepted | Formulas need tuning |
| D-005 | High-quality hand-painted 2D; not pixel art or wooden blocks | Accepted | Art Bible |
| D-006 | Simulation and visual presentation are separate | Accepted | Visuals cannot alter outcomes |
| D-007 | Mobile-first, landscape, touch-first | Accepted | PC input also supported |
| D-008 | iOS, Android, Steam/Windows and Web test/demo targets | Accepted | Shared simulation/content |
| D-009 | Godot 4 and GDScript intended | Proposed baseline | Verify exact stable version and exports |
| D-010 | About 60 battles and 30 principles long-term | Directional target | Not MVP commitment |

## Open decisions
| ID | Question | Next step |
|---|---|---|
| O-001 | Exact Godot stable version | Verify official release/docs at project start |
| O-002 | Camera angle, world scale and sprite scale | Decide from M1 prototype |
| O-003 | Four- or eight-direction animation | Prototype four, then evaluate |
| O-004 | Simulation tick and WEGO window | Prototype and test |
| O-005 | Command delay formula | Start simple and tune |
| O-006 | Cannae force composition/deployment | Historical source review |
| O-007 | Scenario victory conditions | Decide after scenario research |
| O-008 | HTTPS hosting for iPhone test | Compare suitable low-cost options |
| O-009 | Mobile and Steam pricing | Validate demand |
| O-010 | Replay/save depth in MVP | Keep minimal until core loop validates |

## Decision record format
Context; options; decision/rationale; trade-offs; date/approver; related files. Do not silently convert an open question into an accepted decision.
