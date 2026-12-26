local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local Url = require(parent.Http).Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local function buildPlayerLocalizationChoiceUrl(universeId: string)
	return UrlBuilder.new({
		base = Url.GAME_INTERNATIONALIZATION_URL,
		path = "v1/user-localization-settings/player-choice/{universeId}",
	})({ universeId = universeId })
end

return buildPlayerLocalizationChoiceUrl