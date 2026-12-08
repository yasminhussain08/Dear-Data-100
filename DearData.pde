Hijab[] hijabs = new Hijab[100];

color paper = color(239, 233, 218);
float view_scale = 0.75;
int ribbon_count = 11;
int hijabs_per_ribbon = 9;

float ribbon_start_pos = 0.05;
float ribbon_end_pos = 0.95;
float ribbon_width = 70;

void settings() {
  size(int(800 * view_scale), int(1000 * view_scale));
  smooth(8);
}
void setup() {
  Table data = loadTable("Dear Data 100- Data Collection.csv", "header");
  int index = 0;

  for (int ribbon = 0; ribbon < ribbon_count; ribbon++) {
    int section_count = hijabs_per_ribbon;

    // the last ribbon holds the one extra hijab
    if (ribbon == ribbon_count - 1) {
      section_count = 10;
    }

    float total = 0;

    for (int j = 0; j < section_count; j++) {
      total += length_weight(data.getRow(index + j), index + j);
    }

    float position = 0;
    float ribbon_from = get_ribbon_start(ribbon);
    float ribbon_to = get_ribbon_end(ribbon);

    for (int j = 0; j < section_count; j++) {
      TableRow row = data.getRow(index);

      float start = ribbon_from + (ribbon_to - ribbon_from) * (position / total);

      position += length_weight(row, index);

      float end = ribbon_from + (ribbon_to - ribbon_from) * (position / total);

      float gap = 0.0008;

      // bigger gap when the location changes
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
  scale(view_scale);

  for (Hijab hijab : hijabs) {
    hijab.display();
  }
}

float get_ribbon_start(int ribbon) {
  return ribbon_start_pos + ribbon * 0.015;
}

float get_ribbon_end(int ribbon) {
  return ribbon_end_pos - ribbon * 0.02;
}

// Mix two colours: amount 0 gives colour_a, amount 1 gives colour_b
color blend_colour(color colour_a, color colour_b, float amount) {
  float r = red(colour_a) + (red(colour_b) - red(colour_a)) * amount;
  float g = green(colour_a) + (green(colour_b) - green(colour_a)) * amount;
  float b = blue(colour_a) + (blue(colour_b) - blue(colour_a)) * amount;
  return color(r, g, b);
}

// Style determines the length of each fabric section
float length_weight(TableRow row, int index) {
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
PVector ribbon_centre(int ribbon, float t) {
  float start_x = 16 + ribbon * 57;
  float curve = 500 * t * (1 - t);

  float x = start_x + 335 * t;
  float y = 1050 - 980 * t;

  if (ribbon % 2 == 0) {
    x = x + curve;
  } else {
    x = x - curve;
  }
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

// Each object represents one recorded hijab
class Hijab {
  int id, ribbon;
  String pattern, material, location;
  float start, end, fabric_width, fabric_length;
  color base, ink;

  Hijab(TableRow row, int index, int ribbon_number, float start_pos, float end_pos) {
    id = index;
    ribbon = ribbon_number;
    start = start_pos;
    end = end_pos;

    pattern = trim(row.getString("Pattern"));
    material = trim(row.getString("Material"));
    location = trim(row.getString("Location"));
    base = fabric_colour(trim(row.getString("Colour")));

    // fix a typo in the data
    if (material.equals("Chiffom")) {
      material = "Chiffon";
    }

    // dark ink on light fabric, light ink on dark fabric
    if (is_light_fabric()) {
      ink = blend_colour(base, color(46, 32, 28), 0.83);
    } else {
      ink = blend_colour(base, color(244, 229, 201), 0.9);
    }

    fabric_width = ribbon_width + 30 * sin(ribbon);

    if (material.equals("Jersey")) fabric_width *= 1.06;
    if (material.equals("Chiffon")) fabric_width *= 0.92;
    if (!pattern.equals("Plain")) fabric_width = max(fabric_width, 37);

    fabric_length = (end - start) * 980;
  }

  boolean is_light_fabric() {
    return max(red(base), max(green(base), blue(base))) > 157;
  }

  // Calculate a position along and across the fabric
  PVector fabric_point(float along, float across) {
    float t = start + (end - start) * along;
    PVector centre = ribbon_centre(ribbon, t);

    PVector direction = PVector.sub(
      ribbon_centre(ribbon, t + 0.001),
      ribbon_centre(ribbon, t - 0.001)
    );

    direction.normalize();

    float bend = 0.36 + 0.64 * abs(cos(t * 9.4 + ribbon * 0.69));
    bend *= 0.96 - 0.27 * t;

    if (t > 0.7) {
      bend *= 0.24 + 0.76 * abs(cos((t - 0.7) * 11 + ribbon * 0.75));
    }

    if (ribbon % 3 != 1) {
      bend *= min(1, 0.10 + max(0, get_ribbon_end(ribbon) - t) * 13);
    }

    if (ribbon % 4 == 0) {
      bend *= min(1, 0.13 + max(0, t - get_ribbon_start(ribbon)) * 16);
    }

    if (material.equals("Chiffon") && id % 3 == 0) {
      bend *= 0.75 + 0.25 * sin(PI * along);
    }

    float offset = (across - 0.5) * fabric_width * bend;

    return new PVector(
      centre.x - direction.y * offset,
      centre.y + direction.x * offset
    );
  }

  void fabric_vertex(float along, float across) {
    PVector point = fabric_point(along, across);
    vertex(point.x, point.y);
  }

  // Draw the fabric shape between two positions along the ribbon
  void draw_band(float from_along, float to_along, color shade) {
    noStroke();
    fill(shade);
    beginShape();

    for (int i = 0; i <= 12; i++) {
      fabric_vertex(from_along + (to_along - from_along) * i / 12.0, 0);
    }

    for (int i = 12; i >= 0; i--) {
      fabric_vertex(from_along + (to_along - from_along) * i / 12.0, 1);
    }

    endShape(CLOSE);
  }

  void fabric_line(float along_1, float across_1, float along_2, float across_2,
    color shade, float thickness) {

    PVector first = fabric_point(along_1, across_1);
    PVector second = fabric_point(along_2, across_2);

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
      draw_ombre();
    } else if (!chiffon && !modal) {
      draw_band(0, 1, base);
    }

    if (chiffon) {
      draw_chiffon();
    } else if (modal || pattern.equals("Striped")) {
      draw_stripes(modal);
    } else if (plain) {
      draw_threads();
    } else if (pattern.equals("Polka Dot")) {
      draw_spots(false);
    } else if (pattern.equals("Cheetah")) {
      draw_spots(true);
    } else if (pattern.equals("Floral")) {
      draw_floral();
    }

    draw_stitches(chiffon || modal);
  }

  void draw_ombre() {
    color dark = blend_colour(base, color(38, 28, 25), 0.23);
    color light = blend_colour(base, color(246, 233, 210), 0.73);

    for (int i = 0; i < 45; i++) {
      color shade = blend_colour(dark, light, i / 44.0);
      draw_band(i / 45.0, (i + 1) / 45.0, shade);
    }
  }

  void draw_chiffon() {
    int rows = max(5, int(fabric_length / 4));
    int columns = max(4, int(fabric_width / 5));

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < columns; j++) {
        if ((i * 17 + j * 11 + id) % 5 != 0) {
          PVector p = fabric_point((i + 0.5) / rows, (j + 0.5) / columns);

          noStroke();
          fill(blend_colour(base, paper, 0.15 + 0.15 * ((i + j) % 3)));
          ellipse(p.x, p.y, 1.38, 1.38);
        }
      }
    }
  }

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

      fabric_line(along, 0.04, min(0.995, along + 0.02),
        0.96, shade, thickness);
    }
  }

  void draw_threads() {
    int count = 6;

    if (material.equals("Jersey")) count = 8;

    for (int i = 1; i < count; i++) {
      noFill();
      stroke(blend_colour(base, paper, 0.15));
      strokeWeight(0.4);
      beginShape();

      for (int j = 0; j <= 36; j++) {
        fabric_vertex(j / 36.0, i / (float) count);
      }

      endShape();
    }
  }

  // Draw polka dots or cheetah print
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

        noStroke();
        fill(ink);

        if (!cheetah) {
          ellipse(p.x, p.y, 4.1, 4.1);
        } else {
          pushMatrix();
          translate(p.x, p.y);
          rotate(i * 2.3 + j * 0.7);

          float r = 2.9 + 0.65 * sin(i * 3.3 + j * 1.1);
          fill(blend_colour(base, color(148, 98, 51), 0.55));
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

  void draw_floral() {
    int rows = max(2, int(fabric_length / 25));
    int columns = max(1, int(fabric_width / 27));

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < columns; j++) {
        float along = (i + 0.55) / rows;
        float across = (j + 0.5) / columns;
        PVector p = fabric_point(along, across);

        PVector direction = PVector.sub(
          fabric_point(min(1, along + 0.01), across),
          fabric_point(max(0, along - 0.01), across)
        );

        float angle = direction.heading();

        if (i % 2 == 0) angle += 0.3;
        else angle -= 0.3;

        pushMatrix();
        translate(p.x, p.y);
        rotate(angle);
        draw_sprig();
        popMatrix();
      }
    }
  }

  void draw_sprig() {
    color petal = blend_colour(base, color(237, 195, 180), 0.85);
    color leaf = blend_colour(base, color(169, 181, 115), 0.8);

    if (is_light_fabric()) {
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

  void draw_flower(float x, float y, float r, color petal) {
    noStroke();

    for (int i = 0; i < 5; i++) {
      float angle = i * TWO_PI / 5;

      fill(petal);

      if (i % 2 == 0) fill(blend_colour(petal, paper, 0.28));

      ellipse(x + r * cos(angle), y + r * sin(angle),
        r * 1.36, r * 1.36);
    }

    fill(ink);
    ellipse(x, y, r * 0.64, r * 0.64);
  }

  // Location determines the number of stitches
  void draw_stitches(boolean textured) {
    int count = 4;
    color shade = ink;

    if (location.equals("University")) count = 1;
    else if (location.equals("Train")) count = 2;
    else if (location.equals("Shopping Mall")) count = 3;

    if (textured) shade = base;

    for (int i = 0; i < count; i++) {
      float across = 0.36 + i * 0.09;
      fabric_line(0.09, across, 0.135, across, shade, 0.8);
    }
  }
}
