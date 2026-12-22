# Two scenes, for ever: snow, a tree and a sleigh; a countdown and fireworks.
# Only what moves is drawn: still[] keeps the picture behind it.

function at(y, x, c, s) { return "\033[" y ";" x "H\033[38;5;" c "m" s }
function rnd(n) { return int(rand() * n) }

# Still pictures: spaces are see-through.
function put(y, x, c, s,   i, ch) {
	for (i = 1; i <= length(s); i++) {
		ch = substr(s, i, 1)
		if (ch != " " && x + i - 1 >= 1 && x + i - 1 <= W && y >= 1 && y <= H) {
			still[y, x + i - 1] = at(y, x + i - 1, c, ch)
			out = out still[y, x + i - 1]
		}
	}
}
function behind(y, x) { return (y, x) in still ? still[y, x] : at(y, x, 7, " ") }
function flush_out() { printf "%s", out; fflush(); out = "" }
function pause(s) { flush_out(); if (system("sleep " s) != 0) exit }

function size(   l, a) {
	"stty size < /dev/tty" | getline l
	close("stty size < /dev/tty")
	split(l, a, " ")
	if (a[1] == H + 1 && a[2] == W) return 0
	H = a[1] - 1; W = a[2]
	if (H < 10) H = 23
	if (W < 20) W = 80
	return 1
}
function wipe() { split("", still); out = "\033[0m\033[2J" }
function status(s) { out = out "\033[" (H + 1) ";1H\033[0;2m\033[K" substr(s, 1, W - 1) "\033[0m" }

# Letters of 5 rows, drawn solid: a dot of the font is two columns of colour.
function font(   i, j, n, l, a) {
	n = split("A ### #.# ### #.# #.#|E ### #.. ##. #.. ###|H #.# #.# ### #.# #.#|M #...# ##.## #.#.# #...# #...#|" \
		"N #..# ##.# #.## #..# #..#|P ### #.# ### #.. #..|R ##. #.# ##. #.# #.#|S ### #.. ### ..# ###|" \
		"W #...# #...# #.#.# ##.## #...#|X #.# #.# .#. #.# #.#|Y #.# #.# ### .#. .#.|" \
		"0 ### #.# #.# #.# ###|1 .#. ##. .#. .#. ###|2 ### ..# ### #.. ###|3 ### ..# ### ..# ###|4 #.# #.# ### ..# ..#|" \
		"5 ### #.. ### ..# ###|6 ### #.. ### #.# ###|7 ### ..# ..# ..# ..#|8 ### #.# ### #.# ###|9 ### #.# ### ..# ###", l, "|")
	for (i = 1; i <= n; i++) {
		split(l[i], a, " ")
		for (j = 1; j <= 5; j++) glyph[a[1], j] = a[j + 1]
	}
}
function wide(s,   i, w) {
	for (i = 1; i <= length(s); i++) w += substr(s, i, 1) == " " ? 4 : 2 * length(glyph[substr(s, i, 1), 1]) + 2
	return w - 2
}
# A colour for each word. Nothing shows between the dots, for the snow to
# stay out of the letters.
function big(y, s, c1, c2,   i, j, k, x, ch, c, bg) {
	x = int((W - wide(s)) / 2) + 1; c = c1
	for (i = 1; i <= length(s); i++) {
		ch = substr(s, i, 1)
		if (ch == " ") { x += 4; c = c == c1 ? c2 : c1; continue }
		for (j = 1; j <= 5; j++) for (k = 0; k < 2 * length(glyph[ch, 1]) + 2; k++) {
			bg = substr(glyph[ch, j], int(k / 2) + 1, 1) == "#" ? "\033[48;5;" c "m" : ""
			if (x + k < 1 || x + k > W || y + j - 1 > H) continue
			still[y + j - 1, x + k] = "\033[" (y + j - 1) ";" (x + k) "H" bg " \033[0m"
			out = out still[y + j - 1, x + k]
		}
		x += 2 * length(glyph[ch, 1]) + 2
	}
}
# One line, or one per word where it does not fit; the row below it.
function banner(y, s, c1, c2,   i, n, a) {
	if (wide(s) <= W) { big(y, s, c1, c2); return y + 6 }
	n = split(s, a, " ")
	for (i = 1; i <= n; i++) { big(y, a[i], i % 2 ? c1 : c2, c2); y += 6 }
	return y
}

