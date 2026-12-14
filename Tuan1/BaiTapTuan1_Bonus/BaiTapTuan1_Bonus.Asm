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
	aLo dd 0
	aHi dd 0
	bLo dd 0
	bHi dd 0 

.code

TimChuSoTiepTheo proc
	kiemTraKiTu:
		mov bl, byte ptr [esi]
		cmp bl, 0
		je hetChuoi
		cmp bl, '0'
		jb kyTuTiep
		cmp bl, '9'
		jbe timThaySo
	kyTuTiep:
		inc esi
		jmp kiemTraKiTu 
	timThaySo:	
	hetChuoi:
		ret
TimChuSoTiepTheo endp

ChuoiThanhSo64 proc
	push ebx
	push ecx
	push edi
	
	xor edi, edi ; Lo 
	xor ecx, ecx ; Hi
	xor ebx, ebx
	
	docChuSo:
		mov bl, byte ptr [esi]
		cmp bl, '0'
		jb hetChuoiSo
		cmp bl, '9'
		ja hetChuoiSo
		sub ebx, '0'
		
		imul ecx, ecx, 10 ; ecx = ecx * 10
		mov eax, edi  ; eax = edi
		mov edx, 10  
		mul edx ; eax = eax * edx = eax * 10 = edi * 10  return edx:eax 
		mov edi, eax ; edi = eax ; eax luc nay se chua phan thap
		add ecx, edx ; ecx = ecx + edx ; edx luc nay chua chua phan cao 
	
		add edi, ebx ; edi = edi + ebx ; them vao edi tuc phan thap
		adc ecx, 0 ; ecx = ecx + 0 + CF ; xem co cong tran khong ? 
		
		inc esi 
		jmp docChuSo
		
	hetChuoiSo:
		mov eax, edi ; Lo ; Luc nay se chua phan thap
		mov edx, ecx ; Hi luc nay hi se chua phan cao 
		
	pop edi
	pop ecx
	pop ebx
	
	ret
ChuoiThanhSo64 endp


start:
	push offset InputData
	call ReadFileInput
	
	lea esi, InputData
	
	call TimChuSoTiepTheo
	call ChuoiThanhSo64
	
	mov aLo, eax
	mov aHi, edx 
	
	call TimChuSoTiepTheo
	call ChuoiThanhSo64
	
	mov bLo, eax
	mov bHi, edx
	
	mov eax, aLo
	mov edx, aHi
	sub eax, bLo 
	sbb edx, bHi
	jnc luuKetQua ;  Jump if Not Carry, jump if CF = 0 
	
	mov eax, bLo 
	mov edx, bHi
	sub eax, aLo
	sbb edx, aHi
	
	luuKetQua:
		mov aLo, eax
		mov aHi, edx
	
	lea edi, OutputData
	xor ebx, ebx
	mov ecx, 10
	
	again1:
		xor edx, edx ; edx:eax / ecx 
		mov eax, aHi ; eax = aHi
		div ecx ; edx:eax / aHi
		mov aHi, eax ; aHi = aHi / 10 
		mov eax, aLo 
		div ecx 
		mov aLo, eax ; aLo = aLo / 10
		add edx, '0' ; 
		push edx
		inc ebx
		mov eax, aHi
		or eax, aLo
		jnz again1
		
	again2:
		pop edx
		mov byte ptr [edi], dl 
		inc edi 
		dec ebx
		jnz again2
		
	push offset OutputData
	call WriteFileOutput
	push 0 
	call ExitProcess
	
	
	
end start

