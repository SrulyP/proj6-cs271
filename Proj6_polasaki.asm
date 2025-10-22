TITLE String Primitives, Macros, and Lower Level Programming   (Proj6_polasaki.asm)

; Author: Israel Polasak
; Last Modified: 08/16/2024
; OSU email address: Polasaki@oregonstate.edu
; Course number/section:   CS271 Section 400
; Project Number: 6                Due Date: 08/16/2024
; Description: A program that takes a string integer from a user using a macro, and converts this 
;              string into an actual integer. The program then displays the values the user put in,
;              their sum, and their truncated average also using a macro.



INCLUDE Irvine32.inc

;------------------------------------ mGetString Macro --------------------------------
; This macro is used to obtain a string value that represents an integer, from the user.
;
; preconditions: Macro mDisplayString is defined.
;                
; postconditions: Global variable userValue contains the value that the user inputs, and 
;                 global variable stringSize contains the size in bytes of the string.
;
; receives: 
;   prompt - The prompt message that is displayed when the macro is called.
;   userValue - The string value that the user inputs
;   userValueSize - The size that the string the user inputs is allowed to be 
;   stringSize - The size of the string that the user inputs, in bytes.
;	 
; returns:
;   userValue - global variable that now contains the string the user inputted
;   stringSize - global variable that now contains the size in bytes of the string the user
;                inputted.
;------------------------------------------------------------------------------------------

mGetString	       MACRO prompt, userValue, userValueSize, stringSize	
	mDisplayString prompt      									 ; displays prompt by using the display macro
	PUSH		   EDX
	PUSH		   ECX
	PUSH           EAX

	MOV            EDX, userValue
	MOV            ECX, userValueSize
	CALL		   ReadString						             
	MOV            [userValue], EDX		
	MOV            [stringSize], EAX

	POP            EAX
	POP            ECX
	POP            EDX
ENDM


;------------------------------------ mDisplayString Macro -------------------------------
; This macro is used to display a string, functions like WriteString.
;
; preconditions: The string that the is to be displayed is defined and passed as a parameter.
;
; receives: 
;   stringToDisplay - The string that is displayed.
;------------------------------------------------------------------------------------------
mDisplayString    MACRO stringToDisplay
	PUSH          EDX
	MOV			  EDX,  stringToDisplay
	CALL          WriteString
	POP           EDX
ENDM


BUFF_LEN EQU 20

.data

introductionMsg	  BYTE     "String Primitives, Macros, and Lower Level Programming. Written by Israel Polasak.",13,10,0
promptValue       BYTE     "Please enter either a negative or a positive integer in decimal form: ",0
errorMsg          BYTE     "Error: The value you have entered is not valid. Either it was too large or too small, or it was not an integer. Try again.",13,10,13,10,0
displayArrayMsg   BYTE     "You have entered the following integers: ",0
displaySumMsg     BYTE     "The sum of your valid entered integers is ",0
displayAvgMsg     BYTE     "The average of your valid entered integers rounded to the first decimal place is ",0
arrayDisplayMsg   BYTE     "Of the integers you have entered, the following were valid: ",0
sumMsg            BYTE     "The sum of the valid integers is ",0
averageMsg        BYTE     "The average of the valid integers is ",0
userValueString   BYTE     16 DUP (?)
negativeFlag      DWORD    0
userValueTotal    SDWORD   0
userValuesArray   SDWORD   10 DUP (?)			
sum               SDWORD   0
average           SDWORD   ?
registerTemp      SDWORD   ?
userStringSize    SDWORD   ?



.code

main PROC
	PUSHAD
	MOV   EBP, ESP

; display introduction
	mDisplayString OFFSET introductionMsg


; ReadVal
	MOV   ECX, 10
	MOV   EDI, OFFSET userValuesArray
_readValLoop:
	PUSH  ECX
	MOV   userValueTotal, 0                                    ; reset the total for each loop

	PUSH  LENGTHOF userValueString
	PUSH  registerTemp
	PUSH  OFFSET   userValueTotal
	PUSH  userStringSize
	PUSH  OFFSET   userValueString
	PUSH  OFFSET   promptValue
	PUSH  OFFSET   errorMsg
	PUSH  negativeFlag 
    CALL  ReadVal  
	
	MOV   EAX,	  userValueTotal
	STOSD
	ADD   sum,    EAX
	LOOP  _readValLoop

