# Arcade Collection in 8086 Assembly

A console-based arcade game collection developed using **8086 Assembly Language**. This project is designed to run in the **EMU8086 Microprocessor Emulator** and includes multiple classic mini-games inside one menu-driven program.

## Project Overview

This project demonstrates basic 8086 assembly programming concepts such as:

* Menu-driven program structure
* Keyboard input handling
* Screen clearing and cursor positioning
* Use of procedures and macros
* Conditional jumps and loops
* Array-based data storage
* Basic game logic implementation
* DOS interrupt services
* BIOS interrupt services

The project contains four playable games:

1. Memory Game
2. Maze Escape
3. Higher or Lower
4. Tic-Tac-Toe

## Features

### 1. Memory Game

The player must repeat a randomly generated sequence of numbers.
The sequence becomes longer after every correct answer.
The game continues until the player makes a mistake.

### 2. Maze Escape

The player moves through a maze using keyboard controls.
The goal is to reach the exit marked with `E`.

Controls:

```text
W = Move Up
A = Move Left
S = Move Down
D = Move Right
Q = Quit Maze Game
```

### 3. Higher or Lower

The program randomly selects a number between 1 and 20.
The player guesses the number, and the program gives hints:

```text
Too high
Too low
Boiling hot when close to the answer
```

### 4. Tic-Tac-Toe

A two-player Tic-Tac-Toe game played on a 3x3 board.

Player symbols:

```text
Player 1 = X
Player 2 = O
```

The game checks for:

* Player 1 win
* Player 2 win
* Draw
* Invalid moves

## Technologies Used

```text
Language: 8086 Assembly
Simulator: EMU8086
Program Type: DOS-based console application
Memory Model: Small
```

## Requirements

To run this project, you need:

* EMU8086 Microprocessor Emulator
* Windows operating system or compatible environment
* Basic understanding of 8086 Assembly Language

## How to Run the Project

Follow these steps to run the project in EMU8086:

1. Open **EMU8086**.
2. Create a new assembly file.
3. Copy and paste the full source code into the editor.
4. Save the file with a `.asm` extension.

Example:

```text
arcade_collection.asm
```

5. Click **Compile**.
6. After successful compilation, click **Run**.
7. The main menu will appear.
8. Select a game by pressing:

```text
1 = Memory Game
2 = Maze Escape
3 = Higher or Lower
4 = Tic-Tac-Toe
Q = Quit
```

## Project Structure

```text
Arcade Collection
│
├── Main Menu
│   ├── Memory Game
│   ├── Maze Escape
│   ├── Higher or Lower
│   └── Tic-Tac-Toe
│
├── Shared Utilities
│   ├── Clear Screen
│   └── Wait for Key
│
├── Game Procedures
│   ├── Memory Game Procedures
│   ├── Maze Game Procedures
│   ├── Higher or Lower Procedures
│   └── Tic-Tac-Toe Procedures
│
└── Program Exit
```

## Important Code Concepts

### Macro Usage

The project uses a `PRINT` macro to display text messages easily.

```asm
PRINT MACRO MSG
    LEA DX, MSG
    MOV AH, 09H
    INT 21H
ENDM
```

This reduces repeated code and makes the program cleaner.

### Interrupts Used

The project uses DOS and BIOS interrupts:

```text
INT 21H
```

Used for:

* Displaying strings
* Reading keyboard input
* Printing characters
* Exiting the program

```text
INT 10H
```

Used for:

* Clearing the screen
* Setting cursor position

```text
INT 1AH
```

Used for:

* Generating random-like values using system time

## Game Controls

### Main Menu

```text
1 - Memory Game
2 - Maze Escape
3 - Higher or Lower
4 - Tic-Tac-Toe
Q - Quit Program
```

### Maze Escape

```text
W - Move Up
A - Move Left
S - Move Down
D - Move Right
Q - Quit to Main Menu
```

### Tic-Tac-Toe

```text
Enter position from 1 to 9
```

Board layout:

```text
 1 | 2 | 3
---|---|---
 4 | 5 | 6
---|---|---
 7 | 8 | 9
```

## Learning Outcomes

By completing this project, students can learn:

* How to create a menu-based assembly program
* How to use procedures in 8086 assembly
* How to handle keyboard input
* How to display text and characters
* How to manage game states using variables
* How to use arrays in assembly language
* How to apply conditional branching
* How to build simple interactive games in assembly

## Limitations

* The program is designed specifically for EMU8086.
* Graphics are text-based only.
* Random number generation is based on system time.
* The program runs in DOS-style console mode.
* Mouse input is not supported.

## Future Improvements

Possible future improvements include:

* Adding score tracking
* Adding difficulty levels
* Adding more games
* Improving random number generation
* Adding color support
* Adding sound effects using system speaker
* Saving high scores

## File Information

```text
File Name: arcade_collection.asm
Platform: EMU8086
Language: 8086 Assembly
Program Type: Mini-game collection
```

## Conclusion

This Arcade Collection project is a practical demonstration of 8086 Assembly Language programming. It combines multiple small games into one structured program and shows how assembly language can be used to create interactive console-based applications.

The project is suitable for academic submission, lab practice, and learning fundamental microprocessor programming concepts using the EMU8086 simulator.
