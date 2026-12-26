local ProgressLoading = script:FindFirstAncestor("ProgressLoading")

local createNetworking = require(ProgressLoading.createNetworking)
local buildPlayerLocalizationChoiceUrl = require(script.Parent.buildPlayerLocalizationChoiceUrl)

local function fetchPlayerLocalizationChoice(p: string)
	local playerLocalizationChoiceUrl = buildPlayerLocalizationChoiceUrl(p)
	return createNetworking(playerLocalizationChoiceUrl, "GET")
end

return fetchPlayerLocalizationChoice