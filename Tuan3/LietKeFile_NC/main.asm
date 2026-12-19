.386
.model flat, stdcall
.stack 100h
option casemap:none

include user32.inc
include kernel32.inc
include windows.inc
include IO.asm

includelib \masm32\lib\kernel32.lib
includelib \masm32\lib\user32.lib

.data
    question db "Ban co muon xem out.txt khong?",0
    cmdLine  db "notepad.exe out.txt",0
    slash db "\",0
    crlf     db 13,10,0
    folder   db MAX_PATH dup (0)
.code

DuyetThuMuc proc uses esi
    LOCAL hFind:DWORD
    LOCAL findData:WIN32_FIND_DATAA
    LOCAL lenFolder:DWORD
    push offset folder
    call lstrlen 
    mov lenFolder, eax

    mov folder[eax], '\'
    mov folder[eax+1], '*'
    mov folder[eax+2], 0
    
    lea eax, findData
    push eax
    push offset folder
    call FindFirstFileA

    cmp eax, INVALID_HANDLE_VALUE
    je failed

    mov hFind, eax
    mov eax, lenFolder
    mov folder[eax+1], 0

currentEntry:
    lea esi, findData.cFileName
    cmp byte ptr [esi], "."
    jne appendName
    cmp byte ptr [esi+1], 0
    je nextEntry
    cmp byte ptr [esi+1], "."
    jne appendName
    cmp byte ptr [esi+2], 0
    je nextEntry
   
appendName:
    push offset folder
    call WriteFileOutput
    push esi 
    call WriteFileOutput
    test findData.dwFileAttributes, FILE_ATTRIBUTE_DIRECTORY
    jz endLine
    push offset slash
    call WriteFileOutput
endLine:
    push offset crlf
    call WriteFileOutput
    test findData.dwFileAttributes, FILE_ATTRIBUTE_DIRECTORY
    jz nextEntry
    push esi
    push offset folder
    call lstrcatA
    call DuyetThuMuc
    mov eax, lenFolder
    mov folder[eax+1], 0
nextEntry:
    lea eax, findData
    push eax
    push hFind
    call FindNextFileA
    cmp eax, 0
    jne currentEntry
    
    call GetLastError
    cmp eax, ERROR_NO_MORE_FILES
    jne  failed
    push hFind
    call FindClose
done:
    ret
DuyetThuMuc endp

start:
    push offset folder
    call ReadFileInput
    
    call OpenOutput
    call DuyetThuMuc
    
    push hOutput
    call CloseHandle

    push MB_YESNO   
    push offset szOutputPath
    push offset question
    push 0
    call MessageBoxA
    cmp eax, IDYES
    jne finish
    
    push SW_SHOWNORMAL
    push offset cmdLine
    call WinExec
    jmp finish

failed:
    push OFFSET szErrorText
    call ErrorMessage
finish:
    push 0
    call ExitProcess
end start
