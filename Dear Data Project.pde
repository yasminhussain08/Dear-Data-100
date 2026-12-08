Hijab[] hijabs = new Hijab[100];

color paper = color(239, 233, 218);

int ribbonCount = 11;
int hijabsPerRibbon = 9;

float ribbonStart = 0.05;
float ribbonEnd = 0.95;
float ribbonWidth = 70;

void setup() {
  size(800, 1000);
  smooth(8);

  Table data = loadTable("Dear Data 100- Data Collection.csv", "header");
  int index = 0;

  for (int ribbon = 0; ribbon < ribbonCount; ribbon++) {
    int sectionCount = hijabsPerRibbon;

    if (ribbon == ribbonCount - 1) {
      sectionCount = 10;
    }

    float total = 0;

    for (int j = 0; j < sectionCount; j++) {
      total += lengthWeight(data.getRow(index + j), index + j);
    }

    float position = 0;

    for (int j = 0; j < sectionCount; j++) {
      TableRow row = data.getRow(index);

      float start = lerp(getRibbonStart(ribbon),
        getRibbonEnd(ribbon), position / total);

      position += lengthWeight(row, index);

      float end = lerp(getRibbonStart(ribbon),
        getRibbonEnd(ribbon), position / total);

      float gap = 0.0008;

      if (index == 0 ||
        !row.getString(1).equals(data.getRow(index - 1).getString(1))) {
        gap += 0.0017;
      }

      hijabs[index] = new Hijab(row, index, ribbon, start + gap, end - gap);
      index++;
    }
  }

  noLoop();
}

void draw() {
  background(paper);

  for (Hijab hijab : hijabs) {
    hijab.display();
  }
}

float getRibbonStart(int ribbon) {
  return ribbonStart + ribbon * 0.015;
}

float getRibbonEnd(int ribbon) {
  return ribbonEnd - ribbon * 0.02;
}

// Style determines the length of each fabric section
float lengthWeight(TableRow row, int index) {
  String style = trim(row.getString("Style"));
  float weight = 0.70;

  if (style.equals("Draped")) {
    weight = 1.18;
  } else if (style.equals("Wrapped")) {
    weight = 0.94;
  }
  return weight * (0.95 + 0.23 * sin((index + 1) * 2.31));
}

// Create the curved path of each ribbon
PVector ribbonCentre(int ribbon, float t) {
  float startX = 16 + ribbon * 57;
  float curve = 500 * t * (1 - t);

  float x = startX + 335 * t;
  float y = 1050 - 980 * t;

  if (ribbon % 2 == 0) {
    x = x + curve;
  } else {
    x = x - curve;
  }
  return new PVector(x, y);
}

// Convert recorded colours into RGB colours
color fabricColour(String name) {
  if (name.equals("Black")) return color(61, 56, 55);
  if (name.equals("Brown")) return color(145, 104, 77);
  if (name.equals("Beige")) return color(197, 170, 136);
  if (name.equals("Grey")) return color(136, 135, 139);
  if (name.equals("Navy Blue")) return color(52, 74, 100);
  if (name.equals("Cream")) return color(216, 201, 165);
  if (name.equals("Olive Green")) return color(121, 129, 89);
  if (name.equals("Taupe")) return color(169, 148, 128);
  if (name.equals("Dusty Pink")) return color(189, 130, 146);
  if (name.equals("Burgundy")) return color(145, 67, 84);
  if (name.equals("Lilac")) return color(182, 160, 201);
  if (name.equals("Plum")) return color(121, 80, 108);
  if (name.equals("White")) return color(241, 234, 223);
  if (name.equals("Chocolate Brown")) return color(90, 59, 49);
  if (name.equals("Light Blue")) return color(145, 181, 196);
  if (name.equals("Blue")) return color(100, 141, 167);
  if (name.equals("Pink")) return color(206, 148, 167);
  if (name.equals("Sage Green")) return color(153, 174, 145);
  if (name.equals("Purple")) return color(129, 102, 154);
  if (name.equals("Green")) return color(101, 145, 122);

  return color(136, 136, 136);
}

// Each object represents one recorded hijab
class Hijab {
  int id, ribbon;
  String pattern, material, location;
  float start, end, fabricWidth, fabricLength;
  color base, ink;

