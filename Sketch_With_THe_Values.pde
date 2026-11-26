String[] days = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"};
int marginLeft = 90;
int marginTop = 55;
int marginRight = 25;
int marginBottom = 25;

void settings() {
  int h = int(displayHeight * 0.85);
  int w = int(h * 1.15);
  size(w, h);
  pixelDensity(displayDensity()); // Makes text ultra-crisp on high-DPI screens
}

void setup() {
  noLoop(); 
}

void draw() {
  background(255);
  drawChart();
}

void drawChart() {
  float chartW = width - marginLeft - marginRight;
  float chartH = height - marginTop - marginBottom;
  float colW = chartW / 7.0;
  float rowH = chartH / 48.0;

  PFont cleanFont = createFont("Arial", 16, true);
  textFont(cleanFont);

  // Horizontal grid lines + reversed time labels (23:30 at top -> 00:00 at bottom)
  float timeFontSize = min(13, rowH * 0.85);
  textSize(timeFontSize);
  textAlign(RIGHT, CENTER);
  
  for (int i = 0; i < 48; i++) {
    float y = marginTop + i * rowH;
    
    int reversedIndex = 47 - i;
    int hour = reversedIndex / 2;
    int minute = (reversedIndex % 2) * 30;
    
    if (minute == 0) {
      stroke(190);
    } else {
      stroke(230);
    }
    line(marginLeft, y, width - marginRight, y);

    fill(20);
    text(nf(hour, 2) + ":" + nf(minute, 2), marginLeft - 10, y);
  }

  // Bottom line
  stroke(190);
  line(marginLeft, marginTop + chartH, width - marginRight, marginTop + chartH);

  // Vertical lines + day labels
  PFont boldFont = createFont("Arial Bold", 18, true);
  textFont(boldFont);
  textSize(17);
  textAlign(CENTER, BOTTOM);
  
  for (int d = 0; d < 7; d++) {
    float x = marginLeft + d * colW;
    stroke(210);
    line(x, marginTop, x, marginTop + chartH);
    
    fill(0);
    text(days[d], x + colW / 2, marginTop - 10);
  }

  // Right edge
  stroke(210);
  line(width - marginRight, marginTop, width - marginRight, marginTop + chartH);

  // Axes
  stroke(0);
  strokeWeight(1.5);
  line(marginLeft, marginTop, marginLeft, marginTop + chartH);
  line(marginLeft, marginTop + chartH, width - marginRight, marginTop + chartH);
}
