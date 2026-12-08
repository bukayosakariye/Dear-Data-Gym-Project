import java.util.Collections;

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
int marginTop = 55;
int marginRight = 25;
int marginBottom = 65;

Table table;

// Separate list for each day of the week (0 = Mon ... 6 = Sun)
ArrayList<GymVisit>[] dailyVisits = new ArrayList[7];

class GymVisit implements Comparable<GymVisit> {
  float totalMinutes;
  String location;

  GymVisit(float mins, String loc) {
    totalMinutes = mins;
    location = loc;
  }

  // Sort ascending (earliest time on the left -> latest time on the right)
  public int compareTo(GymVisit other) {
    return Float.compare(this.totalMinutes, other.totalMinutes);
  }
}

void settings() {
  int h = int(displayHeight * 0.72); // Leaves plenty of room for taskbar/Dock & title bar
  int w = int(min(displayWidth * 0.90, h * 1.35)); // Fits width cleanly on any screen
  size(w, h);
  pixelDensity(displayDensity());
}


void setup() {
  for (int d = 0; d < 7; d++) {
    dailyVisits[d] = new ArrayList<GymVisit>();
  }

  table = loadTable("CC Dear Data.csv");
  if (table != null) {
    parseData();
  } else {
    println("ERROR: Could not find 'CC Dear Data.csv' in your sketch's 'data' folder.");
  }
  noLoop();
}

void parseData() {
  for (int d = 0; d < 7; d++) {
    dailyVisits[d].clear();
  }

  for (TableRow row : table.rows()) {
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
        float totalMinutes = hour * 60 + minute;
        dailyVisits[dayIndex].add(new GymVisit(totalMinutes, location));
      }
    }
  }

  // Sort each day's visits from earliest to latest
  for (int d = 0; d < 7; d++) {
    Collections.sort(dailyVisits[d]);
  }
}

void draw() {
  background(255);
  drawChart();
  drawBars();
  drawLegend();
}

void drawBars() {
  float chartW = width - marginLeft - marginRight;
  float chartH = height - marginTop - marginBottom;
  float colW = chartW / 7.0;
  float rowH = chartH / 48.0;
  float bottomY = marginTop + chartH;

  float colPadding = 6.0; // Breathing room on left/right edges of each day column
  float usableColW = colW - (colPadding * 2);

  for (int d = 0; d < 7; d++) {
    ArrayList<GymVisit> visits = dailyVisits[d];
    int count = visits.size();
    if (count == 0) continue;

    // Divide available column width equally among all bars on that day
    float gap = (count > 1) ? 2.0 : 0.0;
    float barW = (usableColW - gap * (count - 1)) / count;
    
    // Cap max width if a day only has 1 visit so it isn't overly wide
    if (barW > usableColW * 0.45) {
      barW = usableColW * 0.45;
    }

    // Center the group of bars inside the day column
    float totalGroupW = count * barW + (count - 1) * gap;
    float startX = marginLeft + d * colW + (colW - totalGroupW) / 2.0;

    for (int i = 0; i < count; i++) {
      GymVisit v = visits.get(i);
      float barH = (v.totalMinutes / 30.0) * rowH;
      float x = startX + i * (barW + gap);
      float y = bottomY - barH;

      fill(getGymColor(v.location));
      stroke(40);
      strokeWeight(0.8);
      rect(x, y, barW, barH);
    }
  }
}

color getGymColor(String loc) {
  String l = loc.toLowerCase();
  if (l.startsWith("greenwich")) return gymColors[0];
  if (l.startsWith("old kent"))  return gymColors[1];
  if (l.startsWith("waterloo"))  return gymColors[2];
  if (l.startsWith("lewisham"))  return gymColors[3];
  if (l.startsWith("angel"))     return gymColors[4];
  return color(150);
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

  stroke(190);
  line(marginLeft, marginTop + chartH, width - marginRight, marginTop + chartH);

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

  stroke(210);
  line(width - marginRight, marginTop, width - marginRight, marginTop + chartH);

  stroke(0);
  strokeWeight(1.5);
  line(marginLeft, marginTop, marginLeft, marginTop + chartH);
  line(marginLeft, marginTop + chartH, width - marginRight, marginTop + chartH);
}
