;- ● TOP
; AZJIO 11.05.2024
; регулировка звука

EnableExplicit

Global *Lang, UserIntLang
If OpenLibrary(0, "kernel32.dll")
	*Lang = GetFunction(0, "GetUserDefaultUILanguage")
	If *Lang
		UserIntLang = CallFunctionFast(*Lang)
	EndIf
	CloseLibrary(0)
EndIf


Global Dim Lng.s(8)
Lng(1) = "Create a shortcut?"
Lng(2) = "Yes - create shortcut"
Lng(3) = "No - delete"
Lng(4) = "Cancel - do nothing"
Lng(5) = "Error"
Lng(6) = "Failed to remove shortcut"
Lng(7) = "Startup"
Lng(8) = "Exit"

If UserIntLang = 1049
	Lng(1) = "Создать ярлык?"
	Lng(2) = "Да - создать ярлык"
	Lng(3) = "Нет - удалить"
	Lng(4) = "Отмена - ничего не делать"
	Lng(5) = "Ошибка"
	Lng(6) = "Не удалось удалить ярлык"
	Lng(7) = "Автозагрузка"
	Lng(8) = "Выход"
EndIf

; ts-soft, netmaestro
; https://www.purebasic.fr/english/viewtopic.php?p=403838#p403838
XIncludeFile "VolumeControl.pbi"
XIncludeFile "ForVolCon.pb"


;- ● #Constants
#Window = 0
#ImgGdg = 0
#Image = 0
#Menu = 0
#TrayIcon = 0
#Timer = 0
#Font = 0

Enumeration MenuItem
	#Exit
	#Startup
EndEnumeration



; Macro LOWORD(dwValue)
; 	(dwValue & $FF)
; EndMacro

; Macro HIWORD(dwValue)
; 	(dwValue >> 16)
; EndMacro

Enumeration #WM_USER + 1
	#WM_USER_MOUSEWHEEL
EndEnumeration

Structure MSLLHOOKSTRUCT
	pt.point
	mouseData.l
	flags.l
	time.l
	*dwExtraInfo
EndStructure

Declare SetSoundLevel()

;- ● Global
Global MouseWheelHook, MouseWheelWindow, MouseWheelDir, KeyHook
Global Mute = MediaGetMute(), press, TimerRequired
Global dh, dw, indX, indY
Global pt.POINT
Global g_pos, oldpos
Global x54, y104, xt, x2, w50, xt12, xt4, xt20, y40
Global ini$
Global ColorIndicator = $339933
Global ColorBackground = $99FF99

