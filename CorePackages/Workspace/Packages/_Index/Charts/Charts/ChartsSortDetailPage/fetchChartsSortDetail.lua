local Charts = script:FindFirstAncestor("Charts")
local parent = Charts.Parent

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local getSduiTemplateStore = SduiSharedUtilities.getSduiTemplateStore
local getSduiClientPageScope = SduiSharedUtilities.getSduiClientPageScope
local SduiApiStorePostConfigContentType = SduiSharedUtilities.SduiApiStorePostConfigContentType
local SduiCapabilities = SduiSharedUtilities.SduiCapabilities

local ChartsConstants = require(Charts.ChartsPage.ChartsConstants)
local ChartsPageScopeFields = require(Charts.ChartsPage.ChartsPageScopeFields)
local ChartsPageSession = require(Charts.ChartsPage.ChartsPageSession)
local ChartsSortDetailScopeFields = require(Charts.ChartsSortDetailPage.ChartsSortDetailScopeFields)
local getChartsSortDetailPostUrl = require(Charts.ChartsSortDetailPage.getChartsSortDetailPostUrl)
local getChartsSortDetailPageKey = require(Charts.ChartsSortDetailPage.getChartsSortDetailPageKey)
local buildChartsSortDetailRequest = require(Charts.ChartsSortDetailPage.buildChartsSortDetailRequest)

local SharedFlags = require(parent.SharedFlags)
local FFlagSduiChartsSortDetailGenreFilter = SharedFlags.FFlagSduiChartsSortDetailGenreFilter

local function getInheritedFilterSelections() -- 3 equivalent calls inferred from this helper
	return getSduiClientPageScope(ChartsConstants.ConfigKey).get(ChartsPageScopeFields.FilterSelections)
end

local function extractNextContentPageToken(p) -- 2 equivalent calls inferred from this helper
	local next_content_page_token = p and p.next_content_page_token
	if next_content_page_token and next_content_page_token ~= "" then
		return next_content_page_token
	end
	return nil
end

local function getGenreForRequest(chartsSortDetailPageKey: string)
	local sduiClientPageScope = getSduiClientPageScope(chartsSortDetailPageKey)
	local result = sduiClientPageScope.get(ChartsSortDetailScopeFields.DesiredGenre)
	local result2 = sduiClientPageScope.get(ChartsSortDetailScopeFields.SafeGenre)

	local flag = typeof(result) == "string" and result ~= ""
	local flag2 = typeof(result2) == "string" and result2 ~= ""

	if flag and result ~= result2 then
		return result
	end
	if flag2 then
		return result2
	end
	return nil
end

local function getFilterSelectionsWithGenre(chartsSortDetailPageKey: string)
	local inheritedFilterSelections = getInheritedFilterSelections() -- inferred equivalent call
	local genre = getGenreForRequest(chartsSortDetailPageKey)
	if genre == nil then
		return inheritedFilterSelections
	end

	local clone = if inheritedFilterSelections then table.clone(inheritedFilterSelections) else {}
	clone.selectedGenre = genre
	return clone
end

local function resetStickyGenreIfStale(chartsSortDetailPageKey: string) -- 1 equivalent call inferred from this helper
	local _, v = getSduiApiStore().getData(chartsSortDetailPageKey)
	if v then
		local sduiClientPageScope = getSduiClientPageScope(chartsSortDetailPageKey)
		sduiClientPageScope.set(ChartsSortDetailScopeFields.DesiredGenre, nil)
		sduiClientPageScope.set(ChartsSortDetailScopeFields.SafeGenre, nil)
	end
end

local function fetchChartsSortDetail(sortId: string, loadTimer)
	local inheritedFilterSelections = getInheritedFilterSelections() -- inferred equivalent call
	local chartsSortDetailPageKey = getChartsSortDetailPageKey(sortId, nil, inheritedFilterSelections)

	if FFlagSduiChartsSortDetailGenreFilter then
		resetStickyGenreIfStale(chartsSortDetailPageKey) -- inferred equivalent call
	end

	local chartsSortDetailPostUrl = getChartsSortDetailPostUrl()

	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local charts_page = ServiceContractsProto.apppageplatform.charts.charts_page

	local clientCapabilities = SduiCapabilities.buildClientCapabilities()

	local function buildBody(contentPageToken: string?)
		return buildChartsSortDetailRequest(charts_page, {
			sortId = sortId,
			contentPageToken = contentPageToken,
			sessionId = ChartsPageSession:Get(),
			filterSelections = if FFlagSduiChartsSortDetailGenreFilter
				then getFilterSelectionsWithGenre(chartsSortDetailPageKey)
				else getInheritedFilterSelections(), -- inferred equivalent call

			cachedRobloxComponentToTemplateId = getSduiTemplateStore().getCachedRobloxComponentToTemplateId(
				"ChartsSortDetail"
			),
			clientCapabilities = clientCapabilities,
		})
	end

	getSduiApiStore().fetchIfNeeded({
		responseType = SduiResponseType.Protobuf,
		url = chartsSortDetailPostUrl,
		surfaceKey = "ChartsSortDetail",
		configKey = chartsSortDetailPageKey,
		loadTimer = loadTimer,
		apiProto = charts_page.GetChartsSortDetailResponse,
		postConfig = {
			contentType = SduiApiStorePostConfigContentType.Proto,
			protoMessage = charts_page.GetChartsSortDetailRequest,
			body = buildBody(nil),
		},
		enableTemplateCache = true,

		buildNextPageUrl = function(p)
			if extractNextContentPageToken(p) then -- inferred equivalent call
				return chartsSortDetailPostUrl
			end
			return nil
		end,
		buildNextPagePostBody = function(p)
			local nextContentPageToken = extractNextContentPageToken(p) -- inferred equivalent call
			if not nextContentPageToken then
				return nil
			end
			return buildBody(nextContentPageToken)
		end,
		buildRefreshUrl = function()
			return chartsSortDetailPostUrl
		end,

		buildRefreshPostBody = function()
			return buildBody(nil)
		end,
	})

	return chartsSortDetailPageKey
end

return fetchChartsSortDetail