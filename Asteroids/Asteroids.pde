///////////////
// ASTEROIDS //
///////////////

float vectSpeedShip;
float vectAccelShip;
float shipX;
float shipY;
float shipAngle;
float shipVx ;
float shipVy ;
float shipAx ;
float shipAy ;
float vitesse;
boolean thrustActif = false;
boolean shipLturn = false;
boolean shipRturn = false;

final int NB_MISSILES = 5;

boolean[] missileActif = new boolean[NB_MISSILES];
float[] missileX = new float[NB_MISSILES];
float[] missileY = new float[NB_MISSILES];
float[] missileVx = new float[NB_MISSILES];
float[] missileVy = new float[NB_MISSILES];
float[] missileAngle = new float[NB_MISSILES];

final int NB_ASTEROIDS = 5;

float[] asteroidX = new float[NB_ASTEROIDS];
float[] asteroidY = new float[NB_ASTEROIDS];
float[] asteroidSize = new float[NB_ASTEROIDS];
float[] asteroidVx = new float[NB_ASTEROIDS];
float[] asteroidVy = new float[NB_ASTEROIDS];

int compteur;
float old_secondes, secondes;
float scoreP = 0;

boolean gameOver = false;
boolean init = true;
PFont courier;
PFont AnakinmonoRegular;


import processing.sound.*;

SoundFile bangLarge;
SoundFile bangSmall;
SoundFile fire;
SoundFile thrust;
SoundFile TP;

void setup() {
  size(800, 800);
  background(0, 0, 0);
  courier = createFont("courier", 20);
  AnakinmonoRegular = createFont("AnakinmonoRegular.ttf", 20);
  compteur = 0;
  secondes = old_secondes = 0;
  bangLarge = new SoundFile(this, "bangLarge.wav");
  bangSmall = new SoundFile(this, "bangSmall.wav");
  fire = new SoundFile(this, "fire.wav");
  thrust = new SoundFile(this, "thrust.wav");
  TP = new SoundFile(this, "TP.wav");
  initGame();
}

void initGame() {
  initShip();
  initAsteroids();
  for (int i = 0; i < NB_MISSILES; i++) {
    missileActif[i] = false;
  }
}

void draw() {
  background(0);
  if (init) {
    displayInitScreen();
    return;
  }
  if (gameOver) {
    displayGameOverScreen();
    return;
  }
  moveShip();

  if (shipLturn) {
    shipAngle -= radians(5);
  }
  if (shipRturn) {
    shipAngle += radians(5);
  }
  moveAsteroids();
  displayAsteroids();
  displayBullets();
  displayShip();
  moveBullets();
  displayScore();

  checkMissileAsteroidCollisions();

  if (checkShipAsteroidCollision()) {
    bangLarge.play();
    gameOver = true;
  }

  displayChrono();
}

void initShip() {
  shipX = width / 2.0;
  shipY = height / 2.0;
  shipAngle = 0;
  shipVx = 0;
  shipVy = 0;
}

void moveShip() {
  if (thrustActif) {
    shipAx = 0.25 * cos(shipAngle + HALF_PI);
    shipAy = 0.25 * sin(shipAngle + HALF_PI);
  } else {
    shipAx = 0;
    shipAy = 0;
  }

  shipVx += shipAx;
  shipVy += shipAy;

  if (!thrustActif) {
    shipVx *= 0.98;
    shipVy *= 0.98;
  }

  shipX += shipVx;
  shipY += shipVy;

  if (shipX > width)  shipX -= width;
  if (shipX < 0)      shipX += width;
  if (shipY > height) shipY -= height;
  if (shipY < 0)      shipY += height;
}

void initAsteroids() {
  for (int i = 0; i < NB_ASTEROIDS; i++) {
    createAsteroid(i);
  }
}


