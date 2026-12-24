"""Tiny indexed-colour pixel canvas + RLE rectangle packer (Hamster Knight)."""

PALETTE = [
    0x2B1A24, 0xFFF6E6, 0xF5DCAE, 0xD9A066, 0x8F563B, 0x5A3428, 0xFF8A2A, 0xD95F1E,
    0xFFD23F, 0xE0A020, 0xE5383B, 0x9B1D2E, 0xFF8FAB, 0xD94F9B, 0x8A4FD3, 0x4B2A7B,
    0x3F7FE8, 0x24428F, 0x5AD1E6, 0x2A9D8F, 0x6CC24A, 0x2F7D3B, 0xB5E550, 0xC9D1D9,
    0x8A94A3, 0x4A5262, 0x14101A, 0xF7B267, 0xD98841, 0xFFCFA0, 0xA8F0D0, 0x9AD8FF,
]
(INK, WHITE, CREAM, TAN, BROWN, DBROWN, ORANGE, DORANGE,
 YELLOW, GOLD, RED, DRED, PINK, MAGENTA, PURPLE, DPURPLE,
 BLUE, DBLUE, CYAN, TEAL, GREEN, DGREEN, LIME, SILVER,
 GREY, DGREY, BLACK, FUR, DFUR, PEACH, MINT, SKY) = range(32)


class Px:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.g = [[None] * w for _ in range(h)]

    def p(self, c, *pts):
        for x, y in pts:
            if 0 <= x < self.w and 0 <= y < self.h:
                self.g[y][x] = c
        return self

    def r(self, c, x, y, w=1, h=1):
        return self.p(c, *[(i, j) for j in range(y, y + h) for i in range(x, x + w)])

    def l(self, c, x0, y0, x1, y1, t=1):
        n = max(abs(x1 - x0), abs(y1 - y0)) or 1
        for i in range(n + 1):
            x, y = round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n)
            self.r(c, x, y, t, t)
        return self

    def e(self, c, x, y, w, h):
        cx, cy = x + (w - 1) / 2, y + (h - 1) / 2
        for j in range(y, y + h):
            for i in range(x, x + w):
                if ((i - cx) / (w / 2)) ** 2 + ((j - cy) / (h / 2)) ** 2 <= 1.0:
                    self.p(c, (i, j))
        return self

    def on(self, c, *pts):
        """Paint only where something is already painted (details/shading)."""
        for x, y in pts:
            if 0 <= x < self.w and 0 <= y < self.h and self.g[y][x] is not None:
                self.g[y][x] = c
        return self

    def outline(self, c=INK):
        src = [row[:] for row in self.g]
        for y in range(self.h):
            for x in range(self.w):
                if src[y][x] is None:
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        i, j = x + dx, y + dy
                        if 0 <= i < self.w and 0 <= j < self.h and src[j][i] is not None:
                            self.g[y][x] = c
                            break
        return self

    def paste(self, o, x, y):
        for j in range(o.h):
            for i in range(o.w):
                if o.g[j][i] is not None:
                    self.p(o.g[j][i], (x + i, y + j))
        return self

    def rects(self):
        """Greedy run-length rectangles: list of (x, y, w, h, colour)."""
        done = [[v is None for v in row] for row in self.g]
        out = []
        for y in range(self.h):
            for x in range(self.w):
                if done[y][x]:
                    continue
                c, w, h = self.g[y][x], 1, 1
                while x + w < self.w and not done[y][x + w] and self.g[y][x + w] == c:
                    w += 1
                while y + h < self.h and all(
                        not done[y + h][x + i] and self.g[y + h][x + i] == c for i in range(w)):
                    h += 1
                for j in range(h):
                    for i in range(w):
                        done[y + j][x + i] = True
                out.append((x, y, w, h, c))
        return out

    def packed(self):
        """colour(5) | h-1(5) | w-1(5) | y(5) | x(5) -> 25-bit Number."""
        assert self.w <= 32 and self.h <= 32
        return [c << 20 | (h - 1) << 15 | (w - 1) << 10 | y << 5 | x
                for x, y, w, h, c in self.rects()]

    def image(self, scale=1, bg=None):
        from PIL import Image
        im = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0) if bg is None else bg)
        for y in range(self.h):
            for x in range(self.w):
                v = self.g[y][x]
                if v is not None:
                    c = PALETTE[v]
                    im.putpixel((x, y), (c >> 16, c >> 8 & 255, c & 255, 255))
        return im.resize((self.w * scale, self.h * scale), Image.NEAREST)
