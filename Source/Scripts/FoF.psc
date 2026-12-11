Scriptname FoF extends ActiveMagicEffect

EffectShader Property FOFmofxshader Auto
EffectShader Property EndShader Auto

; (You had these in the file; leaving them in case other parts use them)
ObjectReference Property Dude Auto
MagicEffect Property AbFXCallOfValorHeroEffect Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)
	; Defensive: if the shader was already running for any reason, stop it first
	if FOFmofxshader != None && akCaster != None
		FOFmofxshader.Stop(akCaster)
		FOFmofxshader.Play(akCaster)
	endif
EndEvent

Event OnEffectFinish(Actor akTarget, Actor akCaster)
	; Clean shutdown: stop anything that might be running
	if FOFmofxshader != None && akCaster != None
		FOFmofxshader.Stop(akCaster)
	endif

	if EndShader != None && akCaster != None
		EndShader.Stop(akCaster)
	endif
EndEvent

; Safety net: never leave the red shader on a corpse
Event OnDying(Actor akKiller)
	Actor a = GetTargetActor()
	if a != None
		if FOFmofxshader != None
			FOFmofxshader.Stop(a)
		endif
		if EndShader != None
			EndShader.Stop(a)
		endif
	endif
EndEvent

; If you have a section elsewhere that plays EndShader for 1s,
; keep it—but make it safe:
Function PlayEndShaderPulse(Actor a)
	if EndShader == None || a == None
		return
	endif

	EndShader.Stop(a) ; clear any existing instance
	EndShader.Play(a)
	Utility.Wait(1.0)
	EndShader.Stop(a)
EndFunction
