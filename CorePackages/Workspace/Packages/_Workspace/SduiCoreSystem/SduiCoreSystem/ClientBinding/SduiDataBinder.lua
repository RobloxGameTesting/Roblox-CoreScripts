local LocalizationService = game:GetService("LocalizationService")
local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local ServiceContractsProto = require(parent.ServiceContractsProto)
local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)
local Display = require(parent.Display)
local Responsive = require(parent.Responsive)
local SduiDataBindingFieldNames = require(SduiCoreSystem.ClientBinding.SduiDataBindingFieldNames)
local SduiDataBindingResponsiveFieldName = SduiDataBindingFieldNames.SduiDataBindingResponsiveFieldName

local tryGetPathFromData = require(SduiCoreSystem.ClientBinding.tryGetPathFromData)
local SduiDataBindingContentType = require(SduiCoreSystem.ClientBinding.SduiDataBindingContentType)
local SduiDataBinderTransformUtils = require(SduiCoreSystem.ClientBinding.SduiDataBinderTransformUtils)
local getZendeskUrl = require(parent.DiscoveryUtils).getZendeskUrl
local getSduiPolicyStore = require(SduiCoreSystem.ClientBinding.getSduiPolicyStore)
local resolveSduiPolicyField = require(SduiCoreSystem.ClientBinding.resolveSduiPolicyField)
local getSduiServiceDependenciesStore = require(SduiCoreSystem.ClientBinding.getSduiServiceDependenciesStore)
local getSduiClientPageScope = require(SduiCoreSystem.ClientBinding.getSduiClientPageScope)
local SduiCapabilities = require(SduiCoreSystem.ClientBinding.SduiCapabilities)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppMediaGalleryGamepadSupport = SharedFlags.FFlagLuaAppMediaGalleryGamepadSupport
local FFlagLuaAppEdpKeepFullPageOnPortraitRotation = SharedFlags.FFlagLuaAppEdpKeepFullPageOnPortraitRotation
local FFlagSduiMarketplaceCatalogCategorySupport = SharedFlags.FFlagSduiMarketplaceCatalogCategorySupport
local FFlagSduiMarketplaceCatalogSortSupport = SharedFlags.FFlagSduiMarketplaceCatalogSortSupport
local FFlagSduiAddMarketplaceEntityDataHydration = SharedFlags.FFlagSduiAddMarketplaceEntityDataHydration
local FFlagSduiAddCollectibleItemDataHydration = SharedFlags.FFlagSduiAddCollectibleItemDataHydration
local FFlagSduiLeaderboardComponent = SharedFlags.FFlagSduiLeaderboardComponent
local FFlagSduiCapabilityBindings = SharedFlags.FFlagSduiCapabilityBindings
local FFlagSduiSupportRatingNoPercent = SharedFlags.FFlagSduiSupportRatingNoPercent

local FFlagSduiAddMarketplaceItemFavoriteHydration = require(SduiCoreSystem.FFlagSduiAddMarketplaceItemFavoriteHydration)
local FFlagSduiUniverseOnlyFetchFetchableFields = SharedFlags.FFlagSduiUniverseOnlyFetchFetchableFields
local FFlagSduiBuyRobuxHydration = SharedFlags.FFlagSduiBuyRobuxHydration
local FFlagSduiToggleGamePassVote = SharedFlags.FFlagSduiToggleGamePassVote
local FFlagEnableGroupSidebarSdui = SharedFlags.FFlagEnableGroupSidebarSdui

local DataStatus = DataHydration.DataHydrationTypes.DataStatus

local protobufTimestampToLocalTimeString = SduiDataBinderTransformUtils.protobufTimestampToLocalTimeString

local function updateBadgesInfoStore(badge) -- 1 equivalent call inferred from this helper
	DataHydration.Badges.getBadgeInfoStore(false).updateBadges(badge)
end

local function updateCreatorInfoStore(creator) -- 1 equivalent call inferred from this helper
	DataHydration.Creator.getCreatorInfoStore(false).updateCreatorInfos(creator)
end

local function updateGameInfos(universe) -- 1 equivalent call inferred from this helper
	DataHydration.Game.getGameInfoStore(false).updateGameInfos(universe, false)
end

local function updateAgeRecommendations(ageRecommendation) -- 1 equivalent call inferred from this helper
	DataHydration.Game.getAgeRecommendationStore(false).updateAgeRecommendations(ageRecommendation)
end

local function updateSocialLinkInfos(socialLink) -- 1 equivalent call inferred from this helper
	DataHydration.SocialLink.getSocialLinkInfoStore(false).updateSocialLinkInfos(socialLink)
