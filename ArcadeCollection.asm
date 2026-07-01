.MODEL SMALL
.STACK 100H

; =====================================================================
; SHARED MACROS
; =====================================================================
PRINT MACRO MSG
    LEA DX, MSG
    MOV AH, 09H
    INT 21H
ENDM

.DATA
; =====================================================================
; MAIN MENU DATA
; =====================================================================
MENU_MSG DB 13,10,'====== ARCADE COLLECTION ======'
         DB 13,10,'1. Memory Game'
         DB 13,10,'2. Maze Escape'
         DB 13,10,'3. Higher or Lower'
         DB 13,10,'4. Tic-Tac-Toe'
         DB 13,10,'Q. Quit'
         DB 13,10,'-------------------------------'
         DB 13,10,'Select a game: $'

GLOBAL_NEWLINE DB 13, 10, '$'

; =====================================================================
; GAME 1: MEMORY GAME DATA
; =====================================================================
MAXLEN EQU 50
G1_SEQ DB MAXLEN DUP(?)
G1_INPUT DB MAXLEN DUP(?)
G1_LEVEL DB 1
G1_WRONG DB 0

G1_MSG_TITLE DB 13,10,'===== MEMORY GAME =====$'
G1_MSG_RULE DB 13,10,'Repeat the sequence. Game continues until mistake.$'
G1_MSG_SEQ DB 13,10,13,10,'Sequence: $'
G1_MSG_ASK DB 13,10,'Enter sequence: $'
G1_MSG_OK DB 13,10,'Correct! Next level...$'
G1_MSG_BAD DB 13,10,'Wrong! Game Over.$'
G1_MSG_ENTER DB 13,10,'Press any key to continue...$'

; =====================================================================
; GAME 2: MAZE ESCAPE DATA
; =====================================================================
G2_ROWS EQU 7
G2_COLS EQU 15

G2_MAZE DB '###############'
        DB '#.....#.......#'
        DB '#.###.#.#####.#'
        DB '#.#...#.....#.#'
        DB '#.#.#######.#.#'
        DB '#............E#'
        DB '###############'

G2_PLAYER_ROW DB 1
G2_PLAYER_COL DB 1
G2_NEW_ROW DB ?
G2_NEW_COL DB ?
G2_OLD_ROW DB ?
G2_OLD_COL DB ?
G2_KEY DB ?
G2_WIN DB 0

G2_MSG1 DB 13,10,'Use W A S D to move.$'
G2_MSG2 DB 13,10,'Reach E to win. Press Q to quit to menu.$'
G2_MSGWIN DB 13,10,13,10,'Congratulations! You escaped the maze!$'
G2_MSGQUIT DB 13,10,'Maze exited.$'

; =====================================================================
; GAME 3: HIGHER OR LOWER DATA
; =====================================================================
G3_MSG_WELCOME DB 13,10,'--- HIGHER OR LOWER (EASY MODE) ---', 10, 13
               DB 'I have picked a number from 1 to 20.', 10, 13, '$'
G3_MSG_PROMPT  DB 10, 13, 'Enter your guess: $'
G3_MSG_HIGH    DB 10, 13, 'Too high! Try going lower.', 10, 13, '$'
G3_MSG_LOW     DB 10, 13, 'Too low! Try going higher.', 10, 13, '$'
G3_MSG_HOT     DB '*** BOILING HOT! You are within 3 numbers! ***', 10, 13, '$'
G3_MSG_WIN     DB 10, 13, 'CORRECT! You guessed the secret number!', 10, 13, '$'
G3_SECRET_NUM  DW ?

; =====================================================================
; GAME 4: TIC-TAC-TOE DATA
; =====================================================================
G4_BOARD DB '1','2','3','4','5','6','7','8','9'
G4_PLAYER DB '1'        
G4_MARK DB 'X'          
G4_WINNER DB 0          

