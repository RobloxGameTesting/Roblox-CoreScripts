local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Cryo = require(parent.Cryo)
local SendGameImpressions = require(parent.GameCollections).SendGameImpressions
local UnifiedLogging = require(parent.UnifiedLogging)

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiParsers = SduiCoreSystem.SduiParsers
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local DiscoveryTypes = require(parent.DiscoveryTypes)
local FFlagSduiFixSearchTelemetry = require(parent.SharedFlags).FFlagSduiFixSearchTelemetry
local FFlagLuaAppSponsoredGamePreviewVideo = require(parent.SharedFlags).FFlagLuaAppSponsoredGamePreviewVideo
local FFlagLuaAppSduiPassSortSubId = require(parent.SharedFlags).FFlagLuaAppSduiPassSortSubId

local v = {}

local function sendLegacyGameImpressionsForSdui(
	list,
	p,
	dict,
	p2,
	data,
	p3: number?,
	p4,
	callback,
	p5: number?,
	name: string?
)
	local list2 = {}
	local v2 = if FFlagSduiFixSearchTelemetry then 0 else nil

	for k, v3 in p or v do
		local joined = Cryo.Dictionary.join(v3, {
			isSponsored = SduiParsers.safeParseBoolean(
				v3.adFlag or false,
				p4,
				p2
			),
			gameCollectionItemTypeOverride = if FFlagSduiFixSearchTelemetry then v3.tileType else nil,
			sponsoredGamePreviewVideoEligible = if FFlagLuaAppSponsoredGamePreviewVideo
				then SduiParsers.safeParseBoolean(
					v3.sponsoredGamePreviewVideoEligible or false,
					p4,
					p2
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

	if (if FFlagSduiFixSearchTelemetry then v2 else #list2) > 0 and #list > 0 then
		local itemComponentType = list2[list[1]] and list2[list[1]].itemComponentType or "unknown"

		local v3
		local entry = dict[list[1]]
		if entry then
			local componentType = SduiBuilder.getComponentType(entry, p4)

			local v4 = entry.props and (entry.props.imageAspectRatio or 0) > 1
			v3 = (componentType == "Tile" or componentType == "GameTile") and v4
		end

		local analyticsFieldInAncestors
		if FFlagLuaAppSduiPassSortSubId then
			analyticsFieldInAncestors = findAnalyticsFieldInAncestors("sortSubId", p2)
		end

		if callback then
			callback(list, list2, data.itemsPerRow, p3, v3)
		elseif p4.appPage == AppPage.SearchPage then
			local v4 = {
				searchUuid = findAnalyticsFieldInAncestors("searchUuid", p2),
				emphasisFlag = 0,
				seeAllFlag = 0,

				sortPos = data.collectionPosition,
				gameSetTypeId = tostring(data.collectionId),
			}

			SendGameImpressions.sendFromSearch(
				p4.dependencies.eventIngest,
				p4.dependencies.appAnalytics,
				list,
				list2,
				p4.appPage,
				v4,
				p5,
				p3,
				v3 or false,
				itemComponentType
			)
		elseif p4.appPage == AppPage.ExperienceDetail or p4.appPage == AppPage.GameDetail then
			local refId = data.refId
			SendGameImpressions.sendFromGameDetails(
				p4.dependencies.eventIngest,
				p4.dependencies.appAnalytics,
				list,
				list2,
				tostring(refId)
			)
		else
			SendGameImpressions.sendFromTopicContents(
				p4.dependencies.eventIngest,
				p4.dependencies.appAnalytics,
				list,
				list2,
				p4.appPage,
				tostring(data.collectionId),
				data.collectionPosition,
				p3,
				nil,
				nil,
				p5,
				v3 or false,
				itemComponentType,
				nil,
				nil,
				function(p: string)
					local stringifyValue = if p2 then SduiParseHelpers.stringifyValue(p2.analyticsData) else nil

					p4.dependencies.logger.reportError(SduiErrors.SduiErrorType.FailedToLogGameImpressions, {
						componentType = itemComponentType,
						name = name,
						message = `Failed to log game impressions. reason: {p}. analyticsContext: {stringifyValue}`,
					}, p4.appPage)
				end,
				if FFlagLuaAppSduiPassSortSubId and analyticsFieldInAncestors then tostring(analyticsFieldInAncestors) else nil
			)
		end
	end
end

return sendLegacyGameImpressionsForSdui