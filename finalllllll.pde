String[] days = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"};
String[] gymNames = {"Greenwich", "Old Kent Road", "Waterloo", "Lewisham", "Angel"};
color[] gymColors = {
  color(66, 135, 245),   // Greenwich - Blue
  color(245, 110, 66),   // Old Kent Road - Coral
  color(52, 184, 128),   // Waterloo - Green
  color(156, 98, 224),   // Lewisham - Purple
  color(245, 188, 56)    // Angel - Gold
};

int marginLeft = 90;
int marginTop = 65;
int marginRight = 25;
int marginBottom = 65;

Table table;

// ============================================================================
// INSTANCES OF MY CLASS (ARRAY OF OBJECTS):
// Creating an array to store up to 200 GymVisit objects loaded from the CSV
// ============================================================================
GymVisit[] visits = new GymVisit[200];
int totalValidItems = 0;

// ============================================================================
// NEW CLASS DEFINITION:
// Custom class 'GymVisit' that stores and draws each gym visit as an object
// ============================================================================
class GymVisit {
  int dayIndex;
  int hour;
  int minute;
  float totalMinutes;
  String location;
  color barColor;
  float x;
  float y;
  float w;
  float h;

  // SCAMPER - COMBINE:
  // Combines 3 separate data variables (Day, Time, and Gym Location)
  // into a single object instance so one bar communicates everything at once.
  GymVisit(int d, int hr, int min, String loc) {
    dayIndex = d;
    hour = hr;
    minute = min;
    totalMinutes = hr * 60 + min;
    location = loc;
    barColor = assignGymColor(loc);
  }

  // SCAMPER - SUBSTITUTE:
  // Substitutes repetitive text labels on the chart with a 5-color visual palette,
  // making each gym location instantly recognizable at a glance.
  color assignGymColor(String loc) {
    String l = loc.toLowerCase();
    if (l.startsWith("greenwich")) {
      return gymColors[0];
    } else if (l.startsWith("old kent")) {
      return gymColors[1];
    } else if (l.startsWith("waterloo")) {
      return gymColors[2];
    } else if (l.startsWith("lewisham")) {
      return gymColors[3];
    } else if (l.startsWith("angel")) {
      return gymColors[4];
    } else {
      return color(150);
    }
  }

  void setBounds(float posX, float posY, float barW, float barH) {
    x = posX;
    y = posY;
    w = barW;
    h = barH;
  }

  // Method inside the class to draw each object instance
  void display() {
    if (isHovered() == true) {
      fill(lerpColor(barColor, color(255), 0.25));
      stroke(0);
      strokeWeight(1.8);
    } else {
      fill(barColor);
      stroke(40);
      strokeWeight(0.8);
    }
    rect(x, y, w, h);
  }

  boolean isHovered() {
    if (mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h) {
      return true;
    } else {
      return false;
    }
  }

  String getLabel() {
    return days[dayIndex] + " " + nf(hour, 2) + ":" + nf(minute, 2) + " - " + location;
  }
}

void settings() {
  int h = int(displayHeight * 0.72);
  int w = int(min(displayWidth * 0.90, h * 1.35));
  size(w, h);
  pixelDensity(displayDensity());
}

void setup() {
  table = loadTable("CC Dear Data.csv");
  if (table != null) {
    parseData();
    layoutBars();
  } else {
    println("ERROR: Could not find 'CC Dear Data.csv' in your sketch's 'data' folder.");
  }
}

void parseData() {
  totalValidItems = 0;

  for (int r = 0; r < table.getRowCount(); r++) {
    TableRow row = table.getRow(r);
    if (row.getColumnCount() < 3) continue;

    String rawLoc  = row.getString(0);
    String rawTime = row.getString(1);
    String rawDay  = row.getString(2);

    if (rawLoc == null || rawTime == null || rawDay == null) continue;

    String location = trim(rawLoc);
    String timeStr  = trim(rawTime);
    String dayStr   = trim(rawDay);

    int dayIndex = -1;
    for (int d = 0; d < days.length; d++) {
      if (dayStr.toLowerCase().startsWith(days[d].toLowerCase())) {
        dayIndex = d;
        break;
      }
    }

    String[] timeParts = split(timeStr, ':');
    if (dayIndex != -1 && timeParts != null && timeParts.length >= 2) {
      int hour = int(trim(timeParts[0]));
      int minute = int(trim(timeParts[1]));

      if (hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59) {
        // ====================================================================
        // USING AN INSTANCE OF MY CLASS:
        // Creating a 'new GymVisit' object and saving it into my visits array
        // ====================================================================
        visits[totalValidItems] = new GymVisit(dayIndex, hour, minute, location);
        totalValidItems = totalValidItems + 1;
      }
    }
  }

  // SCAMPER - ADAPT:
  // Adapts a standard total-count bar chart into a chronological daily timeline
  // by sorting visits from earliest to latest within each day column.
  for (int i = 0; i < totalValidItems - 1; i++) {
    for (int j = 0; j < totalValidItems - i - 1; j++) {
      if (visits[j].totalMinutes > visits[j + 1].totalMinutes) {
        GymVisit temp = visits[j];
        visits[j] = visits[j + 1];
        visits[j + 1] = temp;
      }
    }
  }
  println("Loaded " + totalValidItems + " valid gym visits.");
}