end

local function updateMediaAssetStore(mediaAsset) -- 1 equivalent call inferred from this helper
	DataHydration.MediaAsset.getMediaAssetStore(false).updateMediaAssets(mediaAsset)
end

local function updateExperienceEventInfoStore(event) -- 1 equivalent call inferred from this helper
	DataHydration.ExperienceEvents.getExperienceEventInfoStore(false).updateExperienceEventInfos(event)
end

local function updateMarketplaceCatalogCategoryStore(marketplaceCatalogCategory) -- 1 equivalent call inferred from this helper
	DataHydration.MarketplaceCatalogCategory.getMarketplaceCatalogCategoryStore(false).updateMarketplaceCatalogCategories(marketplaceCatalogCategory)
end

local function updateMarketplaceCatalogSortStore(catalogSort) -- 1 equivalent call inferred from this helper
	DataHydration.MarketplaceCatalogSort.getMarketplaceCatalogSortStore(false).updateMarketplaceCatalogSorts(catalogSort)
end

local function updateMarketplaceAssetInfoStore(marketplaceAsset) -- 1 equivalent call inferred from this helper
	DataHydration.MarketplaceAsset.getMarketplaceAssetStore(false).updateMarketplaceAssetInfos(marketplaceAsset)
end

local function updateMarketplaceBundleInfoStore(marketplaceBundle) -- 1 equivalent call inferred from this helper
	DataHydration.MarketplaceBundle.getMarketplaceBundleStore(false).updateMarketplaceBundleInfos(marketplaceBundle)
end

local function updateMarketplaceLookInfoStore(marketplaceLook) -- 1 equivalent call inferred from this helper
	DataHydration.MarketplaceLook.getMarketplaceLookStore(false).updateMarketplaceLookInfos(marketplaceLook)
end

local function updateMarketplaceAssetFavoriteStore(marketplaceAssetUserFavorite) -- 1 equivalent call inferred from this helper
	DataHydration.MarketplaceItemFavorite.getMarketplaceAssetFavoriteStore(false).updateItems(marketplaceAssetUserFavorite)
end

local function updateMarketplaceBundleFavoriteStore(marketplaceBundleUserFavorite) -- 1 equivalent call inferred from this helper
	DataHydration.MarketplaceItemFavorite.getMarketplaceBundleFavoriteStore(false).updateItems(marketplaceBundleUserFavorite)
end

local function updateCollectibleItemInfoStore(collectibleItem) -- 1 equivalent call inferred from this helper
	DataHydration.CollectibleItem.getCollectibleItemStore(false).updateCollectibleItemInfos(collectibleItem)
end

local function updateLeaderboardStatsStore(leaderboardStats) -- 1 equivalent call inferred from this helper
	DataHydration.LeaderboardStats.getLeaderboardStatsStore(false).updateLeaderboardStatsBatch(leaderboardStats)
end

local function updateGamePassStore(gamePass) -- 1 equivalent call inferred from this helper
	DataHydration.Game.getGamePassStore(false).updateGamePassInfos(gamePass)
end

local function updateGamePassVoteStore(gamePassVote)
	local dict = {}
	for k, item in gamePassVote do
		dict[k] = {
			totalUpVotes = tonumber(item.totalUpVotes) or 0,
			totalDownVotes = tonumber(item.totalDownVotes) or 0,
			userVote = item.userVote,
		}
	end
	DataHydration.Game.getGamePassVoteStore(false).updateGamePassVotes(dict)
end

local function updatePlayabilityStore(playability) -- 1 equivalent call inferred from this helper
	DataHydration.Game.getPlayabilityStore(false).updatePlayabilities(playability)
end

local function updateGameDeveloperProductStore(gameDeveloperProduct) -- 1 equivalent call inferred from this helper
	DataHydration.Game.getGameDeveloperProductStore(false).updateGameDeveloperProductInfos(gameDeveloperProduct)
end

local function updateGameSubscriptionStore(gameSubscription) -- 1 equivalent call inferred from this helper
	DataHydration.Game.getGameSubscriptionStore(false).updateGameSubscriptionInfos(gameSubscription)
end

local function updateNotificationBadgeStore(notificationBadge) -- 1 equivalent call inferred from this helper
	DataHydration.NotificationBadge.getNotificationBadgeStore(false).updateNotificationBadges(notificationBadge)
end

