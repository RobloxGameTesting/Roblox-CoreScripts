local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsCommon = require(parent.MomentsCommon)
local audioDuckingFastInts = MomentsCommon.Media.audioDuckingFastInts

local function getTtsDuckScalar(): number
	local compressorParams = audioDuckingFastInts.getCompressorParams()

	if compressorParams.ratio <= 0 then
		return 1
	end
	local product = -compressorParams.threshold * (1 - 1 / compressorParams.ratio)
	local difference = compressorParams.makeupGain - product

	return math.clamp(10 ^ (difference / 20), 0, 1)
end

return getTtsDuckScalar