void createAsteroid(int i) {
  asteroidSize[i] = random(30, 90);
  float marge = 50; 

  int bord = int(random(4));

  if (bord == 0) {
    asteroidX[i] = random(0, width);
    asteroidY[i] = random(0, marge);
  } else if (bord == 1) {
    asteroidX[i] = random(0, width);
    asteroidY[i] = random(height - marge, height);
  } else if (bord == 2) {
    asteroidX[i] = random(0, marge);
    asteroidY[i] = random(0, height);
  } else {
    asteroidX[i] = random(width - marge, width);
    asteroidY[i] = random(0, height);
  }
  float a = random(0, TWO_PI);
  float v = 3;
  asteroidVx[i] = v * cos(a);
  asteroidVy[i] = v * sin(a);
}


void moveAsteroids() {
  for (int i = 0; i < NB_ASTEROIDS; i++) {
    asteroidX[i] += asteroidVx[i];
    asteroidY[i] += asteroidVy[i];

    if (asteroidX[i] > width) {
      asteroidX[i] -= width;  
    }
    if (asteroidX[i] < 0) {
      asteroidX[i] += width;  
    }

    if (asteroidY[i] > height) {
      asteroidY[i] -= height; 
    }
    if (asteroidY[i] < 0) {
      asteroidY[i] += height; 
    }
  }
}


boolean collision(float o1X, float o1Y, float o1D, float o2X, float o2Y, float o2D) {
  float d = dist(o1X, o1Y, o2X, o2Y);
  return d <= o1D / 2 + o2D / 2;
}


boolean checkShipAsteroidCollision() {
  for (int a = 0; a < NB_ASTEROIDS; a++) {
    if (collision(shipX, shipY, 10, asteroidX[a], asteroidY[a], asteroidSize[a])) {
      return true;
    }
  }
  return false;
}

void checkMissileAsteroidCollisions() {
  for (int m = 0; m < NB_MISSILES; m++) {
    if (!missileActif[m]) {
      continue;
    }
    for (int a = 0; a < NB_ASTEROIDS; a++) {
      if (collision(missileX[m], missileY[m], 0, asteroidX[a], asteroidY[a], asteroidSize[a])) {
        bangSmall.play();
        deleteBullet(m);       
        createAsteroid(a);     
        scoreP = scoreP + 1;
        break;                 
      }
    }
  }
}

void shoot() {
  for (int i = 0; i < NB_MISSILES; i++) {
    if (!missileActif[i]) {
      missileActif[i] = true;
      fire.play();
      missileX[i] = shipX;
      missileY[i] = shipY;
      missileAngle[i] = shipAngle - HALF_PI;
      float s = 10;
      missileVx[i] = s * cos(missileAngle[i]);
      missileVy[i] = s * sin(missileAngle[i]);
      return; 
    }
  }
}

void moveBullets() {
  for (int i = 0; i < NB_MISSILES; i++) {
    if (missileActif[i]) {
      missileX[i] -= missileVx[i];
      missileY[i] -= missileVy[i];

      if (missileX[i] < 0 || missileX[i] > width || missileY[i] < 0 || missileY[i] > height) {
        deleteBullet(i);
      }
    }
  }
}


void deleteBullet(int idx) {
  missileActif[idx] = false;
}