G4_MSG_TITLE DB 10, 13, '--- TIC TAC TOE ---', 10, 13, '$'
G4_MSG_P1 DB 10, 13, 'Player 1 (X) turn. Enter position (1-9): $'
G4_MSG_P2 DB 10, 13, 'Player 2 (O) turn. Enter position (1-9): $'
G4_MSG_ERR DB 10, 13, 'Invalid move! Try again.', 10, 13, '$'
G4_MSG_WIN1 DB 10, 13, 'Player 1 (X) WINS!!!', 10, 13, '$'
G4_MSG_WIN2 DB 10, 13, 'Player 2 (O) WINS!!!', 10, 13, '$'
G4_MSG_DRAW DB 10, 13, 'It is a DRAW!', 10, 13, '$'

G4_DIVIDER DB 10, 13, '---|---|---', 10, 13, '$'


.CODE
; =====================================================================
; MAIN MENU ROUTINE
; =====================================================================
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

MAIN_MENU:
    CALL CLEAR_SCREEN
    PRINT MENU_MSG
    
    ; Get Menu Choice
    MOV AH, 01H
    INT 21H
    
    CMP AL, '1'
    JE START_G1
    CMP AL, '2'
    JE START_G2
    CMP AL, '3'
    JE START_G3
    CMP AL, '4'
    JE START_G4
    CMP AL, 'Q'
    JE EXIT_ALL
    CMP AL, 'q'
    JE EXIT_ALL
    
    JMP MAIN_MENU

EXIT_ALL:
    MOV AX, 4C00H
    INT 21H


; =====================================================================
; GAME 1: MEMORY GAME ENGINE
; =====================================================================
START_G1:
    CALL CLEAR_SCREEN
    MOV G1_LEVEL, 1         
    MOV G1_WRONG, 0         
    PRINT G1_MSG_TITLE
    PRINT G1_MSG_RULE
    
G1_LOOP:
    CALL G1_GENERATE_NEXT
    CALL G1_SHOW_SEQUENCE
    CALL WAIT_KEY
    CALL CLEAR_SCREEN

    CALL G1_GET_INPUT
    CALL G1_CHECK_INPUT

    CMP G1_WRONG, 1
    JE G1_GAME_OVER

    PRINT G1_MSG_OK
    INC G1_LEVEL

    PRINT G1_MSG_ENTER
    CALL WAIT_KEY
    CALL CLEAR_SCREEN
    JMP G1_LOOP

G1_GAME_OVER:
    PRINT G1_MSG_BAD
    PRINT G1_MSG_ENTER
    CALL WAIT_KEY
    JMP MAIN_MENU


; =====================================================================
; GAME 2: MAZE ESCAPE ENGINE
; =====================================================================
START_G2:
    MOV G2_PLAYER_ROW, 1    
    MOV G2_PLAYER_COL, 1
    MOV G2_WIN, 0
    CALL G2_DRAW_MAZE

G2_GAME_LOOP:
    MOV AH, 08H
    INT 21H
    MOV G2_KEY, AL

    CMP G2_KEY, 'q'
    JE G2_QUIT_GAME
    CMP G2_KEY, 'Q'
    JE G2_QUIT_GAME

    CALL G2_MOVE_PLAYER

    CMP G2_WIN, 1
    JE G2_WIN_GAME

    JMP G2_GAME_LOOP

G2_WIN_GAME:
    PRINT G2_MSGWIN
    PRINT G1_MSG_ENTER      
    CALL WAIT_KEY
    JMP MAIN_MENU

G2_QUIT_GAME:
    PRINT G2_MSGQUIT
    PRINT G1_MSG_ENTER
    CALL WAIT_KEY
    JMP MAIN_MENU


; =====================================================================
; GAME 3: HIGHER OR LOWER ENGINE
; =====================================================================
START_G3:
    CALL CLEAR_SCREEN
    PRINT G3_MSG_WELCOME
    
    MOV AH, 00H         
    INT 1AH             
    MOV AX, DX          
    MOV DX, 0           
    MOV CX, 20          
    DIV CX              
    INC DX              
    MOV G3_SECRET_NUM, DX  

G3_GAME_LOOP:
    PRINT G3_MSG_PROMPT
    CALL G3_READ_NUMBER 
    
    MOV BX, G3_SECRET_NUM
    CMP AX, BX
    JE G3_WIN              
    JG G3_CHECK_HOT_HIGH   
    JL G3_CHECK_HOT_LOW    