function tree(top,   h, i, j, x, row, mid) {
	mid = int(W / 2) + 1
	h = H - 3 - top
	if (h > 16) h = 16
	if (h > int(W / 2) - 2) h = int(W / 2) - 2
	top = H - 3 - h
	nl = 0
	put(top, mid, 226, "*")
	for (i = 1; i <= h; i++) {
		row = ""
		x = i - int((i - 1) / 4) * 2	# three tiers and a bit
		for (j = 0; j < 2 * x - 1; j++) row = row (j == 0 ? "/" : j == 2 * x - 2 ? "\\" : rnd(3) ? "^" : "*")
		if (x == 1) row = "^"
		put(top + i, mid - x + 1, i % 2 ? 34 : 28, row)
		for (j = 1; j < 2 * x - 2; j++) if (rnd(6) == 0) { nl++; ly[nl] = top + i; lx[nl] = mid - x + 1 + j }
	}
	put(H - 2, mid - 1, 94, "|||"); put(H - 1, mid - 1, 94, "|||")
	sy = top; sx = mid
}

function xmas(   f, i, n, y, x, below, g, gy, gx, gl) {
	wipe()
	below = banner(2, "MERRY XMAS", 196, 40)
	if (H - 3 - below < 5) below = H - 8
	for (i = 1; i <= W; i++) put(H, i, 255, rnd(4) ? "#" : "@")
	tree(below)
	status(" " kernel ", up in " up " s, in your browser. Ctrl+C: shell")
	n = int(W * H / 28); if (n > 130) n = 130
	for (i = 1; i <= n; i++) { fy[i] = rnd(H - 1) + 1; fx[i] = rnd(W) + 1; fs[i] = rnd(3) + 1 }
	g = "~~\\_  ~~\\_  ~~\\_   ____/]"
	gl = length(g)
	gy = below; gx = -gl
	split("196 226 51 201 46 208", hue, " ")
	for (f = 0; f < 260; f++) {
		if (f % 20 == 0 && size()) return 1
		for (i = 1; i <= n; i++) {
			if (f % fs[i]) continue
			y = fy[i]; x = fx[i]
			out = out behind(y, x)
			y++; x += rnd(3) - 1
			if (x < 1) x = W; if (x > W) x = 1
			if (y >= H) {
				# Some of it settles.
				if (rnd(4) == 0 && !((H - 1, x) in still)) put(H - 1, x, 252, rnd(2) ? "." : "_")
				y = 1; x = rnd(W) + 1
			}
			fy[i] = y; fx[i] = x
			if (!((y, x) in still)) out = out at(y, x, fs[i] == 1 ? 255 : fs[i] == 2 ? 250 : 243, fs[i] == 1 ? "*" : fs[i] == 2 ? "+" : ".")
		}
		if (f % 4 == 0) for (i = 1; i <= nl; i++) if (rnd(3) == 0) out = out at(ly[i], lx[i], hue[rnd(6) + 1], "o")
		if (f % 6 == 0) out = out at(sy, sx, f % 12 ? 226 : 231, f % 12 ? "*" : "+")
		if (f > 20 && gx <= W) {
			for (i = 0; i < gl; i++) if (gx + i >= 1 && gx + i <= W) out = out behind(gy, gx + i)
			gx++
			for (i = 1; i <= gl; i++) if (gx + i - 1 >= 1 && gx + i - 1 <= W && !((gy, gx + i - 1) in still) && substr(g, i, 1) != " ")
				out = out at(gy, gx + i - 1, i > gl - 7 ? 196 : 137, substr(g, i, 1))
		}
		pause(0.05)
	}
	return 0
}