; WriteVal

	; display the user array
	mDisplayString OFFSET arrayDisplayMsg
	MOV   EAX, 0
	MOV   ECX, LENGTHOF userValuesArray

_arrayDisplayLoop:
    PUSH  userValuesArray[EAX]  
    CALL  WriteVal
	INC   EAX
	MOV   AL, ','
	CALL  WriteChar 
	MOV   AL, ' '
	CALL  WriteChar 
	LOOP  _arrayDisplayLoop
	CALL  CrLf


	; display the sum
	mDisplayString OFFSET sumMsg
	MOV   EAX, sum
    PUSH  userValuesArray[EAX]                                  
	PUSH  sum
    CALL  WriteVal
	CALL  CrLf
	
	; display the average 
	mDisplayString OFFSET averageMsg
	CALL  CrLf

	POPAD
	POP   EBP
	RET

	Invoke ExitProcess,0	; exit to operating system
main ENDP


;----------------------------------------- ReadVal ------------------------------------------------
; This procedure is used to receive a string  that represents an integer from a user, and converts
; the value into an actual integer value and stores it.
;
; preconditions: Macros mGetString and mWriteString are defined.
;                
; postconditions: Register EAX is changed.
;
; receives: 
;   [EBP] = old EBP			           
;   [EBP + 4] = ret 	              
;   [EBP + 8] = negativeFlag - A flag to see if the value is negative (1 is negative, 0 is positive) 		          
;   [EBP + 12] = errorMsg - An error message if user input is invalid
;   [EBP + 16] = promptValue - A prompt message for the user to put in a value
;   [EBP + 20] = userValueString - The string that the user inputs that represents an integer  
;   [EBP + 24] = userStringSize - The length of the string that the user inputs
;   [EBP + 28] =  userValueTotal - A variable that holds the total in the calculations in conversion.
;   [EBP + 32] = registerTemp - A variable that acts as a temporary register since all other are full 
;   [EBP + 36] = LENGTHOF userValueString - The length of the users string.
;	 
; returns:
;   userValueTotal - global variable that now contains the value that the user has inputted as an
;                    integer instead of a string.
;---------------------------------------------------------------------------------------------------

ReadVal PROC

; Save registers
	PUSH  EBP
	MOV   EBP, ESP
	PUSHAD                   

; Set up destination to userValueTotal
	MOV   EDI, [EBP + 28]									

; Loop point: Prompt for user input and save string bytes amount in userStringLength
_promptNumber:
	mGetString [EBP + 16],[EBP + 20],[EBP + 36],[EBP + 24]	  ; promptValue, userValueString, LENGTHOF userValueString, userStringLength
	CLD
	MOV   ECX, [EBP + 24]									  ; stringSize into ECX to have the charLoop loop as many times as char in string.
	MOV   ESI, [EBP + 20]									  ; point source to userValueString

; check if first character in user string is a sign (+/-)
	LODSB													 
	CMP   AL, 43											 
	JE    _validInputPlus
	CMP   AL, 45										    
	JE    _negativeFlagSet
	MOV   ESI, [EBP + 20]									  ; if the first char was not a sign, point source again to the first char

; check if current char represents a valid integer
_convertCharLoop:
	LODSB													  ; load char of user string in sequence

	CMP   AL, 48											  ; ASCII values: 48 = 0; 57 = 9
	JL    _notValidInput
	CMP   AL, 57                       
	JG    _notValidInput

	; check if negativeFlag is set; if yes, continue on to _validInputNegative.
	MOV   EDX, 1
	CMP   [EBP + 8], EDX
	JE    _validInputNegative
	JMP   _validInput                                        ; if negative flag is not set                               
		
; Set negativeFlag if first char is -.
_negativeFlagSet:	
	MOV   EDX, 1
	MOV   [EBP + 8], EDX
	JMP _validInputPlus

