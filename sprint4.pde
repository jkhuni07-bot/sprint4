int maxMoles = 8;

// 두더지 정보 배열
float[] moleX = new float[maxMoles];
float[] moleY = new float[maxMoles];
int[] moleType = new int[maxMoles];
boolean[] moleActive = new boolean[maxMoles];
int[] moleBirthTime = new int[maxMoles];

int moleSize = 60;
int score = 0;

// 종류별 점수
int[] moleScores = {1, 3, -1, -3};

// 종류별 색상
color[] moleColors = {
  color(139, 99, 66),    // +1 갈색
  color(80, 180, 80),    // +3 초록
  color(255, 170, 0),    // -1 주황
  color(220, 60, 60)     // -3 빨강
};

int lastSpawnTime = 0;
int spawnInterval = 1000;   // 1초마다 생성
int moleLifetime = 3000;    // 3초 후 사라짐

// 망치 애니메이션
boolean hammering = false;
int hammerStartTime = 0;
int hammerDuration = 180;

// 구멍 위치
float[] holeX = new float[maxMoles];
float[] holeY = new float[maxMoles];

// 게임 상태
boolean gameStarted = false;
boolean gameOver = false;

// 제한시간
int gameDuration = 30000;   // 30초
int gameStartTime = 0;

// 시작 버튼
int startBtnX = 300;
int startBtnY = 250;
int startBtnW = 200;
int startBtnH = 80;

// 다시 시작 버튼
int restartBtnX = 300;
int restartBtnY = 330;
int restartBtnW = 200;
int restartBtnH = 80;

void setup() {
  size(800, 600);
  textAlign(CENTER, CENTER);
  textSize(24);

  initHoles();

  for (int i = 0; i < maxMoles; i++) {
    moleActive[i] = false;
  }
}

void draw() {
  background(135, 206, 235);

  if (!gameStarted) {
    drawStartScreen();
  } else if (gameOver) {
    drawGameOverScreen();
  } else {
    drawGameScreen();
  }
}

void drawStartScreen() {
  background(135, 206, 235);

  fill(50, 80, 180);
  textSize(48);
  text("DUDEOJI JABGI", width/2, 130);

  fill(0);
  textSize(24);
  text("PRESS TO START GAME", width/2, 190);
  text("TIME: 30second", width/2, 225);

  // 버튼 hover 효과
  if (mouseX > startBtnX && mouseX < startBtnX + startBtnW &&
      mouseY > startBtnY && mouseY < startBtnY + startBtnH) {
    fill(255, 180, 80);
  } else {
    fill(255, 140, 0);
  }

  rect(startBtnX, startBtnY, startBtnW, startBtnH, 20);

  fill(255);
  textSize(30);
  text("GAME START", startBtnX + startBtnW/2, startBtnY + startBtnH/2);
}

void drawGameScreen() {
  background(135, 206, 235);

  drawGround();

  // 제한시간 체크
  int timeLeft = max(0, (gameDuration - (millis() - gameStartTime)) / 1000);

  if (millis() - gameStartTime >= gameDuration) {
    gameOver = true;
    return;
  }

  // 1초마다 새 두더지 생성
  if (millis() - lastSpawnTime >= spawnInterval) {
    addMole();
    lastSpawnTime = millis();
  }

  // 시간이 지나면 두더지 제거
  for (int i = 0; i < maxMoles; i++) {
    if (moleActive[i]) {
      if (millis() - moleBirthTime[i] >= moleLifetime) {
        moleActive[i] = false;
      }
    }
  }

  // 구멍
  drawHoles();

  // 두더지
  for (int i = 0; i < maxMoles; i++) {
    if (moleActive[i]) {
      drawMole(i);
    }
  }

  // UI
  fill(0);
  textSize(28);
  text("Score: " + score, 100, 40);
  text("Time: " + timeLeft, 700, 40);

  textSize(18);
  text("Brown:+1   Green:+3   Orange:-1   Red:-3", width / 2, 40);

  // 망치
  drawHammer(mouseX, mouseY);
}

void drawGameOverScreen() {
  background(50, 50, 80);

  fill(255);
  textSize(50);
  text("GAME OVER", width/2, 170);

  textSize(30);
  text("SCORE: " + score, width/2, 240);

  // 다시 시작 버튼
  if (mouseX > restartBtnX && mouseX < restartBtnX + restartBtnW &&
      mouseY > restartBtnY && mouseY < restartBtnY + restartBtnH) {
    fill(100, 220, 120);
  } else {
    fill(60, 180, 90);
  }

  rect(restartBtnX, restartBtnY, restartBtnW, restartBtnH, 20);

  fill(255);
  textSize(28);
  text("RESTART", restartBtnX + restartBtnW/2, restartBtnY + restartBtnH/2);
}

