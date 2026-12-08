Hijab[] hijabs = new Hijab[100];

color paper = color(239, 233, 218);

void setup() {
  size(600, 750);
  smooth(8);

  Table data = loadTable("Dear Data 100- Data Collection.csv", "header");
  int index = 0;

  for (int ribbon = 0; ribbon < 11; ribbon++) {
    int section_count = 9;
    if (ribbon == 10) section_count = 10;

    // add up the weights so each hijab gets a share of the ribbon
    float total = 0;
    for (int j = 0; j < section_count; j++) {
      total += length_weight(data.getRow(index + j), index + j);
    }

    float ribbon_from = get_ribbon_start(ribbon);
    float ribbon_to = get_ribbon_end(ribbon);
    float position = 0;

    for (int j = 0; j < section_count; j++) {
      TableRow row = data.getRow(index);

      float start = ribbon_from + (ribbon_to - ribbon_from) * position / total;
      position += length_weight(row, index);
      float end = ribbon_from + (ribbon_to - ribbon_from) * position / total;

      // small gap between hijabs, bigger when the location changes
      float gap = 0.0008;
      if (index == 0 || !row.getString(1).equals(data.getRow(index - 1).getString(1))) {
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
  scale(0.75);

  for (int i = 0; i < hijabs.length; i++) {
    hijabs[i].display();
  }
}

float get_ribbon_start(int ribbon) {
  return 0.05 + ribbon * 0.015;
}

float get_ribbon_end(int ribbon) {
  return 0.95 - ribbon * 0.02;
}

// mix two colours: amount 0 gives colour_a, amount 1 gives colour_b
color blend_colour(color colour_a, color colour_b, float amount) {
  float r = red(colour_a) + (red(colour_b) - red(colour_a)) * amount;
  float g = green(colour_a) + (green(colour_b) - green(colour_a)) * amount;
  float b = blue(colour_a) + (blue(colour_b) - blue(colour_a)) * amount;
  return color(r, g, b);
}

// the style decides how long each hijab is on the ribbon
float length_weight(TableRow row, int index) {
  String style = trim(row.getString("Style"));
  float weight = 0.70;

  if (style.equals("Draped")) weight = 1.18;
  if (style.equals("Wrapped")) weight = 0.94;

  // a little variety so the hijabs are not all the same length
  return weight * (0.95 + 0.05 * (index % 5));
}

// the curved path of each ribbon (t goes from 0 to 1)
PVector ribbon_centre(int ribbon, float t) {
  float x = 16 + ribbon * 57 + 335 * t;
  float y = 1050 - 980 * t;
  float curve = 500 * t * (1 - t);

  if (ribbon % 2 == 0) x = x + curve;
  else x = x - curve;

  return new PVector(x, y);
}

// Convert recorded colours into RGB colours
color fabric_colour(String name) {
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

// each object is one recorded hijab
class Hijab {
  int id, ribbon;
  String pattern, material, location;
  float start, end, fabric_width, fabric_length;
  color base, ink;
  boolean is_light;

  Hijab(TableRow row, int index, int ribbon_number, float start_pos, float end_pos) {
    id = index;
    ribbon = ribbon_number;
    start = start_pos;
    end = end_pos;

    pattern = trim(row.getString("Pattern"));
    material = trim(row.getString("Material"));
    location = trim(row.getString("Location"));
    base = fabric_colour(trim(row.getString("Colour")));

    // dark ink on light fabric, light ink on dark fabric
    is_light = max(red(base), green(base), blue(base)) > 157;
    if (is_light) ink = blend_colour(base, color(46, 32, 28), 0.83);
    else ink = blend_colour(base, color(244, 229, 201), 0.9);

    // width steps through 55, 70, 85, 100 from one ribbon to the next
    fabric_width = 55 + 15 * (ribbon % 4);
    if (material.equals("Jersey")) fabric_width *= 1.06;
    if (material.equals("Chiffon")) fabric_width *= 0.92;
    if (!pattern.equals("Plain")) fabric_width = max(fabric_width, 37);

    fabric_length = (end - start) * 980;
  }

  // a point on the fabric: along goes 0 to 1 down its length,
  // across goes 0 to 1 over its width
  PVector fabric_point(float along, float across) {
    float t = start + (end - start) * along;

    PVector centre = ribbon_centre(ribbon, t);
    PVector before = ribbon_centre(ribbon, t - 0.001);
    PVector after = ribbon_centre(ribbon, t + 0.001);

    // direction the ribbon is heading, scaled to length 1
    float dx = after.x - before.x;
    float dy = after.y - before.y;
    float d = dist(0, 0, dx, dy);
    dx = dx / d;
    dy = dy / d;

    // how much the fabric is flared out (makes it look folded)
    // abs(x % 1 - 0.5) * 2 is a zigzag that goes between 0 and 1
    float bend = 0.36 + 0.64 * abs((t * 3 + ribbon * 0.11) % 1 - 0.5) * 2;
    bend *= 0.96 - 0.27 * t;

    if (t > 0.7) {
      bend *= 0.24 + 0.76 * abs(((t - 0.7) * 3.5 + ribbon * 0.12) % 1 - 0.5) * 2;
    }
    if (ribbon % 3 != 1) {
      bend *= min(1, 0.10 + max(0, get_ribbon_end(ribbon) - t) * 13);
    }
    if (ribbon % 4 == 0) {
      bend *= min(1, 0.13 + max(0, t - get_ribbon_start(ribbon)) * 16);
    }

    float offset = (across - 0.5) * fabric_width * bend;

    return new PVector(centre.x - dy * offset, centre.y + dx * offset);
  }

  // fill the fabric shape between two positions along its length
  void draw_band(float from_along, float to_along, color shade) {
    noStroke();
    fill(shade);
    beginShape();

    for (int i = 0; i <= 12; i++) {
      PVector p = fabric_point(from_along + (to_along - from_along) * i / 12.0, 0);
      vertex(p.x, p.y);
    }
    for (int i = 12; i >= 0; i--) {
      PVector p = fabric_point(from_along + (to_along - from_along) * i / 12.0, 1);
      vertex(p.x, p.y);
    }

    endShape(CLOSE);
  }

  // a straight line across part of the fabric
  void fabric_line(float along_1, float across_1, float along_2, float across_2,
    color shade, float thickness) {
    PVector first = fabric_point(along_1, across_1);
    PVector second = fabric_point(along_2, across_2);

    stroke(shade);
    strokeWeight(thickness);
    line(first.x, first.y, second.x, second.y);
  }

  // work out the pattern and material, then draw it
  void display() {
    boolean plain = pattern.equals("Plain");
    boolean chiffon = plain && material.equals("Chiffon");
    boolean modal = plain && material.equals("Modal") && id % 3 != 0;

    // chiffon and modal have no solid fabric, only dots and lines
    if (pattern.equals("Ombre")) draw_ombre();
    else if (!chiffon && !modal) draw_band(0, 1, base);

    if (chiffon) draw_chiffon();
    else if (modal || pattern.equals("Striped")) draw_stripes(modal);
    else if (plain) draw_threads();
    else if (pattern.equals("Polka Dot")) draw_spots(false);
    else if (pattern.equals("Cheetah")) draw_spots(true);
    else if (pattern.equals("Floral")) draw_floral();

    draw_stitches(chiffon || modal);
  }

  // ombre fades from a darker to a lighter version of the colour
  void draw_ombre() {
    color dark = blend_colour(base, color(38, 28, 25), 0.23);
    color light = blend_colour(base, color(246, 233, 210), 0.73);

    for (int i = 0; i < 45; i++) {
      draw_band(i / 45.0, (i + 1) / 45.0, blend_colour(dark, light, i / 44.0));
    }
  }

  // chiffon is a grid of tiny dots with a few missing
  void draw_chiffon() {
    int rows = max(5, int(fabric_length / 4));
    int columns = max(4, int(fabric_width / 5));

    noStroke();
    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < columns; j++) {
        if ((i * 17 + j * 11 + id) % 5 != 0) {
          PVector p = fabric_point((i + 0.5) / rows, (j + 0.5) / columns);
          fill(blend_colour(base, paper, 0.15 + 0.15 * ((i + j) % 3)));
          ellipse(p.x, p.y, 1.38, 1.38);
        }
      }
    }
  }

  // striped fabric, and modal (which uses its own colour for the lines)
  void draw_stripes(boolean modal) {
    int count = max(9, int(fabric_length / 4.7));
    color shade = ink;
    if (modal) {
      count = max(9, int(fabric_length / 3.6));
      shade = base;
    }

    for (int i = 0; i < count; i++) {
      float along = (i + 0.5) / count;
      float thickness = 0.9;
      if (i % 3 == 0) thickness = 1.9;
      if (modal) thickness = 1.35;

      fabric_line(along, 0.04, min(0.995, along + 0.02), 0.96, shade, thickness);
    }
  }

  // plain fabric gets a few thin lines running along it
  void draw_threads() {
    int count = 6;
    if (material.equals("Jersey")) count = 8;

    noFill();
    stroke(blend_colour(base, paper, 0.15));
    strokeWeight(0.4);

    for (int i = 1; i < count; i++) {
      beginShape();
      for (int j = 0; j <= 36; j++) {
        PVector p = fabric_point(j / 36.0, i / float(count));
        vertex(p.x, p.y);
      }
      endShape();
    }
  }

  // polka dots (cheetah = false) or cheetah spots (cheetah = true)
  void draw_spots(boolean cheetah) {
    int rows = max(4, int(fabric_length / 11));
    int columns = max(3, int(fabric_width / 12));
    if (cheetah) {
      rows = max(4, int(fabric_length / 13));
      columns = max(3, int(fabric_width / 13));
    }

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < columns; j++) {
        float along = (i + 0.55) / rows;
        float across = (j + 0.55 + (i % 2) * 0.10) / columns;
        PVector p = fabric_point(along, across);

        if (!cheetah) {
          noStroke();
          fill(ink);
          ellipse(p.x, p.y, 4.1, 4.1);
        } else {
          // tan spot with a dark outline, three different sizes
          float r = 2.5 + 0.5 * ((i + j) % 3);
          fill(blend_colour(base, color(148, 98, 51), 0.55));
          stroke(43, 31, 25);
          strokeWeight(1.25);
          ellipse(p.x, p.y, r * 2, r * 1.55);
        }
      }
    }
  }

  // floral fabric is a grid of little flower sprigs
  void draw_floral() {
    int rows = max(2, int(fabric_length / 25));
    int columns = max(1, int(fabric_width / 27));

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < columns; j++) {
        PVector p = fabric_point((i + 0.55) / rows, (j + 0.5) / columns);

        // fixed angle, tilted the other way every second row
        float angle = -0.9;
        if (i % 2 == 0) angle = -1.5;

        pushMatrix();
        translate(p.x, p.y);
        rotate(angle);
        draw_flower();
        popMatrix();
      }
    }
  }

  
  void draw_flower() {
    color petal = blend_colour(base, color(237, 195, 180), 0.85);
    color leaf = blend_colour(base, color(169, 181, 115), 0.8);
    if (is_light) {
      petal = blend_colour(base, color(145, 64, 83), 0.77);
      leaf = blend_colour(base, color(78, 100, 55), 0.7);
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

    draw_flower(2, -2, 3, petal);
    draw_flower(-5, 3, 2.1, petal);
    draw_flower(8, -4, 1.7, petal);
  }

  // five round petals around a centre dot
  void draw_flower(float x, float y, float r, color petal) {
    noStroke();

    // where each of the five petals sits around the centre
    float[] petal_x = {1, 0.31, -0.81, -0.81, 0.31};
    float[] petal_y = {0, 0.95, 0.59, -0.59, -0.95};

    for (int i = 0; i < 5; i++) {
      // every other petal is paler
      if (i % 2 == 0) fill(blend_colour(petal, paper, 0.28));
      else fill(petal);

      ellipse(x + r * petal_x[i], y + r * petal_y[i], r * 1.36, r * 1.36);
    }

    fill(ink);
    ellipse(x, y, r * 0.64, r * 0.64);
  }

  // where it was worn decides how many stitches it has
  void draw_stitches(boolean textured) {
    int count = 4;
    if (location.equals("University")) count = 1;
    if (location.equals("Train")) count = 2;
    if (location.equals("Shopping Mall")) count = 3;

    color shade = ink;
    if (textured) shade = base;

    for (int i = 0; i < count; i++) {
      float across = 0.36 + i * 0.09;
      fabric_line(0.09, across, 0.135, across, shade, 0.8);
    }
  }
}
