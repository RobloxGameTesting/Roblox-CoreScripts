local LocalizationService = game:GetService("LocalizationService")
local GameCollections = script:FindFirstAncestor("GameCollections")
local AppStorageService = game:GetService("AppStorageService")
local IXPService = game:GetService("IXPService")
local parent = GameCollections.Parent
local ArgCheck = require(parent.ArgCheck)
local LoggingProtocol = require(parent.LoggingProtocol)
local Cryo = require(parent.Cryo)
local getGameTileLayoutData = require(parent.GameTile).getGameTileLayoutData
local getValidTileBadges = require(parent.GameTile).getValidTileBadges
local getTileBadgeByPositionConfigFromEntry = require(parent.GameTile).getTileBadgeByPositionConfigFromEntry
local GameTile = require(parent.GameTile)
local ItemLayoutDataParsingUtils = GameTile.ItemLayoutDataParsingUtils
local calculateRowPositionFields = require(parent.UnifiedLogging).calculateRowPositionFields
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes

local AppPage = require(parent.RobloxAppEnums).AppPage
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local gameImpressionsEvent = require(script.Parent.gameImpressionsEvent)
local reportGameImpressionCounts = require(script.Parent.reportGameImpressionCounts)
local FeedItemRowDataHitCounter = require(script.Parent.FeedItemRowDataHitCounter)
local FeedItemRowDataMissingCounter = require(script.Parent.FeedItemRowDataMissingCounter)
local FFlagLuaAppGameImpressionsMobileAdsId = require(parent.SharedFlags).FFlagLuaAppGameImpressionsMobileAdsId
local FFlagTraversalHistoryDiscoveryTelemetry = require(parent.SharedFlags).FFlagTraversalHistoryDiscoveryTelemetry

local FFlagLuaAppGameImpressionsAddUnifiedFields = require(parent.SharedFlags).FFlagLuaAppGameImpressionsAddUnifiedFields
local FFlagSduiFixSearchTelemetry = require(parent.SharedFlags).FFlagSduiFixSearchTelemetry
local FFlagLuaAppSponsoredGamePreviewVideo = require(parent.SharedFlags).FFlagLuaAppSponsoredGamePreviewVideo
local FFlagLuaAppHomeMomentVideoFallback = require(parent.SharedFlags).FFlagLuaAppHomeMomentVideoFallback
local FFlagLuaAppDiscoveryMomentVideoTelemetry = require(parent.SharedFlags).FFlagLuaAppDiscoveryMomentVideoTelemetry

local function logSponsoredGamePreviewVideoExposureIfEligible(entryIndexes, list, pageContext: string)
	for _, entryIndex in ipairs(entryIndexes) do
		local item = list[entryIndex]
		if item and item.isSponsored and item.sponsoredGamePreviewVideoEligible == true then
			if pageContext == AppPage.Home then
				IXPService:LogUserLayerExposure(AppUserLayers.SponsoredGamePreviewVideo)
			else
				DiscoveryEventErrorLogger.reportError(
					"SponsoredGamePreviewVideoEligibleImpressionOutsideHome",
					"A sponsored GPV-eligible tile was impressed outside Home; exposure was suppressed",
					{
						pageContext = pageContext,
						entryIndex = entryIndex,
					}
				)
			end
			return
		end
	end
end