local function updateBuyRobuxStores(data)
	local buyRobux = DataHydration.BuyRobux
	if data.buyRobuxOneTimeProduct then
		buyRobux.getOneTimeProductStore(false).updateInfos(data.buyRobuxOneTimeProduct)
	end
	if data.buyRobuxSubscriptionProduct then
		buyRobux.getSubscriptionProductStore(false).updateInfos(data.buyRobuxSubscriptionProduct)
	end
	if data.buyRobuxPendingTransfer then
		buyRobux.getPendingTransferStore(false).updateInfos(data.buyRobuxPendingTransfer)
	end
	if data.buyRobuxBonusItem then
		buyRobux.getBonusItemStore(false).updateInfos(data.buyRobuxBonusItem)
	end
end

local function updateFavoritesStore(universeUserFavorite) -- 1 equivalent call inferred from this helper
	DataHydration.Game.getFavoritesStore(false).updateItems(universeUserFavorite)
end

local function updateUserVoteStore(universeUserVote) -- 1 equivalent call inferred from this helper
	DataHydration.Game.getVotesStore(false).updateUserVoteItems(universeUserVote)
end

local function updateVoteCountsFromUniverses(universe)
	local dict = {}
	local flag = false

	for k, item in universe do
		local totalUpVotes = tonumber(item.totalUpVotes)
		local totalDownVotes = tonumber(item.totalDownVotes)

		if totalUpVotes and totalDownVotes then
			dict[k] = { upVotes = totalUpVotes, downVotes = totalDownVotes }
			flag = true
		end
	end

	if flag then
		DataHydration.Game.getVotesStore(false).updateVoteItems(dict)
	end
end

local function updateGroupInfoStore(community) -- 1 equivalent call inferred from this helper
	DataHydration.Group.getGroupInfoStore(false).updateGroupInfos(community)
end

local function calculateBadgeDerivedField(kind: string, data, _)
	if kind == "created_time_formatted" then
		local created_time = data and (data.created_time or data.createdTime)
		return created_time and protobufTimestampToLocalTimeString(created_time)
	elseif kind == "updated_time_formatted" then
		local updated_time = data and (data.updated_time or data.updatedTime)
		return updated_time and protobufTimestampToLocalTimeString(updated_time)
	elseif kind == "awarded_time_formatted" then
		local awarded_time = data and (data.awarded_time or data.awardedTime)
		return awarded_time and protobufTimestampToLocalTimeString(awarded_time)
	end

	return nil
end

local function calculateUniverseDerivedField(kind: string, data, _)
	if kind == "rating_text_formatted_brief" then
		local totalUpVotes = tonumber(data.totalUpVotes) or 0
		local totalDownVotes = tonumber(data.totalDownVotes) or 0
		local rating = DataHydration.Game.VotesUtils.calculateRating(totalUpVotes, totalDownVotes)
		local v = {
			upVotes = totalUpVotes,
			downVotes = totalDownVotes,
			rating = rating,
		}
		return DataHydration.Game.VotesUtils.getRatingDisplayText(v)
	end

	if FFlagSduiSupportRatingNoPercent and kind == "rating_text_no_percent" then
		local totalUpVotes = tonumber(data.totalUpVotes) or 0
		local totalDownVotes = tonumber(data.totalDownVotes) or 0
		local rating = DataHydration.Game.VotesUtils.calculateRating(totalUpVotes, totalDownVotes)
		local v = {
			upVotes = totalUpVotes,
			downVotes = totalDownVotes,
			rating = rating,
		}
		return DataHydration.Game.VotesUtils.getRatingDisplayText(v, true)
	end

	if kind == "refund_policy_learn_more_url" then
		local robloxLocaleId = LocalizationService.RobloxLocaleId
		return getZendeskUrl(nil, robloxLocaleId, data and data.refund_article_id)
	end
	return nil
end

local function calculateAgeRecommendationDerivedField(kind: string, data, _)
	if kind == "content_rating_image" then
		local igrsRating = data and data.igrsRating
		return igrsRating and DataHydration.Game.AgeRecommendationUtils.getIgrsImage(igrsRating)
	end

	if kind == "filtered_descriptors" then
		local result = {}
		if data and data.descriptors then
			for _, descriptor in data.descriptors do
				if descriptor.contains == true and descriptor.displayName and descriptor.displayName ~= "" then
					table.insert(result, { displayName = descriptor.displayName })
				end
			end
		end
		return result
	end

	if kind == "contains_strong_language" then
		if data and data.descriptors then
			for _, descriptor in data.descriptors do
				if descriptor.contains == true and descriptor.name == "strong-language" then
					return true
				end
			end
		end
		return false
	end

	return nil
end