void layoutBars() {
  float chartW = width - marginLeft - marginRight;
  float chartH = height - marginTop - marginBottom;
  float colW = chartW / 7.0;
  float rowH = chartH / 48.0;
  float bottomY = marginTop + chartH;

  float colPadding = 6.0;
  float usableColW = colW - (colPadding * 2);

  for (int d = 0; d < 7; d++) {
    int count = 0;
    for (int i = 0; i < totalValidItems; i++) {
      if (visits[i].dayIndex == d) {
        count = count + 1;
      }
    }
    if (count == 0) continue;

    // SCAMPER - MODIFY:
    // Modifies bar width dynamically based on how many visits occurred that day,
    // making bars skinnier on busy days so they stand side-by-side without overlapping.
    float gap = 0.0;
    if (count > 1) {
      gap = 2.0;
    }
    float barW = (usableColW - gap * (count - 1)) / count;
    if (barW > usableColW * 0.45) {
      barW = usableColW * 0.45;
    }

    float totalGroupW = count * barW + (count - 1) * gap;
    float startX = marginLeft + d * colW + (colW - totalGroupW) / 2.0;

    int barIndex = 0;
    for (int i = 0; i < totalValidItems; i++) {
      if (visits[i].dayIndex == d) {
        float barH = (visits[i].totalMinutes / 30.0) * rowH;
        float x = startX + barIndex * (barW + gap);
        float y = bottomY - barH;
        
        // Calling method on the GymVisit object instance
        visits[i].setBounds(x, y, barW, barH);
        barIndex = barIndex + 1;
      }
    }
  }
}

void draw() {
  background(255);
  drawTitle();
  drawChart();

  GymVisit hoveredVisit = null;

  // ==========================================================================
  // USING INSTANCES OF MY CLASS:
  // Looping through every GymVisit object instance and telling it to display
  // ==========================================================================
  for (int i = 0; i < totalValidItems; i++) {
    visits[i].display();
    if (visits[i].isHovered() == true) {
      hoveredVisit = visits[i];
    }
  }

  drawLegend();

  if (hoveredVisit != null) {
    drawTooltip(hoveredVisit);
  }
}

// SCAMPER - PUT TO ANOTHER USE:
// Repurposes a traditional statistical bar chart layout as a personal
// fitness habit tracker to reveal weekly gym routine patterns.
void drawTitle() {
  PFont titleFont = createFont("Arial Bold", 16, true);
  textFont(titleFont);
  textAlign(LEFT, TOP);
  fill(20);
  text("Dear Data 100: Gym Visits by Day, Time & Location (" + totalValidItems + " items)", marginLeft, 12);
}

// SCAMPER - ELIMINATE:
// Eliminates visual clutter by removing crowded text labels from every bar,
// revealing exact timestamps and gym names only when hovering over a bar.
void drawTooltip(GymVisit v) {
  PFont tipFont = createFont("Arial Bold", 13, true);
  textFont(tipFont);
  String label = v.getLabel();
  float padding = 8;
  float boxW = textWidth(label) + padding * 2;
  float boxH = 26;

  float tipX = constrain(mouseX + 12, marginLeft, width - marginRight - boxW);
  float tipY = constrain(mouseY - 30, marginTop, height - marginBottom - boxH);

  fill(25, 25, 30, 235);
  noStroke();
  rect(tipX, tipY, boxW, boxH, 5);

  fill(255);
  textAlign(LEFT, CENTER);
  text(label, tipX + padding, tipY + boxH / 2);
}

void drawLegend() {
  float legendY = height - 25;
  float totalW = width - marginLeft - marginRight;
  float itemW = totalW / gymNames.length;

  PFont legendFont = createFont("Arial Bold", 13, true);
  textFont(legendFont);
  textAlign(LEFT, CENTER);

  for (int i = 0; i < gymNames.length; i++) {
    float x = marginLeft + i * itemW + 10;
    fill(gymColors[i]);
    stroke(30);
    strokeWeight(1);
    rect(x, legendY - 7, 14, 14, 3);

    fill(20);
    noStroke();
    text(gymNames[i], x + 20, legendY);
  }
}

void drawChart() {
  float chartW = width - marginLeft - marginRight;
  float chartH = height - marginTop - marginBottom;
  float colW = chartW / 7.0;
  float rowH = chartH / 48.0;

  PFont cleanFont = createFont("Arial", 16, true);
  textFont(cleanFont);

  float timeFontSize = min(13, rowH * 0.85);
  textSize(timeFontSize);
  textAlign(RIGHT, CENTER);

  for (int i = 0; i < 48; i++) {
    float y = marginTop + i * rowH;

    // SCAMPER - REVERSE:
    // Reverses standard top-to-bottom reading order (47 - i) so time rises
    // upward from 00:00 at the bottom baseline to 23:30 at the top.
    int reversedIndex = 47 - i;
    int hour = reversedIndex / 2;
    int minute = (reversedIndex % 2) * 30;

    if (minute == 0) {
      stroke(190);
    } else {
      stroke(230);
    }
    strokeWeight(1);
    line(marginLeft, y, width - marginRight, y);

    fill(20);
    text(nf(hour, 2) + ":" + nf(minute, 2), marginLeft - 10, y);
  }

   // Set up font for the day-of-the-week column headers
  PFont boldFont = createFont("Arial Bold", 16, true);
  textFont(boldFont);
  textAlign(CENTER, BOTTOM);

  // Draw vertical grid lines and Mon-Sun labels above each column
  for (int d = 0; d < 7; d++) {
    float x = marginLeft + d * colW;

    stroke(210);
    line(x, marginTop, x, marginTop + chartH);

    fill(0);
    text(days[d], x + colW / 2, marginTop - 6);
  }

  // Draw the right-side border line to close off Sunday's column
  stroke(210);
  line(width - marginRight, marginTop, width - marginRight, marginTop + chartH);

  // Draw thicker black lines for the main Y-axis (time) and X-axis (00:00 baseline)
  stroke(0);
  strokeWeight(1.5);
  line(marginLeft, marginTop, marginLeft, marginTop + chartH);
  line(marginLeft, marginTop + chartH, width - marginRight, marginTop + chartH);
}
