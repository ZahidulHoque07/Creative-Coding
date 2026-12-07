ChessGame currentGame; // game being displayed

String [] lines; // every row of the csv file, row 0 is the header
int gameNumber; // which game is being shown

PImage boardImage, morningBoard, afternoonBoard, eveningBoard;

PImage whitePawn, whiteKnight, whiteRook, whiteBishop, whiteKing, whiteQueen, whiteKingCheckmate;

PImage blackPawn, blackKnight, blackRook, blackBishop, blackKing, blackQueen, blackKingCheckmate;

PImage checkmated, winner, timeout, resigned, abandoned, draw;


// Chess pieces source: Cburnett chess set, by Colin M. L. Burnett
// Source: https://github.com/lichess-org/lila/tree/master/public/piece/cburnett
// License: GPLv2+

void setup() {
  background(255);
  size(440, 400);
  noStroke();
  lines = loadStrings("Chess.csv");
  textSize(20);

  loadPieces();

  gameNumber = 1;
  boardUpdate();
}

void draw() {
  background(255);
  image(boardImage, 0, 0);
  text(gameNumber, 5, 395);
  currentGame.display();
}

void keyPressed() {
  if (keyCode == RIGHT && gameNumber < lines.length - 1) {
    gameNumber++;
  } else if (keyCode == LEFT && gameNumber > 1) {
    gameNumber--;
  }
  boardUpdate();
}

void loadPieces() {
  morningBoard = loadImage("Morning.png");
  afternoonBoard = loadImage("Afternoon.png");
  eveningBoard = loadImage("Evening.png");

  whitePawn = loadImage("White Pawn.png");
  whiteKnight = loadImage("White Knight.png");
  whiteRook = loadImage("White Rook.png");
  whiteBishop = loadImage("White Bishop.png");
  whiteKing = loadImage("White King.png");
  whiteQueen = loadImage("White Queen.png");
  whiteKingCheckmate = loadImage("White King Checkmate.png");


  blackPawn = loadImage("Black Pawn.png");
  blackKnight = loadImage("Black Knight.png");
  blackRook = loadImage("Black Rook.png");
  blackBishop = loadImage("Black Bishop.png");
  blackKing = loadImage("Black King.png");
  blackQueen = loadImage("Black Queen.png");
  blackKingCheckmate = loadImage("Black King Checkmate.png");

  checkmated = loadImage("Checkmated.png");
  winner = loadImage("Winner.png");
  timeout = loadImage("Timeout.png");
  resigned = loadImage("Resigned.png");
  abandoned = loadImage("Abandoned.png");
  draw = loadImage("Draw.png");
}

void boardUpdate() {
  String [] tokens = split(lines[gameNumber], ","); // splits the row into columns: [1] colour, [4] result, [7] time of day, [8] move count
  randomSeed(gameNumber); // every game is randomly generated, but the same for different runs 
  currentGame = new ChessGame(tokens[7], tokens[1], int(tokens[8]), tokens[4], int(tokens[2]), int(tokens[3])); 


  if (currentGame.time.equals("Morning")) {
    boardImage = morningBoard;
  } else if (currentGame.time.equals("Afternoon")) {
    boardImage = afternoonBoard;
  } else {
    boardImage = eveningBoard;
  }
}
