.386 ; Cho phep dung lenh 386 , thanh ghi 32 bit 
.model flat, stdcall  ; Bo nho phang 32 bit, goi kieu stdcall
.stack 100h ; Khi bao stack 256 byte
option casemap :none  ; Phan biet hoa/thuong, vi du: Create File khac createfile
include user32.inc ; Khai bao prototype cac ham trong user32.dll
include kernel32.inc ; Khai bao prototype cac ham trong kernel32.dll
include windows.inc ; Khai bao cac hang so vi du: NULL, GENERIC_READ, OPEN_EXISTING, INVALID_HANDLE_VALUE
; Directives for the linker to link libraries
includelib c:\masm32\lib\user32.lib ; linker lien ket voi thu vien user32
includelib c:\masm32\lib\kernel32.lib ; linker lien ket voi thu vien kernel32 
.data
	szInputPath db "Input.txt",0 ; Khai bao ten file vao
	szOutputPath db "Output.txt",0 ; Khai bao ten file ra
	szErrorCaption	db "Error!",0 ; Tieu de bao loi 
	szErrorText		db "Cannot OpenFile", 0 ; Noi dung bao loi 
	szOutputString	db 100 dup (0) ; Mang 100 byte = 0 
.code 

ReadFileInput proc Buffer: dword ; 1 tham so dia chi vung nho de chua du lieu doc duoc
	LOCAL FileSizeHigh:dword 		;-8 , 32 bit cao cua kich thuoc file 
	LOCAL FileSize:dword			;-12 ,  32 bit thap cua kich thuoc file 
	LOCAL hHandleFileInput:dword	;-16 , handle cua file
	LOCAL nByteRead:dword			;-20 , so Byte doc duoc
	
	push NULL ; hTemplateFile
	push NULL ; dwFlagsAndAttributes
	push OPEN_EXISTING ; dwCreationDisposition
	push NULL ; lpSecurityAttributes 
	push FILE_SHARE_READ ; dwShareMode
	push GENERIC_READ ; dwDesiredAccess
	push offset szInputPath ; lpFileName
	Call CreateFile ; https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-createfilea
	
	mov  [ebp-16], eax
	;hHandleFileInput
	cmp  eax, INVALID_HANDLE_VALUE
	je	 errReadFileText
	
	lea  eax, [ebp-8]
			;FileSizeHigh
	push eax
	push [ebp -16] 
		;hHandleFileInput
	call GetFileSize 
	mov  [ebp -12], eax
		;FileSize
	
	push 0
	lea  eax, [ebp -20] ;nByteRead
	push eax
	push [ebp-12]	;FileSize
	push Buffer
	push [ebp-16]	;hHandleFileInput
	Call ReadFile 
	
	push [ebp-16]  	;hHandleFileInput
	call CloseHandle
	ret
	
	errReadFileText:
	push offset szErrorText
	call ErrorMessage
ReadFileInput endp


WriteFileOutput proc Buffer:dword
	LOCAL BufferLength:dword
	LOCAL hHandleFileOutput:dword
	LOCAL nByteWrite:dword
	
	push NULL
	push NULL
	push CREATE_ALWAYS
	push NULL
	push FILE_SHARE_READ
	push GENERIC_WRITE
	push offset szOutputPath
	Call CreateFile
	
	mov  hHandleFileOutput, eax
	cmp  eax, INVALID_HANDLE_VALUE
	je	 errWriteFileText

	
	push FILE_BEGIN
	push 0
	push 0
	push hHandleFileOutput
	call SetFilePointer
	
	push Buffer
	call lstrlen
	mov  BufferLength, eax
	
	push 0
	lea  eax, nByteWrite
	push eax
	push BufferLength
	push Buffer
	push hHandleFileOutput
	Call WriteFile 
	
	push hHandleFileOutput
	call CloseHandle
	
	ret

errWriteFileText:
	push offset szErrorText
	call ErrorMessage 
WriteFileOutput endp

ErrorMessage proc ErrText:DWORD
	push 0
	push offset szErrorCaption	; Caption
	push ErrText				; Text
	push 0
	call MessageBox
	ret
	
	push 0
	call ExitProcess
ErrorMessage endp