G3_CHECK_HOT_HIGH:
    MOV CX, AX
    SUB CX, BX          
    CMP CX, 3           
    JLE G3_HIGH_AND_HOT    
    JMP G3_JUST_HIGH       

G3_CHECK_HOT_LOW:
    MOV CX, BX
    SUB CX, AX          
    CMP CX, 3           
    JLE G3_LOW_AND_HOT     
    JMP G3_JUST_LOW        

G3_HIGH_AND_HOT:
    PRINT G3_MSG_HIGH
    PRINT G3_MSG_HOT
    JMP G3_GAME_LOOP

G3_LOW_AND_HOT:
    PRINT G3_MSG_LOW
    PRINT G3_MSG_HOT
    JMP G3_GAME_LOOP

G3_JUST_HIGH:
    PRINT G3_MSG_HIGH
    JMP G3_GAME_LOOP

G3_JUST_LOW:
    PRINT G3_MSG_LOW
    JMP G3_GAME_LOOP

G3_WIN:
    PRINT G3_MSG_WIN
    PRINT G1_MSG_ENTER
    CALL WAIT_KEY
    JMP MAIN_MENU


; =====================================================================
; GAME 4: TIC-TAC-TOE ENGINE
; =====================================================================
START_G4:
    CALL CLEAR_SCREEN
    
    ; Reset the board to 1-9 so you can play multiple times!
    MOV G4_BOARD[0], '1'
    MOV G4_BOARD[1], '2'
    MOV G4_BOARD[2], '3'
    MOV G4_BOARD[3], '4'
    MOV G4_BOARD[4], '5'
    MOV G4_BOARD[5], '6'
    MOV G4_BOARD[6], '7'
    MOV G4_BOARD[7], '8'
    MOV G4_BOARD[8], '9'
    MOV G4_PLAYER, '1'
    MOV G4_MARK, 'X'
    MOV G4_WINNER, 0

G4_GAME_LOOP:
    CALL G4_DRAW_BOARD
    CALL G4_GET_MOVE
    
    CALL G4_CHECK_WIN
    CMP G4_WINNER, 1
    JE G4_GAME_OVER_WIN
    
    CALL G4_CHECK_DRAW
    CMP AL, 1
    JE G4_GAME_OVER_DRAW
    
    CALL G4_SWITCH_PLAYER
    JMP G4_GAME_LOOP

G4_GAME_OVER_WIN:
    CALL G4_DRAW_BOARD
    CMP G4_PLAYER, '1'
    JE G4_P1_WINS
    PRINT G4_MSG_WIN2
    JMP G4_END_PRINT
G4_P1_WINS:
    PRINT G4_MSG_WIN1
    JMP G4_END_PRINT

G4_GAME_OVER_DRAW:
    CALL G4_DRAW_BOARD
    PRINT G4_MSG_DRAW

G4_END_PRINT:
    PRINT G1_MSG_ENTER
    CALL WAIT_KEY
    JMP MAIN_MENU
MAIN ENDP


; =====================================================================
; SHARED UTILITIES
; =====================================================================
WAIT_KEY PROC
    MOV AH, 08H
    INT 21H
    RET
WAIT_KEY ENDP

CLEAR_SCREEN PROC
    MOV AH, 06H
    MOV AL, 00H
    MOV BH, 07H
    MOV CX, 0000H
    MOV DX, 184FH
    INT 10H

    MOV AH, 02H
    MOV BH, 00H
    MOV DX, 0000H
    INT 10H
    RET
CLEAR_SCREEN ENDP


; =====================================================================
; GAME 1 PROCEDURES
; =====================================================================
G1_GENERATE_NEXT PROC
    MOV AH, 00H
    INT 1AH        
    MOV AL, DL
    AND AL, 03H    
    ADD AL, '1'    
    MOV BL, G1_LEVEL
    DEC BL
    MOV BH, 0
    MOV SI, BX
    MOV G1_SEQ[SI], AL
    RET
G1_GENERATE_NEXT ENDP

