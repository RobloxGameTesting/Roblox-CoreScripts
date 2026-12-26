local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTTSCoachmarkImpressionCache = require(MomentsCreation.Storage.MomentsTTSCoachmarkImpressionCache)

local function makeVoiceCoachmarkConfig(a: boolean, b: boolean)
	if not a or not b then
		return nil
	end

	return {
		kind = "voice",
		titleKey = "Feature.Moments.Label.VoiceCoachmarkTitle",
		textKey = "Feature.Moments.Label.VoiceCoachmarkBody",
		impressionCache = MomentsTTSCoachmarkImpressionCache,
	}
end

return makeVoiceCoachmarkConfig