local function getDataObjectSignal(kind, _, p: string, flag: boolean?)
	if kind == "badge" then
		return DataHydration.Badges.getBadgeInfoStore(false).getBadgeInfo(tostring(p))
	end

	if kind == "creator" then
		return DataHydration.Creator.getCreatorInfoStore(false).getCreatorInfo(p)
	elseif kind == "universe" then
		if flag then
			return DataHydration.Game.getGameInfoStore(false).getAndFetchGameInfo(p)
		end
		return DataHydration.Game.getGameInfoStore(false).getGameInfo(p)
	elseif kind == "ageRecommendation" then
		if flag then
			return DataHydration.Game.getAgeRecommendationStore(false).getAndFetchAgeRecommendation(p)
		end
		return DataHydration.Game.getAgeRecommendationStore(false).getAgeRecommendation(p)
	elseif kind == "socialLink" then
		return DataHydration.SocialLink.getSocialLinkInfoStore(false).getSocialLinkInfo(p)
	elseif kind == "mediaAsset" then
		return DataHydration.MediaAsset.getMediaAssetStore(false).getMediaAsset(p)
	elseif kind == "playability" then
		if flag then
			return DataHydration.Game.getPlayabilityStore(false).getAndFetchPlayability(tostring(p))
		end
		return DataHydration.Game.getPlayabilityStore(false).getPlayability(tostring(p))
	elseif kind == SduiDataBindingContentType.universeUserVote then
		return DataHydration.Game.getVotesStore(false).getUserVote(p)
	elseif kind == SduiDataBindingContentType.universeUserFavorite then
		if flag then
			return DataHydration.Game.getFavoritesStore(false).getAndFetchFavorite(p)
		end
		return DataHydration.Game.getFavoritesStore(false).getFavorite(p)
	elseif kind == SduiDataBindingContentType.universeUserFollow then
		if flag then
			return DataHydration.Game.getFollowingsStore(false).getAndFetchFollowing(p)
		end
		return DataHydration.Game.getFollowingsStore(false).getFollowing(p)
	elseif kind == SduiDataBindingContentType.universeUserVoteFeedbackMetadata then
		if flag then
			return DataHydration.Game.getUserVoteFeedbackMetadataStore(false).getAndFetchUserVoteFeedbackMetadata(tostring(p))
		end
		return DataHydration.Game.getUserVoteFeedbackMetadataStore(false).getUserVoteFeedbackMetadata(tostring(p))
	end
	if FFlagEnableGroupSidebarSdui and kind == SduiDataBindingContentType.community then
		return DataHydration.Group.getGroupInfoStore(false).getGroupInfo(p)
	end

	if kind == "gamePass" then
		return DataHydration.Game.getGamePassStore(false).getGamePassInfo(tostring(p))
	end
	if FFlagSduiToggleGamePassVote and kind == SduiDataBindingContentType.gamePassVote then
		return DataHydration.Game.getGamePassVoteStore(false).getGamePassVote(tostring(p))
	end
	if kind == "event" then
		return DataHydration.ExperienceEvents.getExperienceEventInfoStore(false).getExperienceEventInfo(p)
	end
	if FFlagSduiMarketplaceCatalogCategorySupport and kind == "marketplaceCatalogCategory" then
		return DataHydration.MarketplaceCatalogCategory.getMarketplaceCatalogCategoryStore(false).getMarketplaceCatalogCategory(p)
	end
	if FFlagSduiMarketplaceCatalogSortSupport and kind == "marketplaceCatalogSort" then
		return DataHydration.MarketplaceCatalogSort.getMarketplaceCatalogSortStore(false).getMarketplaceCatalogSort(p)
	end
	if kind == "song" then
		return DataHydration.Song.getSongInfoStore(false).getSongInfo(tostring(p))
	end
	if FFlagSduiAddMarketplaceEntityDataHydration then
		if kind == "marketplaceAsset" then
			return DataHydration.MarketplaceAsset.getMarketplaceAssetStore(false).getMarketplaceAssetInfo(p)
		end
		if kind == "marketplaceBundle" then
			return DataHydration.MarketplaceBundle.getMarketplaceBundleStore(false).getMarketplaceBundleInfo(p)
		end
		if kind == "marketplaceLook" then
			return DataHydration.MarketplaceLook.getMarketplaceLookStore(false).getMarketplaceLookInfo(p)
		end
	end
	if FFlagSduiAddMarketplaceItemFavoriteHydration then
		if kind == SduiDataBindingContentType.marketplaceAssetUserFavorite then
			local marketplaceAssetFavoriteStore = DataHydration.MarketplaceItemFavorite.getMarketplaceAssetFavoriteStore(false)
			if flag then
				return (marketplaceAssetFavoriteStore.getAndFetchFavorite(tostring(p)))
			end
			return (marketplaceAssetFavoriteStore.getFavorite(tostring(p)))
		end
		if kind == SduiDataBindingContentType.marketplaceBundleUserFavorite then
			local marketplaceBundleFavoriteStore = DataHydration.MarketplaceItemFavorite.getMarketplaceBundleFavoriteStore(false)
			if flag then
				return (marketplaceBundleFavoriteStore.getAndFetchFavorite(tostring(p)))
			end
			return (marketplaceBundleFavoriteStore.getFavorite(tostring(p)))
		end
	end
	if FFlagSduiAddCollectibleItemDataHydration and kind == "collectibleItem" then
		return DataHydration.CollectibleItem.getCollectibleItemStore(false).getCollectibleItemInfo(p)
	end
	if FFlagSduiLeaderboardComponent and kind == "leaderboardStats" then
		return DataHydration.LeaderboardStats.getLeaderboardStatsStore(false).getLeaderboardStats(tostring(p))
	end
	if kind == "gameDeveloperProduct" then
		return DataHydration.Game.getGameDeveloperProductStore(false).getGameDeveloperProductInfo(tostring(p))
	end
	if kind == "gameSubscription" then
		return DataHydration.Game.getGameSubscriptionStore(false).getGameSubscriptionInfo(tostring(p))
	end
	if kind == "notificationBadge" then
		return DataHydration.NotificationBadge.getNotificationBadgeStore(false).getNotificationBadge(tostring(p))
	end
	if FFlagSduiBuyRobuxHydration then
		if kind == "buyRobuxOneTimeProduct" then
			return DataHydration.BuyRobux.getOneTimeProductStore(false).getInfo(tostring(p))
		elseif kind == "buyRobuxSubscriptionProduct" then
			return DataHydration.BuyRobux.getSubscriptionProductStore(false).getInfo(tostring(p))
		elseif kind == "buyRobuxPendingTransfer" then
			return DataHydration.BuyRobux.getPendingTransferStore(false).getInfo(tostring(p))
		elseif kind == "buyRobuxBonusItem" then
			return DataHydration.BuyRobux.getBonusItemStore(false).getInfo(tostring(p))
		end
	end
	return nil
