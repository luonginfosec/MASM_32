.386 ; Cho phep dung lenh 386 , thanh ghi 32 bit 
.model flat, stdcall  ;32 bit memory model
.stack 100h ; Khi bao stack 256 byte
option casemap :none  ; Phan biet hoa/thuong, vi du: Create File khac createfile
include user32.inc ; Khai bao prototype cac ham trong user32.dll
include kernel32.inc ; Khai bao prototype cac ham trong kernel32.dll
include IO.asm ; Dung thu vien IO.asm
; Directives for the linker to link libraries
includelib c:\masm32\lib\user32.lib
includelib c:\masm32\lib\kernel32.lib
.data
	InputData db 100 dup (0)
	OutputData db 100 dup (0)
	so dd 0
	so1 dd 0
	count db 0
.code

TimChuSoTiepTheo proc
	kiemTraKiTu:
		mov bl, byte ptr [esi]
		cmp bl, 0
		je  hetChuoi       
		cmp bl, '0'
		jb  kyTuTiep
		cmp bl, '9'
		jbe timThaySo      
	kyTuTiep:
		inc esi
		jmp kiemTraKiTu
	timThaySo:
		ret                
	hetChuoi:
		ret               
TimChuSoTiepTheo endp

ChuoiThanhSo proc
	xor eax, eax 
	xor ebx, ebx
	docChuSo:
		mov bl, byte ptr [esi]
		cmp bl, '0'
		jb hetChuoiSo
		cmp bl, '9'
		ja hetChuoiSo ; jump if above
		sub bl, '0'
		imul eax, eax, 10 
		add eax, ebx
		inc esi 
		jmp docChuSo
	hetChuoiSo:	
		ret
ChuoiThanhSo endp


start:
	push offset InputData
	call ReadFileInput
	
	; Bat dau code tu day, Ghi ket qua vao OutputData
	;--------------------------------------
	
	lea esi, InputData
	
	call TimChuSoTiepTheo
	call ChuoiThanhSo
	
	mov so, eax 
	
	call TimChuSoTiepTheo
	call ChuoiThanhSo
	
	mov so1, eax 
	
	
	mov eax, so 
	mov ebx, so1
	
	cmp eax, ebx
	jbe xong
	mov so, ebx
	mov so1, eax
	
	xong:
	
	mov eax, so1
	mov ebx, so
	sub eax, ebx
	
	mov so, eax
	
	;--------------------------------------
	
	; Ket thuc code o day
	lea edi,OutputData
		mov ecx,10
		mov eax,so
		again1:
			mov edx,0
			div ecx ; edx:eax : ecx => eax , edx  
			add edx,30h ; cong de ra so
			push edx 
			inc count ; tang bien diem 
			cmp eax,0
			jne again1  ; doan nay de dem so chu so
		again2: 
			pop edx 
			mov byte ptr[edi],dl;
			dec count
			inc edi
			cmp count,0
			jne again2 ; Gan chuoi vao edi

	push offset OutputData
	call WriteFileOutput
	push 0
	Call ExitProcess
end start

