.386
.model flat, stdcall
.stack 4096
ExitProcess proto,dw

include Irvine32.inc

.DATA
title BYTE "Sorting Algorithms (Quick Sort, Merge Sort) in Assembly",0
origSize DWORD 10
OrigArr DWORD 34,12,78,56,9,0,23,45,67,11
QuickArr DWORD origSize DUP(?)
MergeArr DWORD origSize DUP(?)
TempArr DWORD origSize DUP(?)
msgOriginal BYTE "Original array:",0
msgQuickBefore BYTE "QuickSort (input):",0
msgQuickAfter BYTE "QuickSort (sorted):",0
msgMergeBefore BYTE "MergeSort (input):",0
msgMergeAfter BYTE "MergeSort (sorted):",0
comma BYTE ", ",0
nl BYTE 0Dh,0Ah,0
format BYTE "%d",0

.CODE
main PROC
    mov edx, OFFSET title
    call WriteString
    call Crlf

    mov eax, origSize
    mov ecx, eax
    mov esi, OFFSET OrigArr
    mov edi, OFFSET QuickArr
    xor ebx, ebx
copy_loop1:
    mov edx, [esi + ebx*4]
    mov [edi + ebx*4], edx
    inc ebx
    dec ecx
    jnz copy_loop1

    mov eax, origSize
    mov ecx, eax
    mov esi, OFFSET OrigArr
    mov edi, OFFSET MergeArr
    xor ebx, ebx
copy_loop2:
    mov edx, [esi + ebx*4]
    mov [edi + ebx*4], edx
    inc ebx
    dec ecx
    jnz copy_loop2

    mov edx, OFFSET msgOriginal
    call WriteString
    call Crlf
    mov eax, origSize
    mov esi, OFFSET OrigArr
    push eax
    push esi
    call PrintArray
    add esp,8

    call Crlf
    mov edx, OFFSET msgQuickBefore
    call WriteString
    call Crlf
    mov eax, origSize
    mov esi, OFFSET QuickArr
    push eax
    push esi
    call PrintArray
    add esp,8

    mov eax, 0
    mov ecx, origSize
    INVOKE QuickSort, 0, origSize-1

    call Crlf
    mov edx, OFFSET msgQuickAfter
    call WriteString
    call Crlf
    mov eax, origSize
    mov esi, OFFSET QuickArr
    push eax
    push esi
    call PrintArray
    add esp,8

    call Crlf
    mov edx, OFFSET msgMergeBefore
    call WriteString
    call Crlf
    mov eax, origSize
    mov esi, OFFSET MergeArr
    push eax
    push esi
    call PrintArray
    add esp,8

    INVOKE MergeSort, 0, origSize-1

    call Crlf
    mov edx, OFFSET msgMergeAfter
    call WriteString
    call Crlf
    mov eax, origSize
    mov esi, OFFSET MergeArr
    push eax
    push esi
    call PrintArray
    add esp,8

    call Crlf
    invoke ExitProcess,0
main ENDP

PrintArray PROC uses esi eax ecx edx
    push ebp
    mov ebp,esp
    mov esi, [ebp+8]
    mov eax, [ebp+12]
    mov ecx, eax
    xor ebx, ebx
print_loop:
    mov edx, [esi + ebx*4]
    push edx
    push OFFSET format
    call WriteInt
    add esp,8
    cmp ebx, ecx-1
    je print_end
    mov edx, OFFSET comma
    call WriteString
    inc ebx
    jmp print_loop
print_end:
    call Crlf
    pop ebp
    ret 8
PrintArray ENDP

QuickSort PROC
    push ebp
    mov ebp, esp
    mov eax, [ebp+8]
    mov ebx, [ebp+12]
    cmp eax, ebx
    jge qs_end
    push eax
    push ebx
    call Partition
    add esp,8
    mov esi, eax
    dec esi
    push esi
    push [ebp+8]
    call QuickSort
    add esp,8
    mov edi, eax
    push [ebp+12]
    push edi
    call QuickSort
    add esp,8