G1_SHOW_SEQUENCE PROC
    PRINT G1_MSG_SEQ
    MOV CL, G1_LEVEL
    MOV CH, 0
    MOV SI, 0
G1_SHOW_LOOP:
    MOV DL, G1_SEQ[SI]
    MOV AH, 02H
    INT 21H
    MOV DL, ' '
    MOV AH, 02H
    INT 21H
    INC SI
    LOOP G1_SHOW_LOOP
    PRINT G1_MSG_ENTER
    RET
G1_SHOW_SEQUENCE ENDP

G1_GET_INPUT PROC
    PRINT G1_MSG_ASK
    MOV CL, G1_LEVEL
    MOV CH, 0
    MOV SI, 0
G1_INPUT_LOOP:
    MOV AH, 01H
    INT 21H
    MOV G1_INPUT[SI], AL
    INC SI
    LOOP G1_INPUT_LOOP
    RET
G1_GET_INPUT ENDP

G1_CHECK_INPUT PROC
    MOV G1_WRONG, 0
    MOV CL, G1_LEVEL
    MOV CH, 0
    MOV SI, 0
G1_CHECK_LOOP:
    MOV AL, G1_INPUT[SI]
    CMP AL, G1_SEQ[SI]
    JNE G1_SET_WRONG
    INC SI
    LOOP G1_CHECK_LOOP
    RET
G1_SET_WRONG:
    MOV G1_WRONG, 1
    RET
G1_CHECK_INPUT ENDP


; =====================================================================
; GAME 2 PROCEDURES
; =====================================================================
G2_DRAW_MAZE PROC
    CALL CLEAR_SCREEN
    MOV SI, OFFSET G2_MAZE
    MOV BH, 0
G2_ROW_LOOP:
    MOV BL, 0
G2_COL_LOOP:
    CMP BH, G2_PLAYER_ROW
    JNE G2_NORMAL_CHAR
    CMP BL, G2_PLAYER_COL
    JNE G2_NORMAL_CHAR
    MOV DL, 'P'
    JMP G2_SHOW_CHAR
G2_NORMAL_CHAR:
    MOV DL, [SI]
G2_SHOW_CHAR:
    MOV AH, 02H
    INT 21H
    INC SI
    INC BL
    CMP BL, G2_COLS
    JL G2_COL_LOOP
    PRINT GLOBAL_NEWLINE
    INC BH
    CMP BH, G2_ROWS
    JL G2_ROW_LOOP
    PRINT G2_MSG1
    PRINT G2_MSG2
    RET
G2_DRAW_MAZE ENDP

G2_MOVE_PLAYER PROC
    MOV AL, G2_PLAYER_ROW
    MOV G2_NEW_ROW, AL
    MOV G2_OLD_ROW, AL
    MOV AL, G2_PLAYER_COL
    MOV G2_NEW_COL, AL
    MOV G2_OLD_COL, AL
    
    CMP G2_KEY, 'w'
    JE G2_MOVE_UP
    CMP G2_KEY, 'W'
    JE G2_MOVE_UP
    CMP G2_KEY, 's'
    JE G2_MOVE_DOWN
    CMP G2_KEY, 'S'
    JE G2_MOVE_DOWN
    CMP G2_KEY, 'a'
    JE G2_MOVE_LEFT
    CMP G2_KEY, 'A'
    JE G2_MOVE_LEFT
    CMP G2_KEY, 'd'
    JE G2_MOVE_RIGHT
    CMP G2_KEY, 'D'
    JE G2_MOVE_RIGHT
    RET

G2_MOVE_UP:
    DEC G2_NEW_ROW
    JMP G2_CHECK_MOVE
G2_MOVE_DOWN:
    INC G2_NEW_ROW
    JMP G2_CHECK_MOVE
G2_MOVE_LEFT:
    DEC G2_NEW_COL
    JMP G2_CHECK_MOVE
G2_MOVE_RIGHT:
    INC G2_NEW_COL

