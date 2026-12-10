"""Create the original game's six RGB444 ROM images from geometric artwork."""
from pathlib import Path

FONT = dict(
    A="010/101/111/101/101", C="111/100/100/100/111",
    D="110/101/101/101/110", E="111/100/110/100/111",
    F="111/100/110/100/100", G="111/100/101/101/111",
    H="101/101/111/101/101", I="111/010/010/010/111",
    K="101/101/110/101/101", L="100/100/100/100/111",
    M="101/111/111/101/101", N="101/111/111/111/101",
    O="111/101/101/101/111", P="111/101/111/100/100",
    R="110/101/110/101/101", S="111/100/111/001/111",
    T="111/010/010/010/010", U="101/101/101/101/111",
    V="101/101/101/101/010", W="101/101/111/111/101",
    Y="101/101/010/010/010",
)
FONT.update({"1":"010/110/010/010/111", "2":"111/001/111/100/111",
             "3":"111/001/111/001/111", "4":"101/101/111/001/001",
             "5":"111/100/111/001/111", "6":"111/100/111/101/111"})


class Canvas:
    def __init__(self, width, height, color):
        self.width = width
        self.height = height
        self.data = [[color] * width for _ in range(height)]

    def put(self, x, y, color):
        if 0 <= x < self.width and 0 <= y < self.height:
            self.data[y][x] = color

    def rect(self, x, y, w, h, color):
        for row in range(y, y+h):
            for col in range(x, x+w):
                self.put(col, row, color)

    def ellipse(self, cx, cy, rx, ry, color):
        for y in range(cy-ry, cy+ry+1):
            for x in range(cx-rx, cx+rx+1):
                if (x-cx)**2*ry**2 + (y-cy)**2*rx**2 <= rx**2*ry**2:
                    self.put(x,y,color)

    def text(self, x, y, text, size=2, color=0xFDE):
        for char in text:
            glyph = FONT.get(char, "000/000/000/000/000")
            for j, row in enumerate(glyph.split("/")):
                for i, pixel in enumerate(row):
                    if pixel == "1":
                        self.rect(x+i*size, y+j*size, size, size, color)
            x += 4*size

    def save(self, path):
        path.write_text("".join(f"{p:03x}\n" for row in self.data for p in row),
                        encoding="ascii")


def panel(background, title):
    image = Canvas(180,120,background)
    image.rect(0,0,180,5,0x48C)
    image.rect(0,115,180,5,0x48C)
    image.text(12,15,title,3)
    return image


def main():
    out = Path("build/assets")
    out.mkdir(parents=True, exist_ok=True)

    start = panel(0x126,"WHACK A MOLE")
    start.text(25,56,"1 START")
    start.text(25,85,"2 SETTINGS")
    start.save(out/"start.mem")

    settings = panel(0x214,"SETTINGS")
    settings.text(12,50,"ROLE")
    settings.text(87,44,"PIG",1)
    settings.text(131,44,"PENGUIN",1)
    settings.text(12,94,"SPEED")
    settings.text(87,94,"SLOW",1)
    settings.text(131,94,"FAST",1)
    settings.save(out/"settings.mem")

    game = panel(0x352,"")
    for x, y, key in [(27,35,"4"),(87,35,"5"),(152,35,"6"),(54,85,"2"),(122,85,"3")]:
        game.ellipse(x,y,22,12,0x630)
        game.ellipse(x,y,18,8,0x210)
        game.text(x-2,y+16,key,1)
    game.save(out/"game.mem")

    gameover = panel(0x416,"GAME OVER")
    gameover.text(20,61,"ENTER TO MENU")
    gameover.save(out/"gameover.mem")

    pig = Canvas(90,60,0xFFF)
    pig.ellipse(25,16,11,13,0xF79)
    pig.ellipse(65,16,11,13,0xF79)
    pig.ellipse(45,32,30,23,0xF9A)
    pig.ellipse(45,40,15,8,0xD68)
    for x in (33,57):
        pig.ellipse(x,28,3,3,0x211)
    for x in (40,50):
        pig.ellipse(x,40,2,2,0x612)
    pig.save(out/"pig.mem")

    penguin = Canvas(90,60,0xFFF)
    penguin.ellipse(45,33,27,25,0x135)
    penguin.ellipse(45,34,17,18,0xFFE)
    penguin.rect(40,34,10,5,0xF90)
    for x in (38,52):
        penguin.ellipse(x,26,2,2,0x111)
    penguin.save(out/"penguin.mem")


if __name__ == "__main__":
    main()