function city(   x, w, h, y, i, r) {
	for (x = 1; x <= W; x += w) {
		w = rnd(6) + 5; h = rnd(int(H / 6) + 1) + 2
		for (y = H - h + 1; y <= H; y++) {
			r = ""
			for (i = 1; i < w; i++) r = r (y == H - h + 1 ? "_" : i == 1 || i == w - 1 ? "|" : rnd(4) ? ":" : "#")
			put(y, x, y == H - h + 1 ? 240 : 238, r)
			for (i = 2; i < w - 1; i++) if (y > H - h + 1 && rnd(4) == 0) put(y, x + i - 1, 220, "#")
		}
	}
}
function burst(y, x,   i, n, a, v, c) {
	n = 26; c = hue[rnd(6) + 1]
	for (i = 1; i <= n; i++) {
		np++; a = 6.2832 * i / n; v = 0.45 + rand() * 0.55
		py[np] = y; px[np] = x; vy[np] = -sin(a) * v * 0.62; vx[np] = cos(a) * v * 1.5
		life[np] = 14 + rnd(12); pc[np] = rnd(5) ? c : 231
	}
}
function spark(   i, k, y, x) {
	k = 0
	for (i = 1; i <= np; i++) {
		y = int(py[i]); x = int(px[i])
		if (y >= 1 && y < H && x >= 1 && x <= W) out = out behind(y, x)
		if (--life[i] <= 0) continue
		k++
		py[k] = py[i] + vy[i]; px[k] = px[i] + vx[i]; vy[k] = vy[i] * 0.96 + 0.025; vx[k] = vx[i] * 0.95
		life[k] = life[i]; pc[k] = pc[i]
		y = int(py[k]); x = int(px[k])
		if (y >= 1 && y < H && x >= 1 && x <= W && !((y, x) in still))
			out = out at(y, x, life[k] < 5 ? 240 : pc[k], life[k] > 16 ? "@" : life[k] > 10 ? "*" : life[k] > 5 ? "+" : ".")
	}
	np = k
}
function newyear(   f, i, y, t, nr, ry, rx, rt) {
	wipe(); city(); np = 0
	status(" " kernel ", up in " up " s, in your browser. Ctrl+C: shell")
	split("196 226 51 201 46 208", hue, " ")
	for (i = 3; i >= 1; i--) {
		big(int(H / 2) - 3, i "", 231, 231); pause(0.8)
		for (y = int(H / 2) - 3; y < int(H / 2) + 2; y++) { out = out "\033[" y ";1H\033[K"; for (t = 1; t <= W; t++) delete still[y, t] }
	}
	y = int(H / 5)
	if (wide("HAPPY NEW YEAR") > W) y = 2
	y = banner(y, "HAPPY NEW YEAR", 226, 208)
	big(y + 1, year "", 51, 87)
	for (i = 1; i <= 3; i++) burst(int(H / 3) + rnd(4), int(W * i / 4))
	for (f = 0; f < 260; f++) {
		if (f % 20 == 0 && size()) return 1
		if (f < 235 && nr < 4 && rnd(7) == 0) { nr++; ry[nr] = H - 1; rx[nr] = rnd(W - 8) + 5; rt[nr] = 2 + rnd(int(H / 2)) }
		t = 0
		for (i = 1; i <= nr; i++) {
			out = out behind(ry[i], rx[i])
			ry[i]--
			if (ry[i] <= rt[i]) { burst(ry[i], rx[i]); continue }
			t++; ry[t] = ry[i]; rx[t] = rx[i]; rt[t] = rt[i]
			if (!((ry[t], rx[t]) in still)) out = out at(ry[t], rx[t], 223, "|")
		}
		nr = t
		spark()
		pause(0.05)
	}
	return 0
}

BEGIN {
	srand(); font(); size()
	"date '+%Y %m'" | getline now
	split(now, d, " ")
	year = d[1] + (d[2] > 6)	# the one that is coming, or has just come
	while (1) { while (xmas()); while (newyear()); }
}