end

local dict = {
	responsive = true,
	policy = true,
	clientPageScope = true,
	capability = if FFlagSduiCapabilityBindings then true else nil,
}

local function isClientContentType(key)
	return dict[key] or false
end

local function getFieldValueForClientContentType(p, list, p2, p3)
	if p == SduiDataBindingContentType.clientPageScope then
		local configKey = if p3 then p3.configKey else nil
		if not configKey or #list < 2 then
			return nil
		end
		local item = list[2]
		return getSduiClientPageScope(configKey).getSignal(item)(p2), nil
	end

	if p == SduiDataBindingContentType.responsive then
		if #list ~= 2 then
			return nil
		end
		local item = list[2]
		if item == SduiDataBindingResponsiveFieldName.screenWidth then
			local viewportSize = Display.GetDisplayStore(p2).getViewportSize(p2)
			return viewportSize.X
		elseif item == SduiDataBindingResponsiveFieldName.screenHeight then
			local viewportSize = Display.GetDisplayStore(p2).getViewportSize(p2)
			return viewportSize.Y
		elseif item == SduiDataBindingResponsiveFieldName.isPortrait then
			local viewportSize = Display.GetDisplayStore(p2).getViewportSize(p2)
			return viewportSize.X < viewportSize.Y
		elseif item == SduiDataBindingResponsiveFieldName.isSpatial then
			return Display.GetDisplayStore(p2).getIsSpatial(p2)
		elseif item == SduiDataBindingResponsiveFieldName.lastInput then
			return Responsive.GetInputModeStore(p2).getLastInputType(p2)
		elseif item == SduiDataBindingResponsiveFieldName.preferredInput then
			return Responsive.GetInputModeStore(p2).getPreferredInputType(p2)
		end

		if item == SduiDataBindingResponsiveFieldName.isCompactTouch then
			if FFlagLuaAppEdpKeepFullPageOnPortraitRotation then
				local viewportSize = Display.GetDisplayStore(p2).getViewportSize(p2)
				local preferredInputType = Responsive.GetInputModeStore(p2).getPreferredInputType(p2)
				return Responsive.getIsCompactTouch(viewportSize, preferredInputType)
			end
			local viewportSize = Display.GetDisplayStore(p2).getViewportSize(p2)
			local preferredInputType = Responsive.GetInputModeStore(p2).getPreferredInputType(p2)
			local maxWidth = Responsive.BreakpointConfig.sizes[Responsive.Keys.Small].maxWidth
			local flag = viewportSize.X < viewportSize.Y
			return maxWidth >= viewportSize.X and flag and preferredInputType == Responsive.Input.Touch
		end

		if FFlagLuaAppMediaGalleryGamepadSupport and item == SduiDataBindingResponsiveFieldName.isDirectional then
			local lastInputType = Responsive.GetInputModeStore(p2).getLastInputType(p2)
			return lastInputType == Responsive.Input.Directional
		end
	end

	if FFlagSduiCapabilityBindings and p == SduiDataBindingContentType.capability then
		if #list < 2 then
			return nil
		end

		return SduiCapabilities.isEnabled(list[2])
	end

	if p == SduiDataBindingContentType.policy then
		if #list < 2 then
			return nil
		end
		local appPolicy = getSduiPolicyStore().getAppPolicy(p2)
		if appPolicy == nil then
			local text = table.concat(list, ".")
			error(`Failed to find policy table when binding value {text}`)
		end

		local item = list[2]
		local sduiPolicyField, v = resolveSduiPolicyField(appPolicy, item)
		if sduiPolicyField then
			return v
		end

		local rawPolicy = appPolicy.getRawPolicy()
		if rawPolicy then
			local path, v2 = tryGetPathFromData(rawPolicy, list, 2)
			if path then
				return v2
			end
			local text = table.concat(list, ".")
			error(`Failed to find policy value for '{text}'`)
		else
			local text = table.concat(list, ".")
			error(`Failed to find rawPolicy table when binding value {text}`)
		end
	end

	return nil
