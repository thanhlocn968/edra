extends Node2D
class_name AshenWastesEnvironmentBlockout

## Temporary authored greybox backdrop. Final pixels are supplied through PixelLab.

func _ready() -> void:
	z_index = -10
	queue_redraw()

func _draw() -> void:
	_draw_sky()
	_draw_far_ridge()
	_draw_ruined_skyline()
	_draw_midground_ruins()
	_draw_ground()
	_draw_ash_motes()

func _draw_sky() -> void:
	draw_rect(Rect2(-700.0, -400.0, 1400.0, 420.0), Color(0.055, 0.071, 0.086))
	draw_rect(Rect2(-700.0, -155.0, 1400.0, 120.0), Color(0.082, 0.098, 0.11, 0.9))
	draw_rect(Rect2(-700.0, -55.0, 1400.0, 55.0), Color(0.11, 0.12, 0.125, 0.72))
	draw_rect(Rect2(-700.0, -190.0, 1400.0, 3.0), Color(0.24, 0.25, 0.25, 0.32))

func _draw_far_ridge() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(-700, -48), Vector2(-570, -120), Vector2(-470, -82),
		Vector2(-340, -165), Vector2(-210, -86), Vector2(-70, -140),
		Vector2(65, -72), Vector2(210, -155), Vector2(340, -90),
		Vector2(470, -170), Vector2(610, -90), Vector2(700, -128),
		Vector2(700, 10), Vector2(-700, 10)
	]), Color(0.105, 0.125, 0.135))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-700, -20), Vector2(-540, -66), Vector2(-390, -42),
		Vector2(-220, -102), Vector2(-45, -45), Vector2(130, -85),
		Vector2(285, -35), Vector2(455, -92), Vector2(620, -38),
		Vector2(700, -62), Vector2(700, 8), Vector2(-700, 8)
	]), Color(0.145, 0.16, 0.165))

func _draw_ruined_skyline() -> void:
	# Distant broken towers and rooflines.
	draw_rect(Rect2(-525, -210, 28, 170), Color(0.12, 0.14, 0.145))
	draw_colored_polygon(PackedVector2Array([Vector2(-535, -210), Vector2(-511, -258), Vector2(-500, -210)]), Color(0.12, 0.14, 0.145))
	draw_rect(Rect2(-495, -168, 54, 128), Color(0.13, 0.15, 0.155))
	draw_rect(Rect2(-480, -185, 12, 18), Color(0.055, 0.07, 0.075))
	draw_rect(Rect2(405, -225, 24, 185), Color(0.12, 0.14, 0.145))
	draw_colored_polygon(PackedVector2Array([Vector2(398, -225), Vector2(417, -267), Vector2(435, -225)]), Color(0.12, 0.14, 0.145))
	draw_rect(Rect2(429, -155, 48, 115), Color(0.13, 0.15, 0.155))
	draw_rect(Rect2(447, -177, 11, 22), Color(0.055, 0.07, 0.075))
	draw_rect(Rect2(565, -115, 16, 75), Color(0.13, 0.15, 0.155))
	draw_colored_polygon(PackedVector2Array([Vector2(558, -115), Vector2(573, -146), Vector2(588, -115)]), Color(0.13, 0.15, 0.155))

func _draw_midground_ruins() -> void:
	# Broken wall left of the Scout.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-610, 8), Vector2(-610, -78), Vector2(-565, -78),
		Vector2(-565, -103), Vector2(-535, -103), Vector2(-535, -42),
		Vector2(-490, -42), Vector2(-490, 8)
	]), Color(0.16, 0.17, 0.17))
	draw_rect(Rect2(-598, -63, 18, 25), Color(0.065, 0.08, 0.085))
	draw_rect(Rect2(-550, -86, 8, 26), Color(0.065, 0.08, 0.085))
	# Collapsed arch near the echo site.
	draw_rect(Rect2(185, -92, 20, 92), Color(0.17, 0.17, 0.16))
	draw_rect(Rect2(295, -92, 20, 92), Color(0.17, 0.17, 0.16))
	draw_colored_polygon(PackedVector2Array([
		Vector2(185, -92), Vector2(205, -117), Vector2(225, -130),
		Vector2(250, -135), Vector2(275, -130), Vector2(295, -117),
		Vector2(315, -92), Vector2(295, -82), Vector2(205, -82)
	]), Color(0.17, 0.17, 0.16))
	draw_rect(Rect2(221, -80, 58, 80), Color(0.07, 0.085, 0.09))
	# Leaning broken pillars in the far-right Pilgrim area.
	draw_colored_polygon(PackedVector2Array([
		Vector2(520, 0), Vector2(535, -118), Vector2(550, -120),
		Vector2(545, 0)
	]), Color(0.18, 0.18, 0.17))
	draw_colored_polygon(PackedVector2Array([
		Vector2(610, 0), Vector2(596, -92), Vector2(609, -101),
		Vector2(626, 0)
	]), Color(0.18, 0.18, 0.17))
	# Broken lintel.
	draw_colored_polygon(PackedVector2Array([
		Vector2(520, -118), Vector2(550, -132), Vector2(580, -122),
		Vector2(610, -110), Vector2(607, -96), Vector2(548, -105)
	]), Color(0.20, 0.19, 0.18))

func _draw_ground() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(-700, -2), Vector2(-610, -4), Vector2(-520, 1),
		Vector2(-430, -2), Vector2(-330, 2), Vector2(-220, -1),
		Vector2(-110, 2), Vector2(0, -1), Vector2(110, 2),
		Vector2(220, -2), Vector2(330, 1), Vector2(440, -2),
		Vector2(560, 1), Vector2(700, -2), Vector2(700, 160),
		Vector2(-700, 160)
	]), Color(0.105, 0.105, 0.105))
	draw_rect(Rect2(-700, 4, 1400, 18), Color(0.16, 0.15, 0.14))
	draw_rect(Rect2(-700, 22, 1400, 12), Color(0.075, 0.08, 0.08))
	# Ash ridges and scattered stones.
	for x in [-565, -445, -290, -80, 75, 365, 490, 635]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 20, 2), Vector2(x - 7, -7), Vector2(x + 9, -4),
			Vector2(x + 22, 3), Vector2(x + 18, 8), Vector2(x - 15, 8)
		]), Color(0.22, 0.21, 0.19))
	for x in [-505, -365, -145, 165, 345, 575]:
		draw_line(Vector2(x, 11), Vector2(x + 18, 8), Color(0.29, 0.27, 0.24), 2.0)
	# Subtle ember stain at the echo site, not a gameplay marker.
	draw_circle(Vector2(245, 0), 30.0, Color(0.72, 0.31, 0.10, 0.06))

func _draw_ash_motes() -> void:
	var motes := [
		Vector2(-520, -240), Vector2(-430, -175), Vector2(-315, -285),
		Vector2(-220, -205), Vector2(-85, -310), Vector2(40, -225),
		Vector2(155, -285), Vector2(260, -185), Vector2(375, -260),
		Vector2(490, -205), Vector2(590, -300), Vector2(-575, -105),
		Vector2(-355, -88), Vector2(-125, -118), Vector2(90, -90),
		Vector2(315, -112), Vector2(520, -72), Vector2(640, -155)
	]
	for index in range(motes.size()):
		var mote: Vector2 = motes[index]
		var radius := 1.0 if index % 3 == 0 else 2.0
		draw_circle(mote, radius, Color(0.68, 0.70, 0.67, 0.28))
