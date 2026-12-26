local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local function createApplyingLayeredClothingStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(false)

	local function startedApplyingLayeredClothing()
		fn(true)
	end

	local function finishedApplyingLayeredClothing()
		fn(false)
	end

	local function reset()
		fn(false)
	end

	return {
		getApplyingLayeredClothing = sessionScopedSignal,
		startedApplyingLayeredClothing = startedApplyingLayeredClothing,
		finishedApplyingLayeredClothing = finishedApplyingLayeredClothing,
		reset = reset,
	}
end

return createApplyingLayeredClothingStore