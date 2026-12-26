local MomentsCreation = script:FindFirstAncestor("MomentsCreation")

local GetFIntMomentsTTSStartTimeMinTailSeconds = require(MomentsCreation.Flags.GetFIntMomentsTTSStartTimeMinTailSeconds)

local function clampTtsStartTime(value: number, p: number): number
	local max = math.max(0, p - GetFIntMomentsTTSStartTimeMinTailSeconds())
	return math.clamp(value, 0, max)
end

return clampTtsStartTime