  Hijab(TableRow row, int index, int r, float a, float b) {
    id = index;
    ribbon = r;
    start = a;
    end = b;

    pattern = trim(row.getString("Pattern"));
    material = trim(row.getString("Material"));
    location = trim(row.getString("Location"));
    base = fabricColour(trim(row.getString("Colour")));

    if (material.equals("Chiffom")) {
      material = "Chiffon";
    }

    if (lightFabric()) {
      ink = lerpColor(base, color(46, 32, 28), 0.83);
    } else {
      ink = lerpColor(base, color(244, 229, 201), 0.9);
    }

    fabricWidth = ribbonWidth + 30 * sin(ribbon);

    if (material.equals("Jersey")) fabricWidth *= 1.06;
    if (material.equals("Chiffon")) fabricWidth *= 0.92;
    if (!pattern.equals("Plain")) fabricWidth = max(fabricWidth, 37);

    fabricLength = (end - start) * 980;
  }

  boolean lightFabric() {
    return max(red(base), max(green(base), blue(base))) > 157;
  }

  // Calculate a position along and across the fabric
  PVector fabricPoint(float along, float across) {
    float t = lerp(start, end, along);
    PVector centre = ribbonCentre(ribbon, t);

    PVector direction = PVector.sub(
      ribbonCentre(ribbon, t + 0.001),
      ribbonCentre(ribbon, t - 0.001)
    );

    direction.normalize();

    float bend = 0.36 + 0.64 * abs(cos(t * 9.4 + ribbon * 0.69));
    bend *= 0.96 - 0.27 * t;

    if (t > 0.7) {
      bend *= 0.24 + 0.76 * abs(cos((t - 0.7) * 11 + ribbon * 0.75));
    }

    if (ribbon % 3 != 1) {
      bend *= min(1, 0.10 + max(0, getRibbonEnd(ribbon) - t) * 13);
    }

    if (ribbon % 4 == 0) {
      bend *= min(1, 0.13 + max(0, t - getRibbonStart(ribbon)) * 16);
    }

    if (material.equals("Chiffon") && id % 3 == 0) {
      bend *= 0.75 + 0.25 * sin(PI * along);
    }

    float offset = (across - 0.5) * fabricWidth * bend;

    return new PVector(
      centre.x - direction.y * offset,
      centre.y + direction.x * offset
    );
  }

  void fabricVertex(float along, float across) {
    PVector point = fabricPoint(along, across);
    vertex(point.x, point.y);
  }

  // Draw the fabric shape
  void drawBand(float a, float b, color shade) {
    noStroke();
    fill(shade);
    beginShape();

    for (int i = 0; i <= 12; i++) {
      fabricVertex(lerp(a, b, i / 12.0), 0);
    }

    for (int i = 12; i >= 0; i--) {
      fabricVertex(lerp(a, b, i / 12.0), 1);
    }

    endShape(CLOSE);
  }

  void fabricLine(float a, float b, float c, float d,
    color shade, float thickness) {

    PVector first = fabricPoint(a, b);
    PVector second = fabricPoint(c, d);

    stroke(shade);
    strokeWeight(thickness);
    line(first.x, first.y, second.x, second.y);
  }

  // Display the correct pattern and material
  void display() {
    boolean plain = pattern.equals("Plain");
    boolean chiffon = plain && material.equals("Chiffon");
    boolean modal = plain && material.equals("Modal") && id % 3 != 0;

    if (pattern.equals("Ombre")) {
      drawOmbre();
    } else if (!chiffon && !modal) {
      drawBand(0, 1, base);
    }

    if (chiffon) {
      drawChiffon();
    } else if (modal || pattern.equals("Striped")) {
      drawStripes(modal);
    } else if (plain) {
      drawThreads();
    } else if (pattern.equals("Polka Dot")) {
      drawSpots(false);
    } else if (pattern.equals("Cheetah")) {
      drawSpots(true);
    } else if (pattern.equals("Floral")) {
      drawFloral();
    }

    drawStitches(chiffon || modal);
  }

  void drawOmbre() {
    color dark = lerpColor(base, color(38, 28, 25), 0.23);
    color light = lerpColor(base, color(246, 233, 210), 0.73);

    for (int i = 0; i < 45; i++) {
      color shade = lerpColor(dark, light, i / 44.0);
      drawBand(i / 45.0, (i + 1) / 45.0, shade);
    }
  }

