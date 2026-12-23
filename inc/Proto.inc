; Prototipi di funzione per un facile accesso da tutto il progetto

; file WinMain.asm
WinMain 		proto :DWORD, :DWORD, :DWORD, :DWORD

; file RegisterWindowMainClass.asm
RegisterWindowMainClass proto

; file MainWndProc.asm
MainWndProc 		proto :DWORD, :DWORD, :DWORD, :DWORD

; file FrameBuffer.asm
CreateFrameBuffer	proto :DWORD, :DWORD, :DWORD
DestroyFrameBuffer	proto :DWORD
ClearBuffer		proto :DWORD, :DWORD
PutPixel		proto :DWORD, :DWORD, :DWORD, :DWORD 
ReadPixel           	proto :DWORD, :DWORD, :DWORD

; file Lines.asm
DrawLineDDA		proto :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD

; file Text.asm
DrawCharStroke		proto :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
DrawStringStroke	proto :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD

; file TextMatrix.asm
DrawCharMatrix     	proto :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
DrawStringMatrix    	proto :DWORD, :DWORD, :DWORD, :DWORD, :DWORD

; file DisplayFile.asm
DfReset             	proto
DfPutPoint          	proto :DWORD, :DWORD, :DWORD
DfGetPoint          	proto :DWORD, :DWORD, :DWORD, :DWORD
DfEnter             	proto :DWORD
MoveAbs2            	proto :DWORD, :DWORD
LineAbs2            	proto :DWORD, :DWORD
MoveRel2            	proto :DWORD, :DWORD
LineRel2            	proto :DWORD, :DWORD

; file Interpreter.asm
NdcToPixelX         proto :DWORD, :SDWORD
NdcToPixelY         proto :DWORD, :SDWORD
DoMove              proto :DWORD, :SDWORD, :SDWORD
DoLine              proto :DWORD, :SDWORD, :SDWORD
Interpret           proto :DWORD, :DWORD, :DWORD

; file DisplayControl.asm
NewFrame            proto
Display             proto
DfInitialize        proto
MakePictureCurrent  proto :DWORD






; file TestDraw.asm
TestDraw           proto :DWORD
TestLines	   proto :DWORD
TestStroke	   proto :DWORD
TestMatrix	   proto :DWORD
TestDisplayFile	   proto :DWORD
TestHouses         proto :DWORD
House              proto
TestFramesStart    proto :DWORD
TestFramesTick     proto :DWORD