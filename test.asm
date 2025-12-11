; --------------- получение элемента из массива
.data
    numbers dword 11, 12, 13, 14, 15, 16, 17, 18
.code
main proc
    lea rbx, numbers         ; загружаем в регистр RBX адрес переменной numbers
    mov rsi, 5               ; индекс получаемого двойного слова - получаем 6 элемент
    mov eax, [rbx + rsi*4]   ; в регистр EAX загружаем данные с адреса [rbx + rsi*4], то есть число 16
    ret
main endp
end

; ---------------- стек
.code
main proc
    sub rsp, 16          ; резервируем в стеке 16 байт
    mov byte ptr [rsp], 10        ; по адресу в RSP помещаем число 10
    mov byte ptr [rsp+1], 11      ; по адресу в RSP+1 помещаем число 11

    movzx rax, byte ptr [rsp]      ; RAX = 10
    add rsp, 16         ; восстанавливаем данные из стека
    ret
main endp
end

; -------------- указатели
.data
    nums dword 11, 12, 13, 14, 15, 16
    p qword ?
.code
main proc
    ; установка указателя
    mov rax, offset nums + 4    ; загружаем адрес переменной nums + 4
    mov p, rax                  ; сохраняем адрес в переменную p

    ; получение данных по указателю
    mov rbx, p              ; в rbx помещаем адрес из переменной p
    mov rax, [rbx]          ; обращаемся по адресу из rbx
    ret
main endp
end

; -------- строки
.data
    text byte "Hello", 0
.code
main proc
    lea rbx, text
    xor rax, rax    ; в регистре RAX по умолчанию 0
startWhile:
    cmp byte ptr [rbx+rax*1], 0     ; сравниваем значение по адресу [rbx+rax*1] c 0
    je endWhile                 ; если дошли до нулевого байта, выходим из цикла
    inc rax                     ; увеличиваем счетчик на 1
    jmp startWhile              ; переходим обратно к startWhile
endWhile:
    ret
main endp
end
;-----------------------------------------------
.data
    text byte textLength, "Hello World"
    textLength = $-text-1
.code
main proc
    lea rbx, text
    mov rax, textLength     ; в регистре RAX - 11
    ret
main endp
end

; -------- сортировка массива ---------
.data
    ; массив для сортировки:
    numbers dword 2, 1, 14, 11
        dword 5, 9, 4, 10
        dword 6, 8, 16, 12
        dword 7, 3, 15, 13
    elemSize = 4    ; размер одного элемента
    numbersLength = ($ - numbers) / elemSize  ; число элементов
    swap byte ? ; swap - индикатор, был ли на предыдущей итерации обмен значениями
.code

; Параметры
; в RCX - адрес массива
; в RDX - количество элементов
sort proc
    dec rdx ; нам надо пройти на 1 цикл меньше, поэтому уменьшаем на 1
; внешний цикл:
outer:
    mov swap, 0
    xor rbx, rbx    ; RBX = 0 - счетчик проверенных элементов
inner:
    cmp rbx, rdx    ; пока не сравним все элементы, то есть RBX < RDX
    jnb innerEnd
    mov eax, [rcx + rbx*elemSize]  ; EAX = numbers[RBX]
    cmp eax, [rcx + rbx*elemSize + elemSize] ; сравниваем, большем ли число из EAX, чем numbers[RBX + 1]
    jna withoutSwap ; если EAX не больше, то переходим к метке withoutSwap

    ; если же numbers[RBX] > numbers[RBX + 1], то обмениваем значениями
    mov r8d, [rcx + rbx*elemSize + elemSize]
    mov [rcx + rbx*elemSize + elemSize], eax
    mov [rcx + rbx*elemSize], r8d
    mov swap, 1          ; устанавливаем, что был совершен обмен
withoutSwap:
    inc rbx         ; увеличиваем счетчик элементов
    jmp inner       ; переход для сравнения новой пары элементов
; Если был совершен обмен, то переходим обратно к outer
innerEnd:
    cmp swap, 1
    je outer
    ret
sort endp

main proc
    lea rcx, numbers
    mov rdx, numbersLength ; 16 элементов в массиве
    call sort

    ; для примера получим последний элемент
    lea rbx, numbers
    mov eax, [rbx + (numbersLength-1) * elemSize ]
    ret
main endp
end

; --------------- двуменрный массив