G2_CHECK_MOVE:
    CALL G2_GET_MAZE_INDEX
    CMP BYTE PTR [SI], '#'
    JE G2_CANNOT_MOVE
    CMP BYTE PTR [SI], 'E'
    JE G2_FOUND_EXIT
    
    CALL G2_ERASE_OLD_PLAYER
    MOV AL, G2_NEW_ROW
    MOV G2_PLAYER_ROW, AL
    MOV AL, G2_NEW_COL
    MOV G2_PLAYER_COL, AL
    CALL G2_DRAW_PLAYER
    RET

G2_FOUND_EXIT:
    CALL G2_ERASE_OLD_PLAYER
    MOV AL, G2_NEW_ROW
    MOV G2_PLAYER_ROW, AL
    MOV AL, G2_NEW_COL
    MOV G2_PLAYER_COL, AL
    CALL G2_DRAW_PLAYER
    MOV G2_WIN, 1
    RET

G2_CANNOT_MOVE:
    RET
G2_MOVE_PLAYER ENDP

G2_GET_MAZE_INDEX PROC
    MOV AL, G2_NEW_ROW
    MOV BL, G2_COLS
    MUL BL
    MOV BL, G2_NEW_COL
    MOV BH, 0
    ADD AX, BX
    MOV SI, OFFSET G2_MAZE
    ADD SI, AX
    RET
G2_GET_MAZE_INDEX ENDP

G2_ERASE_OLD_PLAYER PROC
    MOV AH, 02H
    MOV BH, 00H
    MOV DH, G2_OLD_ROW
    MOV DL, G2_OLD_COL
    INT 10H
    MOV DL, '.'
    MOV AH, 02H
    INT 21H
    RET
G2_ERASE_OLD_PLAYER ENDP

G2_DRAW_PLAYER PROC
    MOV AH, 02H
    MOV BH, 00H
    MOV DH, G2_PLAYER_ROW
    MOV DL, G2_PLAYER_COL
    INT 10H
    MOV DL, 'P'
    MOV AH, 02H
    INT 21H
    RET
G2_DRAW_PLAYER ENDP


; =====================================================================
; GAME 3 PROCEDURES
; =====================================================================
G3_READ_NUMBER PROC NEAR
    MOV BX, 0           
G3_READ_CHAR:
    MOV AH, 01H         
    INT 21H
    CMP AL, 13          
    JE G3_END_READ         
    CMP AL, '0'
    JL G3_READ_CHAR
    CMP AL, '9'
    JG G3_READ_CHAR

    SUB AL, 48          
    MOV AH, 0           
    MOV CX, AX          

    MOV AX, BX
    MOV DX, 10
    MUL DX              
    
    ADD AX, CX
    MOV BX, AX          
    JMP G3_READ_CHAR       
G3_END_READ:
    MOV AX, BX          
    RET                 
G3_READ_NUMBER ENDP


; =====================================================================
; GAME 4 PROCEDURES (TIC-TAC-TOE)
; =====================================================================
G4_DRAW_BOARD PROC NEAR
    PRINT G4_MSG_TITLE

    LEA SI, G4_BOARD
    MOV CX, 3           
G4_DRAW_ROW:
    MOV AH, 02H
    MOV DL, ' '
    INT 21H
    MOV DL, [SI]        
    INT 21H
    MOV DL, ' '
    INT 21H
    MOV DL, '|'
    INT 21H
    MOV DL, ' '
    INT 21H
    MOV DL, [SI+1]      
    INT 21H
    MOV DL, ' '
    INT 21H
    MOV DL, '|'
    INT 21H
    MOV DL, ' '
    INT 21H
    MOV DL, [SI+2]      
    INT 21H
    
    ADD SI, 3           
    DEC CX
    CMP CX, 0
    JE G4_DRAW_DONE
    
    PRINT G4_DIVIDER
    PRINT GLOBAL_NEWLINE
    JMP G4_DRAW_ROW
    
G4_DRAW_DONE:
    PRINT GLOBAL_NEWLINE
    RET
G4_DRAW_BOARD ENDP

G4_GET_MOVE PROC NEAR
G4_INPUT_START:
    CMP G4_PLAYER, '1'
    JE G4_PROMPT_P1
    PRINT G4_MSG_P2
    JMP G4_DO_PROMPT
G4_PROMPT_P1:
    PRINT G4_MSG_P1
