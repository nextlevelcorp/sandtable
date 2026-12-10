class_name SimParams
extends RefCounted
## Tunable gameplay parameters (SIM_MODEL.md "Parameters").
## These are design values for calibration, NOT historical facts.

const TICK_SECONDS: float = 0.1

# --- Categories ------------------------------------------------------------
enum Category { INFANTRY, CAVALRY }

## category -> {speed (units/s), turn_rate (rad/s), power, footprint}
var category_stats: Dictionary = {
	Category.INFANTRY: {"speed": 40.0, "turn_rate": 1.2, "power": 1.0, "footprint": Vector2(96, 40)},
	Category.CAVALRY: {"speed": 90.0, "turn_rate": 1.8, "power": 1.1, "footprint": Vector2(80, 36)},
}
## [attacker category][defender category] combat multiplier.
var matchup: Array = [
	[1.0, 0.9],   # infantry vs infantry, cavalry
	[0.8, 1.0],   # cavalry vs infantry (frontal charge into formed foot is weak), cavalry
]

# --- Contact and combat ----------------------------------------------------
var contact_margin: float = 6.0          ## OBB gap still counted as contact.
var base_damage_per_s: float = 0.010     ## Strength fraction per second at multiplier 1.
var side_damage_mult: Array[float] = [1.0, 1.6, 2.2]   ## front, flank, rear
var side_morale_shock: Array[float] = [0.0, 8.0, 15.0] ## one-off morale hit when such contact starts
var side_threat_per_s: Array[float] = [0.0, 1.5, 3.0]  ## ongoing morale loss per attacker on that side
var morale_per_strength: float = 120.0   ## morale lost per 1.0 strength lost
var cohesion_per_strength: float = 2.5   ## cohesion lost per 1.0 strength lost
var damage_variance: float = 0.1         ## +/- fraction, from the seeded RNG
var disordered_attack_mult: float = 0.6
var pursuit_damage_mult: float = 1.5     ## extra multiplier against routed targets
var pursuit_cohesion_cost_per_s: float = 0.03

# --- Morale ----------------------------------------------------------------
var morale_max: float = 100.0
var morale_waver: float = 45.0           ## below: DISORDERED
var morale_rout: float = 20.0            ## below: ROUTED
var morale_rally: float = 40.0           ## routed formation rallies above this
var morale_recovery_per_s: float = 1.0   ## when out of contact
var commander_recovery_bonus_per_s: float = 1.5
var commander_radius: float = 260.0
var rout_contagion: float = 10.0         ## friendly within radius starts routing
var rout_contagion_radius: float = 220.0

# --- Encirclement ------------------------------------------------------------
var escape_sectors: int = 8
var escape_probe_distance: float = 140.0 ## how far along each escape direction is checked
var escape_lane_clearance: float = 26.0  ## enemy footprint grown by this when testing escape points
var encircled_free_sectors: int = 2      ## <= this many free sectors = encircled
var encirclement_morale_per_s: float = 4.0  ## while in contact, scaled by ((blocked - 0.5) / 0.5)^2 once > half the directions are blocked

# --- Movement states ---------------------------------------------------------
var retreat_speed_mult: float = 0.75
var rout_speed_mult: float = 1.2
var dispersed_strength: float = 0.15     ## below this the formation dissolves

# --- Command delay -------------------------------------------------------------
var order_base_delay_ticks: int = 3
var messenger_speed: float = 150.0       ## world units per second
var no_commander_delay_ticks: int = 30


func stat(category: int, key: String) -> Variant:
	return category_stats[category][key]
