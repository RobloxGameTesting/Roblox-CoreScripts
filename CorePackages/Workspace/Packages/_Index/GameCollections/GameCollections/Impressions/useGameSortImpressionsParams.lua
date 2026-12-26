local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent
local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local AppPage = require(parent.RobloxAppEnums).AppPage
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local RoactAnalytics = require(parent.RoactServiceTags).RoactAnalytics
local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal
local DiscoveryTypes = require(parent.DiscoveryTypes)
local DiscoveryAvailability = require(parent.DiscoveryAvailability)
local GameSortLoadSource = DiscoveryAvailability.GameSortLoadSource
local reportWarning = require(parent.DiscoveryAnalytics).Points.reportWarning
local LoggingProtocol = require(parent.LoggingProtocol)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger
local ApportioningDiagnosticTelemetry = require(parent.DiscoveryUtils).ApportioningDiagnosticTelemetry
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes

local SendGameImpressions = require(script.Parent.SendGameImpressions)
local FFlagLuaAppEnableNxMRoduxApportioning = require(parent.SharedFlags).FFlagLuaAppEnableNxMRoduxApportioning

local FFlagLuaAppEnableNxMApportioningExtraLogging = require(parent.SharedFlags).FFlagLuaAppEnableNxMApportioningExtraLogging

local function getGameSetTypeId(data, flag: boolean) -- 1 equivalent call inferred from this helper
	if data ~= nil then
		if flag then
			return data.topicId
		end
		return data.gameSetTypeId
	end

	return nil
end

local function getGameSetTargetId(data, flag: boolean) -- 1 equivalent call inferred from this helper
	if not flag and data ~= nil then
		return data.gameSetTargetId
	end

	return nil
end

local function getAppliedFilters(data, flag: boolean) -- 1 equivalent call inferred from this helper
	if not flag and data then
		return data.appliedFilters
	end

	return nil
end

local function useGameSortImpressionsParams(
	data,
	flag: boolean,
	p: number,
	pageContext: string,
	flag2: boolean?,
	p2: string?,
	p3: string?,
	gameSortId: string,
	event,
	p4: number?,
	p5: number?,
	list,
	p6
)
	local roactService = useRoactService(AppEventIngestService)
	local roactService2 = useRoactService(RoactAnalytics)

	local sortLoadSource = if pageContext == AppPage.Home and data and data.topicId
		then GameSortLoadSource.getSortLoadSource(data.topicId)
		else nil

	local sortSubId = if data then data.sortSubId else nil
	local analyticsData = if data then data.analyticsData else nil

	local callback = React.useCallback(
		function(list2)
			if list == nil or #list == 0 then
				DiscoveryEventErrorLogger.reportError(
					"useGameSortImpressionsParams_MissingEntries",
					"useGameSortImpressionsParams: entries is nil or empty for game sort impressions",
					{
						pageContext = pageContext,
						gameSortId = gameSortId,
					}
				)
				return
			end

			if FFlagLuaAppEnableNxMApportioningExtraLogging then
				local blankCount = 0
				local realTileCount = 0
				local missingCount = 0
				local firstIndex
				local lastIndex
				for _, item in ipairs(list2) do
					if firstIndex == nil or item < firstIndex then
						firstIndex = item
					end
					if lastIndex == nil or item > lastIndex then
						lastIndex = item
					end
					local item2 = list and list[item]
					if item2 == nil then
						missingCount += 1
					elseif item2.gameCollectionItemTypeOverride == GameCollectionItemTypes.GameCollectionItemType.Blank then
						blankCount += 1
					else
						realTileCount += 1
					end
				end
				ApportioningDiagnosticTelemetry.log("ImpressionsBatchSent", {
					batchSize = #list2,
					realTileCount = realTileCount,
					blankCount = blankCount,
					missingCount = missingCount,
					firstIndex = firstIndex,
					lastIndex = lastIndex,
					entriesCount = #list,
					pageContext = pageContext,
					gameSortId = gameSortId,
					sortIndexOnPage = p,
					topicId = data and data.topicId,
					nxmApportioningFlagValue = FFlagLuaAppEnableNxMRoduxApportioning,
				})
			end

			if pageContext == AppPage.SearchPage then
				if not p6 then
					reportWarning(
						LoggingProtocol.default,
						"useGameSortImpressionsParams_MissingSearchParams",
						"useGameSortImpressionsParams: searchParams is nil for search page game sort impressions"
					)
				end

				local v = {
					searchUuid = p6 and p6.searchUuid,
					emphasisFlag = if p6 and p6.hasEmphasizedTile then 1 else 0,
					seeAllFlag = 1,
					sortPos = p,
					gameSetTypeId = data and data.topicId,
				}

				SendGameImpressions.sendFromSearch(
					roactService,
					roactService2,
					list2,
					list,
					pageContext,
					v,
					p4,
					p5,
					flag2,
					p2
				)
			else
				local gameSetTypeId = getGameSetTypeId(data, flag) -- inferred equivalent call
				local gameSetTargetId = getGameSetTargetId(data, flag) -- inferred equivalent call
				local appliedFilters = getAppliedFilters(data, flag) -- inferred equivalent call

				SendGameImpressions.sendFromTopicContents(
					roactService,
					roactService2,
					list2,
					list,
					pageContext,
					gameSetTypeId,
					p,
					p5,
					gameSetTargetId,
					p3,
					p4,
					flag2,
					p2,
					appliedFilters,
					sortLoadSource,
					nil,
					sortSubId,
					analyticsData
				)
			end
		end,
		{
			roactService,
			roactService2,
			p,
			flag2,
			p2,
			flag,
			data,
			pageContext,
			p4,
			p5,
			p3,
			list,
			sortLoadSource,
			sortSubId,
			analyticsData,
			p6,
			gameSortId,
		}
	)

	local ref = React.useRef(nil)
	if ref.current == nil then
		ref.current = Signal.new()
	end
	local current = ref.current

	React.useEffect(function()
		current:fire()

		local connection

		if event then
			connection = event:connect(function()
				current:fire()
			end)
		end

		return function()
			if connection then
				connection:disconnect()
			end
		end
	end, { event, current })

	local callback2 = React.useCallback(function()
		current:fire()
	end, { current })

	return callback, current, callback2
end

return useGameSortImpressionsParams