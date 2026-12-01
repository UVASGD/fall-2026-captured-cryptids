class_name WorldWrap
## Single source of truth for the horizontal wrap. The world repeats every WIDTH px;
## keep parallax repeat sizes at whole-number multiples of (WIDTH * scroll_scale).

const WIDTH := 960.0
const LEFT := -WIDTH / 2.0
const RIGHT := WIDTH / 2.0

## The copy of base_x that is closest to ref_x (usually the camera's x).
static func nearest_x(base_x: float, ref_x: float) -> float:
	return ref_x + wrapf(base_x - ref_x, LEFT, RIGHT)
