class_name PaintingTextures
extends RefCounted

## Procedural painting generator. Each artwork id receives its own subject,
## composition and palette so gallery rooms read differently:
## - classical-* : oil-painting style portraits / landscapes / still lifes
## - hall-*      : large sweeping "old master" views
## - modern-*    : bold abstract and geometric compositions
## - se-*        : large contemporary / premium pieces


static func paint(art_id: String, w: int, h: int) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	match art_id:
		"classical-01":
			_paint_portrait_blue(img, w, h)
		"classical-02":
			_paint_orchard_dusk(img, w, h)
		"classical-03":
			_paint_still_life(img, w, h)
		"classical-04":
			_paint_harbor(img, w, h)
		"hall-01":
			_paint_venice(img, w, h)
		"hall-02":
			_paint_triumph(img, w, h)
		"modern-01":
			_paint_composition_red(img, w, h)
		"modern-02":
			_paint_city_nocturne(img, w, h)
		"modern-03":
			_paint_study_grey(img, w, h)
		"se-01":
			_paint_aurora(img, w, h)
		"se-02":
			_paint_meadow(img, w, h)
		"se-03":
			_paint_currents(img, w, h)
		"se-04":
			_paint_morning_light(img, w, h)
		_:
			_paint_abstract_default(img, w, h)
	_grain(img, art_id.hash())
	return img


# ---------------------------------------------------------------------------
# Image helpers
# ---------------------------------------------------------------------------