  void drawChiffon() {
    int rows = max(5, int(fabricLength / 4));
    int columns = max(4, int(fabricWidth / 5));

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < columns; j++) {
        if ((i * 17 + j * 11 + id) % 5 != 0) {
          PVector p = fabricPoint((i + 0.5) / rows, (j + 0.5) / columns);

          noStroke();
          fill(lerpColor(base, paper, 0.15 + 0.15 * ((i + j) % 3)));
          ellipse(p.x, p.y, 1.38, 1.38);
        }
      }
    }
  }

  void drawStripes(boolean modal) {
    int count = max(9, int(fabricLength / 4.7));
    color shade = ink;

    if (modal) {
      count = max(9, int(fabricLength / 3.6));
      shade = base;
    }

    for (int i = 0; i < count; i++) {
      float along = (i + 0.5) / count;
      float thickness = 0.9;

      if (i % 3 == 0) thickness = 1.9;
      if (modal) thickness = 1.35;

      fabricLine(along, 0.04, min(0.995, along + 0.02),
        0.96, shade, thickness);
    }
  }

  void drawThreads() {
    int count = 6;

    if (material.equals("Jersey")) count = 8;

    for (int i = 1; i < count; i++) {
      noFill();
      stroke(lerpColor(base, paper, 0.15));
      strokeWeight(0.4);
      beginShape();

      for (int j = 0; j <= 36; j++) {
        fabricVertex(j / 36.0, i / (float) count);
      }

      endShape();
    }
  }

  // Draw polka dots or cheetah print
  void drawSpots(boolean cheetah) {
    int rows = max(4, int(fabricLength / 11));
    int columns = max(3, int(fabricWidth / 12));

    if (cheetah) {
      rows = max(4, int(fabricLength / 13));
      columns = max(3, int(fabricWidth / 13));
    }

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < columns; j++) {
        float along = (i + 0.55) / rows;
        float across = (j + 0.55 + (i % 2) * 0.10) / columns;
        PVector p = fabricPoint(along, across);

        noStroke();
        fill(ink);

        if (!cheetah) {
          ellipse(p.x, p.y, 4.1, 4.1);
        } else {
          pushMatrix();
          translate(p.x, p.y);
          rotate(i * 2.3 + j * 0.7);

          float r = 2.9 + 0.65 * sin(i * 3.3 + j * 1.1);
          fill(lerpColor(base, color(148, 98, 51), 0.55));
          ellipse(0, 0, r * 2, r * 1.55);

          noFill();
          stroke(43, 31, 25);
          strokeWeight(1.25);
          arc(0, 0, r * 2, r * 1.55, 0, 2.1);
          arc(0, 0, r * 2, r * 1.55, 3.15, 5.2);
          popMatrix();
        }
      }
    }
  }

  void drawFloral() {
    int rows = max(2, int(fabricLength / 25));
    int columns = max(1, int(fabricWidth / 27));

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < columns; j++) {
        float along = (i + 0.55) / rows;
        float across = (j + 0.5) / columns;
        PVector p = fabricPoint(along, across);

        PVector direction = PVector.sub(
          fabricPoint(min(1, along + 0.01), across),
          fabricPoint(max(0, along - 0.01), across)
        );

        float angle = direction.heading();

        if (i % 2 == 0) angle += 0.3;
        else angle -= 0.3;

        pushMatrix();
        translate(p.x, p.y);
        rotate(angle);
        drawSprig();
        popMatrix();
      }
    }
  }

  void drawSprig() {
    color petal = lerpColor(base, color(237, 195, 180), 0.85);
    color leaf = lerpColor(base, color(169, 181, 115), 0.8);

    if (lightFabric()) {
      petal = lerpColor(base, color(145, 64, 83), 0.77);
      leaf = lerpColor(base, color(78, 100, 55), 0.7);
    }

    stroke(leaf);
    strokeWeight(1);
    line(-8, 4, 8, -4);

    noStroke();
    fill(leaf);

    for (int i = -5; i <= 6; i += 6) {
      float y = -i * 0.5;
      triangle(i, y, i - 4, y - 5, i + 2, y - 2);
      triangle(i, y, i + 4, y + 3, i + 5, y + 1);
    }

    drawFlower(2, -2, 3, petal);
    drawFlower(-5, 3, 2.1, petal);
    drawFlower(8, -4, 1.7, petal);
  }

  void drawFlower(float x, float y, float r, color petal) {
    noStroke();

    for (int i = 0; i < 5; i++) {
      float angle = i * TWO_PI / 5;

      fill(petal);

      if (i % 2 == 0) fill(lerpColor(petal, paper, 0.28));

      ellipse(x + r * cos(angle), y + r * sin(angle),
        r * 1.36, r * 1.36);
    }

    fill(ink);
    ellipse(x, y, r * 0.64, r * 0.64);
  }

  // Location determines the number of stitches
  void drawStitches(boolean textured) {
    int count = 4;
    color shade = ink;

    if (location.equals("University")) count = 1;
    else if (location.equals("Train")) count = 2;
    else if (location.equals("Shopping Mall")) count = 3;

    if (textured) shade = base;

    for (int i = 0; i < count; i++) {
      float across = 0.36 + i * 0.09;
      fabricLine(0.09, across, 0.135, across, shade, 0.8);
    }
  }
}