Global DPI.d = 1
Define hDC0 = GetWindowDC_(0)
DPI.d = GetDeviceCaps_(hDC0, #LOGPIXELSY)/96
ReleaseDC_(0, hDC0)
x54 = 54 * DPI
y104 = 104 * DPI
x2 = 2 * DPI
w50 = 50 * DPI
xt12 = 12 * DPI
xt4 = 4 * DPI
xt20 = 20 * DPI
y40 = 40 * DPI

ExamineDesktops()
dw = DesktopWidth(0)
dh = DesktopHeight(0)


Procedure numICO(g_pos)
	Protected nICO
	Select g_pos
		Case 0 To 5
			nICO = 1
		Case 6 To 15
			nICO = 2
		Case 16 To 25
			nICO = 3
		Case 26 To 35
			nICO = 4
		Case 36 To 45
			nICO = 5
		Case 46 To 55
			nICO = 6
		Case 56 To 65
			nICO = 7
		Case 66 To 75
			nICO = 8
		Case 76 To 85
			nICO = 9
		Case 86 To 95
			nICO = 10
		Case 96 To 100
			nICO = 11
		Default
			nICO = 13
	EndSelect
	ChangeSysTrayIcon(#TrayIcon , ImageID(nICO))
EndProcedure

Procedure LowLevelMouseProc(nCode.i, wParam.i, *p.MSLLHOOKSTRUCT)
	Protected wNewParam.l, lNewParam.l
	If nCode = #HC_ACTION And wParam = #WM_MOUSEWHEEL
		wNewParam = *p\mouseData & $FFFF0000
		lNewParam = (*p\pt\y << 16) | (*p\pt\x & $FFFF)
		PostMessage_(MouseWheelWindow, #WM_USER_MOUSEWHEEL, wNewParam, lNewParam)
	EndIf
	ProcedureReturn CallNextHookEx_(MouseWheelHook, nCode, wParam, *p)
EndProcedure


Procedure myKeyboardHook(nCode, wParam, *p.KBDLLHOOKSTRUCT)
	If nCode = #HC_ACTION And *p\vkCode = #VK_LSHIFT
		If wParam = #WM_KEYDOWN
			press = 1
		ElseIf wParam = #WM_KEYUP
			press = 0
			If TimerRequired
				TimerRequired = 0
				AddWindowTimer(#Window, #Timer, 1500)
			EndIf
		EndIf
	EndIf
	ProcedureReturn CallNextHookEx_(KeyHook, nCode, wParam, *p)
EndProcedure


Procedure AddMouseWheelHook(hWnd)
	If MouseWheelHook = 0
		MouseWheelHook = SetWindowsHookEx_(#WH_MOUSE_LL, @LowLevelMouseProc(), GetModuleHandle_(0), 0)
	EndIf
	If KeyHook = 0
		KeyHook = SetWindowsHookEx_(#WH_KEYBOARD_LL,@myKeyboardHook(),GetModuleHandle_(0),0)
	EndIf
	MouseWheelWindow = hWnd
	ProcedureReturn MouseWheelHook
EndProcedure


Procedure RemoveMouseWheelHook()
	If MouseWheelHook
		UnhookWindowsHookEx_(MouseWheelHook)
		MouseWheelHook = 0
	EndIf
	If KeyHook
		UnhookWindowsHookEx_(KeyHook)
		KeyHook = 0
	EndIf
EndProcedure


; без копирования
Procedure Limit(*Value.integer, Min, Max)
	If *Value\i < Min
		*Value\i = Min
	ElseIf *Value\i > Max
		*Value\i = Max
	EndIf
EndProcedure

; Structure Point64
; 	StructureUnion
; 		p.POINT
; 		q.q
; 	EndStructureUnion
; EndStructure

Procedure Callback(WindowID, Message, wParam.l, lParam.l)
	Protected Result = #PB_ProcessPureBasicEvents
	Protected StepSize = 5
	Protected key, Delta
; 	Protected cursor.Point64

	Select Message
		Case #WM_USER_MOUSEWHEEL ; тут не работает key
; 		Case #WM_MOUSEWHEEL
			; info = "User Message Delta = " + Str(HIWORD(dwValue) / #WHEEL_DELTA)
			; info + " / X = " + Str(LOWORD(lParam)) + " /  Y = " + Str(HIWORD(lParam))
			; Debug info
; 			key = (wParam & $FFFF) & #MK_SHIFT ; LoWord

; 			Debug key
; 			GetCursorPos_(cursor)
			If press; Or WindowFromPoint_(cursor\q) = WindowID(#Window)
				Delta = wParam >> 16
				
				If oldpos >= 20
					StepSize = 5
				ElseIf oldpos < 5
					StepSize = 1
				ElseIf oldpos < 20
					StepSize = 3
				EndIf
				; 				Debug Delta
				g_pos + Delta / (#WHEEL_DELTA / StepSize)
				Limit(@g_pos, 0, 100)
				If Not IsWindowVisible_(WindowID(#Window))
					HideWindow(#Window, #False, #PB_Window_NoActivate)
					TimerRequired = 1
				EndIf
				If TimerRequired = 0
					RemoveWindowTimer(#Window, #Timer)
					TimerRequired = 1
				EndIf
				If oldpos <> g_pos
					; 					Debug g_pos
					oldpos = g_pos
					SetSoundLevel()
				EndIf
			EndIf
			
	EndSelect
	
	ProcedureReturn Result
EndProcedure

Procedure SetSoundLevel()
	If StartDrawing(ImageOutput(#Image))
		DrawingMode(#PB_2DDrawing_Transparent)
		If Mute
			Box(0, 0, x54, y104, $9999FF) ; Red
			Box(x2, (102 - g_pos) * DPI, w50, g_pos * DPI, $333399)
		Else
			Box(0, 0, x54, y104, ColorBackground) ; Green
			Box(x2, (102 - g_pos) * DPI, w50, g_pos * DPI, ColorIndicator)
		EndIf
		DrawingFont(FontID(#Font))
		xt = xt12
		If g_pos = 100
			xt = xt4
		ElseIf g_pos < 10
			xt = xt20
		EndIf
		DrawText(xt, y40, Str(g_pos), 0)
		StopDrawing()
		SetGadgetState(#ImgGdg, ImageID(#Image))
	EndIf
	MediaSetVolume(g_pos)
	numICO(g_pos)
EndProcedure

Procedure Startup()
	Protected Path$, PathLnk$
	Path$ = ProgramFilename()
	PathLnk$ = GetUserDirectory(#PB_Directory_ProgramData) + "Microsoft\Windows\Start Menu\Programs\Startup\VolCon.lnk"
; 	PathLnk$ = GetUserDirectory(#PB_Directory_AllUserData) + "Microsoft\Windows\Start Menu\Programs\StartUp\VolCon.lnk"
	If FileSize(PathLnk$) > 0 ; Если ярлык существует, то
		Select MessageRequester(Lng(1), Lng(2) + #CRLF$ + Lng(3) + #CRLF$ + Lng(4), #PB_MessageRequester_YesNoCancel )
			Case #PB_MessageRequester_Yes
				CreateLink(Path$, PathLnk$, "", "", "", #SW_SHOWNORMAL, 0, Path$, 0)
			Case #PB_MessageRequester_No
				If Not DeleteFile(PathLnk$, #PB_FileSystem_Force)
					MessageRequester(Lng(5), Lng(6))
				EndIf
		EndSelect
	ElseIf MessageRequester(Lng(1), Lng(2), #PB_MessageRequester_YesNo) = #PB_MessageRequester_Yes
		CreateLink(Path$, PathLnk$, "", "", "", #SW_SHOWNORMAL, 0, Path$, 0)
	EndIf
	RunProgram(GetPathPart(PathLnk$))
EndProcedure



;- ● DataSection
DataSection
	IconTitle:
	IncludeBinary "VolCon.ico"
	IconTitleend:
; 	Icon0:
; 	IncludeBinary "images" + #PS$ + "0.ico"
; 	Icon0end:
	Icon1:
	IncludeBinary "images" + #PS$ + "1.ico"
	Icon1end:
	Icon2:
	IncludeBinary "images" + #PS$ + "2.ico"
	Icon2end:
	Icon3:
	IncludeBinary "images" + #PS$ + "3.ico"
	Icon3end:
	Icon4:
	IncludeBinary "images" + #PS$ + "4.ico"
	Icon4end:
	Icon5:
	IncludeBinary "images" + #PS$ + "5.ico"
	Icon5end:
	Icon6:
	IncludeBinary "images" + #PS$ + "6.ico"
	Icon6end:
	Icon7:
	IncludeBinary "images" + #PS$ + "7.ico"
	Icon7end:
	Icon8:
	IncludeBinary "images" + #PS$ + "8.ico"
	Icon8end:
	Icon9:
	IncludeBinary "images" + #PS$ + "9.ico"
	Icon9end:
	Icon10:
	IncludeBinary "images" + #PS$ + "10.ico"
	Icon10end:
	Icon11:
	IncludeBinary "images" + #PS$ + "11.ico"
	Icon11end:
	Icon12:
	IncludeBinary "images" + #PS$ + "12.ico"
	Icon12end:
	Icon13:
	IncludeBinary "images" + #PS$ + "13.ico"
	Icon13end:
EndDataSection

CatchImage(0, ?IconTitle)
CatchImage(1, ?Icon1)
CatchImage(2, ?Icon2)
CatchImage(3, ?Icon3)
CatchImage(4, ?Icon4)
CatchImage(5, ?Icon5)
CatchImage(6, ?Icon6)
CatchImage(7, ?Icon7)
CatchImage(8, ?Icon8)
CatchImage(9, ?Icon9)
CatchImage(10, ?Icon10)
CatchImage(11, ?Icon11)
CatchImage(12, ?Icon12)
CatchImage(13, ?Icon13)


;- ini
ini$ = GetPathPart(ProgramFilename()) + "VolCon.ini"
g_pos = -1
indX = (dw - 90) / DPI
indY = (dh - 230) / DPI
If OpenPreferences(ini$)
	indX = ReadPreferenceInteger("x", indX)
	indY = ReadPreferenceInteger("y", indY)
	g_pos = ReadPreferenceInteger("StartLevel", g_pos)
	ColorIndicator = ColorValidate(ReadPreferenceString("ColorIndicator", ""), ColorIndicator)
	ColorBackground = ColorValidate(ReadPreferenceString("ColorBackground", ""), ColorBackground)
	ClosePreferences()
EndIf

If g_pos < 0
	g_pos = MediaGetVolume()
Else
	Limit(@g_pos, 0, 100)
	MediaSetVolume(g_pos)
EndIf
oldpos = g_pos

; Если при масштабировании координаты оказались за пределами экрана
Limit(@indX, 0, (dw - 54) / DPI)
Limit(@indY, 0, (dh - 104) / DPI)


;-┌───GUI───┐
If OpenWindow(#Window, indX, indY, 54, 104, "-|-", #PB_Window_BorderLess | #PB_Window_Invisible | #PB_Window_NoActivate)
	SetWindowLongPtr_(WindowID(#Window), #GWL_EXSTYLE, GetWindowLongPtr_(WindowID(#Window),  #GWL_EXSTYLE) | #WS_EX_TOOLWINDOW)
; If OpenWindow(#Window, dw - 80, dh - 180, 54, 104, "Mouse Hook", #PB_Window_BorderLess | #PB_Window_Invisible | #PB_Window_NoActivate)
	StickyWindow(#Window, #True) 
	ImageGadget(#ImgGdg, 0, 0, x54, y104, 0)
	LoadFont(#Font, "Arial", 20)
	CreateImage(#Image, x54, y104, 32, ColorBackground)
	
	If CreatePopupMenu(#Menu)
		MenuItem(#Startup, Lng(7))
		MenuItem(#Exit, Lng(8))
	EndIf
	
	
	AddMouseWheelHook(WindowID(#Window))
	; 	AddMouseWheelHook(GetDesktopWindow_())
	

	SetWindowCallback(@Callback())
	
	AddSysTrayIcon(#TrayIcon, WindowID(#Window), ImageID(13))
	If Mute
		ChangeSysTrayIcon(#TrayIcon , ImageID(12))
	Else
		numICO(g_pos)
	EndIf

;-┌───Loop───┐
	Repeat
		Select WaitWindowEvent()
;- ├ Timer Events
			Case #PB_Event_Timer
				If EventTimer() = #Timer
					GetCursorPos_(@pt.POINT)
					If pt\y / DPI > WindowY(#Window) And pt\y / DPI < (WindowY(#Window) + WindowHeight(#Window)) And
					   pt\x / DPI > WindowX(#Window) And pt\x / DPI < (WindowX(#Window) + WindowWidth(#Window))
						Continue
					EndIf
					TimerRequired = 0
					RemoveWindowTimer(#Window, #Timer)
					HideWindow(#Window, #True)
					If Mute
						ChangeSysTrayIcon(#TrayIcon , ImageID(12))
					EndIf
				EndIf
;- ├ SysTray Events
			Case #PB_Event_SysTray
				Select EventType()
					Case #PB_EventType_LeftDoubleClick
						Mute = 1 - Mute
						MediaSetMute(Mute)
						If Mute
							ChangeSysTrayIcon(#TrayIcon , ImageID(12))
						Else
							g_pos = MediaGetVolume()
							numICO(g_pos)
						EndIf
					Case #PB_EventType_RightClick;, #PB_EventType_LeftClick
						DisplayPopupMenu(#Menu, WindowID(#Window)) ; show popup menu
				EndSelect

			; Case #PB_Event_RightClick
				; DisplayPopupMenu(#Menu, WindowID(#Window))
;- ├ Gadget Events
			Case #PB_Event_Gadget
				Select EventGadget()
					Case #ImgGdg
						Select EventType()
							Case #PB_EventType_LeftClick
								GetCursorPos_(@pt.POINT)
								g_pos = pt\y / DPI - WindowY(#Window)
								g_pos = 102 - g_pos
								Limit(@g_pos, 0, 100)
								SetSoundLevel()
								RemoveWindowTimer(#Window, #Timer)
								AddWindowTimer(#Window, #Timer, 1500)
; 								Debug g_pos
							Case #PB_EventType_RightClick
								DisplayPopupMenu(#Menu, WindowID(#Window))
							Case #PB_EventType_DragStart
								SendMessage_(WindowID(#Window), #WM_NCLBUTTONDOWN, #HTCAPTION,0)
						EndSelect
				EndSelect

;- ├ Menu Events
			Case #PB_Event_Menu
				Select EventMenu()
					Case #Exit
						Break
					Case #Startup
						Startup()
				EndSelect
			Case #PB_Event_CloseWindow
				Break
		EndSelect
	ForEver
;-└───Loop───┘
	
; 	используем чужие переменные
	x2 = WindowX(#Window)
	y40 = WindowY(#Window)
	If x2 <> indX Or y40 <> indY
		If OpenPreferences(ini$)
			WritePreferenceInteger("x", x2)
			WritePreferenceInteger("y", y40)
			ClosePreferences()
		EndIf
	EndIf

	RemoveMouseWheelHook()
	RemoveSysTrayIcon(#TrayIcon)
	FreeMenu(#Menu)
	CloseWindow(#Window)
	End
EndIf
; IDE Options = PureBasic 6.04 LTS (Windows - x64)
; CursorPosition = 398
; FirstLine = 328
; Folding = B0
; EnableXP
; DPIAware
; UseIcon = VolCon.ico
; Executable = VolCon.exe
; CompileSourceDirectory
; Compiler = PureBasic 6.04 LTS - C Backend (Windows - x64)
; EnableBuildCount = 0
; IncludeVersionInfo
; VersionField0 = 0.4.1.%BUILDCOUNT
; VersionField2 = AZJIO
; VersionField3 = VolCon
; VersionField4 = 0.4.1
; VersionField6 = VolCon
; VersionField9 = AZJIO