
Procedure IsHex(*text)
	Protected flag = 1, *c.Character = *text

	If *c\c = 0
		ProcedureReturn 0
	EndIf

	Repeat
		If Not ((*c\c >= '0' And *c\c <= '9') Or (*c\c >= 'a' And *c\c <= 'f') Or (*c\c >= 'A' And *c\c <= 'F'))
			flag = 0
			Break
		EndIf
		*c + SizeOf(Character)
	Until Not *c\c

; 	Debug flag
	ProcedureReturn flag
EndProcedure

Procedure RGBtoBGR(c)
; 	ProcedureReturn RGB(Blue(c), Green(c), Red(c))
	ProcedureReturn ((c & $00FF00) | ((c & $0000FF) << 16) | ((c & $FF0000) >> 16))
EndProcedure

; def если пустая строка или больше 6 или 5 или 4
; def в BGR, не RGB, то есть готовое для применения
; Color$ это RGB прочитанный из ini с последующим преобразованием в BGR
Procedure ColorValidate(Color$, def = 0)
	Protected tmp$, tmp2$, i
; 	Debug Color$
	i = Len(Color$)
	If i <= 6 And IsHex(@Color$)
		Select i
			Case 6
; 				def = Val("$" + Color$)
; 				RGBtoBGR2(@def)
				def = RGBtoBGR(Val("$" + Color$))
			Case 1
				def = Val("$" + LSet(Color$, 6, Color$))
			Case 2
				def = Val("$" + Color$ + Color$ + Color$)
			Case 3
; 				сразу переворачиваем в BGR
				For i = 3 To 1 Step -1
					tmp$ = Mid(Color$, i, 1)
					tmp2$ + tmp$ + tmp$
				Next
				def = Val("$" + tmp2$)
		EndSelect
	EndIf
; 	Debug Hex(def)
	ProcedureReturn def
EndProcedure


; Fred
; https://www.purebasic.fr/english/viewtopic.php?p=61476#p61476
Procedure CreateLink(PATH$, LINK$, Argument$, DESCRIPTION$, WorkingDirectory$, ShowCommand.l, HotKey.l, IconFile$, IconIndexInFile.l)
    Protected result = 0, hres
    Protected ShellLink.IShellLinkA
    Protected PersistFile.IPersistFile
    result = 0
    CoInitialize_(0)
    If CoCreateInstance_(?CLSID_ShellLink, 0, 1, ?IID_IShellLink, @ShellLink.IShellLinkA) = 0
        ;
        ShellLink\SetPath(PATH$)
        ShellLink\SetArguments(Argument$)
        ShellLink\SetWorkingDirectory(WorkingDirectory$)
        ShellLink\SetDescription(DESCRIPTION$)
        ShellLink\SetShowCmd(ShowCommand)

        ; Горячие клавиши:
        ; Код виртуальной клавиши находится в младшем байте, а флаги-модификаторы — в старшем байте.
        ; Флаги модификаторов могут представлять собой комбинацию следующих значений:
        ;
        ; HOTKEYF_ALT = ALT key
        ; HOTKEYF_CONTROL = CTRL key
        ; HOTKEYF_EXT = Extended key
        ; HOTKEYF_SHIFT = SHIFT key
        ;
        ShellLink\SetHotkey(HotKey)
        ShellLink\SetIconLocation(IconFile$, IconIndexInFile)


        ;-ShellLink_SAVE:
        ; Запрос IShellLink Для интерфейса IPersistFile Для сохранения ярлыка в постоянном хранилище.
        If ShellLink\QueryInterface(?IID_IPersistFile, @PersistFile.IPersistFile) = 0
            ; Убедитесь, что строка имеет формат Unicode.
            ; Сохраните ссылку, вызвав IPersistFile::Save.
            ;hres = ppf->Save(wsz, TRUE);
            hres = PersistFile\SAVE(LINK$, #True)
            result = 1
            PersistFile\Release()
        EndIf
        ShellLink\Release()
    EndIf
    CoUninitialize_()
    ProcedureReturn result

    DataSection
        CLSID_ShellLink:
        ; 00021401-0000-0000-C000-000000000046
        Data.l $00021401
        Data.w $0000, $0000
        Data.b $C0, $00, $00, $00, $00, $00, $00, $46
        IID_IShellLink:
        ; DEFINE_SHLGUID(IID_IShellLinkA, 0x000214EEL, 0, 0);
        ; C000-000000000046
        Data.l $000214EE
        Data.w $0000, $0000
        Data.b $C0, $00, $00, $00, $00, $00, $00, $46
        IID_IPersistFile:
        ; 0000010b-0000-0000-C000-000000000046
        Data.l $0000010b
        Data.w $0000, $0000
        Data.b $C0, $00, $00, $00, $00, $00, $00, $46
    EndDataSection

EndProcedure

; IDE Options = PureBasic 6.04 LTS (Windows - x64)
; CursorPosition = 119
; FirstLine = 89
; Folding = -
; EnableXP
; DPIAware
; UseIcon = VolCon.ico
; Executable = VolCon.exe
; Compiler = PureBasic 6.04 LTS - C Backend (Windows - x64)
; EnableBuildCount = 0
; IncludeVersionInfo
; VersionField0 = 0.2.0.%BUILDCOUNT
; VersionField2 = AZJIO
; VersionField3 = VolCon
; VersionField4 = 0.2.0
; VersionField6 = VolCon
; VersionField9 = AZJIO