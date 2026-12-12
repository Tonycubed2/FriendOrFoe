Scriptname FriendorFoeMCM extends SKI_ConfigBase

; Friend or Foe - MCM (version 5)
; FoeToggle: 0 = highlight ON, 5 = highlight OFF

GlobalVariable Property FoeToggle Auto

; ---------------- hotkey ----------------
int Property CastSpellKeycode = 33 Auto
bool RequireCtrlKey = True
int KeyPressed = 29
bool RequireShiftKey = False
bool RequireAltKey = False
int AddToggleOptionCtrl
int AddToggleOptionAlt
int AddToggleOptionShift
int inputGOkey

; ---------------- auto on (new in 3) ----------------
bool AutoCombat = False          ; auto ON in any combat
bool AutoDungeon = False         ; auto ON in combat, dungeons only
bool AutoSurface = False         ; auto ON in combat, outside dungeons only
int oid_AutoCombat
int oid_AutoDungeon
int oid_AutoSurface

bool AutoTurnedOn = False        ; we turned it on, so we turn it off when the fight ends
bool SkipThisFight = False       ; player switched it off by hand during this fight
int NotInCombatTicks = 0         ; combat must be over for 2 checks in a row (stops flicker)
float Property CheckInterval = 1.0 Auto

string[] DungeonKeywordNames
Keyword[] DungeonKeywords
bool KeywordsLoaded = False


Event OnConfigInit()
	ModName = "Friend or Foe"
	Pages = new string[1]
	Pages[0] = "Settings"
	RegisterForKey(CastSpellKeycode)
EndEvent

int Function GetVersion()
	return 5
EndFunction

Event OnVersionUpdate(int a_version)
	if a_version >= 5 && CurrentVersion < 5
		RegisterForKey(CastSpellKeycode)
		if AutoCombat || AutoDungeon || AutoSurface
			RegisterForSingleUpdate(CheckInterval)
		endif
	endif
EndEvent


; ---------------- hotkey toggle ----------------
Event OnKeyDown(Int KeyCode)
	if KeyCode != CastSpellKeycode || UI.IsTextInputEnabled()
		return
	endif
	if KeyPressed == 0 || ModifierHeld()
		if FoeToggle.GetValueInt() == 0
			FoeToggle.SetValueInt(5)
			Debug.Notification("Friend or Foe: OFF")
		else
			FoeToggle.SetValueInt(0)
			Debug.Notification("Friend or Foe: ON")
		endif
		; a hand toggle takes over from the auto mode until the fight ends
		if AutoTurnedOn
			AutoTurnedOn = False
			SkipThisFight = True
		endif
	endif
EndEvent


; left or right Ctrl / Alt / Shift
bool Function ModifierHeld()
	if KeyPressed == 29
		return Input.IsKeyPressed(29) || Input.IsKeyPressed(157)
	elseif KeyPressed == 56
		return Input.IsKeyPressed(56) || Input.IsKeyPressed(184)
	elseif KeyPressed == 42
		return Input.IsKeyPressed(42) || Input.IsKeyPressed(54)
	endif
	return Input.IsKeyPressed(KeyPressed)
EndFunction


; ---------------- auto on / off ----------------
Function StartAutoCheck()
	NotInCombatTicks = 0
	RegisterForSingleUpdate(CheckInterval)
EndFunction

Event OnUpdate()
	if !AutoCombat && !AutoDungeon && !AutoSurface
		; all auto options off: give back control, stop checking
		if AutoTurnedOn && FoeToggle.GetValueInt() == 0
			FoeToggle.SetValueInt(5)
			Debug.Notification("Friend or Foe: OFF")
		endif
		AutoTurnedOn = False
		SkipThisFight = False
		return
	endif

	Actor player = Game.GetPlayer()
	bool inCombat = player.IsInCombat()

	if inCombat
		NotInCombatTicks = 0

		; player switched it off by hand while we had it on
		if AutoTurnedOn && FoeToggle.GetValueInt() != 0
			AutoTurnedOn = False
			SkipThisFight = True
		endif

		if !SkipThisFight && !AutoTurnedOn && FoeToggle.GetValueInt() != 0
			bool wantOn = AutoCombat
			if AutoDungeon || AutoSurface
				bool inDungeon = IsPlayerInDungeon(player)
				wantOn = (AutoDungeon && inDungeon) || (AutoSurface && !inDungeon)
			endif
			if wantOn
				FoeToggle.SetValueInt(0)
				AutoTurnedOn = True
				Debug.Notification("Friend or Foe: ON (combat)")
			endif
		endif
	else
		NotInCombatTicks += 1
		if NotInCombatTicks >= 2
			if AutoTurnedOn && FoeToggle.GetValueInt() == 0
				FoeToggle.SetValueInt(5)
				Debug.Notification("Friend or Foe: OFF (combat over)")
			endif
			AutoTurnedOn = False
			SkipThisFight = False
		endif
	endif

	RegisterForSingleUpdate(CheckInterval)
EndEvent