.data
    numbers dword 1, 2, 3, 4
            dword 5, 6, 7, 8
            dword 9, 10, 11, 12
    elemSize = 4    ; размер одного элемента - dword
    rows = 3        ; кол-во строк
    cols =  4       ; кол-во столбцов

    rowIndex dword 1     ; обращаемся к 2-й строке
    colIndex dword 2     ; обращаемся к 3-му столбцу

; Нам надо получить [rbx + (cols * rowIndex + colIndex) * elemSize]
.code
main proc
    lea rbx, numbers    ; в RBX - адрес массива numbers
    xor rdx, rdx
    mov edx, rowIndex   ; в RDX индекс строки - rowIndex
    imul edx, cols      ; cols * rowIndex
    add edx, colIndex   ; cols * rowIndex + colIndex
    mov eax, [rbx + rdx * elemSize]    ; EAX = 7
    ret
main endp
end

; --------------------------- структруры
point struct    ; структура представляет точку
    x word ?    ; координата Х
    y word ?    ; координата Y
point ends

.data
    center point {}
.code
main proc
    mov rdx, 5
    mov center.x, 6
    mov center.y, dx

    xor rax, rax
    mov ax, word ptr center.y    ; EAX = 5
    ret
main endp
end

; -------------------- объединения
char union    ; структура представляет символ таблицы ASCII
    letter byte ?       ; символ
    num_code dword ?    ; его числовой код
char ends

.data
    symbol char {}
.code
main proc
    mov rdx, "c"
    mov symbol.letter, dl       ; устанавливаем значение letter
    mov eax, symbol.num_code    ; EAX = 99 - код символа c
    ret
main endp
end

; Здесь в регистр rdx помещается символ "c", который имеет код 99 в таблице ASCII.
; Далее этот символ передаем в переменную letter. Но поскольку переменная letter представляет младший байт
; переменной num_code, то num_code также будет содержать значение 99.

; ------------------- условия

.data
    a dword 24
    b dword 22
.code
main proc
    mov eax, a
begin_if:
    cmp eax, b      ; сравниваем a и b
    jne else_if     ; если условие не верно - к метке else_if
    mov eax, 1      ; если a и b равны
    jmp end_if      ; в конец конструкции id
else_if:
    mov eax, 0      ; если a и b не равны
end_if:
    ret
main endp
end

; -------- while

data
    i dword 0
.code
main proc
    mov i, 0
while_start:
    cmp i, 10
    jnl while_end   ; если i не меньше 10, переход к метке while_end
    ; выполняемые действия
    inc i
    jmp while_start
while_end:
    mov eax, i      ; EAX = 10
    ret
main endp
end

; ------ do while

.code
main proc
    mov eax, 1          ; помещаем в регистр EAX  число 1
do_while:
    ; выполняемые действия
    add eax, 1      ; действия цикла - EAX = EAX + 1
    cmp eax, 10      ; сравнивание значение регистра EAX с числом 10
    jl do_while     ; если EAX меньше 10, переход к метке do_while
    ret
main endp
end

; ----- стек фрейма и локальные переменные

; other: имеет свои локалки и возвращает (локалка1 + локалка2)
other proc
    push rbp
    mov  rbp, rsp
    sub  rsp, 8               ; два локала: [rbp-4], [rbp-8]

    mov  dword ptr [rbp-4], 3 ; локалка1 = 3
    mov  [rbp-8], edx         ; локалка2 = второй аргумент (edx)

    mov  eax, [rbp-4]
    add  eax, [rbp-8]         ; eax = локалка1 + локалка2

    mov  rsp, rbp
    pop  rbp
    ret
other endp

; sum: сохраняет свои локалки, вызывает other (до mov rsp, rbp)
sum proc
    push rbp
    mov  rbp, rsp
    sub  rsp, 8               ; два локала: [rbp-4], [rbp-8]

    mov  dword ptr [rbp-4], 7 ; локалка1 = 7
    mov  [rbp-8], ecx         ; локалка2 = ecx (первый аргумент sum)

    ; подготовка аргументов для other: other(arg1 = [rbp-4], arg2 = [rbp-8])
    mov  ecx, dword ptr [rbp-4]
    mov  edx, dword ptr [rbp-8]
    call other                ; <-- rbp остаётся стабильным, rsp изменится временно

    ; результат other в eax (и rax)
    ; здесь можно использовать eax; Epilog ниже
    mov  rsp, rbp
    pop  rbp
    ret
sum endp

main proc
    mov  rcx, 12
    call sum       ; ожидаемо RAX = other(7,12) = 3 + 12 = 15
    ret
main endp
end
