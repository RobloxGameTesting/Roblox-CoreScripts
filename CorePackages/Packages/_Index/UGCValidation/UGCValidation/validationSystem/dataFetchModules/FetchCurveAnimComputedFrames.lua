local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local CurveAnimationFrameCalculator = require(Package.util.CurveAnimationFrameCalculator)

local getFFlagUGCValidateRunValidationsOnSecondaryCurveAnimations = require(Package.flags.getFFlagUGCValidateRunValidationsOnSecondaryCurveAnimations)

local FetchCurveAnimComputedFrames = {}

function FetchCurveAnimComputedFrames.getData(list, list2)
	if #list == 0 then
		return nil
	end

	local result = {}
	local fFlagUGCValidateRunValidationsOnSecondaryCurveAnimations = getFFlagUGCValidateRunValidationsOnSecondaryCurveAnimations()
	local len = if fFlagUGCValidateRunValidationsOnSecondaryCurveAnimations then #list else 1
	for i = 1, len do
		local item = list[i]
		local success, result2, animLength, positionMagnitudeFrames, tracks = pcall(function()
			return CurveAnimationFrameCalculator.calculateAnimFramesAtOrigin(item)
		end)

		if not success then
			return nil
		end

		table.insert(result, {
			animation = if fFlagUGCValidateRunValidationsOnSecondaryCurveAnimations and list2 then list2[i] else nil,
			animFrames = result2,
			animLength = animLength,
			positionMagnitudeFrames = positionMagnitudeFrames,
			tracks = tracks,
		})
	end

	return result
end

return FetchCurveAnimComputedFrames