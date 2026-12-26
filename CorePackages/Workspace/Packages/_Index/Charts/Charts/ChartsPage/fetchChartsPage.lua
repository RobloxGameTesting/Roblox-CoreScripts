local Charts = script:FindFirstAncestor("Charts")
local parent = Charts.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local getSduiTemplateStore = SduiSharedUtilities.getSduiTemplateStore
local getSduiClientPageScope = SduiSharedUtilities.getSduiClientPageScope
local SduiApiStorePostConfigContentType = SduiSharedUtilities.SduiApiStorePostConfigContentType
local SduiCapabilities = SduiSharedUtilities.SduiCapabilities

local ChartsPageSession = require(Charts.ChartsPage.ChartsPageSession)
local getChartsPagePostUrl = require(Charts.ChartsPage.getChartsPagePostUrl)
local getChartsPageStreamUrl = require(Charts.ChartsPage.getChartsPageStreamUrl)
local ChartsConstants = require(Charts.ChartsPage.ChartsConstants)
local ChartsPageScopeFields = require(Charts.ChartsPage.ChartsPageScopeFields)
local chartsMergeStrategy = require(Charts.ChartsPage.chartsMergeStrategy)
local buildChartsPageRequest = require(Charts.ChartsPage.buildChartsPageRequest)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableTopSongsSort = SharedFlags.FFlagEnableTopSongsSort
local GetFStringTopSongsSortExploreApiPageType = SharedFlags.GetFStringTopSongsSortExploreApiPageType
local FFlagSduiChartsRequestPlaceholders = SharedFlags.FFlagSduiChartsRequestPlaceholders
local FFlagSduiChartsPlaceholderMergeStrategySupport = SharedFlags.FFlagSduiChartsPlaceholderMergeStrategySupport
local FFlagChartsHydrationStreaming = SharedFlags.FFlagChartsHydrationStreaming

local function getCurrentFilterSelections() -- 1 equivalent call inferred from this helper
	return getSduiClientPageScope(ChartsConstants.ConfigKey).get(ChartsPageScopeFields.FilterSelections)
end

local function getCurrentPageType() -- 1 equivalent call inferred from this helper
	return if FFlagEnableTopSongsSort then GetFStringTopSongsSortExploreApiPageType() else nil
end

local function extractNextFeedPageToken(p)
	local page_entries = p and p.page_entries
	if not page_entries then
		return nil
	end
	for _, page_entry in page_entries do
		local pageEntry_page_entry = page_entry.page_entry
		if pageEntry_page_entry and pageEntry_page_entry.identifier == "charts_feed" then
			local input_data = page_entry.input_data
			local kind = input_data and input_data.kind
			local value = kind and kind.value
			local next_page_token = value and value.next_page_token
			if next_page_token and next_page_token ~= "" then
				return next_page_token
			end
		end
	end
	return nil
end

local function fetchChartsPage(loadTimer, flag: boolean?)
	local configKey = ChartsConstants.ConfigKey
	local sduiApiStore = getSduiApiStore()

	local _, v = sduiApiStore.getData(configKey)
	local v2 = (flag or v) and not sduiApiStore.isInFlight(configKey)
	if v2 then
		ChartsPageSession:Refresh()
	end

	local url = if FFlagChartsHydrationStreaming then getChartsPageStreamUrl() else getChartsPagePostUrl()

	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local charts_page = ServiceContractsProto.apppageplatform.charts.charts_page
	local clientCapabilities = SduiCapabilities.buildClientCapabilities()

	local function buildBody(feedPageToken: string?)
		return buildChartsPageRequest(charts_page, {
			feedPageToken = feedPageToken,
			sessionId = ChartsPageSession:Get(),
			filterSelections = getCurrentFilterSelections(), -- inferred equivalent call
			pageType = getCurrentPageType(), -- inferred equivalent call
			includePlaceholders = if FFlagSduiChartsRequestPlaceholders then true else nil,
			hydrationStreamEnabled = if FFlagChartsHydrationStreaming then true else nil,
			cachedRobloxComponentToTemplateId = getSduiTemplateStore().getCachedRobloxComponentToTemplateId(
				AppPage.Games
			),
			clientCapabilities = clientCapabilities,
		})
	end

	local ifNeeded = sduiApiStore.fetchIfNeeded({
		responseType = SduiResponseType.Protobuf,
		url = url,
		surfaceKey = AppPage.Games,
		configKey = configKey,
		loadTimer = loadTimer,
		apiProto = charts_page.GetChartsPageResponse,
		mergeStrategy = if FFlagSduiChartsPlaceholderMergeStrategySupport then chartsMergeStrategy else nil,
		postConfig = {
			contentType = SduiApiStorePostConfigContentType.Proto,
			protoMessage = charts_page.GetChartsPageRequest,
			body = buildBody(nil),
		},
		enableTemplateCache = true,
		enableStreaming = if FFlagChartsHydrationStreaming then true else nil,

		allowNoConfigsBuilt = if FFlagChartsHydrationStreaming then true else nil,

		buildNextPageUrl = function(p)
			return if extractNextFeedPageToken(p) then url else nil
		end,
		buildNextPagePostBody = function(p)
			local nextFeedPageToken = extractNextFeedPageToken(p)
			if not nextFeedPageToken then
				return nil
			end
			return buildBody(nextFeedPageToken)
		end,

		buildRefreshUrl = function()
			if not sduiApiStore.isInFlight(configKey) then
				ChartsPageSession:Refresh()
			end
			return url
		end,

		buildRefreshPostBody = function()
			return buildBody(nil)
		end,
	}, flag)

	return ifNeeded, configKey
end

return fetchChartsPage