qs_end:
    pop ebp
    ret 8
QuickSort ENDP

Partition PROC
    push ebp
    mov ebp, esp
    mov edx, [ebp+8]
    mov ecx, [ebp+12]
    mov eax, edx
    add eax, ecx
    shr eax,1
    mov esi, OFFSET QuickArr
    mov ebx, [esi + eax*4]
    mov edi, edx
    mov eax, ecx
part_loop:
    mov eax, OFFSET QuickArr
    mov eax, [eax + edi*4]
    cmp eax, ebx
    jge part_i_done
    inc edi
    jmp part_loop
part_i_done:
part_j_loop:
    mov eax, OFFSET QuickArr
    mov eax, [eax + ecx*4]
    cmp eax, ebx
    jle part_j_done
    dec ecx
    jmp part_j_loop
part_j_done:
    cmp edi, ecx
    jg part_ret
    push edi
    push ecx
    call SwapQuick
    add esp,8
    inc edi
    dec ecx
    jmp part_loop
part_ret:
    mov eax, edi
    pop ebp
    ret 8
Partition ENDP

SwapQuick PROC
    push ebp
    mov ebp, esp
    mov esi, [ebp+8]
    mov edi, [ebp+12]
    mov ebx, OFFSET QuickArr
    mov eax, [ebx + esi*4]
    mov edx, [ebx + edi*4]
    mov [ebx + esi*4], edx
    mov [ebx + edi*4], eax
    pop ebp
    ret 8
SwapQuick ENDP

MergeSort PROC
    push ebp
    mov ebp, esp
    mov eax, [ebp+8]
    mov ebx, [ebp+12]
    cmp eax, ebx
    jge ms_end
    mov ecx, eax
    add ecx, ebx
    shr ecx,1
    push eax
    push ecx
    call MergeSort
    add esp,8
    push ecx
    inc ecx
    push ebx
    push ecx
    call MergeSort
    add esp,12
    push eax
    push ebx
    push [ebp+8]
    push ecx
    call Merge
    add esp,16
ms_end:
    pop ebp
    ret 8
MergeSort ENDP

Merge PROC
    push ebp
    mov ebp, esp
    mov esi, [ebp+8]
    mov edi, [ebp+12]
    mov edx, [ebp+16]
    mov ecx, [ebp+20]
    mov ebx, OFFSET MergeArr
    mov eax, esi
    mov ebp, edx
    mov edx, ecx
    mov ecx, OFFSET TempArr
merge_loop:
    cmp eax, ebp
    jg left_done
    cmp edx, edi
    jg right_done
    mov esi, [ebx + eax*4]
    mov edi, [ebx + edx*4]
    cmp esi, edi
    jle take_left
    mov edi, [ebx + edx*4]
    mov [ecx + ebx*0], edi
    inc edx
    jmp store_inc
take_left:
    mov edi, [ebx + eax*4]
    mov [ecx + ebx*0], edi
    inc eax
store_inc:
    add ecx,4
    jmp merge_loop
left_done:
    cmp eax, ebp
    jg copy_right
copy_left_tail:
    mov edi, [ebx + eax*4]
    mov [ecx + ebx*0], edi
    inc eax
    add ecx,4
    cmp eax, ebp
    jle copy_left_tail
    jmp after_copy
copy_right:
    cmp edx, edi
    jg after_copy
copy_right_tail:
    mov edi, [ebx + edx*4]
    mov [ecx + ebx*0], edi
    inc edx
    add ecx,4
    cmp edx, edi
    jle copy_right_tail
after_copy:
    mov esi, OFFSET TempArr
    mov edi, [ebp+8]
    mov ecx, [ebp+12]
    xor ebx, ebx
copy_back:
    cmp edi, ecx
    jg copy_back_end
    mov eax, [esi + ebx*4]
    mov [MergeArr + edi*4], eax
    inc edi
    inc ebx
    jmp copy_back
copy_back_end:
    pop ebp
    ret 16
Merge ENDP

END main
