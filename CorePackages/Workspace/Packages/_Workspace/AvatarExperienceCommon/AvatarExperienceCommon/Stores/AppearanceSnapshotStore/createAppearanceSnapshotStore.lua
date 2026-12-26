local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal
local tutils = require(parent.tutils)
local CharacterHistoryStateChangeButtonActivated = require(AvatarExperienceCommon.State.CharacterHistoryStateChangeButtonActivated)

local function createAppearanceSnapshotStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(nil)
	return {
		getSnapshot = sessionScopedSignal,
		captureSnapshot = function(p)
			fn(tutils.deepCopy(p))
		end,
		reset = function()
			fn(nil)
		end,
	}
end

return createAppearanceSnapshotStore