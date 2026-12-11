# Cannae — historical source records (M3)

Format: `HISTORICAL_SOURCE_TEMPLATE.md`, condensed so that several claims share one source block.
**Status of every record: Pending human review.** The passages were read through a web fetch of
the Fordham-hosted English text of Polybius (summary-level read; page-level check pending), so chapter numbers are right but exact
wording must be re-checked against the Loeb edition before any quotation is used in the game.
Nothing here is tied to a page number of a printed edition.

## Source identity
- Source ID: POLYB
- Full citation: Polybius, *Histories*, Book 3, chapters 107-118 (battle of Cannae); English translation (Paton, Loeb; and the public-domain Shuckburgh translation).
- Source type: Primary (Greek historian, born c. 200 BCE, wrote within about 60 years of the battle; uses Roman and Carthaginian-side informants, not preserved).
- Access date: 2026-12-11
- Reviewer: pending human review · Status: Pending

## Claims used by the scenario

| # | Claim | Passage | Game use | Kind | Confidence |
|---|---|---|---|---|---|
| 1 | Romans face south, Carthaginians face north. | 3.113-114 | `facing_deg` 90 (Rome) / -90 (Carthage) | Fact (Polybius) | Medium |
| 2 | Roman horse on the right next to the river, allied horse on the left; infantry maniples deployed deeper than wide. | 3.113-114 | Cavalry placement; river on the west | Fact (Polybius); river identity contested | Medium |
| 3 | Carthaginian horse on both wings (Iberian/Celtic on the left near the river, Numidians on the right); Iberians and Celts in the centre; Libyans on the wings. | 3.113-114 | Deployment x/y | Fact (Polybius) | Medium |
| 4 | The centre was advanced in a crescent, then gave ground under Roman pressure. | 3.113-115 | Player plan: advance, then retreat the centre (round 1-2 in the balance test) | Fact (Polybius); degree of deliberate retreat is interpretation | Medium |
| 5 | Libyans turned inward and struck the Roman flanks; Carthaginian cavalry came round behind; the Romans were surrounded. | 3.115-116 | Encirclement mechanic and the winning scripted plan | Fact (Polybius) with modern debate on timing | Medium |
| 6 | Roman dead about 70,000 (Polybius); other ancient authors differ. | 3.117 | Not used for numbers; only flavour text later | Contested | Low |
| 7 | Armies: Romans about 80,000 foot and a little over 6,000 horse; Carthaginians about 10,000 horse and not more than 40,000 foot. | 3.113-114 | **Not used as game numbers.** See below | Contested | Low |

## What the sources do not establish
- Polybius does not give an exact Carthaginian total, a wind direction, or exact Libyan counts. (Later authors mention wind and dust; treat as unverified for this game.)
- Exact positions, block sizes and frontage are not recorded. All coordinates, footprints and `power` values in `data/battles/cannae.json` are **gameplay abstraction**.
- Whether the river was the Aufidus (modern Ofanto) on the south side, and where the battlefield lay, is debated by modern scholars. The map shows a river on the west only as a placeholder consistent with claim 2.

## Use in game
- Briefing / map / unit data: claims 1-5 inform deployment and mechanics.
- Gameplay abstraction (not history): 15 formations; `power` ratios compress the historical size gap so a small slice stays playable (claim 7); round limit, victory thresholds (O-007).
- Automated tests check software behaviour only, not historical truth.
- Open (O-006): final force composition still needs Utku's review.
