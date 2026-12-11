Scriptname FOFToggleScript extends ActiveMagicEffect

; 0 = ON  (highlight enabled)
; 5 = OFF (highlight disabled)
GlobalVariable Property FoeToggle Auto

; Optional feedback (safe to leave unfilled in CK)
Sound Property ToggleOnSFX Auto
Sound Property ToggleOffSFX Auto

; Optional screen flash (safe to leave unfilled in CK)
ImageSpaceModifier Property ToggleOnIMOD Auto
ImageSpaceModifier Property ToggleOffIMOD Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)

	Actor playerRef = Game.GetPlayer()
	int cur = FoeToggle.GetValueInt()

	; If currently OFF -> turn ON
	if cur != 0
		FoeToggle.SetValueInt(0)

		Debug.Notification("Friend or Foe: ON")

		if ToggleOnSFX
			ToggleOnSFX.Play(playerRef)
		endif

		if ToggleOnIMOD
			ToggleOnIMOD.Apply(1.0)
		endif

	; Else currently ON -> turn OFF
	else
		FoeToggle.SetValueInt(5)

		Debug.Notification("Friend or Foe: OFF")

		if ToggleOffSFX
			ToggleOffSFX.Play(playerRef)
		endif

		if ToggleOffIMOD
			ToggleOffIMOD.Apply(1.0)
		endif
	endif

EndEvent

Event OnEffectFinish(Actor akTarget, Actor akCaster)
	; Intentionally blank
EndEvent
