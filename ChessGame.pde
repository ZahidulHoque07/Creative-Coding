class ChessGame {
  String time; // "Morning", "Afternoon", or "Evening", determines board colours
  String playerColour; // whether i played black or white
  int moveCount; // number of moves
  String result; // how the game ended
  int myRating; // my rating at the time of the game
  int opponentRating; // my opponent's rating at the time of the game

  PImage[] pieces; // image of each piece
  String[] squares; // the square where each piece is located

  ChessGame(String gameTime, String colour, int moves, String gameResult, int rating1, int rating2) {
    time = gameTime;
    playerColour = colour;
    moveCount = moves;
    result = gameResult;
    myRating = rating1;
    opponentRating = rating2;

    generatePieces();
  }

  void generatePieces() {
    int remaining = moveCount; // creates a "budget" of points to spend on pieces (their material value)

    pieces = new PImage[moveCount];
    squares = new String[moveCount];

    int count = 0;

    while (remaining > 0) {
      int choice = int(random(5)); // picks a random piece type
      PImage piece;

      boolean white = random(2) < 1; // 50/50 chance of being white or black

      if (choice == 0) {
        piece = white ? whitePawn : blackPawn;
      } else if (choice == 1) {
        piece = white ? whiteKnight : blackKnight;
      } else if (choice == 2) {
        piece = white ? whiteBishop : blackBishop;
      } else if (choice == 3) {
        piece = white ? whiteRook : blackRook;
      } else {
        piece = white? whiteQueen : blackQueen;
      }

      int value = pieceValue(piece); // stores value of chosen piece

      if (value <= remaining) { // if there is space in the "budget" for the chosen piece
        pieces[count] = piece;

        String square ="";

        boolean occupied = true; // runs at least once

        while (occupied) {
          char file = (char) int(random(8) + 'a'); // picks a random file (a-h) by generating a random number (0-7) and adding it to the value of the letter a and then casting it back to a char
          int rank = int(random(8)) + 1;

          square = file + str(rank); // creates a string representing the square ("e4")

          occupied = squareOccupied(square, count); // checks if the square is already occupied by another piece
        }

        squares[count] = square; // stores the square of the piece in the squares array at count

        remaining -= value; // spends the value of the piece from the "budget"
        count++;
      }
    }

    PImage[] temp = new PImage[count]; // making a smaller array of exactly count slots

    for (int i = 0; i < count; i++) {
      temp[i] = pieces[i]; // copy over only slots that hold a piece
    }

    pieces = temp; // point the pieces array to the new smaller array

    String[] tempSquares = new String[count]; // the same for the squares array

    for (int i = 0; i < count; i++) {
      tempSquares[i] = squares[i];
    }

    squares = tempSquares;
  }

  boolean squareOccupied(String square, int count) {

    String countSquare = "a1"; // this is where the gameNumber is displayed, pieces do not generate here so its never covered
    if (playerColour.equals("black")) {
      countSquare = "h8"; // the board flips for black, so a1 becomes h8
    }

    if (square.equals("e1") || square.equals("e8") || square.equals(countSquare)) { // squares that have to stay empty: the kings and the square where the gameNumber is displayed
      return true;
    }

    for (int i = 0; i < count; i++) {
      if (squares[i].equals(square)) { // if array squares at value i is equal to square, so "e4".equals("e4")
        return true; // square is occupied
      }
    }

    return false;
  }

  void drawPiece(String square, PImage piece, int offsetX, int offsetY, int w, int h) { // piece drawing but also the small icons next to the kings, which is why there are so many parameters
    int col = square.charAt(0) - 'a'; // turns the letter of the square into a number, so "e4" becomes 4 (0 indexed)
    int row = 8 - Character.getNumericValue(square.charAt(1)); // takes the number from "e4" and then takes that away from 8, rank 8 is the top row (0) and rank 1 the bottom (7), because the screen counts down from the top

    if (playerColour.equals("black")) { // flips the board for black, so a1 becomes h8 and e4 becomes d5
      col = 7 - col;
      row = 7 - row;
    }

    float x = col * 50; // each square is 50 pixels
    float y = row * 50;

    image(piece, x + offsetX, y + offsetY, w, h);
  }

  void display() {
    for (int i = 0; i < pieces.length; i++) {
      drawPiece(squares[i], pieces[i], 0, 0, 50, 50); // draws each piece
    }
    gameResult(); // draws the kings and the small icons next to them
    drawRatingBar(); // draws the rating bar on the right
  }

  int pieceValue(PImage piece) { // returns the material value of a piece
    if (piece == whitePawn || piece == blackPawn) {
      return 1;
    } else if (piece == whiteKnight || piece == blackKnight) {
      return 3;
    } else if (piece == whiteBishop || piece == blackBishop) {
      return 3;
    } else if (piece == whiteRook || piece == blackRook) {
      return 5;
    } else if (piece == whiteQueen || piece == blackQueen) {
      return 9;
    }

    return 0; // never reached, java needs a return value
  }

  void gameResult() {
    boolean whiteCheckmated = // if im white and checkmated OR if im black and win by checkmate
      (result.equals("checkmated") && playerColour.equals("white")) ||
      (result.equals("win (checkmate)") && playerColour.equals("black"));

    boolean blackCheckmated = // if im black and checkmated OR if im white and win by checkmate
      (result.equals("checkmated") && playerColour.equals("black")) ||
      (result.equals("win (checkmate)") && playerColour.equals("white"));

    drawPiece("e1", whiteCheckmated ? whiteKingCheckmate : whiteKing, 0, 0, 50, 50); // different image for the kings checkmated or not checkmated
    drawPiece("e8", blackCheckmated ? blackKingCheckmate : blackKing, 0, 0, 50, 50);

    boolean whiteLost = // every way white can lose
      (result.equals("checkmated") && playerColour.equals("white")) ||
      (result.equals("resigned") && playerColour.equals("white")) ||
      (result.equals("timeout") && playerColour.equals("white")) ||
      (result.equals("win (checkmate)") && playerColour.equals("black")) ||
      (result.equals("win (resignation)") && playerColour.equals("black")) ||
      (result.equals("win (timeout)") && playerColour.equals("black")) ||
      (result.equals("win (abandonment)") && playerColour.equals("black"));

    boolean blackLost = // every way black can lose
      (result.equals("checkmated") && playerColour.equals("black")) ||
      (result.equals("resigned") && playerColour.equals("black")) ||
      (result.equals("timeout") && playerColour.equals("black")) ||
      (result.equals("win (checkmate)") && playerColour.equals("white")) ||
      (result.equals("win (resignation)") && playerColour.equals("white")) ||
      (result.equals("win (timeout)") && playerColour.equals("white")) ||
      (result.equals("win (abandonment)") && playerColour.equals("white"));

    if (whiteLost) {
      if (result.equals("checkmated") || result.equals("win (checkmate)")) {
        drawPiece("e1", checkmated, 35, -5, 20, 20); //draw checkmated icon next to the king
      } else if (result.equals("resigned") || result.equals("win (resignation)")) {
        drawPiece("e1", resigned, 35, -5, 20, 20); // draw resigned icon next to the king
      } else if (result.equals("timeout") || result.equals("win (timeout)")) {
        drawPiece("e1", timeout, 35, -5, 20, 20); // draw timeout icon next to the king
      } else if (result.equals("win (abandonment)")) {
        drawPiece("e1", abandoned, 35, -5, 20, 20); // draw abandoned icon next to the king
      }

      drawPiece("e8", winner, 35, -5, 20, 20); // draw winner icon next to the other king
    }

    if (blackLost) { // same as whiteLost but for black
      if (result.equals("checkmated") || result.equals("win (checkmate)")) {
        drawPiece("e8", checkmated, 35, -5, 20, 20);
      } else if (result.equals("resigned") || result.equals("win (resignation)")) {
        drawPiece("e8", resigned, 35, -5, 20, 20);
      } else if (result.equals("timeout") || result.equals("win (timeout)")) {
        drawPiece("e8", timeout, 35, -5, 20, 20);
      } else if (result.equals("win (abandonment)")) {
        drawPiece("e8", abandoned, 35, -5, 20, 20);
      }

      drawPiece("e1", winner, 35, -5, 20, 20);
    }
    if (result.equals("timevsinsufficient")) { // only ways in my data where there is a draw
      drawPiece("e1", draw, 35, -5, 20, 20);
      drawPiece("e8", draw, 35, -5, 20, 20);
    }
  }
  void drawRatingBar() {
    pushStyle(); // save the drawing settings, so changing them for the bar doesn't affect anything else

    // my share of both ratings combined, as a height in pixels (the bar is 400 high)
    float myHeight = 400.0 * myRating / (myRating + opponentRating);

    // each side's segment is the colour they played
    color myColour = playerColour.equals("white") ? color(255) : color(40);
    color opponentColour = playerColour.equals("white") ? color(40) : color(255);

    stroke(0); // thin outline so the white segment shows up on the white background

    fill(opponentColour);
    rect(400, 0, 40, 400 - myHeight); // opponent on top

    fill(myColour);
    rect(400, 400 - myHeight, 40, myHeight); // me on the bottom, like the board

    stroke(128);
    line(400, 200, 440, 200); // middle line = equal ratings

    int diff = myRating - opponentRating; // rating difference (me minus opponent), shown at the bottom of the bar
    String diffText = diff > 0 ? "+" + diff : str(diff); // add a + for positive numbers; negatives already have a minus
    fill(opponentColour); // the opposite colour to my segment, so the text can be read
    textSize(12); // smaller than the game number so four characters fit in the 40-pixel strip
    textAlign(CENTER);
    text(diffText, 420, 392); // 420 is the middle of the strip

    popStyle(); // put the drawing settings back
  }
}