end

local function calculateDerivedFieldValue(kind, item: string, data, p)
	if kind == "badge" then
		return calculateBadgeDerivedField(item, data, p)
	elseif kind == "universe" then
		return calculateUniverseDerivedField(item, data, p)
	elseif kind == "ageRecommendation" then
		return calculateAgeRecommendationDerivedField(item, data, p)
	elseif kind == SduiDataBindingContentType.universeUserVoteFeedbackMetadata then
		local userVoteFeedbackMetadataStore = DataHydration.Game.getUserVoteFeedbackMetadataStore(false)
		return userVoteFeedbackMetadataStore.calculateDerivedField(item, data, p)
	end
	if FFlagSduiToggleGamePassVote and kind == SduiDataBindingContentType.gamePassVote then
		local gamePassVoteStore = DataHydration.Game.getGamePassVoteStore(false)
		return gamePassVoteStore.calculateDerivedField(item, data, p)
	end
	if kind == "event" then
		local experienceEventInfoStore = DataHydration.ExperienceEvents.getExperienceEventInfoStore(false)
		local localization = getSduiServiceDependenciesStore().getDependencies("SduiDataBinder").localization
		return experienceEventInfoStore.calculateDerivedField(item, data, p, localization)
	end
	return nil
end

local function getUniverseIcon(p: string, p2, p3)
	local fetchGameIcon = DataHydration.Game.getGameIconStore(false).getAndFetchGameIcon(tostring(p), p3)
	local data = fetchGameIcon.data(p2)
	local status = fetchGameIcon.status(p2)
	if data and data.url then
		return data.url, status
	end
	return nil, status
end

local function getUniverseVoteRatingText(p: string, p2, flag: boolean?)
	local vote = DataHydration.Game.getVotesStore(false).getVote(p)
	local data = vote.data(p2)
	local status = vote.status(p2)
	local upVotes = if data then data.upVotes else 0
	local downVotes = if data then data.downVotes else 0

	return DataHydration.Game.VotesUtils.getRatingDisplayText({
		upVotes = upVotes,
		downVotes = downVotes,
		rating = DataHydration.Game.VotesUtils.calculateRating(upVotes, downVotes),
	}, flag), status
end

local function resolveFieldFromData(p, list, data, p2) -- 1 equivalent call inferred from this helper
	if data == nil then
		return false, nil
	end

	local path, v = tryGetPathFromData(data, list, 2)
	if path then
		return true, v
	end

	if #list == 2 then
		local derivedFieldValue = calculateDerivedFieldValue(p, list[2], data, p2)
		return derivedFieldValue ~= nil, derivedFieldValue
	end

	return false, nil
end

local function getDataHydrationField(p, list, p2: string, p3, flag: boolean?)
	if #list < 2 then
		return nil, nil
	end

	local dataObjectSignal = getDataObjectSignal(p, list, p2, flag)
	if not dataObjectSignal then
		local text = table.concat(list, ".")
		error(`No available data object for {p} {text} for id: {p2}`)
	end

	local data = dataObjectSignal.data(p3)
	local status = dataObjectSignal.status(p3)
	if not data then
		return nil, status
	end

	local path, v = tryGetPathFromData(data, list, 2)
	if path then
		return v, status
	end

	if #list == 2 then
		local item = list[2]
		return calculateDerivedFieldValue(p, item, data, p3), status
	end

	return nil, status
