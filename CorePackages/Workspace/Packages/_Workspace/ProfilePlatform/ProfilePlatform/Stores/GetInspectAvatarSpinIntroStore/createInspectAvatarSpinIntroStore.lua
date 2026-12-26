local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local function createInspectAvatarSpinIntroStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(false)
	local sessionScopedSignal2, fn2 = createSessionScopedSignal(false)

	local function markIntroPlayed()
		fn(true)
	end

	local function markDragged()
		fn2(true)
	end

	local function reset()
		fn(false)
		fn2(false)
	end

	return {
		getHasPlayedIntro = sessionScopedSignal,
		markIntroPlayed = markIntroPlayed,
		getHasDragged = sessionScopedSignal2,
		markDragged = markDragged,
		reset = reset,
	}
end

return createInspectAvatarSpinIntroStore