local function addGameFields(
	entryIndexes,
	byEntryIndex,
	p,
	flag,
	p2,
	gameSortId: string?,
	options,
	p3,
	pageContext: string?
)
	local placeIds = {}
	local entryIndexes2 = {}
	local topicContentsIndexes = {}
	local universeIds = {}
	local list = {}
	local list2 = {}
	local assetIds = {}
	local list3 = if FFlagLuaAppDiscoveryMomentVideoTelemetry then {} else nil
	local list4 = {}
	local list5 = {}
	local rowInSorts = {}
	local list6 = {}
	local list7 = {}
	local list8 = {}
	local list9 = {}
	local list10 = {}
	local gameCollectionItemTypeOverrides = {}
	local analyticsData = {}
	local set = {}

	local hasSponsoredContent = false
	for _, entryIndex in ipairs(entryIndexes) do
		local entry = byEntryIndex[entryIndex]

		if entry ~= nil then
			if entry.gameCollectionItemTypeOverride == GameCollectionItemTypes.GameCollectionItemType.Blank then
				DiscoveryEventErrorLogger.reportError(
					"InvalidGameImpressionCollectionItemType",
					"An impression for a blank tile was attempted to be logged, which should not happen.",
					{
						entryIndex = entryIndex,
						pageContext = pageContext,
						emphasisFlag = if p3 then p3.emphasisFlag else nil,
						sortPos = if p3 then p3.sortPos else nil,
						gameSortId = gameSortId,
					}
				)
			else
				local uiIndex = entry.uiIndex or entryIndex
				local topicContentsIndex = entry.topicContentsIndex or entryIndex

				table.insert(placeIds, entry.placeId or 0)
				table.insert(entryIndexes2, entryIndex)
				table.insert(universeIds, entry.universeId or 0)
				table.insert(topicContentsIndexes, topicContentsIndex)

				if entry.isSponsored then
					hasSponsoredContent = true
					table.insert(list4, 1)
					table.insert(list5, entry.adId or 0)
				else
					table.insert(list4, 0)
					table.insert(list5, 0)
				end

				table.insert(
					gameCollectionItemTypeOverrides,
					entry.gameCollectionItemTypeOverride or GameCollectionItemTypes.GameCollectionItemType.GameTile
				)

				local rowPositionFields = calculateRowPositionFields(uiIndex, p, p2)

				if p and p > 0 then
					table.insert(rowInSorts, rowPositionFields.rowInSort)

					if p2 then
						table.insert(list6, rowPositionFields.rowOnPage)
						table.insert(list7, rowPositionFields.positionInRow)
					end
				else
					ArgCheck.assert(p ~= 0)

					if p2 then
						table.insert(list6, p2)
						table.insert(list7, uiIndex)
					end
				end

				local gameTileLayoutData = getGameTileLayoutData(entry, gameSortId)

				local tileBadge = getTileBadgeByPositionConfigFromEntry(entry)
					or gameTileLayoutData.tileBadgesByPosition

				local v

				if entry.tileBadgeIds then
					v = entry.tileBadgeIds
				elseif tileBadge then
					local validTileBadges = getValidTileBadges(tileBadge)
					local texts = {}

					for k, validTileBadge in validTileBadges do
						local mapped = Cryo.List.map(validTileBadge, function(p)
							return p.analyticsId
						end)

						if #mapped > 0 then
							table.insert(texts, k .. "=" .. table.concat(mapped, "+"))
						end
					end

					if #texts > 0 then
						v = table.concat(texts, "&")
					end
				end

				table.insert(list8, v or "0")

				if flag then
					if entry and entry.thumbnailAssetId then
						table.insert(list, entry.thumbnailAssetId)
					else
						local wideImageAssetId
						if entry and entry.primaryWideImageAssetId then
							wideImageAssetId = entry.primaryWideImageAssetId
						else
							wideImageAssetId = ItemLayoutDataParsingUtils.getWideImageAssetId(gameTileLayoutData)
						end

						local v2 = wideImageAssetId or entry and entry.primaryWideAssetId or nil
						table.insert(list, v2 or "0")
					end

					if entry and entry.thumbnailListId then
						table.insert(list2, entry.thumbnailListId)
					else
						local wideImageListId
						if entry and entry.primaryWideImageListId then
							wideImageListId = entry.primaryWideImageListId
						else
							wideImageListId = gameTileLayoutData
								and gameTileLayoutData.primaryMediaAsset
								and gameTileLayoutData.primaryMediaAsset.wideImageListId
						end

						local v2 = wideImageListId or entry and entry.primaryWideListId or "0"
						table.insert(list2, v2)
					end

					if entry and entry.videoThumbnailAssetId then
						table.insert(assetIds, entry.videoThumbnailAssetId)
						if FFlagLuaAppDiscoveryMomentVideoTelemetry then
							table.insert(list3, "0")
						end
					else
						local assetId

						if FFlagLuaAppHomeMomentVideoFallback then
							local layoutDataVideo = GameTile.getLayoutDataVideo(
								gameTileLayoutData,
								entry and entry.primaryWideVideoAssetId
							)
							assetId = layoutDataVideo and layoutDataVideo.assetId
							if FFlagLuaAppDiscoveryMomentVideoTelemetry then
								table.insert(list3, layoutDataVideo and layoutDataVideo.isMoment and "1" or "0")
							end
						elseif entry and entry.primaryWideVideoAssetId then
							assetId = entry.primaryWideVideoAssetId
						else
							assetId = gameTileLayoutData
								and gameTileLayoutData.primaryMediaAsset
								and gameTileLayoutData.primaryMediaAsset.wideVideoAssetId
						end

						table.insert(assetIds, assetId or "0")
					end

					local analytics
					if entry and entry.footer and entry.footer.analytics then
						analytics = entry.footer.analytics
					elseif gameTileLayoutData and gameTileLayoutData.footer and gameTileLayoutData.footer.analytics then
						analytics = gameTileLayoutData.footer.analytics
					end

					if analytics and analytics.textLiteral then
						table.insert(list9, analytics.textLiteral)
					else
						table.insert(list9, "0")
					end

					if analytics and analytics.locKey then
						table.insert(list10, analytics.locKey)
					else
						table.insert(list10, "0")
					end
				end

				local analyticsData2 = entry.analyticsData
				if analyticsData2 then
					for k in analyticsData2 do
						set[k] = true
					end
				end
				table.insert(analyticsData, analyticsData2 or {})
			end
		end
	end
	local len = #placeIds
	ArgCheck.assert(len == #entryIndexes2)
	ArgCheck.assert(len == #topicContentsIndexes)
	ArgCheck.assert(len == #universeIds)
	ArgCheck.assert(len == #list4)
	ArgCheck.assert(len == #list5)
	if #rowInSorts > 0 then
		ArgCheck.assert(len == #rowInSorts)
	end
	if #list6 > 0 then
		ArgCheck.assert(len == #list6)
	end
	if #list7 > 0 then
		ArgCheck.assert(len == #list7)
	end

	local texts = {
		rootPlaceIds = table.concat(placeIds, ","),
		absPositions = table.concat(entryIndexes2, ","),
		topicDataPositions = table.concat(topicContentsIndexes, ","),
		universeIds = table.concat(universeIds, ","),
	}
	if hasSponsoredContent then
		texts.adFlags = table.concat(list4, ",")
		texts.adIds = table.concat(list5, ",")
	end
	if FFlagLuaAppGameImpressionsAddUnifiedFields then
		texts.hasSponsoredContent = hasSponsoredContent
	end
	if #rowInSorts > 0 then
		texts.rows = table.concat(rowInSorts, ",")
	end
	if #list6 > 0 then
		texts.rowsOnPage = table.concat(list6, ",")
	end
	if #list7 > 0 then
		texts.positionsInRows = table.concat(list7, ",")
	end

	if flag and #list > 0 then
		texts.thumbnailAssetIds = table.concat(list, ",")
	end

	if flag and #list2 > 0 then
		texts.thumbnailListIds = table.concat(list2, ",")
	end

	if flag and #assetIds > 0 then
		texts.videoThumbnailAssetIds = table.concat(assetIds, ",")
	end

	if FFlagLuaAppDiscoveryMomentVideoTelemetry and #list3 > 0 and not set.videoIsMoment then
		texts.videoIsMoment_arr = table.concat(list3, ",")
	end

	if #list8 > 0 then
		texts.tileBadgeContexts = table.concat(list8, ",")
	end

	if list9 and #list9 > 0 then
		texts.footerTextLiterals = table.concat(list9, ",")
	end

	if list10 and #list10 > 0 then
		texts.footerLocalizationKeys = table.concat(list10, ",")
	end

	if #gameCollectionItemTypeOverrides > 0 then
		texts.tileTypes = table.concat(gameCollectionItemTypeOverrides, ",")
	end

	local texts2 = {}

	if next(set) then
		for k in set do
			local list11 = {}
			for _, item in analyticsData do
				table.insert(list11, item[k] or "0")
			end
			texts2[`{k}_arr`] = table.concat(list11, ",")
		end
	end

	local joined = Cryo.Dictionary.join(texts2, options or {})

	if next(joined) then
		texts.analyticsData = joined
	end

	return texts, len
end

local function addMobileAdvertisingIdToEventParams(gameFields) -- 4 equivalent calls inferred from this helper
	local mobileAdvertisingId = AppStorageService:GetItem("MobileAdvertisingId")
	if mobileAdvertisingId and mobileAdvertisingId ~= "" then
		gameFields.mobileAdvertisingId = mobileAdvertisingId
	end
end

local function hasNoEntries(list): boolean -- 3 equivalent calls inferred from this helper
	if FFlagSduiFixSearchTelemetry then
		return not list or next(list) == nil
	end
	return not list or #list == 0
end

local function sendFromTopicContents(
	p,
	p2,
	list,
	list2,
	pageContext: string,
	gameSetTypeId: string,
	sortPos: number,
	p3: number?,
	gameSetTargetId: number?,
	pageId: string?,
	p4: number?,
	flag: boolean?,
	componentType: string?,
	appliedFilters: string?,
	loadSource: string?,
	callback,
	sortSubId: string?,
	options
)
	if not p or not p2 then
		if callback then
			callback(`Missing analytics service eventIngest: {p} appAnalytics: {p2}`)
		end
		return
	end

	if not list or #list == 0 then
		if callback then
			callback(`Missing impressionsToSend or impressionsToSend == 0 {list}`)
		end
		return
	elseif hasNoEntries(list2) then -- inferred equivalent call
		if callback then
			callback(`Missing topicContentsEntries or topicContentsEntries == 0 {list2}`)
		end
		return
	end

	if FFlagLuaAppSponsoredGamePreviewVideo then
		logSponsoredGamePreviewVideoExposureIfEligible(list, list2, pageContext)
	end

	if p3 then
		LoggingProtocol.default:logRobloxTelemetryCounter(FeedItemRowDataHitCounter)
	else
		LoggingProtocol.default:logRobloxTelemetryCounter(FeedItemRowDataMissingCounter)
	end

	local gameFields, len = addGameFields(
		list,
		list2,
		p4,
		flag,
		p3,
		gameSetTypeId,
		options
	)
	gameFields = Cryo.Dictionary.join(gameFields, {
		sortPos = sortPos,
		gameSetTypeId = gameSetTypeId,
		gameSetTargetId = gameSetTargetId,
		pageId = pageId,
		componentType = componentType,
		locale = LocalizationService.RobloxLocaleId,
		appliedFilters = appliedFilters,
		loadSource = loadSource,
		sortSubId = sortSubId,
	})

	if FFlagLuaAppGameImpressionsMobileAdsId then
		addMobileAdvertisingIdToEventParams(gameFields) -- inferred equivalent call
	end

	gameImpressionsEvent(p, pageContext, gameFields)
	reportGameImpressionCounts(p2, pageContext, len)
end

local function sendFromSearch(
	p,
	p2,
	list,
	list2,
	pageContext: string,
	p3,
	p4,
	p5,
	flag: boolean?,
	componentType: string?
)
	if not p or not p2 then
		return
	end

	if not list or #list == 0 then
		return
	elseif hasNoEntries(list2) then -- inferred equivalent call
		return
	end

	local gameFields, len = addGameFields(
		list,
		list2,
		p4,
		flag,
		p5,
		nil,
		nil,
		p3,
		pageContext
	)
	gameFields = Cryo.Dictionary.join(gameFields, p3, {
		locale = LocalizationService.RobloxLocaleId,
		componentType = componentType,
	})

	if FFlagLuaAppGameImpressionsMobileAdsId then
		addMobileAdvertisingIdToEventParams(gameFields) -- inferred equivalent call
	end

	gameImpressionsEvent(p, pageContext, gameFields)
	reportGameImpressionCounts(p2, pageContext, len)
end

local function sendFromGameDetails(p, p2, list, p3, refId)
	local gameFields, len = addGameFields(list, p3)
	gameFields.locale = LocalizationService.RobloxLocaleId
	gameFields.refId = refId

	if FFlagLuaAppGameImpressionsMobileAdsId then
		addMobileAdvertisingIdToEventParams(gameFields) -- inferred equivalent call
	end

	gameImpressionsEvent(p, "recommended", gameFields)
	reportGameImpressionCounts(p2, "recommended", len)
end

local function sendFromSeeAll(
	p,
	p2,
	list,
	list2,
	pageContext: string,
	gameSetTypeId: string,
	gameSetTargetId: number?,
	pageId: string?,
	appliedFilters: string?,
	flag: boolean?
)
	if not p or not p2 then
		return
	end

	if not list or #list == 0 then
		return
	elseif hasNoEntries(list2) then -- inferred equivalent call
		return
	end

	if FFlagLuaAppSponsoredGamePreviewVideo then
		logSponsoredGamePreviewVideoExposureIfEligible(list, list2, pageContext)
	end

	local gameFields, len = addGameFields(list, list2, nil, flag)
	gameFields = Cryo.Dictionary.join(gameFields, {
		gameSetTypeId = gameSetTypeId,
		gameSetTargetId = gameSetTargetId,
		pageId = pageId,
		locale = LocalizationService.RobloxLocaleId,
		seeAllFlag = 1,
		appliedFilters = appliedFilters,
	})

	if FFlagLuaAppGameImpressionsMobileAdsId then
		addMobileAdvertisingIdToEventParams(gameFields) -- inferred equivalent call
	end

	gameImpressionsEvent(p, pageContext, gameFields)
	reportGameImpressionCounts(p2, pageContext, len, 1)
end

local sendFromTraversalHistoryPage = if FFlagTraversalHistoryDiscoveryTelemetry
	then function(p, p2, list, p3, p4: number, p5: number)
		if not p or not p2 then
			return
		end

		local gameFields, len = addGameFields(list, p3, p4, false, p5)
		gameFields = Cryo.Dictionary.join(gameFields, {
			locale = LocalizationService.RobloxLocaleId,
		})
		gameImpressionsEvent(p, "InExpHistoryPage", gameFields)
		reportGameImpressionCounts(p2, "InExpHistoryPage", len)
	end
	else nil

return {
	sendFromTopicContents = sendFromTopicContents,
	sendFromSearch = sendFromSearch,
	sendFromGameDetails = sendFromGameDetails,
	sendFromSeeAll = sendFromSeeAll,
	sendFromTraversalHistoryPage = sendFromTraversalHistoryPage,
}