static func _vgrad(img: Image, top: Color, bottom: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	for y in range(h):
		var t: float = float(y) / float(max(h - 1, 1))
		var col := top.lerp(bottom, t)
		for x in range(w):
			img.set_pixel(x, y, col)


static func _band(img: Image, y0: float, y1: float, top: Color, bottom: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var ya := clampi(int(round(y0 * h)), 0, h)
	var yb := clampi(int(round(y1 * h)), 0, h)
	if yb <= ya:
		return
	for y in range(ya, yb):
		var t: float = float(y - ya) / float(max(yb - ya - 1, 1))
		var col := top.lerp(bottom, t)
		for x in range(w):
			img.set_pixel(x, y, col)


static func _rect(img: Image, x0: float, y0: float, x1: float, y1: float, c: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var ax := clampi(int(round(min(x0, x1) * w)), 0, w)
	var bx := clampi(int(round(max(x0, x1) * w)), 0, w)
	var ay := clampi(int(round(min(y0, y1) * h)), 0, h)
	var by := clampi(int(round(max(y0, y1) * h)), 0, h)
	for y in range(ay, by):
		for x in range(ax, bx):
			img.set_pixel(x, y, c)


static func _circle(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var rx: float = r * w
	var ry: float = r * w
	var x0 := clampi(int(cx * w - rx), 0, w - 1)
	var x1 := clampi(int(cx * w + rx) + 1, 0, w)
	var y0 := clampi(int(cy * h - ry), 0, h - 1)
	var y1 := clampi(int(cy * h + ry) + 1, 0, h)
	for y in range(y0, y1):
		for x in range(x0, x1):
			var dx: float = (float(x) / float(max(w - 1, 1)) - cx) / max(r, 0.0001)
			var dy: float = (float(y) / float(max(h - 1, 1)) - cy) / max(r, 0.0001)
			if dx * dx + dy * dy <= 1.0:
				img.set_pixel(x, y, c)


static func _ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var x0 := clampi(int((cx - rx) * w), 0, w - 1)
	var x1 := clampi(int((cx + rx) * w) + 1, 0, w)
	var y0 := clampi(int((cy - ry) * h), 0, h - 1)
	var y1 := clampi(int((cy + ry) * h) + 1, 0, h)
	for y in range(y0, y1):
		for x in range(x0, x1):
			var nx: float = (float(x) / float(max(w - 1, 1)) - cx) / max(rx, 0.0001)
			var ny: float = (float(y) / float(max(h - 1, 1)) - cy) / max(ry, 0.0001)
			if nx * nx + ny * ny <= 1.0:
				img.set_pixel(x, y, c)


static func _ellipse_ring(img: Image, cx: float, cy: float, rx: float, ry: float, thick: float, c: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	for y in range(0, h):
		for x in range(0, w):
			var nx: float = (float(x) / float(max(w - 1, 1)) - cx) / max(rx, 0.0001)
			var ny: float = (float(y) / float(max(h - 1, 1)) - cy) / max(ry, 0.0001)
			var d := nx * nx + ny * ny
			if d >= 0.82 and d <= 1.02:
				img.set_pixel(x, y, c)


static func _trunk(img: Image, cx: float, top_y: float, bottom_y: float, width: float, c: Color) -> void:
	_rect(img, cx - width * 0.5, top_y, cx + width * 0.5, bottom_y, c)


static func _vignette(img: Image, strength: float) -> void:
	var w := img.get_width()
	var h := img.get_height()
	for y in range(h):
		for x in range(w):
			var nx: float = float(x) / float(max(w - 1, 1)) * 2.0 - 1.0
			var ny: float = float(y) / float(max(h - 1, 1)) * 2.0 - 1.0
			var d := sqrt(nx * nx * 0.55 + ny * ny)
			var f := clampf((d - 0.62) / 0.6, 0.0, 1.0) * strength
			if f > 0.01:
				img.set_pixel(x, y, img.get_pixel(x, y).darkened(f))


static func _speckle(img: Image, count: int, colors: Array[Color], seed: int) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for i in range(count):
		var x := rng.randi_range(0, w - 1)
		var y := rng.randi_range(0, h - 1)
		var c := colors[rng.randi_range(0, colors.size() - 1)]
		img.set_pixel(x, y, c)


static func _grain(img: Image, seed: int) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var count := w * h / 90
	for i in range(count):
		var x := rng.randi_range(0, w - 1)
		var y := rng.randi_range(0, h - 1)
		var c := img.get_pixel(x, y)
		var v := 0.93 + rng.randf() * 0.14
		img.set_pixel(x, y, Color(c.r * v, c.g * v, c.b * v, 1.0))


static func _rows_ripple(img: Image, y_start: float, count: int, c: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	for i in range(count):
		var yy := clampi(int((y_start + float(i) * 0.012) * h), 0, h - 1)
		for x in range(w):
			img.set_pixel(x, yy, c)


# ---------------------------------------------------------------------------
# Classical room
# ---------------------------------------------------------------------------

static func _paint_portrait_blue(img: Image, w: int, h: int) -> void:
	_vgrad(img, Color(0.07, 0.11, 0.22), Color(0.11, 0.17, 0.36))
	# Cool studio light from the left.
	_ellipse(img, 0.16, 0.32, 0.34, 0.30, Color(0.16, 0.24, 0.44))
	_ellipse(img, 0.22, 0.33, 0.22, 0.20, Color(0.21, 0.31, 0.53))
	# Deep navy dress silhouette.
	_ellipse(img, 0.5, 0.72, 0.36, 0.26, Color(0.035, 0.05, 0.12))
	_rect(img, 0.32, 0.60, 0.68, 1.0, Color(0.05, 0.07, 0.16))
	# Shoulders and neck.
	_ellipse(img, 0.5, 0.60, 0.20, 0.10, Color(0.06, 0.08, 0.18))
	_rect(img, 0.455, 0.45, 0.545, 0.70, Color(0.90, 0.78, 0.66))
	# Hair cap, then face.
	_ellipse(img, 0.5, 0.355, 0.165, 0.185, Color(0.06, 0.045, 0.04))
	_ellipse(img, 0.5, 0.475, 0.115, 0.135, Color(0.93, 0.80, 0.67))
	# Features.
	_circle(img, 0.465, 0.46, 0.007, Color(0.10, 0.07, 0.06))
	_circle(img, 0.535, 0.46, 0.007, Color(0.10, 0.07, 0.06))
	_ellipse(img, 0.5, 0.53, 0.035, 0.012, Color(0.45, 0.25, 0.22))
	# Lace collar highlight.
	_ellipse(img, 0.5, 0.585, 0.075, 0.03, Color(0.92, 0.88, 0.82))
	# Gold oval medallion frame hint.
	_ellipse_ring(img, 0.5, 0.475, 0.345, 0.38, 0.012, Color(0.72, 0.58, 0.30))
	_vignette(img, 0.5)


static func _paint_orchard_dusk(img: Image, w: int, h: int) -> void:
	_band(img, 0.0, 0.52, Color(0.99, 0.90, 0.66), Color(0.93, 0.73, 0.44))
	_band(img, 0.52, 0.72, Color(0.62, 0.62, 0.38), Color(0.42, 0.48, 0.28))
	_band(img, 0.72, 1.0, Color(0.36, 0.42, 0.24), Color(0.16, 0.22, 0.12))
	# Far hill line.
	_ellipse(img, 0.5, 0.56, 0.72, 0.10, Color(0.55, 0.58, 0.34))
	# Orchard path receding.
	for i in range(10):
		var t := float(i) / 9.0
		var half_w: float = 0.02 + t * 0.17
		_rect(img, 0.5 - half_w, 0.55 + t * 0.42, 0.5 + half_w, 0.56 + t * 0.45, Color(0.80, 0.68, 0.42).lerp(Color(0.58, 0.48, 0.30), t))
	# Tree rows with trunks and leafy canopies.
	for side in [-1.0, 1.0]:
		for i in range(3):
			var t: float = 0.30 + float(i) * 0.13
			var cx: float = 0.5 + side * (0.16 + float(i) * 0.10)
			_trunk(img, cx, 0.52, t, 0.014, Color(0.25, 0.18, 0.12))
			_ellipse(img, cx, t - 0.03, 0.075, 0.06, Color(0.22, 0.34, 0.17))
			_ellipse(img, cx, t - 0.055, 0.055, 0.045, Color(0.30, 0.44, 0.22))
			_ellipse(img, cx - 0.03, t - 0.02, 0.05, 0.04, Color(0.35, 0.50, 0.26))
	# Soft golden haze above the horizon.
	_band(img, 0.50, 0.57, Color(0.99, 0.86, 0.62), Color(0.95, 0.78, 0.50))
	_vignette(img, 0.35)


static func _paint_still_life(img: Image, w: int, h: int) -> void:
	_vgrad(img, Color(0.34, 0.28, 0.18), Color(0.18, 0.14, 0.09))
	# Table surface and front.
	_band(img, 0.52, 0.68, Color(0.26, 0.17, 0.10), Color(0.13, 0.085, 0.05))
	_band(img, 0.68, 1.0, Color(0.10, 0.07, 0.04), Color(0.05, 0.03, 0.02))
	# Cream linen drape.
	_ellipse(img, 0.5, 0.60, 0.40, 0.14, Color(0.94, 0.91, 0.83))
	_ellipse(img, 0.36, 0.63, 0.14, 0.09, Color(0.86, 0.82, 0.72))
	_ellipse(img, 0.64, 0.58, 0.16, 0.10, Color(0.90, 0.87, 0.78))
	# Peaches.
	for i in range(4):
		var px: float = [0.40, 0.56, 0.66, 0.45][i]
		var py: float = [0.62, 0.60, 0.63, 0.67][i]
		_circle(img, px, py, 0.085, Color(0.96, 0.62, 0.22))
		_circle(img, px - 0.02, py - 0.02, 0.025, Color(0.99, 0.80, 0.45))
		_circle(img, px, py, 0.09, Color(0.90, 0.50, 0.16))
	# A small leaf.
	_ellipse(img, 0.60, 0.56, 0.045, 0.018, Color(0.30, 0.50, 0.24))
	_ellipse(img, 0.60, 0.56, 0.018, 0.045, Color(0.24, 0.42, 0.20))
	_vignette(img, 0.45)


static func _paint_harbor(img: Image, w: int, h: int) -> void:
	_band(img, 0.0, 0.42, Color(0.99, 0.94, 0.80), Color(0.94, 0.88, 0.78))
	_band(img, 0.42, 0.46, Color(0.90, 0.85, 0.74), Color(0.80, 0.76, 0.64))
	_band(img, 0.46, 1.0, Color(0.58, 0.72, 0.74), Color(0.24, 0.40, 0.48))
	# Distant stone quay with arches.
	_rect(img, 0.0, 0.38, 1.0, 0.45, Color(0.88, 0.80, 0.66))
	_rect(img, 0.0, 0.44, 1.0, 0.48, Color(0.72, 0.62, 0.48))
	for i in range(9):
		var bx := 0.06 + i * 0.11
		_rect(img, bx, 0.42, bx + 0.05, 0.46, Color(0.94, 0.89, 0.79))
	# Sails.
	for s in range(3):
		var sx: float = [0.30, 0.60, 0.80][s]
		var sy: float = [0.52, 0.47, 0.55][s]
		var sz: float = [0.05, 0.075, 0.04][s]
		var hull := Color(0.12, 0.10, 0.08)
		_rect(img, sx - 0.02, sy + sz, sx + 0.03, sy + sz + 0.02, hull)
		var sail_c := Color(0.99, 0.98, 0.93)
		# Two small triangular sails via stacked rects approximating slopes.
		for i in range(int(sz * 60.0)):
			var t: float = float(i) / max(sz * 60.0 - 1.0, 1.0)
			_rect(img, sx - (0.5 - t * 0.5) * 0.05, sy + float(i) / 60.0, sx + (0.5 - t * 0.5) * 0.05, sy + float(i + 1) / 60.0, sail_c)
	# Sun glitter on the water and gentle ripples.
	_rect(img, 0.40, 0.50, 0.60, 0.52, Color(1.0, 0.93, 0.72))
	_rect(img, 0.43, 0.55, 0.57, 0.565, Color(1.0, 0.95, 0.80))
	_rows_ripple(img, 0.66, 12, Color(0.86, 0.94, 0.94))
	_rows_ripple(img, 0.80, 10, Color(0.68, 0.82, 0.85))
	_vignette(img, 0.30)


# ---------------------------------------------------------------------------
# Main hall
# ---------------------------------------------------------------------------

static func _paint_venice(img: Image, w: int, h: int) -> void:
	_band(img, 0.0, 0.34, Color(0.94, 0.95, 0.92), Color(0.98, 0.90, 0.76))
	# Palazzo facades across the middle.
	_rect(img, 0.0, 0.22, 1.0, 0.44, Color(0.90, 0.82, 0.66))
	_rect(img, 0.0, 0.26, 0.34, 0.44, Color(0.96, 0.90, 0.78))
	_rect(img, 0.34, 0.24, 0.62, 0.44, Color(0.82, 0.70, 0.54))
	_rect(img, 0.62, 0.27, 1.0, 0.44, Color(0.92, 0.85, 0.70))
	for bx in [0.06, 0.20, 0.42, 0.52, 0.72, 0.86]:
		_rect(img, bx, 0.20, bx + 0.02, 0.44, Color(0.60, 0.50, 0.38))
	# Window rows.
	for fy in [0.30, 0.36]:
		for i in range(14):
			var wx := 0.03 + i * 0.068
			_rect(img, wx, fy, wx + 0.02, fy + 0.028, Color(0.18, 0.16, 0.14))
	# Canal water with reflected light.
	_band(img, 0.44, 0.58, Color(0.52, 0.66, 0.66), Color(0.30, 0.46, 0.50))
	_band(img, 0.58, 1.0, Color(0.30, 0.46, 0.50), Color(0.10, 0.18, 0.22))
	# Vertical reflection streaks of the facades.
	for rx in [0.08, 0.22, 0.44, 0.55, 0.74, 0.88]:
		var rw: float = 0.018
		for i in range(8):
			_rect(img, rx, 0.45 + float(i) * 0.05, rx + rw, 0.45 + float(i) * 0.05 + 0.02, Color(0.95, 0.88, 0.74).lerp(Color(0.30, 0.42, 0.44), float(i) / 8.0))
	# Ripples and a gondola silhouette.
	_rows_ripple(img, 0.72, 14, Color(0.72, 0.84, 0.84))
	_rows_ripple(img, 0.90, 8, Color(0.52, 0.66, 0.66))
	_ellipse(img, 0.5, 0.78, 0.16, 0.03, Color(0.07, 0.06, 0.06))
	_rect(img, 0.48, 0.60, 0.52, 0.78, Color(0.07, 0.06, 0.06))
	_circle(img, 0.50, 0.58, 0.018, Color(0.60, 0.30, 0.26))
	_vignette(img, 0.25)


static func _paint_triumph(img: Image, w: int, h: int) -> void:
	_band(img, 0.0, 0.55, Color(0.99, 0.95, 0.82), Color(1.0, 0.82, 0.52))
	_band(img, 0.55, 0.70, Color(0.98, 0.76, 0.44), Color(0.86, 0.60, 0.34))
	# Radiant halo over the square.
	_circle(img, 0.5, 0.30, 0.26, Color(1.0, 0.90, 0.55))
	_circle(img, 0.5, 0.30, 0.17, Color(1.0, 0.96, 0.72))
	_circle(img, 0.5, 0.30, 0.09, Color(1.0, 0.99, 0.90))
	# Light rays outward.
	for i in range(18):
		var a := float(i) / 18.0 * TAU
		var col := Color(1.0, 0.88, 0.50)
		for step in range(3):
			var r0 := 0.20 + float(step) * 0.055
			var cx := 0.5 + cos(a) * r0
			var cy := 0.30 + sin(a) * r0 * 0.75
			_circle(img, cx, cy, 0.020, col)
	# Crowd silhouettes in the square.
	var band_y := 0.76
	_rect(img, 0.0, band_y, 1.0, 1.0, Color(0.10, 0.09, 0.08))
	_rect(img, 0.0, 0.70, 1.0, 0.76, Color(0.16, 0.14, 0.12))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for x in range(26):
		var bx := 0.015 + x * 0.038 + rng.randf_range(-0.008, 0.008)
		var bh: float = rng.randf_range(0.06, 0.13)
		_rect(img, bx, band_y - bh, bx + 0.016, band_y, Color(0.07, 0.065, 0.06))
	# Two banners on poles.
	for px in [0.22, 0.78]:
		_rect(img, px, 0.45, px + 0.004, band_y, Color(0.08, 0.07, 0.06))
		_circle(img, px + 0.05, 0.62, 0.02, Color(0.72, 0.18, 0.16))
		_circle(img, px + 0.05, 0.62, 0.008, Color(0.90, 0.45, 0.30))
	_vignette(img, 0.15)


# ---------------------------------------------------------------------------
# Modern room
# ---------------------------------------------------------------------------

static func _paint_composition_red(img: Image, w: int, h: int) -> void:
	_rect(img, 0.0, 0.0, 1.0, 1.0, Color(0.19, 0.18, 0.17))
	# Bold red plane, upper left.
	_rect(img, 0.05, 0.06, 0.66, 0.52, Color(0.78, 0.11, 0.08))
	_rect(img, 0.05, 0.06, 0.66, 0.17, Color(0.88, 0.20, 0.12))
	# Off-white counter plane.
	_rect(img, 0.60, 0.44, 1.0, 0.88, Color(0.92, 0.90, 0.86))
	# Charcoal vertical forms.
	_rect(img, 0.05, 0.52, 0.40, 1.0, Color(0.10, 0.10, 0.10))
	_rect(img, 0.40, 0.66, 0.62, 1.0, Color(0.16, 0.15, 0.14))
	# Small accent shapes.
	_rect(img, 0.72, 0.20, 0.94, 0.36, Color(0.24, 0.22, 0.20))
	_circle(img, 0.83, 0.60, 0.05, Color(0.85, 0.72, 0.20))
	# Hard black lines.
	_rect(img, 0.0, 0.52, 1.0, 0.545, Color(0.02, 0.02, 0.02))
	_rect(img, 0.40, 0.0, 0.42, 1.0, Color(0.02, 0.02, 0.02))
	_rect(img, 0.60, 0.0, 0.615, 1.0, Color(0.02, 0.02, 0.02))
	_rect(img, 0.05, 0.545, 0.40, 1.0, Color(0.02, 0.02, 0.02))


static func _paint_city_nocturne(img: Image, w: int, h: int) -> void:
	_band(img, 0.0, 1.0, Color(0.03, 0.04, 0.11), Color(0.01, 0.015, 0.05))
	# Distant tower band.
	_rect(img, 0.0, 0.38, 1.0, 0.62, Color(0.02, 0.03, 0.09))
	# Near skyline silhouettes.
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var x := 0.0
	while x < 1.0:
		var bw: float = rng.randf_range(0.03, 0.09)
		var bh: float = rng.randf_range(0.22, 0.52)
		_rect(img, x, 1.0 - bh, x + bw, 1.0, Color(0.05, 0.07, 0.13))
		x += bw + rng.randf_range(0.008, 0.03)
	# Taller foreground buildings.
	_rect(img, 0.06, 0.42, 0.16, 1.0, Color(0.08, 0.10, 0.17))
	_rect(img, 0.80, 0.50, 0.92, 1.0, Color(0.08, 0.10, 0.17))
	# Sodium and cool lit windows.
	for i in range(80):
		var wx: float = rng.randf()
		var wy: float = rng.randf_range(0.60, 0.96)
		if wx > 0.05 and wx < 0.95:
			var c := Color(1.0, 0.72, 0.30) if rng.randf() > 0.4 else Color(0.62, 0.80, 0.95)
			_rect(img, wx, wy, wx + 0.012, wy + 0.02, c)
	# Soft street haze at the bottom.
	_band(img, 0.94, 1.0, Color(0.10, 0.10, 0.12), Color(0.16, 0.13, 0.10))


static func _paint_study_grey(img: Image, w: int, h: int) -> void:
	_rect(img, 0.0, 0.0, 1.0, 1.0, Color(0.78, 0.78, 0.76))
	# Soft overlapping geometry.
	_circle(img, 0.5, 0.44, 0.30, Color(0.60, 0.60, 0.58))
	_circle(img, 0.52, 0.46, 0.19, Color(0.70, 0.70, 0.68))
	_circle(img, 0.34, 0.70, 0.10, Color(0.86, 0.86, 0.84))
	_circle(img, 0.62, 0.70, 0.14, Color(0.46, 0.46, 0.46))
	# Fine grey bars.
	_rect(img, 0.24, 0.18, 0.76, 0.21, Color(0.32, 0.32, 0.32))
	_rect(img, 0.10, 0.24, 0.13, 0.90, Color(0.22, 0.22, 0.22))
	_circle(img, 0.26, 0.32, 0.035, Color(0.15, 0.15, 0.15))
	_circle(img, 0.74, 0.30, 0.045, Color(0.93, 0.93, 0.91))


# ---------------------------------------------------------------------------
# Special exhibition
# ---------------------------------------------------------------------------

static func _paint_aurora(img: Image, w: int, h: int) -> void:
	_band(img, 0.0, 0.86, Color(0.005, 0.008, 0.03), Color(0.02, 0.035, 0.06))
	_band(img, 0.86, 1.0, Color(0.03, 0.05, 0.05), Color(0.01, 0.015, 0.02))
	_speckle(img, 90, [Color(0.95, 0.97, 1.0, 1), Color(0.8, 0.85, 0.95, 1)], 11)
	# Aurora curtains as swaying vertical ribbons.
	var curtains: Array[float] = [0.14, 0.32, 0.50, 0.68, 0.86]
	var colors: Array[Color] = [
		Color(0.18, 0.80, 0.45),
		Color(0.10, 0.72, 0.55),
		Color(0.55, 0.35, 0.80),
		Color(0.12, 0.65, 0.75),
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var phase := rng.randf_range(0.0, 6.28)
	for c in range(curtains.size()):
		var base_x := curtains[c]
		var col := colors[c % colors.size()]
		for step in range(70):
			var t := float(step) / 69.0
			var y: float = 0.06 + t * 0.80
			var sway := sin(y * 9.0 + phase + c * 1.7) * 0.05
			var cx := base_x + sway
			var rad: float = 0.012 + t * 0.020
			var fade := 0.55 + 0.45 * sin(t * 16.0 + c * 2.1)
			var cc := Color(col.r * fade, col.g * fade, col.b * fade, 1.0)
			_circle(img, cx, y, rad, cc)
			_circle(img, cx - rad * 1.5, y + 0.01, rad * 0.7, cc)
			_circle(img, cx + rad * 1.5, y + 0.012, rad * 0.7, cc)
	# Dark mountain fringe.
	_ellipse(img, 0.5, 0.91, 0.9, 0.07, Color(0.015, 0.02, 0.025))


static func _paint_meadow(img: Image, w: int, h: int) -> void:
	_band(img, 0.0, 0.32, Color(0.72, 0.86, 0.80), Color(0.86, 0.93, 0.82))
	# Rolling hills.
	_ellipse(img, 0.22, 0.36, 0.45, 0.13, Color(0.56, 0.72, 0.48))
	_ellipse(img, 0.80, 0.37, 0.42, 0.11, Color(0.48, 0.66, 0.42))
	# Field bands.
	_band(img, 0.38, 0.60, Color(0.45, 0.62, 0.34), Color(0.38, 0.56, 0.30))
	_band(img, 0.60, 1.0, Color(0.52, 0.68, 0.36), Color(0.34, 0.50, 0.26))
	# Grass stroke rows.
	for i in range(24):
		var yy: float = 0.42 + float(i) * 0.024
		var darker := i % 2 == 0
		_rows_ripple(img, yy, 1, Color(0.34, 0.50, 0.26) if darker else Color(0.56, 0.72, 0.42))
	# Wildflowers.
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in range(90):
		var fx: float = rng.randf()
		var fy: float = rng.randf_range(0.55, 0.98)
		var c: Color = [Color(0.99, 0.98, 0.92), Color(0.92, 0.35, 0.30), Color(0.99, 0.85, 0.45)][rng.randi_range(0, 2)]
		_circle(img, fx, fy, 0.006, c)
	# A single distant tree.
	_trunk(img, 0.30, 0.40, 0.50, 0.012, Color(0.25, 0.22, 0.15))
	_circle(img, 0.30, 0.36, 0.06, Color(0.30, 0.46, 0.25))
	_vignette(img, 0.18)


static func _paint_currents(img: Image, w: int, h: int) -> void:
	_band(img, 0.0, 1.0, Color(0.015, 0.08, 0.16), Color(0.01, 0.05, 0.11))
	var palette: Array[Color] = [
		Color(0.16, 0.55, 0.80),
		Color(0.08, 0.42, 0.68),
		Color(0.30, 0.70, 0.85),
		Color(0.05, 0.26, 0.46),
		Color(0.62, 0.88, 0.95),
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	for rib in range(13):
		var y0: float = rng.randf_range(-0.1, 0.9)
		var amp: float = rng.randf_range(0.02, 0.07)
		var freq: float = rng.randf_range(4.0, 10.0)
		var ph := rng.randf_range(0.0, 6.28)
		var rad: float = rng.randf_range(0.012, 0.03)
		var col := palette[rng.randi_range(0, palette.size() - 1)]
		for step in range(90):
			var t := float(step) / 89.0
			var y: float = y0 + t * 1.1
			if y < 0.0 or y > 1.0:
				continue
			var sway := sin(t * freq + ph) * amp
			var cx := 0.5 + sway
			_circle(img, cx, y, rad, col)
			_circle(img, cx + amp * 0.8, y + 0.012, rad * 0.65, col)
	# Bright foam highlights.
	for i in range(40):
		var fx: float = rng.randf()
		var fy: float = rng.randf_range(0.1, 0.95)
		_circle(img, fx, fy, 0.005, Color(0.85, 0.96, 1.0))


static func _paint_morning_light(img: Image, w: int, h: int) -> void:
	_rect(img, 0.0, 0.0, 1.0, 1.0, Color(0.95, 0.93, 0.84))
	# Light spilling from the upper left across a paper screen.
	for y in range(h):
		var t := float(y) / float(max(h - 1, 1))
		var cx := 0.02 + t * 0.95
		for x in range(w):
			var nx: float = float(x) / float(max(w - 1, 1))
			var d := absf(nx - cx) / 0.20
			if d < 1.0:
				var warm := Color(1.0, 0.97, 0.85).lerp(Color(0.99, 0.93, 0.72), d * 0.5)
				img.set_pixel(x, y, warm)
	# Soft window shape high left.
	_rect(img, 0.06, 0.08, 0.34, 0.30, Color(1.0, 0.99, 0.94))
	_rect(img, 0.08, 0.10, 0.32, 0.28, Color(1.0, 0.96, 0.78))
	# Paper screen lattice in light wood.
	for i in range(4):
		var gy := 0.16 + i * 0.22
		_rect(img, 0.0, gy, 1.0, gy + 0.012, Color(0.74, 0.60, 0.38))
		_rect(img, 0.0, gy, 1.0, gy + 0.02, Color(0.62, 0.48, 0.30))
	_rect(img, 0.33, 0.0, 0.345, 1.0, Color(0.74, 0.60, 0.38))
	_rect(img, 0.66, 0.0, 0.675, 1.0, Color(0.74, 0.60, 0.38))
	# Frame edge shadow on the right.
	_rect(img, 0.94, 0.0, 1.0, 1.0, Color(0.84, 0.80, 0.70))


static func _paint_abstract_default(img: Image, w: int, h: int) -> void:
	_vgrad(img, Color(0.18, 0.28, 0.50), Color(0.06, 0.10, 0.20))
	_circle(img, 0.5, 0.4, 0.16, Color(0.85, 0.6, 0.25))
	_ellipse(img, 0.5, 0.85, 0.6, 0.2, Color(0.1, 0.12, 0.15))
	_vignette(img, 0.4)
