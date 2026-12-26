local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local getSduiTemplateStore = SduiSharedUtilities.getSduiTemplateStore

local AddSystemInfoToArgs = require(parent.DiscoveryUtils).AddSystemInfoToArgs
local getSearchViewportSize = require(parent.DiscoveryUtils).getSearchViewportSize
local getSearchResultsPageUrl = require(script.Parent.getSearchResultsPageUrl)
local getSearchResultsPageConfigKey = require(script.Parent.getSearchResultsPageConfigKey)

local FFlagSearchEmphasisViewportSdui = require(SearchResults.Flags.FFlagSearchEmphasisViewportSdui)

local object

local function getViewportSnapshot(searchResultsPageConfigKey: string)
	if object == nil then
		object = setmetatable({}, { __mode = "k" })
	end
	local object2 = object
	local data = getSduiApiStore().getData(searchResultsPageConfigKey)
	local entry = object2[data]
	if entry ~= nil then
		return entry
	end

	local searchViewportSize = getSearchViewportSize()

	if searchViewportSize ~= nil then
		object2[data] = searchViewportSize
	end
	return searchViewportSize
end

local SharedFlags = require(parent.SharedFlags)
local FFlagSduiSearchClientTemplateCache = SharedFlags.FFlagSduiSearchClientTemplateCache
local FFlagSduiSearchGuidedPills = SharedFlags.FFlagSduiSearchGuidedPills
local SduiSearchGuidedPillScope = require(script.Parent.GuidedPill.SduiSearchGuidedPillScope)

local function buildPostBody(
	searchQuery: string,
	sessionId: string,
	globalSessionId: string,
	cachedRobloxComponentToTemplateId,
	vector: Vector2?,
	searchResultsPageConfigKey: string?
)
	local postBody = {
		searchQuery = searchQuery,
		sessionId = sessionId,
		globalSessionId = globalSessionId,
		clientCapabilities = SduiSharedUtilities.SduiCapabilities.buildClientCapabilities():jsonEncode(),
	}
	AddSystemInfoToArgs(postBody)
	if FFlagSearchEmphasisViewportSdui and vector ~= nil then
		postBody.viewportWidth = vector.X
		postBody.viewportHeight = vector.Y
	end

	if
		FFlagSduiSearchClientTemplateCache
		and cachedRobloxComponentToTemplateId ~= nil
		and next(cachedRobloxComponentToTemplateId) ~= nil
	then
		postBody.cachedRobloxComponentToTemplateId = cachedRobloxComponentToTemplateId
	end
	if FFlagSduiSearchGuidedPills and searchResultsPageConfigKey ~= nil then
		local selectedOption = SduiSearchGuidedPillScope.getSelectedOptionForRequest(searchResultsPageConfigKey)
		if selectedOption ~= nil then
			local suggestions = SduiSearchGuidedPillScope.getSuggestionsForRequest(searchResultsPageConfigKey)
			postBody.guidedSearchContext = {
				selectedOption = selectedOption,
				suggestions = if suggestions ~= nil and #suggestions > 0 then suggestions else nil,
			}
		end
	end
	return postBody
end

local function fetchSearchResultsPageIfNeeded(
	searchQuery: string,
	sessionId: string,
	globalSessionId: string,
	loadTimer,
	flag: boolean?
)
	local cachedRobloxComponentToTemplateId
	if FFlagSduiSearchClientTemplateCache then
		cachedRobloxComponentToTemplateId = getSduiTemplateStore().getCachedRobloxComponentToTemplateId(AppPage.SearchPage)
	end

	local searchResultsPageUrl = getSearchResultsPageUrl(searchQuery, sessionId, globalSessionId)
	local searchResultsPageConfigKey = getSearchResultsPageConfigKey(sessionId)
	local viewportSnapshot
	if FFlagSearchEmphasisViewportSdui then
		viewportSnapshot = getViewportSnapshot(searchResultsPageConfigKey)
	end

	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local search_results_page = ServiceContractsProto.apppageplatform.search.search_results_page

	getSduiApiStore().fetchIfNeeded({
		responseType = SduiResponseType.Protobuf,
		url = searchResultsPageUrl,
		surfaceKey = AppPage.SearchPage,
		configKey = searchResultsPageConfigKey,
		loadTimer = loadTimer,
		apiProto = search_results_page.GetSearchResultsPageResponse,
		enableTemplateCache = if FFlagSduiSearchClientTemplateCache then true else nil,
		enableStreaming = true,
		mergeStrategy = SduiSharedUtilities.streamingFeedMergeStrategy,
		postConfig = {
			contentType = SduiSharedUtilities.SduiApiStorePostConfigContentType.Json,
			body = buildPostBody(
				searchQuery,
				sessionId,
				globalSessionId,
				if FFlagSduiSearchClientTemplateCache then cachedRobloxComponentToTemplateId else nil,
				viewportSnapshot,
				if FFlagSduiSearchGuidedPills then searchResultsPageConfigKey else nil
			),
		},

		buildRefreshPostBody = if FFlagSduiSearchGuidedPills
			then function()
				return buildPostBody(
					searchQuery,
					sessionId,
					globalSessionId,
					if FFlagSduiSearchClientTemplateCache then getSduiTemplateStore().getCachedRobloxComponentToTemplateId(AppPage.SearchPage) else nil,
					viewportSnapshot
						or (if FFlagSearchEmphasisViewportSdui then getViewportSnapshot(searchResultsPageConfigKey) else nil),
					searchResultsPageConfigKey
				)
			end
			else nil,
	}, flag)
end

return fetchSearchResultsPageIfNeeded