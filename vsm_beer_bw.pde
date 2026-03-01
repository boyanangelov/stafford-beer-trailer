// ============================================================
//  VIABLE SYSTEM MODEL  ·  Stafford Beer (1972)
//  Monochrome — black background, no labels
//  Processing 3.x
// ============================================================

// ---- Node geometry -----------------------------------------
final float NW  = 118, NH  = 40;
final float S1W =  92, S1H = 36;

// ---- Node positions ----------------------------------------
PVector posS5, posS4, posS3;
PVector[] posS1 = new PVector[3];

// ---- Animation state ---------------------------------------
float envT        = 0;
float scanAngle   = 0;
float algTimer    = 0;
boolean algActive = false;
int     algSrc    = 0;
float   algT      = 0;

// ---- Particles ---------------------------------------------
ArrayList<Particle> particles = new ArrayList<Particle>();


// ============================================================
void setup() {
  size(900, 700);
  smooth(8);
  frameRate(60);

  posS5    = new PVector(450,  72);
  posS4    = new PVector(450, 172);
  posS3    = new PVector(450, 288);
  posS1[0] = new PVector(170, 480);
  posS1[1] = new PVector(450, 480);
  posS1[2] = new PVector(730, 480);
}


// ============================================================
void draw() {
  background(0);

  drawEnvBorder();
  drawLocalEnvs();
  drawChannels();
  drawS2Coordination();
  drawS4Radar();
  drawNodes();
  updateAndDrawParticles();
  spawnParticles();
  drawAlgedonic();

  envT      += 0.003;
  scanAngle += 0.006;
  algTimer  += 1.0 / 60.0;

  if (!algActive && algTimer > 7 + random(5)) {
    algActive = true;
    algSrc    = (int) random(3);
    algT      = 0;
    algTimer  = 0;
  }
  if (algActive) {
    algT += 0.011;
    if (algT >= 1.0) algActive = false;
  }
}


// ============================================================
//  ENVIRONMENT BORDER
// ============================================================
void drawEnvBorder() {
  pushStyle();
  int   pts = 120;
  float cx  = 450, cy = 355;
  float rx  = 390, ry = 295;

  fill(255, 10);
  noStroke();
  beginShape();
  for (int i = 0; i <= pts; i++) {
    float a = TWO_PI * i / pts;
    float n = noise(cos(a) * 0.6 + 1.5, sin(a) * 0.6 + 1.5, envT);
    float r = 1 + 0.05 * (n - 0.5);
    curveVertex(cx + rx * r * cos(a), cy + ry * r * sin(a));
  }
  endShape(CLOSE);

  stroke(255, 55);
  strokeWeight(0.9);
  noFill();
  beginShape();
  for (int i = 0; i <= pts; i++) {
    float a = TWO_PI * i / pts;
    float n = noise(cos(a) * 0.6 + 1.5, sin(a) * 0.6 + 1.5, envT);
    float r = 1 + 0.05 * (n - 0.5);
    curveVertex(cx + rx * r * cos(a), cy + ry * r * sin(a));
  }
  endShape(CLOSE);

  popStyle();
}


// ============================================================
//  LOCAL ENVIRONMENTS
// ============================================================
void drawLocalEnvs() {
  pushStyle();
  noFill();
  strokeWeight(0.6);
  for (int i = 0; i < 3; i++) {
    PVector p = posS1[i];
    float pulse = 1 + 0.04 * sin(frameCount * 0.03 + i * TWO_PI / 3);
    stroke(255, 30);
    ellipse(p.x, p.y + 30, (S1W + 28) * pulse, 54 * pulse);
  }
  popStyle();
}


// ============================================================
//  S2 COORDINATION
// ============================================================
void drawS2Coordination() {
  pushStyle();
  stroke(255, 55);
  strokeWeight(0.7);
  noFill();
  float y = posS1[0].y - 40;

  for (int seg = 0; seg < 2; seg++) {
    float x1 = posS1[seg].x     + S1W * 0.5;
    float x2 = posS1[seg + 1].x - S1W * 0.5;
    beginShape();
    for (float x = x1; x <= x2; x += 2) {
      float t  = (x - x1) / (x2 - x1);
      float wy = y + 7 * sin(t * TWO_PI * 2.5 + frameCount * 0.05);
      vertex(x, wy);
    }
    endShape();
  }
  popStyle();
}


// ============================================================
//  CHANNELS
// ============================================================
void drawChannels() {
  // main vertical axis — brightest
  gradLine(posS5, posS4, 180, 145);
  gradLine(posS4, posS3, 145, 115);

  // S3 → S1 — medium
  for (int i = 0; i < 3; i++) {
    gradLine(posS3, posS1[i], 115, 85);
  }

}

// Monochrome gradient line: brightness fades from ba to bb
void gradLine(PVector a, PVector b, float ba, float bb) {
  pushStyle();
  strokeWeight(0.9);
  int steps = 30;
  for (int i = 0; i < steps; i++) {
    float t  = (float)  i      / steps;
    float t2 = (float)(i + 1)  / steps;
    float br = lerp(ba, bb, t);
    stroke(br, br, br, 110);
    line(lerp(a.x, b.x, t),  lerp(a.y, b.y, t),
         lerp(a.x, b.x, t2), lerp(a.y, b.y, t2));
  }
  popStyle();
}


void dashedLine(PVector a, PVector b, float dash, float gap) {
  float total = dist(a.x, a.y, b.x, b.y);
  float t = 0;
  while (t < total) {
    float t1 = t / total;
    float t2 = min((t + dash) / total, 1.0);
    line(lerp(a.x, b.x, t1), lerp(a.y, b.y, t1),
         lerp(a.x, b.x, t2), lerp(a.y, b.y, t2));
    t += dash + gap;
  }
}


