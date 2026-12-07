/*  This class displays a visualisation of the number of streams for each artist
 This is visualised with moving music notes, that are represented in the respective colours of each artist
 The visualisation of the notes is layered, so the ones in the top will be more visible, and the ones lower down more opaque
 The program also allows you to move between each level, as there are 39 artists it would not be logical or even possible to display all at once
 There is a 'Level' display window, that signals to the user which level they are currently viewing
 */

class MusicNote {
  EachArtist sharedRef;
  ArrayList<String> uniqueArtists = new ArrayList<String>();
  ArrayList <Integer> eachArtistStreams = new ArrayList<Integer>();
  ArrayList <Float> xCords = new ArrayList<Float>();
  ArrayList <Float> yCords = new ArrayList<Float>();
  ArrayList <Float> vxs = new ArrayList<Float>();
  ArrayList <Float> vys = new ArrayList<Float>();
  int loadedImages[];
  PImage note;
  int pointer;  //signifies where in the list the user is, and which values (number of notes corresdonding to number of streams) should be displayed
  boolean fillArray;
  boolean doDisplay;  //Checks whether box containing artist information should be displayed
  boolean displayFPS;

  MusicNote(EachArtist artistRef) {
    sharedRef = artistRef;
    eachArtistStreams = sharedRef.getEachArtistStreams();
    uniqueArtists = sharedRef.getUniqueArtists();
    note = loadImage("musicNote.png");
    pointer = 0;
    fillArray = true;
    doDisplay = false;
    displayFPS = false;
  }

  void populateArrays() {    //Populates arrays 'xCords' and 'yCords' with x and y starting positions for each music note that should be displayed, as well as velocity for x and y
    int tempPointer = 0;
    tempPointer = pointer;
    if (fillArray == true) {  //only fills the arrays when program is first booted up or position in list is changed with arrow keys
      for (int i=0; i<3; i++) {  //loops through 3 times, for each of the 3 levels
        for (int n=0; n<eachArtistStreams.get(tempPointer); n++) { //loop size is determined by the amount of streams for each artist
          xCords.add(random(0, width));  //creates a random x cordinate for each note between 0 and width
          yCords.add(random(0, height));  //creates a random y cordinate for each note between 0 and height
          vxs.add(random(-2, -3));  //creates a random speed for each note between -2 and - 3, so that there is a slight difference in speed between each note
          vys.add(random(-0.5, -2.5));  //Does the same for the y cordinate, this combination makes the notes travle diagonally from bottom right to top left
        }
        tempPointer = tempPointer + 1;
      }
    }
    fillArray = false;  //sets fillArray to false so that the loop is not called again until the user moves through the list with arrow keys
  }

  void handleKeyPressed() {  //Connects MusicNote to main class so that keyPressed can be registered
    if (pointer >=0 && pointer < 36.1) {
      if (key == CODED) {  //checks whether key is cooded, so UP and DOWN arrows can be detected
        if (keyCode == UP && pointer != 36) {
          pointer = pointer + 1;  //pointer is incremented to match new position that needs to be retrived from eachArtistStreams
          xCords.clear();    //both arrays get cleared so that new cords get added to a blank array, and won't be added at the end of the already existing cords that are present
          yCords.clear();
          fillArray = true;  //set to true so blank xCords/yCords arrays are filled with new, respective values
        }
        if (pointer > 0) {
          if (keyCode == DOWN) {
            pointer = pointer - 1;
            xCords.clear();
            yCords.clear();
            fillArray = true;
          }
        }
      }
    }
    if (key == 'o' || key == 'O') {
      doDisplay = !doDisplay;  //reverses doDisplay every time o is pressed, creating a switch
    }
    if (key == 'p' || key == 'P') {
      displayFPS = !displayFPS;  //does the same for fps when p is pressed
    }
  }

  void displayNotes() {
    int brightness = 30;    //determines the brightness of the music notes depending on the level they are in (upper levels = more bright, lower levels = less bright)
    int tempPointer = 0;
    float noteColour = 0;
    int counter = 1;  //counter checks how many loops has been made, so that the conditional statement is met when counter is equal to the equivalent streaming values in eachArtistStreams
    float size = 20;
    int loopChecker = 2;  //loop checker ensures loop does not go out of bounds of eachArtistStreams
    tempPointer = pointer + 2;
    for (int i=xCords.size()-1; i>=0; i--) {  
      //loop is decreasing, so that pointer is pointing at last value in xCords/yCords arrays 
      //This is so that the smaller notes are displayed first, so that the medium and large notes are 'drawn' on top
      noteColour = (tempPointer * 137.5) % 360;
      tint(noteColour, 100, brightness);
      image(note, xCords.get(i), yCords.get(i), size, size);  //creates note in position according to cords created in populateArrays
      if (counter == eachArtistStreams.get(tempPointer) && loopChecker > 0) {  //Checks whether counter value is equal to the number of streams in the position tempPointer is pointing to
        brightness = brightness*2;  //changes all values so that the next level is displayed as larger, and brighter than the previous one, creating an illusion of depth
        tempPointer = tempPointer - 1;
        counter = 1;
        size = size*2;
        loopChecker = loopChecker - 1;
        counter = 0;
      }
      counter = counter + 1;
    }
  }

  void displayBox(boolean boolVal1, boolean boolVal2) {  //Takes two boolean values, one that checks whether the artist box needs to be displayed, the other checks for fps 
    if (boolVal1 == true) {  //If o is pressed, then box displaying artists is created
      fill(360);
      rect(width-100, 0, 100, 20);
      fill(0);
      textSize(15);
      textAlign(CENTER, CENTER);
      text("Level: "+pointer, width-50, 10);
      fill(360);
      rect(width-100, 20, 100, 100);
      fill(0);
      text("ARTISTS", width-50, 30);
      line(width-90, 40, width-10, 40);
      textSize(10);
      text(uniqueArtists.get(pointer), width-50, 50);
      text(uniqueArtists.get(pointer+1), width-50, 70);
      text(uniqueArtists.get(pointer+2), width-50, 90);
    }
    if (boolVal2 == true) {  //If p is pressed, the current fps of the program is dispalyed
      fill(360);
      textSize(20);
      textAlign(LEFT);
      text(frameRate, 0, 20);
    }
  }

  void moveNotes() {
    for (int i=0; i<xCords.size(); i++) {  //loops through and moves the position by the random vxs/vys values initialised in populateArrays
      xCords.set(i, xCords.get(i) + vxs.get(i));
      yCords.set(i, yCords.get(i) + vys.get(i));
      if (xCords.get(i) < -100) {  //if the x cordinates move past -100, the respective note is moved the same position but on the other side of the canvans meaning it continously moves across the screen
        xCords.set(i, xCords.get(i)+ (width + 100));
        yCords.set(i, -yCords.get(i)+height);
      }
    }
  }

  void draw() {
    background(0);
    populateArrays();
    displayNotes();
    moveNotes();
    displayBox(doDisplay, displayFPS);
  }
}