G4_DO_PROMPT:
    MOV AH, 01H
    INT 21H
    
    CMP AL, '1'
    JL G4_INVALID_MOVE
    CMP AL, '9'
    JG G4_INVALID_MOVE
    
    SUB AL, '1'
    MOV AH, 0
    MOV SI, AX          
    
    MOV AL, G4_BOARD[SI]
    CMP AL, 'X'
    JE G4_INVALID_MOVE
    CMP AL, 'O'
    JE G4_INVALID_MOVE
    
    MOV AL, G4_MARK
    MOV G4_BOARD[SI], AL
    RET

G4_INVALID_MOVE:
    PRINT G4_MSG_ERR
    JMP G4_INPUT_START
G4_GET_MOVE ENDP

G4_SWITCH_PLAYER PROC NEAR
    CMP G4_PLAYER, '1'
    JE G4_SET_P2
    MOV G4_PLAYER, '1'
    MOV G4_MARK, 'X'
    RET
G4_SET_P2:
    MOV G4_PLAYER, '2'
    MOV G4_MARK, 'O'
    RET
G4_SWITCH_PLAYER ENDP

G4_CHECK_WIN PROC NEAR
    MOV AL, G4_MARK
    
    CMP G4_BOARD[0], AL
    JNE G4_CHECK_R2
    CMP G4_BOARD[1], AL
    JNE G4_CHECK_R2
    CMP G4_BOARD[2], AL
    JE G4_WIN_FOUND

G4_CHECK_R2:
    CMP G4_BOARD[3], AL
    JNE G4_CHECK_R3
    CMP G4_BOARD[4], AL
    JNE G4_CHECK_R3
    CMP G4_BOARD[5], AL
    JE G4_WIN_FOUND

G4_CHECK_R3:
    CMP G4_BOARD[6], AL
    JNE G4_CHECK_C1
    CMP G4_BOARD[7], AL
    JNE G4_CHECK_C1
    CMP G4_BOARD[8], AL
    JE G4_WIN_FOUND

G4_CHECK_C1:
    CMP G4_BOARD[0], AL
    JNE G4_CHECK_C2
    CMP G4_BOARD[3], AL
    JNE G4_CHECK_C2
    CMP G4_BOARD[6], AL
    JE G4_WIN_FOUND

G4_CHECK_C2:
    CMP G4_BOARD[1], AL
    JNE G4_CHECK_C3
    CMP G4_BOARD[4], AL
    JNE G4_CHECK_C3
    CMP G4_BOARD[7], AL
    JE G4_WIN_FOUND

G4_CHECK_C3:
    CMP G4_BOARD[2], AL
    JNE G4_CHECK_D1
    CMP G4_BOARD[5], AL
    JNE G4_CHECK_D1
    CMP G4_BOARD[8], AL
    JE G4_WIN_FOUND

G4_CHECK_D1:
    CMP G4_BOARD[0], AL
    JNE G4_CHECK_D2
    CMP G4_BOARD[4], AL
    JNE G4_CHECK_D2
    CMP G4_BOARD[8], AL
    JE G4_WIN_FOUND

G4_CHECK_D2:
    CMP G4_BOARD[2], AL
    JNE G4_NO_WIN
    CMP G4_BOARD[4], AL
    JNE G4_NO_WIN
    CMP G4_BOARD[6], AL
    JE G4_WIN_FOUND

G4_NO_WIN:
    MOV G4_WINNER, 0
    RET
G4_WIN_FOUND:
    MOV G4_WINNER, 1
    RET
G4_CHECK_WIN ENDP

G4_CHECK_DRAW PROC NEAR
    MOV CX, 9
    LEA SI, G4_BOARD
G4_DRAW_LOOP:
    MOV AL, [SI]
    CMP AL, 'X'
    JE G4_NEXT_CELL
    CMP AL, 'O'
    JE G4_NEXT_CELL
    
    MOV AL, 0
    RET
G4_NEXT_CELL:
    INC SI
    LOOP G4_DRAW_LOOP
    
    MOV AL, 1
    RET
G4_CHECK_DRAW ENDP

END MAIN