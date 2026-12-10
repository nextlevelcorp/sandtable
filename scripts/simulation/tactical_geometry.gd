class_name TacticalGeometry
extends RefCounted
## Pure geometry on formation footprints (oriented rectangles). No state.
## Local frame: +x = facing (depth axis), +y = right (frontage axis).


static func half_extents(f: Formation) -> Vector2:
	return Vector2(f.footprint.y * 0.5, f.footprint.x * 0.5)  # (depth, frontage)


static func to_local(f: Formation, world: Vector2) -> Vector2:
	return (world - f.position).rotated(-f.facing)


## True if the two footprints, each grown by margin/2, overlap (separating axis test).
static func footprints_touch(a: Formation, b: Formation, margin: float) -> bool:
	return _obb_overlap(a.position, a.facing, half_extents(a) + Vector2.ONE * margin * 0.5,
		b.position, b.facing, half_extents(b) + Vector2.ONE * margin * 0.5)


static func footprint_overlaps_at(f: Formation, pos: Vector2, other: Formation) -> bool:
	return _obb_overlap(pos, f.facing, half_extents(f), other.position, other.facing, half_extents(other))


static func point_in_footprint(f: Formation, world: Vector2, grow: float) -> bool:
	var local := to_local(f, world)
	var h := half_extents(f) + Vector2.ONE * grow
	return absf(local.x) <= h.x and absf(local.y) <= h.y


## Which side of `defender` the `attacker` is touching: the face of the defender's
## rectangle that the attacker's centre lies furthest outside of.
static func contact_side(defender: Formation, attacker_position: Vector2) -> int:
	var local := to_local(defender, attacker_position)
	var h := half_extents(defender)
	var front_gap := local.x - h.x
	var rear_gap := -local.x - h.x
	var flank_gap := absf(local.y) - h.y
	if front_gap >= rear_gap and front_gap >= flank_gap:
		return Formation.ContactSide.FRONT
	if rear_gap >= flank_gap:
		return Formation.ContactSide.REAR
	return Formation.ContactSide.FLANK


static func _obb_overlap(pa: Vector2, ra: float, ha: Vector2, pb: Vector2, rb: float, hb: Vector2) -> bool:
	var axes_a := [Vector2.from_angle(ra), Vector2.from_angle(ra).orthogonal()]
	var axes_b := [Vector2.from_angle(rb), Vector2.from_angle(rb).orthogonal()]
	var d := pb - pa
	for axis: Vector2 in axes_a + axes_b:
		var proj_a := ha.x * absf(axes_a[0].dot(axis)) + ha.y * absf(axes_a[1].dot(axis))
		var proj_b := hb.x * absf(axes_b[0].dot(axis)) + hb.y * absf(axes_b[1].dot(axis))
		if absf(d.dot(axis)) > proj_a + proj_b:
			return false
	return true
