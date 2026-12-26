local AiOverviewSentiment = require(script.AiOverviewSentiment)
local SafetyResourceBannerAction = require(script.SafetyResourceBannerAction)

return {
	AiOverviewSentiment = AiOverviewSentiment,
	SafetyResourceBannerAction = SafetyResourceBannerAction,
	Context = {
		ExperienceTile = "ExperienceTile",
		SearchExperienceTile = "SearchExperienceTile",
		PeopleListInHomePage = "peopleListInHomePage",
		GamePlayIntentInPlacesList = "gamePlayIntentInPlacesList",
		PlayerContextualMenu = "PlayerContextualMenu",
		HoldToPlayLauncher = "HoldToPlayLauncher",
		InExpHistoryTile = "InExpHistoryTile",
		InstantPlay = "InstantPlay",
		ChatInviteCard = "ChatInviteCard",
	},
}