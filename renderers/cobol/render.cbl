       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG-VAL          PIC X(10).
       01 V1               PIC 9(3).
       01 V2               PIC 9(3).
       01 V3               PIC 9(3).
       01 V4               PIC 9(3).
       01 X1               PIC 9(3) VALUE 20.
       01 X2               PIC 9(3) VALUE 80.
       01 X3               PIC 9(3) VALUE 140.
       01 X4               PIC 9(3) VALUE 200.
       01 IDX-X            PIC 9(3).
       01 IDX-Y            PIC 9(3).
       01 R                PIC 9(3).
       01 G                PIC 9(3).
       01 B                PIC 9(3).
       01 H                PIC 9(3).
       01 CURV             PIC 9(3).
       01 DISP-R           PIC ZZ9.
       01 DISP-G           PIC ZZ9.
       01 DISP-B           PIC ZZ9.
       01 OUT-LINE         PIC X(20).
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           ACCEPT ARG-VAL FROM ARGUMENT-VALUE
           MOVE FUNCTION NUMVAL(ARG-VAL) TO V1
           ACCEPT ARG-VAL FROM ARGUMENT-VALUE
           MOVE FUNCTION NUMVAL(ARG-VAL) TO V2
           ACCEPT ARG-VAL FROM ARGUMENT-VALUE
           MOVE FUNCTION NUMVAL(ARG-VAL) TO V3
           ACCEPT ARG-VAL FROM ARGUMENT-VALUE
           MOVE FUNCTION NUMVAL(ARG-VAL) TO V4

           DISPLAY "P3"
           DISPLAY "240 120"
           DISPLAY "255"

           PERFORM VARYING IDX-Y FROM 0 BY 1 UNTIL IDX-Y > 119
               PERFORM VARYING IDX-X FROM 0 BY 1 UNTIL IDX-X > 239
                   MOVE 13 TO R
                   MOVE 17 TO G
                   MOVE 23 TO B

                   IF IDX-X >= X1 AND IDX-X < X1 + 30
                       COMPUTE H ROUNDED = V1 * 90 / 100
                       IF IDX-Y >= 110 - H AND IDX-Y < 110
                           MOVE V1 TO CURV
                           PERFORM SET-TIER
                       END-IF
                   END-IF
                   IF IDX-X >= X2 AND IDX-X < X2 + 30
                       COMPUTE H ROUNDED = V2 * 90 / 100
                       IF IDX-Y >= 110 - H AND IDX-Y < 110
                           MOVE V2 TO CURV
                           PERFORM SET-TIER
                       END-IF
                   END-IF
                   IF IDX-X >= X3 AND IDX-X < X3 + 30
                       COMPUTE H ROUNDED = V3 * 90 / 100
                       IF IDX-Y >= 110 - H AND IDX-Y < 110
                           MOVE V3 TO CURV
                           PERFORM SET-TIER
                       END-IF
                   END-IF
                   IF IDX-X >= X4 AND IDX-X < X4 + 30
                       COMPUTE H ROUNDED = V4 * 90 / 100
                       IF IDX-Y >= 110 - H AND IDX-Y < 110
                           MOVE V4 TO CURV
                           PERFORM SET-TIER
                       END-IF
                   END-IF

                   MOVE R TO DISP-R
                   MOVE G TO DISP-G
                   MOVE B TO DISP-B
                   DISPLAY FUNCTION TRIM(DISP-R) " "
                       FUNCTION TRIM(DISP-G) " "
                       FUNCTION TRIM(DISP-B)
               END-PERFORM
           END-PERFORM
           STOP RUN.

       SET-TIER.
           IF CURV < 20
               MOVE 128 TO R MOVE 128 TO G MOVE 128 TO B
           ELSE IF CURV < 35
               MOVE 200 TO R MOVE 60 TO G MOVE 60 TO B
           ELSE IF CURV < 50
               MOVE 220 TO R MOVE 140 TO G MOVE 40 TO B
           ELSE IF CURV < 65
               MOVE 220 TO R MOVE 210 TO G MOVE 60 TO B
           ELSE IF CURV < 80
               MOVE 110 TO R MOVE 200 TO G MOVE 90 TO B
           ELSE IF CURV < 92
               MOVE 70 TO R MOVE 190 TO G MOVE 210 TO B
           ELSE
               MOVE 190 TO R MOVE 90 TO G MOVE 220 TO B
           END-IF.
