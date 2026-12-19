.data
    szInputPath    db "input.txt",0
    szOutputPath   db "out.txt",0
    szErrorCaption db "Error",0
    szErrorText    db "Kiem tra input.txt va duong dan thu muc.",0
    szWriteError   db "Khong the ghi out.txt.",0
    hOutput        dd 0

.code
ErrorMessage proc ErrText:DWORD
    push MB_ICONERROR
    push offset szErrorCaption
    push ErrText
    push 0
    call MessageBoxA
    push 1
    call ExitProcess
ErrorMessage endp

ReadFileInput proc Buffer:DWORD
    LOCAL hInput:DWORD
    LOCAL nByteRead:DWORD

    push 0
    push FILE_ATTRIBUTE_NORMAL
    push OPEN_EXISTING
    push 0
    push FILE_SHARE_READ
    push GENERIC_READ
    push offset szInputPath
    call CreateFileA
    cmp eax, INVALID_HANDLE_VALUE
    je readError
    mov hInput, eax

    push 0
    lea eax, nByteRead
    push eax
    push MAX_PATH
    push Buffer
    push hInput
    call ReadFile
    test eax, eax
    jz readError

    push hInput
    call CloseHandle
    mov eax, nByteRead
    cmp eax, MAX_PATH
    jae readError
    mov edx, Buffer
    mov byte ptr [edx+eax], 0
    ret
readError:
    push offset szErrorText
    call ErrorMessage
ReadFileInput endp

OpenOutput proc
    push 0
    push FILE_ATTRIBUTE_NORMAL
    push CREATE_ALWAYS
    push 0
    push FILE_SHARE_READ
    push FILE_APPEND_DATA
    push offset szOutputPath
    call CreateFileA
    cmp eax, INVALID_HANDLE_VALUE
    je openError
    mov hOutput, eax
    ret
openError:
    push offset szWriteError
    call ErrorMessage
OpenOutput endp

WriteFileOutput proc Buffer:DWORD
    LOCAL nByteWrite:DWORD
    LOCAL BufferLength:DWORD

    push Buffer
    call lstrlenA
    mov BufferLength, eax

    push 0
    lea edx, nByteWrite
    push edx
    push eax
    push Buffer
    push hOutput
    call WriteFile
    test eax, eax
    jz writeError
    mov eax, nByteWrite
    cmp eax, BufferLength
    jne writeError
    ret
writeError:
    push offset szWriteError
    call ErrorMessage
WriteFileOutput endp