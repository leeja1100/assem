INCLUDE Irvine32.inc

.data
titleMsg BYTE "===== SHAKESPEARE'S FIVE GREAT COMEDIES =====",0

menuMsg BYTE "1. Show Book List",0Dh,0Ah,
             "2. Borrow a Book",0Dh,0Ah,
             "3. Return a Book",0Dh,0Ah,
             "4. Show Available Books",0Dh,0Ah,
             "5. Exit",0Dh,0Ah,
             "Select: ",0

book1 BYTE "A Midsummer Night's Dream",0
book2 BYTE "The Merchant of Venice",0
book3 BYTE "The Taming of the Shrew",0
book4 BYTE "Twelfth Night",0
book5 BYTE "As You Like It",0

bookNames DWORD OFFSET book1, OFFSET book2, OFFSET book3, OFFSET book4, OFFSET book5

bookStatus BYTE 0,1,0,0,1

availableMsg BYTE " [Available]",0Dh,0Ah,0
borrowedMsg BYTE " [Borrowed]",0Dh,0Ah,0

numberPrompt BYTE "Enter book number (1-5): ",0
borrowOK BYTE "Borrow completed: ",0
returnOK BYTE "Return completed: ",0

alreadyBorrowed BYTE "This book is already borrowed.",0Dh,0Ah,0
notBorrowed BYTE "This book is not borrowed.",0Dh,0Ah,0
invalidMsg BYTE "Invalid number or menu choice.",0Dh,0Ah,0

availableCountMsg BYTE "Available books: ",0
borrowedCountMsg BYTE "Borrowed books: ",0
goodbyeMsg BYTE "Program ended.",0Dh,0Ah,0

availableCount DWORD 0
bookIndex DWORD 0
choice DWORD 0

.code

main PROC

MenuLoop:
    call Clrscr

    mov edx, OFFSET titleMsg
    call WriteString
    call Crlf

    mov edx, OFFSET menuMsg
    call WriteString

    call ReadInt
    mov choice, eax

    cmp choice, 1
    je DoList

    cmp choice, 2
    je DoBorrow

    cmp choice, 3
    je DoReturn

    cmp choice, 4
    je DoCount

    cmp choice, 5
    je DoExit

    mov edx, OFFSET invalidMsg
    call WriteString
    call WaitMsg
    jmp MenuLoop

DoList:
    call DisplayBooks
    call WaitMsg
    jmp MenuLoop

DoBorrow:
    call BorrowBook
    call WaitMsg
    jmp MenuLoop

DoReturn:
    call ReturnBook
    call WaitMsg
    jmp MenuLoop

DoCount:
    call CountBooks
    call WaitMsg
    jmp MenuLoop

DoExit:
    mov edx, OFFSET goodbyeMsg
    call WriteString
    exit

main ENDP

DisplayBooks PROC
    call Crlf
    mov ecx, 5
    mov esi, 0

ListLoop:
    mov eax, esi
    inc eax
    call WriteDec

    mov al, '.'
    call WriteChar

    mov al, ' '
    call WriteChar

    mov edx, [bookNames + esi*4]
    call WriteString

    mov al, [bookStatus + esi]
    cmp al, 0
    jne ListBorrowed

    mov edx, OFFSET availableMsg
    call WriteString
    jmp ListNext

ListBorrowed:
    mov edx, OFFSET borrowedMsg
    call WriteString

ListNext:
    inc esi
    loop ListLoop

    ret
DisplayBooks ENDP

BorrowBook PROC
    mov edx, OFFSET numberPrompt
    call WriteString

    call ReadInt

    cmp eax, 1
    jl BadBookNumber

    cmp eax, 5
    jg BadBookNumber

    dec eax
    mov bookIndex, eax
    mov esi, eax

    mov al, [bookStatus + esi]
    cmp al, 1
    je BorrowFail

    mov BYTE PTR [bookStatus + esi], 1

    mov edx, OFFSET borrowOK
    call WriteString

    mov edx, [bookNames + esi*4]
    call WriteString
    call Crlf

    ret

BorrowFail:
    mov edx, OFFSET alreadyBorrowed
    call WriteString
    ret

BadBookNumber:
    mov edx, OFFSET invalidMsg
    call WriteString
    ret

BorrowBook ENDP

ReturnBook PROC
    mov edx, OFFSET numberPrompt
    call WriteString

    call ReadInt

    cmp eax, 1
    jl BadReturnNumber

    cmp eax, 5
    jg BadReturnNumber

    dec eax
    mov bookIndex, eax
    mov esi, eax

    mov al, [bookStatus + esi]
    cmp al, 0
    je ReturnFail

    mov BYTE PTR [bookStatus + esi], 0

    mov edx, OFFSET returnOK
    call WriteString

    mov edx, [bookNames + esi*4]
    call WriteString
    call Crlf

    ret

ReturnFail:
    mov edx, OFFSET notBorrowed
    call WriteString
    ret

BadReturnNumber:
    mov edx, OFFSET invalidMsg
    call WriteString
    ret

ReturnBook ENDP

CountBooks PROC
    mov availableCount, 0
    mov esi, 0
    mov ecx, 5

CountLoop:
    cmp BYTE PTR [bookStatus + esi], 0
    jne CountNext

    inc availableCount

CountNext:
    inc esi
    loop CountLoop

    mov edx, OFFSET availableCountMsg
    call WriteString

    mov eax, availableCount
    call WriteDec
    call Crlf

    mov edx, OFFSET borrowedCountMsg
    call WriteString

    mov eax, 5
    sub eax, availableCount
    call WriteDec
    call Crlf

    ret
CountBooks ENDP

END main