; If first char was -:
_validInputNegative:

	; Convert the ASCII char to decimal integer value
	SUB   AL, 48
	MOVZX EAX, AL											  ; store AL in a temp register (since we change EAX) 
	MOV   [EBP + 32], EAX											 

  ; Add the integer value to the current total:			      10 * userValueTotal - new integer value 

	; 10 * userValueTotal
	MOV   EAX, [EDI]									 
	MOV   EBX, 10
	IMUL   EBX
	JO    _notValidInput
	MOV   EBX, EAX

	; - new integer value  													 
	SUB   EBX, [EBP + 32]								     
	JO    _notValidInput
	MOV   [EDI], EBX                                   
	JO    _notValidInput
	JMP	  _validInputPlus

; If ASCII represents a valid integer:
_validInput:

	; Convert the ASCII char to decimal integer value
	SUB   AL, 48
	MOVZX EAX, AL											  ; store AL in a temp register (since we change EAX) 
	MOV   [EBP + 32], EAX									
					 

 ; Add the integer value to the current total:			      10 * userValueTotal + new integer value 
	
	; 10 * userValueTotal
	MOV   EAX, [EDI]									     
	MOV   EBX, 10
	MUL   EBX
	JO    _notValidInput
	MOV   EBX, EAX
	
	; + new integer value 											 
	ADD   EBX, [EBP + 32]								      
	JO    _notValidInput
	MOV   [EDI], EBX                                   

; If first char was a plus sign, continue to the next char.
_validInputPlus:

	LOOP  _convertCharLoop
	JMP   _finishedConversions

; If char was not valid:
_notValidInput:
	MOV   ECX, 0
	MOV   [EDI], ECX                                          ; reset userValueTotal and ECX so it loops correctly for users next input 
	mDisplayString [EBP + 12]								  ; display errorMsg
	JMP   _promptNumber


_finishedConversions:	    
	MOV   EAX, [EBP + 28]                                     ; move back userValueTotal into EAX.

_doneValidation:
	POPAD
	POP   EBP
	RET   28
ReadVal ENDP


;----------------------------------------- WriteVal -----------------------------------------------
; This procedure is used to take an integer from user input and converts it into a string. The 
; procedure then displays this value. 
;
; preconditions: The macro mDisplayString is set up. An integer value is pushed onto the stack. 
;
; receives: 
;   [EBP] = old EBP
;   [EBP + 4] = ret;	   
;   [EBP + 8] = numToString - The integer value that is changed into a string (such as sum, average)     
;---------------------------------------------------------------------------------------------------

WriteVal PROC
	PUSH  EBP
	MOV   EBP, ESP 
	SUB   ESP, BUFF_LEN
	PUSHAD
	
	LEA   EDI, [EBP - BUFF_LEN]                               ; set EDI to point to buffer
	MOV   ESI, [EBP + 8]                                      ; make source numToString

_conversionStart:
	; check if the number is negative
	MOV   EAX, [EBP + 8]
	CMP   EAX, 0
    JGE   _positiveNum      

; if it is negative, put in a - sign, move on to next position.
	MOV   AL, '-'
	STOSB
	NEG   EAX                                                 ; make num pos. to avoid problems w/ division

_positiveNum:
    MOV   ECX, 0										      ; set char counter to 0

; value / 10, push EDX and inc ECX (char counter)
_divideLoop:
	MOV   EDX, 0                                              ; set EDX = 0 to store the remainder from the value/10
    MOV   EBX, 10
    DIV   EBX
    PUSH  EDX										          ; push the remainder onto the stack (so we can pop it later)
    INC   ECX											 	  ; increase the char counter (to know how many times we will pop EDX)
    CMP   EAX, 0                                              ; check if we have divided all integers
	JNE   _divideLoop    

; Loop to pop value, ECX = amount of EDX pushes were made
_popLoop:
    POP   EDX											      ; get the ASCII char from the stack.
	STOSB					 
	LOOP  _popLoop										 
   
	; add null terminator
    MOV   AL, 0
	STOSB
	
	LEA   EDI, [EBP - BUFF_LEN]
	mDisplayString EDI


	POPAD
	MOV   ESP, EBP
	POP   EBP
	RET   4
WriteVal ENDP


END main