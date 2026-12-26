local MomentsCreation = script:FindFirstAncestor("MomentsCreation")

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local FFlagMomentsTTSTooManyDigitsError = require(MomentsCreation.Flags.FFlagMomentsTTSTooManyDigitsError)

local dict = {
	FilteredText = "moderated",
	FilteredAudio = "moderated",

	NotEnoughQuota = "quotaExceeded",
	["Rate limited by the client"] = "quotaExceeded",

	Timeout = "timeout",
}

local function classifyTTSError(key: string?)
	if key == nil then
		return "failure"
	end

	if FFlagMomentsTTSTooManyDigitsError and key == "TooManyDigits" then
		return "tooManyDigits"
	end
	return dict[key] or "failure"
end

return classifyTTSError