void initHoles() {
  int index = 0;

  for (int r = 0; r < 2; r++) {
    for (int c = 0; c < 4; c++) {
      holeX[index] = 140 + c * 170;
      holeY[index] = 310 + r * 130;
      moleX[index] = holeX[index];
      moleY[index] = holeY[index];
      index++;
    }
  }
}

void drawGround() {
  noStroke();
  fill(80, 150, 90);
  rect(0, height / 2 - 40, width, height / 2 + 40);
}

void drawHoles() {
  for (int i = 0; i < maxMoles; i++) {
    fill(70, 40, 20);
    noStroke();
    ellipse(holeX[i], holeY[i] + 25, 90, 35);
  }
}

void addMole() {
  int[] emptyIndices = new int[maxMoles];
  int count = 0;

  for (int i = 0; i < maxMoles; i++) {
    if (!moleActive[i]) {
      emptyIndices[count] = i;
      count++;
    }
  }

  if (count > 0) {
    int pick = emptyIndices[int(random(count))];
    moleType[pick] = int(random(4));
    moleBirthTime[pick] = millis();
    moleActive[pick] = true;
  }
}

void drawMole(int i) {
  float x = moleX[i];
  float y = moleY[i];
  color bodyColor = moleColors[moleType[i]];

  noStroke();
  fill(bodyColor);
  ellipse(x, y, moleSize, moleSize * 0.9);

  fill(bodyColor);
  ellipse(x, y - 10, moleSize * 0.85, moleSize * 0.7);

  fill(bodyColor);
  ellipse(x - 20, y + 10, 16, 16);
  ellipse(x + 20, y + 10, 16, 16);

  fill(255, 170, 180);
  ellipse(x, y, 16, 12);

  fill(0);
  ellipse(x - 10, y - 10, 5, 5);
  ellipse(x + 10, y - 10, 5, 5);

  fill(255);
  rectMode(CENTER);
  rect(x - 4, y + 10, 6, 10);
  rect(x + 4, y + 10, 6, 10);
  rectMode(CORNER);

  fill(0);
  textSize(16);
  String label = "";
  if (moleScores[moleType[i]] > 0) {
    label = "+" + moleScores[moleType[i]];
  } else {
    label = str(moleScores[moleType[i]]);
  }
  text(label, x, y - 55);
}

void drawHammer(float x, float y) {
  pushMatrix();
  translate(x, y);

  float angle = radians(20);

  if (hammering) {
    int elapsed = millis() - hammerStartTime;
    if (elapsed < hammerDuration) {
      float progress = map(elapsed, 0, hammerDuration, 0, 1);
      angle = radians(20 + sin(progress * PI) * 80);
    } else {
      hammering = false;
    }
  }

  rotate(angle);

  stroke(120, 70, 20);
  strokeWeight(10);
  line(0, 0, 0, 85);

  noStroke();
  fill(120);
  rectMode(CENTER);
  rect(0, -20, 50, 24, 6);
  fill(80);
  rect(12, -20, 16, 30, 4);
  rectMode(CORNER);

  popMatrix();
}

void mousePressed() {
  // 시작 버튼 클릭
  if (!gameStarted) {
    if (mouseX > startBtnX && mouseX < startBtnX + startBtnW &&
        mouseY > startBtnY && mouseY < startBtnY + startBtnH) {
      startGame();
    }
    return;
  }

  // 게임오버 후 다시 시작 버튼
  if (gameOver) {
    if (mouseX > restartBtnX && mouseX < restartBtnX + restartBtnW &&
        mouseY > restartBtnY && mouseY < restartBtnY + restartBtnH) {
      resetGame();
    }
    return;
  }

  // 게임 중 망치 휘두르기
  hammering = true;
  hammerStartTime = millis();

  // 클릭한 위치의 두더지 판정
  for (int i = 0; i < maxMoles; i++) {
    if (moleActive[i]) {
      float d = dist(mouseX, mouseY, moleX[i], moleY[i]);

      if (d < moleSize / 2) {
        score += moleScores[moleType[i]];
        moleActive[i] = false;
        return;
      }
    }
  }
}

void startGame() {
  gameStarted = true;
  gameOver = false;
  score = 0;
  gameStartTime = millis();
  lastSpawnTime = millis();

  for (int i = 0; i < maxMoles; i++) {
    moleActive[i] = false;
  }
}

void resetGame() {
  gameStarted = false;
  gameOver = false;
  score = 0;

  for (int i = 0; i < maxMoles; i++) {
    moleActive[i] = false;
  }
}