void displayInitScreen() {
  pushMatrix();
  translate(330,100);
  rotate(0.75*PI);
  scale(5);
  fill(0);
  stroke(255,0,0);
   beginShape();
    vertex(-5, -5);
    vertex(5, -5);
    vertex(0, -15);
    vertex(-5, -5);
    endShape();
  fill(0);
  stroke(255, 255, 255);
  beginShape();
  vertex(-7, -7);
  vertex(0, 10);
  vertex(7, -7);
  vertex(0, -5);
  vertex(-7, -7);
  endShape();
  popMatrix();
  //texte en blanc
  fill(255);
  //taille du texte
  textSize(70);
  textAlign(CENTER, CENTER);
  textFont(AnakinmonoRegular);
  textSize(50);
  text("ASTEROIDS", 400, 270);
  textSize(20);
  textFont(courier);
  textAlign(LEFT, CENTER);
  text("Vous êtes confronté à des champs d'astéroïdes \n le but est de survivre le plus longtemps possible \n en évitant les astéroïdes et en les détruisant.", 120, 400);
  textSize(20);

  text("COMMANDES \n ========= \n ▶ = tourne sur la droite \n ◀ = tourne sur la gauche \n ▲ = allume le moteur \n ESPACE = tire \n ENTER/RETURN = téléportation aléatoire", 120, 550);
  textAlign(CENTER);
  text("<< ESPACE pour commencer >>", 400, 700);
}

void displayGameOverScreen() {
  fill(255);
  textSize(100);
  textAlign(CENTER, CENTER);
  textFont(AnakinmonoRegular);
  textSize(90);
  text("GAME OVER", 400, 270);
  textSize(20);
  textAlign(CENTER);
  textFont(courier);
  text("You lose... Try again !", 400, 420);
  textSize(20);
}

void displayShip() {
  pushMatrix();
  translate(shipX, shipY);
  rotate(shipAngle);
  fill(0, 0, 0);
  stroke(255, 0, 0);
  if (thrustActif) {
    beginShape();
    vertex(-5, -5);
    vertex(5, -5);
    vertex(0, -15);
    vertex(-5, -5);
    endShape();
  }
  fill(0, 0, 0);
  stroke(255, 255, 255);
  beginShape();
  vertex(-7, -7);
  vertex(0, 10);
  vertex(7, -7);
  vertex(0, -5);
  vertex(-7, -7);
  endShape();
  popMatrix();
}

void displayAsteroids() {
  fill(0);
  stroke(255);
  for (int i = 0; i < NB_ASTEROIDS; i++) {
    ellipse(asteroidX[i], asteroidY[i], asteroidSize[i], asteroidSize[i]);
  }
}

void displayBullets() {
  for (int i = 0; i < NB_MISSILES; i++) {
    if (missileActif[i]) {
      pushMatrix();
      translate(missileX[i], missileY[i]);
      rotate(missileAngle[i]);
      stroke(255, 255, 255);
      line(0, 0, 10, 0);
      popMatrix();
    }
  }
}


void displayChrono() {
  compteur++;
  old_secondes = secondes;
  secondes = max(old_secondes, int(compteur / frameRate * 10) / 10.0);
  fill(255);
  text("Time: " + secondes, 100, 80);
}

void displayScore() {
  fill(255);
  textFont(courier);
  text("Score : " + scoreP, 600, 80);
}


void keyPressed() {
  if (init && (key == ' ')) {
    init = false;
    compteur = 0;
    return;
  }

  if (gameOver && (keyCode == ENTER || keyCode == RETURN)) {
    gameOver = false;
    scoreP = 0;
    compteur = 0;
    secondes = 0;
    old_secondes = 0;
    thrustActif = false;
    shipLturn = false;
    shipRturn = false;
    initGame();
    return;
  }

  if (!init && !gameOver) {
    if (keyCode == RIGHT) {
      shipRturn = true;
    }
    if (keyCode == LEFT) {
      shipLturn = true;
    }
    if (keyCode == UP) {
      if (!thrustActif) {
        thrust.play();
      }
      thrustActif = true;
    }
    if (key == ' ') {
      shoot();
    }
    if (keyCode == ENTER || keyCode == RETURN) {
      TP.play();
      shipX = random(0, width);
      shipY = random(0, height);
    }
  }
}


void keyReleased() {
  if (!init && !gameOver) {
    if (keyCode == UP) {
      thrustActif = false;
    }
    if (keyCode == RIGHT) {
      shipRturn = false;
    }
    if (keyCode == LEFT) {
      shipLturn = false;
    }
  }
}