// ============================================================
//  S4 RADAR
// ============================================================
void drawS4Radar() {
  PVector c   = new PVector(posS4.x, posS4.y);
  float   r   = 84;
  float   swp = PI / 5.5;

  pushStyle();
  noStroke();
  fill(255, 10);
  arc(c.x, c.y, r * 2, r * 2, scanAngle - swp,        scanAngle, PIE);
  fill(255, 20);
  arc(c.x, c.y, r * 2, r * 2, scanAngle - swp * 0.35, scanAngle, PIE);

  stroke(255, 140);
  strokeWeight(0.8);
  noFill();
  line(c.x, c.y, c.x + r * cos(scanAngle), c.y + r * sin(scanAngle));

  stroke(255, 18);
  strokeWeight(0.5);
  ellipse(c.x, c.y, r * 2, r * 2);

  popStyle();
}


// ============================================================
//  NODES  (brightness encodes system level: S5 brightest)
// ============================================================
void drawNodes() {
  drawNode(posS5,    NW,  NH,  255);   // policy — brightest
  drawNode(posS4,    NW,  NH,  210);   // intelligence
  drawNode(posS3,    NW,  NH,  170);   // control
  for (int i = 0; i < 3; i++) {
    drawNode(posS1[i], S1W, S1H, 130); // operations — dimmest
  }
}

void drawNode(PVector pos, float w, float h, float brightness) {
  pushStyle();
  rectMode(CENTER);
  noStroke();

  // outer glow
  for (int g = 5; g >= 1; g--) {
    fill(brightness, brightness, brightness, 9 * (6 - g));
    rect(pos.x, pos.y, w + g * 5, h + g * 5, 8);
  }

  // box body (near-black fill, white border)
  fill(brightness * 0.04, brightness * 0.04, brightness * 0.04, 230);
  stroke(brightness, brightness, brightness, 200);
  strokeWeight(1.1);
  rect(pos.x, pos.y, w, h, 5);

  popStyle();
}


// ============================================================
//  PARTICLE
// ============================================================
class Particle {
  PVector pos, vel;
  float   brightness, alpha, sz;

  Particle(PVector from, PVector to, float br) {
    pos        = from.copy();
    vel        = PVector.sub(to, from);
    vel.normalize();
    vel.mult(1.3 + random(1.3));
    brightness = br;
    alpha      = 170 + random(80);
    sz         = 2.0 + random(2.2);
  }

  void update()  { pos.add(vel); alpha -= 1.8; }
  boolean dead() { return alpha <= 0; }

  void display() {
    pushStyle();
    noStroke();
    fill(brightness, brightness, brightness, alpha);
    ellipse(pos.x, pos.y, sz, sz);
    fill(brightness, brightness, brightness, alpha * 0.2);
    ellipse(pos.x - vel.x * 2.5, pos.y - vel.y * 2.5, sz * 0.55, sz * 0.55);
    popStyle();
  }
}

void spawnParticles() {
  if (frameCount %  9 == 0) particles.add(new Particle(posS5, posS4, 240));
  if (frameCount % 18 == 0) particles.add(new Particle(posS4, posS5, 240));

  if (frameCount % 11 == 0) particles.add(new Particle(posS4, posS3, 200));
  if (frameCount % 22 == 0) particles.add(new Particle(posS3, posS4, 200));

  if (frameCount % 13 == 0) {
    for (int i = 0; i < 3; i++) {
      particles.add(new Particle(posS3, posS1[i], 165));
    }
  }

  if (frameCount % 17 == 0) {
    int src = (int) random(3);
    particles.add(new Particle(posS1[src], posS3, 165));
  }

  if (frameCount % 24 == 0) {
    int from = (int) random(3);
    int to   = (from == 1) ? (random(1) > 0.5 ? 0 : 2) : 1;
    particles.add(new Particle(posS1[from], posS1[to], 120));
  }
}

void updateAndDrawParticles() {
  ArrayList<Particle> dead = new ArrayList<Particle>();
  for (Particle p : particles) {
    p.update();
    if (p.dead()) { dead.add(p); continue; }
    p.display();
  }
  particles.removeAll(dead);
}


// ============================================================
//  ALGEDONIC SIGNAL  (pure white — most luminous element)
// ============================================================
void drawAlgedonic() {
  if (!algActive) return;

  PVector src = posS1[algSrc];
  PVector dst = posS5;

  float cx1 = src.x - 90, cy1 = src.y - 60;
  float cx2 = dst.x - 90, cy2 = dst.y + 60;

  pushStyle();

  // ghost path
  noFill();
  stroke(255, 40);
  strokeWeight(0.7);
  bezier(src.x, src.y, cx1, cy1, cx2, cy2, dst.x, dst.y);

  // traveling pulse — pure white, sharpest
  float bx = bezierPoint(src.x, cx1, cx2, dst.x, algT);
  float by = bezierPoint(src.y, cy1, cy2, dst.y, algT);

  noStroke();
  for (int g = 5; g >= 1; g--) {
    fill(255, 28 * (6 - g));
    ellipse(bx, by, g * 5.5, g * 5.5);
  }
  fill(255);
  ellipse(bx, by, 7, 7);

  // arrival flash
  if (algT > 0.87) {
    float fa = map(algT, 0.87, 1.0, 0, 180);
    fill(255, fa * 0.35);
    ellipse(dst.x, dst.y, 65, 65);
  }

  popStyle();
}
