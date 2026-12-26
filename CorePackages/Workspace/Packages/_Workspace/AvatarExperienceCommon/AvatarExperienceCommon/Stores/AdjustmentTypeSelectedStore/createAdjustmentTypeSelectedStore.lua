local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal
local AdjustmentType = require(AvatarExperienceCommon.Enums.AdjustmentType)

local Position = AdjustmentType.Position

local function createAdjustmentTypeSelectedStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(Position)

	local function setAdjustmentType(adjustmentType)
		fn(adjustmentType)
	end

	local function reset()
		fn(Position)
	end

	return {
		getAdjustmentTypeSelected = sessionScopedSignal,
		setAdjustmentType = setAdjustmentType,
		reset = reset,
	}
end

return createAdjustmentTypeSelectedStore