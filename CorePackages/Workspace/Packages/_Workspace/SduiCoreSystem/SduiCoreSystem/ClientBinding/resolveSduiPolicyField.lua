local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local SduiPolicyFieldKey = require(SduiCoreSystem.ClientBinding.SduiPolicyFieldKey)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local FFlagSduiConditionalPropsAppPolicyCondition = require(parent.SharedFlags).FFlagSduiConditionalPropsAppPolicyCondition

local function resolveSduiPolicyField(data, p: string)
	if FFlagSduiConditionalPropsAppPolicyCondition then
		if p == SduiPolicyFieldKey.showInContextPersonalizedRecommendationsSearchOmnisearchExperiences then
			return true, data.getShowInContextPersonalizedRecommendationsSearchOmnisearchExperiences()
		elseif p == SduiPolicyFieldKey.showInContextPersonalizedRecommendationsSearchPowerSearch then
			return true, data.getShowInContextPersonalizedRecommendationsSearchPowerSearch()
		elseif p == SduiPolicyFieldKey.showInContextPersonalizedRecommendationsSearchMarketplace then
			return true, data.getShowInContextPersonalizedRecommendationsSearchMarketplace()
		elseif p == SduiPolicyFieldKey.showInContextPersonalizedRecommendationsSearchOmnisearchGameItems then
			return true, data.getShowInContextPersonalizedRecommendationsSearchOmnisearchGameItems()
		elseif p == SduiPolicyFieldKey.showInContextPersonalizedRecommendationsSettings then
			return true, data.getShowInContextPersonalizedRecommendationsSettings()
		end
	end

	if p == SduiPolicyFieldKey.SearchBar then
		return true, data.getSearchBar()
	end

	if p == SduiPolicyFieldKey.GameDetailsMorePage then
		return true, data.getGameDetailsMorePage()
	elseif p == SduiPolicyFieldKey.GameDetailsSubtitle then
		return true, data.getGameDetailsSubtitle()
	elseif p == SduiPolicyFieldKey.GameDetailsPlayWithFriends then
		return true, data.getGameDetailsPlayWithFriends()
	elseif p == SduiPolicyFieldKey.ShowGlobalCounters then
		return true, data.getShowGlobalCounters()
	elseif p == SduiPolicyFieldKey.GameInfoList then
		return true, data.getGameInfoList()
	elseif p == SduiPolicyFieldKey.GamePlaysAndRatings then
		return true, data.getGamePlaysAndRatings()
	elseif p == SduiPolicyFieldKey.GameReportingDisabled then
		return true, data.getGameReportingDisabled()
	elseif p == SduiPolicyFieldKey.RecommendedGames then
		return true, data.getRecommendedGames()
	elseif p == SduiPolicyFieldKey.SocialLinks then
		return true, data.getSocialLinks()
	elseif p == SduiPolicyFieldKey.SocialGroupLinks then
		return true, data.getSocialGroupLinks()
	elseif p == SduiPolicyFieldKey.CommunityLinksEnabled then
		return true, data.getCommunityLinksEnabled()
	elseif p == SduiPolicyFieldKey.GameInfoShowBadges then
		return true, data.getGameInfoShowBadges()
	elseif p == SduiPolicyFieldKey.GameInfoShowCreated then
		return true, data.getGameInfoShowCreated()
	elseif p == SduiPolicyFieldKey.GameInfoShowGamepasses then
		return true, data.getGameInfoShowGamepasses()
	elseif p == SduiPolicyFieldKey.GameInfoShowGenre then
		return true, data.getGameInfoShowGenre()
	elseif p == SduiPolicyFieldKey.GameInfoShowSubgenre then
		return true, data.getGameInfoShowSubgenre()
	elseif p == SduiPolicyFieldKey.GameInfoShowMaxPlayers then
		return true, data.getGameInfoShowMaxPlayers()
	elseif p == SduiPolicyFieldKey.GameInfoShowServers then
		return true, data.getGameInfoShowServers()
	elseif p == SduiPolicyFieldKey.GameInfoShowUpdated then
		return true, data.getGameInfoShowUpdated()
	elseif p == SduiPolicyFieldKey.GameInfoShowAgeRecommendation then
		return true, data.getGameInfoShowAgeRecommendation()
	elseif p == SduiPolicyFieldKey.GameInfoShowVoiceAndChatFeatures then
		return true, data.getGameInfoShowVoiceAndChatFeatures()
	elseif p == SduiPolicyFieldKey.GameInfoShowChatFeatures then
		return true, data.getGameInfoShowChatFeatures()
	elseif p == SduiPolicyFieldKey.GameInfoListDeveloper then
		return true, data.getGameInfoListDeveloper()
	elseif p == SduiPolicyFieldKey.GameInfoListShowRNVDeveloper then
		return true, data.getGameInfoListShowRNVDeveloper()
	elseif p == SduiPolicyFieldKey.ShowPassesOnExperienceDetails then
		return true, data.getShowPassesOnExperienceDetails()
	elseif p == SduiPolicyFieldKey.EnableAggregateLikesFavoritesCount then
		return true, data.getEnableAggregateLikesFavoritesCount()
	elseif p == SduiPolicyFieldKey.ExperienceDetailsNoticeType then
		return true, data.getExperienceDetailsNoticeType()
	elseif p == SduiPolicyFieldKey.NotificationsCanReceiveExperience then
		return true, data.getNotificationsCanReceiveExperience()
	elseif p == SduiPolicyFieldKey.InviteFriendsDisabled then
		return true, data.getInviteFriendsDisabled()
	elseif p == SduiPolicyFieldKey.WebViewSupport then
		return true, data.getWebViewSupport()
	elseif p == SduiPolicyFieldKey.UseRoundedCorners then
		return true, data.getUseRoundedCorners()
	elseif p == SduiPolicyFieldKey.RenameFriendsToConnections then
		return true, data.getRenameFriendsToConnections()
	elseif p == SduiPolicyFieldKey.UseLuafiedReportFlow then
		return true, data.getUseLuafiedReportFlow()
	elseif p == SduiPolicyFieldKey.ExperienceInviteShareLinkEnabled then
		return true, data.getExperienceInviteShareLinkEnabled()
	elseif p == SduiPolicyFieldKey.ExperienceChatAvailability then
		return true, data.getExperienceChatAvailability()
	end

	if p == SduiPolicyFieldKey.DisableIAPEntryPoint then
		return true, data.getDisableIAPEntryPoint()
	elseif p == SduiPolicyFieldKey.PurchasePromptIncludingWarning then
		return true, data.getPurchasePromptIncludingWarning()
	elseif p == SduiPolicyFieldKey.DisableResellingCollectiblesForCompliance then
		return true, data.getDisableResellingCollectiblesForCompliance()
	elseif p == SduiPolicyFieldKey.CatalogPremiumCategory then
		return true, data.getCatalogPremiumCategory()
	elseif p == SduiPolicyFieldKey.CatalogPremiumContent then
		return true, data.getShowCatalogPremiumContent()
	elseif p == SduiPolicyFieldKey.ShowVNGTosForRobuxUpsell then
		return true, data.getShowVNGTosForRobuxUpsell()
	elseif p == SduiPolicyFieldKey.ShouldUseDMCCALegalDisclosureInApp then
		return true, data.getShouldUseDMCCALegalDisclosureInApp()
	elseif p == SduiPolicyFieldKey.RedirectBuyRobuxToVNG then
		return true, data.getRedirectBuyRobuxToVNG()
	elseif p == SduiPolicyFieldKey.RobuxUpsellFlowMobile then
		return true, data.getRobuxUpsellFlowMobile()
	elseif p == SduiPolicyFieldKey.EnablePremiumUserFeatures then
		return true, data.getEnablePremiumUserFeatures()
	elseif p == SduiPolicyFieldKey.DisablePremiumEntrypoint then
		return true, data.getDisablePremiumEntrypoint()
	end
	return false, nil
end

return resolveSduiPolicyField