Function LoadDungeonKeywords()
	DungeonKeywordNames = new string[18]
	DungeonKeywordNames[0] = "LocTypeDungeon"
	DungeonKeywordNames[1] = "LocTypeClearable"
	DungeonKeywordNames[2] = "LocTypeDraugrCrypt"
	DungeonKeywordNames[3] = "LocTypeDragonPriestLair"
	DungeonKeywordNames[4] = "LocTypeDwarvenAutomatons"
	DungeonKeywordNames[5] = "LocTypeFalmerHive"
	DungeonKeywordNames[6] = "LocTypeAnimalDen"
	DungeonKeywordNames[7] = "LocTypeBanditCamp"
	DungeonKeywordNames[8] = "LocTypeVampireLair"
	DungeonKeywordNames[9] = "LocTypeWarlockLair"
	DungeonKeywordNames[10] = "LocTypeWerewolfLair"
	DungeonKeywordNames[11] = "LocTypeHagravenNest"
	DungeonKeywordNames[12] = "LocTypeForswornCamp"
	DungeonKeywordNames[13] = "LocTypeMine"
	DungeonKeywordNames[14] = "LocTypeSprigganGrove"
	DungeonKeywordNames[15] = "LocTypeShipwreck"
	DungeonKeywordNames[16] = "LocTypeMilitaryFort"
	DungeonKeywordNames[17] = "LocTypeGiantCamp"
	DungeonKeywords = new Keyword[18]
	int i = 0
	while i < 18
		DungeonKeywords[i] = Keyword.GetKeyword(DungeonKeywordNames[i])
		i += 1
	endwhile
	KeywordsLoaded = True
EndFunction

; Dungeon = inside an interior cell whose location is a dungeon type.
; Interiors with no location at all (many mod-added dungeons) also count.
bool Function IsPlayerInDungeon(Actor player)
	if !player.IsInInterior()
		return False
	endif
	Location loc = player.GetCurrentLocation()
	if loc == None
		return True
	endif
	if !KeywordsLoaded
		LoadDungeonKeywords()
	endif
	int i = 0
	while i < DungeonKeywords.Length
		if DungeonKeywords[i] && loc.HasKeyword(DungeonKeywords[i])
			return True
		endif
		i += 1
	endwhile
	return False
EndFunction


; ---------------- MCM page ----------------
Event OnPageReset(string page)
	if page == "Settings" || page == ""
		SetCursorFillMode(TOP_TO_BOTTOM)
		AddHeaderOption("Hotkey")
		inputGOkey = AddKeyMapOption("ToggleEnemyIdentify", CastSpellKeycode)
		AddToggleOptionCtrl = AddToggleOption("Ctrl", RequireCtrlKey)
		AddToggleOptionAlt = AddToggleOption("Alt", RequireAltKey)
		AddToggleOptionShift = AddToggleOption("Shift", RequireShiftKey)

		SetCursorPosition(1)
		AddHeaderOption("Auto On")
		oid_AutoCombat = AddToggleOption("Auto ON in any combat", AutoCombat)
		oid_AutoDungeon = AddToggleOption("Auto ON in combat, dungeons only", AutoDungeon)
		oid_AutoSurface = AddToggleOption("Auto ON in combat, surface only", AutoSurface)
	endif
EndEvent

Event OnOptionHighlight(int a_option)
	if a_option == oid_AutoCombat
		SetInfoText("Turns enemy highlighting ON when any fight starts, and OFF when the fight ends.")
	elseif a_option == oid_AutoDungeon
		SetInfoText("Same as above, but only for fights inside dungeons (caves, crypts, forts, lairs, mines).")
	elseif a_option == oid_AutoSurface
		SetInfoText("Same as above, but only for fights outside dungeons (open world, cities, towns, houses).")
	elseif a_option == inputGOkey
		SetInfoText("Key to toggle enemy highlighting on and off.")
	endif
EndEvent

Event OnOptionKeyMapChange(int option, int a_keyCode, string a_conflictControl, string a_conflictName)
	bool continue = true
	if a_conflictControl != ""
		string msg
		if a_conflictName != ""
			msg = "This key is already mapped to:\n'" + a_conflictControl + "'\n(" + a_conflictName + ")\n\nAre you sure you want to continue?"
		else
			msg = "This key is already mapped to:\n'" + a_conflictControl + "'\n\nAre you sure you want to continue?"
		endif
		continue = ShowMessage(msg, true, "$Yes", "$No")
	endif
	if continue
		UnregisterForKey(CastSpellKeycode)
		CastSpellKeycode = a_keyCode
		RegisterForKey(CastSpellKeycode)
		SetKeymapOptionValue(inputGOkey, a_keyCode)
	endif
EndEvent

Event OnOptionSelect(int a_option)
	if a_option == AddToggleOptionCtrl
		RequireCtrlKey = !RequireCtrlKey
		if RequireCtrlKey
			RequireAltKey = False
			RequireShiftKey = False
			KeyPressed = 29
		else
			KeyPressed = 0
		endif
	elseif a_option == AddToggleOptionAlt
		RequireAltKey = !RequireAltKey
		if RequireAltKey
			RequireCtrlKey = False
			RequireShiftKey = False
			KeyPressed = 56
		else
			KeyPressed = 0
		endif
	elseif a_option == AddToggleOptionShift
		RequireShiftKey = !RequireShiftKey
		if RequireShiftKey
			RequireCtrlKey = False
			RequireAltKey = False
			KeyPressed = 42
		else
			KeyPressed = 0
		endif
	elseif a_option == oid_AutoCombat
		AutoCombat = !AutoCombat
		if AutoCombat
			AutoDungeon = False
			AutoSurface = False
			StartAutoCheck()
		endif
	elseif a_option == oid_AutoDungeon
		AutoDungeon = !AutoDungeon
		if AutoDungeon
			AutoCombat = False
			AutoSurface = False
			StartAutoCheck()
		endif
	elseif a_option == oid_AutoSurface
		AutoSurface = !AutoSurface
		if AutoSurface
			AutoCombat = False
			AutoDungeon = False
			StartAutoCheck()
		endif
	endif
	ForcePageReset()
EndEvent