end

local function resolveUniverseField(p, list, p2: string, p3, flag: boolean?)
	if #list == 2 then
		if list[2] == "icon" then
			return getUniverseIcon(p2, p3)
		elseif list[2] == "largeIcon" then
			return getUniverseIcon(p2, p3, DataHydration.Game.GameIconSize.Large)
		end
		if list[2] == "rating_text_formatted_brief" then
			return getUniverseVoteRatingText(p2, p3)
		end
		if FFlagSduiSupportRatingNoPercent and list[2] == "rating_text_no_percent" then
			return getUniverseVoteRatingText(p2, p3, true)
		end
	end

	if not flag then
		return getDataHydrationField(p, list, p2, p3, flag)
	end

	local gameInfoStore = DataHydration.Game.getGameInfoStore(false)
	local gameInfo, v = gameInfoStore.getGameInfo(p2)
	local data = gameInfo.data(p3)
	local status = gameInfo.status(p3)
	local fieldFromData, v2 = resolveFieldFromData(p, list, data, p3) -- inferred equivalent call
	if fieldFromData then
		return v2, status
	end

	local v3
	if FFlagSduiUniverseOnlyFetchFetchableFields then
		v3 = not gameInfoStore.fetchableFields or gameInfoStore.fetchableFields[list[2]] == true
	end

	if
		v
		and (
			not FFlagSduiUniverseOnlyFetchFetchableFields
			or FFlagSduiUniverseOnlyFetchFetchableFields and (data == nil or v3)
		)
	then
		gameInfoStore.getAndFetchGameInfo(p2)
		return nil, DataStatus.NotReady
	end

	return nil, status
end

local dict2 = {
	badge = getDataHydrationField,
	creator = getDataHydrationField,
	universe = resolveUniverseField,
	ageRecommendation = getDataHydrationField,
	mediaAsset = getDataHydrationField,
	socialLink = getDataHydrationField,
	event = getDataHydrationField,
	marketplaceCatalogCategory = if FFlagSduiMarketplaceCatalogCategorySupport then getDataHydrationField else nil,

	marketplaceCatalogSort = if FFlagSduiMarketplaceCatalogSortSupport then getDataHydrationField else nil,
	marketplaceAsset = if FFlagSduiAddMarketplaceEntityDataHydration then getDataHydrationField else nil,
	marketplaceBundle = if FFlagSduiAddMarketplaceEntityDataHydration then getDataHydrationField else nil,
	marketplaceLook = if FFlagSduiAddMarketplaceEntityDataHydration then getDataHydrationField else nil,
	marketplaceAssetUserFavorite = if FFlagSduiAddMarketplaceItemFavoriteHydration then getDataHydrationField else nil,

	marketplaceBundleUserFavorite = if FFlagSduiAddMarketplaceItemFavoriteHydration then getDataHydrationField else nil,

	collectibleItem = if FFlagSduiAddCollectibleItemDataHydration then getDataHydrationField else nil,
	leaderboardStats = if FFlagSduiLeaderboardComponent then getDataHydrationField else nil,
	song = getDataHydrationField,
	gamePass = getDataHydrationField,
	gamePassVote = if FFlagSduiToggleGamePassVote then getDataHydrationField else nil,
	gameDeveloperProduct = getDataHydrationField,
	gameSubscription = getDataHydrationField,
	playability = getDataHydrationField,
	universeUserVote = getDataHydrationField,
	universeUserFavorite = getDataHydrationField,
	universeUserFollow = getDataHydrationField,
	universeUserVoteFeedbackMetadata = getDataHydrationField,
	userProfile = DataHydration.UserProfile and DataHydration.UserProfile.resolveField,
	community = if FFlagEnableGroupSidebarSdui then getDataHydrationField else nil,
	notificationBadge = getDataHydrationField,
	buyRobuxOneTimeProduct = if FFlagSduiBuyRobuxHydration then getDataHydrationField else nil,
	buyRobuxSubscriptionProduct = if FFlagSduiBuyRobuxHydration then getDataHydrationField else nil,
	buyRobuxPendingTransfer = if FFlagSduiBuyRobuxHydration then getDataHydrationField else nil,
	buyRobuxBonusItem = if FFlagSduiBuyRobuxHydration then getDataHydrationField else nil,
}

