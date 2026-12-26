local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Cryo = require(parent.Cryo)
local SendGameImpressions = require(parent.GameCollections).SendGameImpressions
local AppPage = require(parent.RobloxAppEnums).AppPage

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers
local SduiParsers = SduiCoreSystem.SduiParsers
local FFlagSduiSearchResultsPageEnabled = require(parent.SharedFlags).FFlagSduiSearchResultsPageEnabled
local FFlagSduiFixSearchTelemetry = require(parent.SharedFlags).FFlagSduiFixSearchTelemetry
local FFlagLuaAppSponsoredGamePreviewVideo = require(parent.SharedFlags).FFlagLuaAppSponsoredGamePreviewVideo
local FFlagLuaAppSduiPassSortSubId = require(parent.SharedFlags).FFlagLuaAppSduiPassSortSubId
local FFlagSduiForwardAnalyticsDataToGameClick = require(parent.SharedFlags).FFlagSduiForwardAnalyticsDataToGameClick

local v = {}

local fn = if FFlagSduiForwardAnalyticsDataToGameClick
	then require(ServerDrivenUi.Analytics.filterAndStringifyAnalyticsData)
	else function(items)
		if not items or type(items) ~= "table" then
			return nil
		end

		local texts = {}

		for k, item in items do
			if
				type(k) == "string"
				and (type(item) == "string" or type(item) == "number" or type(item) == "boolean")
			then
				texts[k] = tostring(item)
			end
		end

		if not next(texts) then
			return nil
		end

		return texts
	end

local function SduiGameImpressionsHandler(p, list, p2, data, p3: number?)
	if not data then
		p.dependencies.logger.reportError(
			SduiErrors.SduiErrorType.FailedToLogGameImpressions,
			{ name = "SduiGameImpressionsHandler", message = "Missing collectionAnalyticsData" },
			p.appPage
		)
		return
	end

	local list2 = {}
	local v2 = if FFlagSduiFixSearchTelemetry then 0 else nil

	for k, v3 in p2 or v do
		local joined = Cryo.Dictionary.join(v3, {
			analyticsData = fn(v3) or Cryo.None,
			isSponsored = SduiParsers.safeParseBoolean(v3.adFlag or false, p, v),
			gameCollectionItemTypeOverride = if FFlagSduiFixSearchTelemetry then v3.tileType else nil,
			sponsoredGamePreviewVideoEligible = if FFlagLuaAppSponsoredGamePreviewVideo
				then SduiParsers.safeParseBoolean(
					v3.sponsoredGamePreviewVideoEligible or false,
					p,
					v
				)
				else nil,
		})

		if FFlagSduiFixSearchTelemetry then
			list2[k] = joined
			v2 += 1
		else
			table.insert(list2, joined)
		end
	end

	if #list == 0 or (if FFlagSduiFixSearchTelemetry then v2 == 0 else #list2 == 0) then
		p.dependencies.logger.reportError(SduiErrors.SduiErrorType.FailedToLogGameImpressions, {
			name = "SduiGameImpressionsHandler",
			message = `No entries to log: impressionIndexes={#list}, gameImpressionEntries={if FFlagSduiFixSearchTelemetry then v2 else #list2}`,
		}, p.appPage)
		return
	end

	local item = list2[list[1]]
	local itemComponentType = if item then item.itemComponentType else "unknown"

	if p.appPage == AppPage.SearchPage then
		local v3 = {
			searchUuid = data.searchUuid,
			emphasisFlag = if FFlagSduiSearchResultsPageEnabled then (if data.hasEmphasizedTile then 1 else 0) else 0,

			seeAllFlag = FFlagSduiSearchResultsPageEnabled and tonumber(data.seeAllFlag) or 0,

			sortPos = data.collectionPosition,
			gameSetTypeId = tostring(data.collectionId),
		}
		SendGameImpressions.sendFromSearch(
			p.dependencies.eventIngest,
			p.dependencies.appAnalytics,
			list,
			list2,
			p.appPage,
			v3,
			data.itemsPerRow,
			p3,
			data.isWideTiles or false,
			itemComponentType
		)
	elseif p.appPage == AppPage.ExperienceDetail or p.appPage == AppPage.GameDetail then
		local refId = data.refId
		SendGameImpressions.sendFromGameDetails(
			p.dependencies.eventIngest,
			p.dependencies.appAnalytics,
			list,
			list2,
			tostring(refId)
		)
	elseif data.seeAllFlag then
		SendGameImpressions.sendFromSeeAll(
			p.dependencies.eventIngest,
			p.dependencies.appAnalytics,
			list,
			list2,
			p.appPage,
			tostring(data.collectionId),
			data.gameSetTargetId,
			nil,
			data.appliedFilters,
			data.isWideTiles or false
		)
	else
		SendGameImpressions.sendFromTopicContents(
			p.dependencies.eventIngest,
			p.dependencies.appAnalytics,
			list,
			list2,
			p.appPage,
			tostring(data.collectionId),
			data.collectionPosition,
			p3,
			data.gameSetTargetId,
			nil,
			data.itemsPerRow,
			data.isWideTiles or false,
			itemComponentType,
			data.appliedFilters,
			nil,
			function(p4: string)
				local stringifyValue = SduiParseHelpers.stringifyValue(data)

				p.dependencies.logger.reportError(SduiErrors.SduiErrorType.FailedToLogGameImpressions, {
					componentType = itemComponentType,
					name = "SduiGameImpressionsHandler",
					message = `Failed to log game impressions. reason: {p4}. analyticsContext: {stringifyValue}`,
				}, p.appPage)
			end,
			if FFlagLuaAppSduiPassSortSubId and data.sortSubId then tostring(data.sortSubId) else nil,
			fn(data)
		)
	end
end

return SduiGameImpressionsHandler