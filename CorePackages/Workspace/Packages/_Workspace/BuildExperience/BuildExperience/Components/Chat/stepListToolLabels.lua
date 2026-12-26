local BuildExperience = script:FindFirstAncestor("BuildExperience")

local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local dict = {
	execute_luau = "Feature.Build.Label.ToolCodeRunning",
	manage_developer_product = "Feature.Build.Label.ToolDeveloperProductRunning",
	manage_game_pass = "Feature.Build.Label.ToolGamePassRunning",
	manage_subscription = "Feature.Build.Label.ToolSubscriptionRunning",
	manage_monetization = "Feature.Build.Label.ToolMonetizationRunning",
}

local function getRunningKey(key: string?)
	local getChatToolActivityLocalizationKey = LocalizationStrings.getChatToolActivityLocalizationKey
	local chatToolActivityLocalizationKey = getChatToolActivityLocalizationKey(key, "in_progress")
	if chatToolActivityLocalizationKey == nil or key == nil then
		return chatToolActivityLocalizationKey
	end
	return dict[key] or chatToolActivityLocalizationKey
end

return { getRunningKey = getRunningKey }