local function getFieldValue(key, list, p: string, p2, flag: boolean?)
	if #list < 2 then
		return nil, nil
	end

	local fn = dict2[key]
	if fn == nil then
		return nil, nil
	end
	return fn(key, list, p, p2, flag)
end

local function updateDataStores(data)
	if data.badge then
		updateBadgesInfoStore(data.badge) -- inferred equivalent call
	end
	if data.creator then
		updateCreatorInfoStore(data.creator) -- inferred equivalent call
	end
	if data.universe then
		updateGameInfos(data.universe) -- inferred equivalent call
		updateVoteCountsFromUniverses(data.universe)
	end
	if data.ageRecommendation then
		updateAgeRecommendations(data.ageRecommendation) -- inferred equivalent call
	end
	if data.socialLink then
		updateSocialLinkInfos(data.socialLink) -- inferred equivalent call
	end
	if data.mediaAsset then
		updateMediaAssetStore(data.mediaAsset) -- inferred equivalent call
	end
	if data.playability then
		updatePlayabilityStore(data.playability) -- inferred equivalent call
	end
	if data.universeUserFavorite then
		updateFavoritesStore(data.universeUserFavorite) -- inferred equivalent call
	end
	if data.universeUserVote then
		updateUserVoteStore(data.universeUserVote) -- inferred equivalent call
	end
	if data.userProfile then
		DataHydration.UserProfile.updateFromHydration(data.userProfile)
	end
	if FFlagEnableGroupSidebarSdui and data.community then
		updateGroupInfoStore(data.community) -- inferred equivalent call
	end
	if data.gamePass then
		updateGamePassStore(data.gamePass) -- inferred equivalent call
	end
	if FFlagSduiToggleGamePassVote and data.gamePassVote then
		updateGamePassVoteStore(data.gamePassVote)
	end
	if data.event then
		updateExperienceEventInfoStore(data.event) -- inferred equivalent call
	end
	if FFlagSduiMarketplaceCatalogCategorySupport and data.marketplaceCatalogCategory then
		updateMarketplaceCatalogCategoryStore(data.marketplaceCatalogCategory) -- inferred equivalent call
	end
	if FFlagSduiMarketplaceCatalogSortSupport and data.catalogSort then
		updateMarketplaceCatalogSortStore(data.catalogSort) -- inferred equivalent call
	end
	if data.song then
		DataHydration.Song.getSongInfoStore(false).updateSongs(data.song)
	end
	if FFlagSduiAddMarketplaceEntityDataHydration then
		if data.marketplaceAsset then
			updateMarketplaceAssetInfoStore(data.marketplaceAsset) -- inferred equivalent call
		end
		if data.marketplaceBundle then
			updateMarketplaceBundleInfoStore(data.marketplaceBundle) -- inferred equivalent call
		end
		if data.marketplaceLook then
			updateMarketplaceLookInfoStore(data.marketplaceLook) -- inferred equivalent call
		end
	end
	if FFlagSduiAddMarketplaceItemFavoriteHydration then
		if data.marketplaceAssetUserFavorite then
			updateMarketplaceAssetFavoriteStore(data.marketplaceAssetUserFavorite) -- inferred equivalent call
		end
		if data.marketplaceBundleUserFavorite then
			updateMarketplaceBundleFavoriteStore(data.marketplaceBundleUserFavorite) -- inferred equivalent call
		end
	end
	if FFlagSduiAddCollectibleItemDataHydration and data.collectibleItem then
		updateCollectibleItemInfoStore(data.collectibleItem) -- inferred equivalent call
	end
	if FFlagSduiLeaderboardComponent and data.leaderboardStats then
		updateLeaderboardStatsStore(data.leaderboardStats) -- inferred equivalent call
	end
	if data.gameDeveloperProduct then
		updateGameDeveloperProductStore(data.gameDeveloperProduct) -- inferred equivalent call
	end
	if data.gameSubscription then
		updateGameSubscriptionStore(data.gameSubscription) -- inferred equivalent call
	end
	if data.notificationBadge then
		updateNotificationBadgeStore(data.notificationBadge) -- inferred equivalent call
	end
	if FFlagSduiBuyRobuxHydration then
		updateBuyRobuxStores(data)
	end
end

return {
	updateDataStores = updateDataStores,
	getDataObjectSignal = getDataObjectSignal,
	getFieldValue = getFieldValue,
	calculateBadgeDerivedField = calculateBadgeDerivedField,
	calculateUniverseDerivedField = calculateUniverseDerivedField,
	isClientContentType = isClientContentType,
	getFieldValueForClientContentType = getFieldValueForClientContentType,
	calculateAgeRecommendationDerivedField = calculateAgeRecommendationDerivedField,
}