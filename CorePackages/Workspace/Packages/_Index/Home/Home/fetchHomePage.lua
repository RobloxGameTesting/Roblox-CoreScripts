local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local DiscoveryAvailability = require(parent.DiscoveryAvailability)
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus
local LoggingProtocol = require(parent.LoggingProtocol)
local Promise = require(parent.Promise)
local SetPageSessionTimestamp = require(parent.PageSessionRodux).SetPageSessionTimestamp
local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiServiceDependenciesStore = SduiCoreSystem.getSduiServiceDependenciesStore
local SduiPoolStore = SduiCoreSystem.SduiPoolStore
local SduiLogger = SduiCoreSystem.SduiLogger
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers
local OneByTwoTileTelemetry = require(parent.SponsoredTilesTelemetry).OneByTwoTileTelemetry
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local getSduiTemplateStore = SduiSharedUtilities.getSduiTemplateStore
local SduiApiStorePostConfigContentType = SduiSharedUtilities.SduiApiStorePostConfigContentType
local SduiCapabilities = SduiSharedUtilities.SduiCapabilities
local GetStartupStore = require(parent.StartupStore).GetStartupStore

local HomeConstants = require(Home.HomeConstants)
local HomePageFocusedFetchUtils = require(Home.HomePageFocusedFetchUtils)
local HomePageSession = require(Home.HomePageSession)
local HomeOmniFeedCache = require(parent.DiscoveryUtils).HomeOmniFeedCache
local SduiHomePageCachePayload = require(Home.SduiHomePageCachePayload)
local getHomePageUrl = require(Home.getHomePageUrl)
local buildHomePageRequest = require(Home.buildHomePageRequest)
local buildHomeFeedStats = require(Home.buildHomeFeedStats)
local measureHomeCollectionLayout = require(Home.measureHomeCollectionLayout)
local writeHomePageSduiPrefetchDescriptor = require(Home.writeHomePageSduiPrefetchDescriptor)
local writeHomePageSduiPrefetchClientCapabilities = require(Home.writeHomePageSduiPrefetchClientCapabilities)
local PrefetchProtocol = require(parent.PrefetchProtocol).PrefetchProtocol
local FriendsRecommendations = require(parent.DataHydration.FriendsRecommendations)
local FriendRecommendations = FriendsRecommendations.FriendRecommendations

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableHomePageSduiPrefetch = SharedFlags.FFlagEnableHomePageSduiPrefetch
local FFlagUseSignalsForStartup = SharedFlags.FFlagUseSignalsForStartup

local FFlagHomePageSduiPrefetchExtendedClientCapabilities = SharedFlags.FFlagHomePageSduiPrefetchExtendedClientCapabilities
local FFlagLuaAppSduiHomePageSupport = SharedFlags.FFlagLuaAppSduiHomePageSupport
local FFlagLuaAppSduiHomeFeedStats = SharedFlags.FFlagLuaAppSduiHomeFeedStats
local FFlagLuaAppSduiHomeTtiMilestones = SharedFlags.FFlagLuaAppSduiHomeTtiMilestones
local FFlagLuaAppAddHasOneByTwoFieldSdui = SharedFlags.FFlagLuaAppAddHasOneByTwoFieldSdui
local FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui = SharedFlags.FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui

local function resolveRequestIntent(requestIntent: string?, forceRefresh: boolean?) -- 1 equivalent call inferred from this helper
	if typeof(requestIntent) == "string" and requestIntent ~= "" then
		return requestIntent
	end

	return if forceRefresh then HomeConstants.RequestIntent.ManualRefresh else HomeConstants.RequestIntent.LogIn
end

local function createHomePageRequestConfig(data, data2)
	local homeApi = data.homeApi
	return {
		responseType = SduiResponseType.Protobuf,
		url = getHomePageUrl(),
		surfaceKey = AppPage.Home,
		configKey = data2.configKey,
		loadTimer = data.pageTimer,
		apiProto = homeApi.HomePageResponse,
		postConfig = {
			contentType = SduiApiStorePostConfigContentType.Proto,
			protoMessage = homeApi.HomePageRequest,
			body = buildHomePageRequest(homeApi, {
				sessionId = data2.sessionId,
				topicIds = data2.topicIds,
				requestIntent = data.requestIntent,
				contextualFeatures = data.contextualFeatures,
				cachedRobloxComponentToTemplateId = getSduiTemplateStore().getCachedRobloxComponentToTemplateId(
					AppPage.Home
				),
				clientCapabilities = data.clientCapabilities,
				collectionLayout = data.collectionLayout,
			}),
		},
		enableTemplateCache = true,
		enableStreaming = false,
		allowNoConfigsBuilt = true,
	}
end

local function readRequestId(p) -- 2 equivalent calls inferred from this helper
	local request_id = if type(p) == "table" then p.request_id else nil
	return if request_id ~= nil and request_id ~= "" then request_id else nil
end

local function hasOneByTwoInResponse(p): boolean
	if type(p) ~= "table" then
		return false
	end
	for _, page_entry in p.page_entries or {} do
		local input_data = page_entry.input_data
		local value = if input_data and input_data.kind then input_data.kind.value else nil
		local content_pools = if value then value.content_pools else nil
		if not content_pools then
			continue
		end
		for _, content_pool in content_pools do
			for _, item in content_pool.items or {} do
				local layout = item.layout
				local col_span = if layout then layout.col_span or 1 else nil
				if layout and layout.row_span == 2 and col_span == 1 then
					return true
				end
			end
		end
	end
	return false
end

local function readFriendRecommendations(p)
	local hydration_data = if type(p) == "table" then p.hydration_data else nil
	local friend_recommendation = if type(hydration_data) == "table" then hydration_data.friend_recommendation else nil
	if type(friend_recommendation) == "table" then
		return (FriendRecommendations.mapFromProto(friend_recommendation))
	end
	return {}
end

local sduiPoolStore

local function registerOneByTwoTileFunnelListener() -- 1 equivalent call inferred from this helper
	sduiPoolStore = SduiPoolStore.getSduiPoolStore(HomeConstants.ConfigKey)
	sduiPoolStore.setOneByTwoTileFunnelListener({
		onPlaced = OneByTwoTileTelemetry.logOneByTwoTilePlaced,
		onSkipped = OneByTwoTileTelemetry.logOneByTwoTileSkipped,
	})
end

local function logOneByTwoTileResponseReceivedFromDecodedResponse(p)
	if type(p) ~= "table" then
		return
	end
	for _, page_entry in p.page_entries or {} do
		local value = page_entry.input_data and page_entry.input_data.kind and page_entry.input_data.kind.value
		local content_pools = value and value.content_pools
		if content_pools then
			for _, oneByTwoTileFlowIdsFromPool in SduiCoreSystem.getOneByTwoTileFlowIdsFromPools(content_pools) do
				OneByTwoTileTelemetry.logOneByTwoTileResponseReceived({
					oneByTwoTileFlowId = oneByTwoTileFlowIdsFromPool.oneByTwoTileFlowId,
					contentType = oneByTwoTileFlowIdsFromPool.contentType,
					adId = oneByTwoTileFlowIdsFromPool.adId,
					alignmentType = oneByTwoTileFlowIdsFromPool.alignmentType,
					componentType = "OneByTwoTile",
					isSdui = true,
				})
			end
		end
	end
end

local function commitHomeSession(_, p)
	if not HomePageSession:Commit(readRequestId(p)) then -- inferred equivalent call
		return
	end

	local dependencies = getSduiServiceDependenciesStore().getDependencies(AppPage.Home)
	assert(dependencies, "dependencies is nil")
	dependencies.dispatch(SetPageSessionTimestamp(AppPage.Home))
end

local function setHomePageDataSource(homePageDataSource: string) -- 2 equivalent calls inferred from this helper
	DiscoveryAvailability.Signals.getCacheStore().setHomePageDataSource(homePageDataSource)
end

local function isServingCachedHomePage(): boolean -- 1 equivalent call inferred from this helper
	return DiscoveryAvailability.Signals.getCacheStore().getHomePageDataSource(false) == "Cache"
end

local count = 0
local currentValue
local homePageSession

local function setHomePageDataStatuses(homePageDataStatuses: string)
	if FFlagUseSignalsForStartup then
		GetStartupStore(false).setHomePageDataStatus(homePageDataStatuses)
		GetStartupStore(false).setFetchHomePageDataStatusAll(homePageDataStatuses)
	else
		local dependencies = getSduiServiceDependenciesStore().getDependencies(AppPage.Home)
		if dependencies == nil then
			return
		end
		dependencies.dispatch({ type = "SetHomePageDataStatus", status = homePageDataStatuses })
		dependencies.dispatch({ type = "SetFetchHomePageDataStatusAll", status = homePageDataStatuses })
	end
end

local function fetchHomePage(pageTimer, data)
	if FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui then
		registerOneByTwoTileFunnelListener() -- inferred equivalent call
	end

	local configKey = HomeConstants.ConfigKey
	local sduiApiStore = getSduiApiStore()

	local forceRefresh = if data then data.forceRefresh else nil
	local contextualFeatures = if data then data.contextualFeatures else nil
	local requestIntent = resolveRequestIntent(if data then data.requestIntent else nil, forceRefresh) -- inferred equivalent call
	local focusedRefresh = if data then data.focusedRefresh else nil

	local _, v = sduiApiStore.getData(configKey)
	local v2 = (forceRefresh or v) and not sduiApiStore.isInFlight(configKey) and not focusedRefresh
	local v3 = FFlagLuaAppSduiHomeTtiMilestones and data ~= nil and data.logLaunchTtiMilestones == true and v2

	local v4
	if FFlagLuaAppSduiHomeTtiMilestones and v3 then
		count += 1
		v4 = count
		currentValue = v4
		LoggingProtocol.default:logEventOnce("fetch_homepage_data_begin")
	end
	if v2 then
		setHomePageDataStatuses(retrievalStatus.Fetching)

		local adopt = false
		if FFlagEnableHomePageSduiPrefetch and HomePageSession:GetCommitted() == nil then
			local result = PrefetchProtocol.default:popPendingPrefetchGuid()
			if result ~= nil then
				adopt = HomePageSession:Adopt(result)
			end
		end
		if not adopt then
			HomePageSession:Refresh()
		end
	end
	if FFlagLuaAppSduiHomeTtiMilestones and v3 then
		homePageSession = HomePageSession:Get()
	end

	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local home_page = ServiceContractsProto.apppageplatform.home.home_page

	local enabledCapabilityNumbersWithoutExtendedMarker = SduiCapabilities.getEnabledCapabilityNumbersWithoutExtendedMarker()
	local clientCapabilities = SduiCapabilities.buildClientCapabilities()

	local collectionLayout = if FFlagEnableHomePageSduiPrefetch then measureHomeCollectionLayout() else nil

	local data2 = {
		pageTimer = pageTimer,
		homeApi = home_page,
		requestIntent = requestIntent,
		contextualFeatures = contextualFeatures,
		clientCapabilities = clientCapabilities,
		collectionLayout = collectionLayout,
	}

	local v5 = if focusedRefresh then HomePageFocusedFetchUtils.register(focusedRefresh) else nil
	if focusedRefresh and v5 == nil then
		return Promise.resolve(false), configKey
	end

	local homePageSession2 = if FFlagLuaAppSduiHomeTtiMilestones then HomePageSession:Get() else nil
	local homePageRequestConfig = createHomePageRequestConfig(data2, {
		configKey = configKey,
		sessionId = if FFlagLuaAppSduiHomeTtiMilestones then homePageSession2 else HomePageSession:Get(),
		topicIds = if focusedRefresh then { focusedRefresh.topicId } else nil,
	})
	homePageRequestConfig.mergeStrategy = SduiSharedUtilities.streamingFeedMergeStrategy
	if v5 then
		HomePageFocusedFetchUtils.applyToRequestConfig(homePageRequestConfig, v5)
	end

	if v5 == nil then
		function homePageRequestConfig.onSuccess(p, p2)
			if FFlagLuaAppSduiHomePageSupport then
				FriendRecommendations.getStore().replaceFriendRecommendations(readFriendRecommendations(p2))
			end
			commitHomeSession(p, p2)
			if FFlagLuaAppSduiHomeFeedStats then
				SduiLogger.reportSduiV2FeedStats(
					buildHomeFeedStats(p2),
					AppPage.Home,
					readRequestId(p2), -- inferred equivalent call
					nil,
					if FFlagLuaAppAddHasOneByTwoFieldSdui then hasOneByTwoInResponse(p2) else nil
				)
			end
			if FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui then
				local success, result = pcall(function()
					logOneByTwoTileResponseReceivedFromDecodedResponse(p2)
					return nil
				end)
				if not success then
					SduiLogger.reportError(SduiErrors.SduiErrorType.CodeError, {
						name = "OneByTwoTileResponseReceived",
						message = SduiParseHelpers.stringifyValue(result),
					}, AppPage.Home)
				end
			end
			setHomePageDataStatuses(retrievalStatus.Done)

			if FFlagLuaAppSduiHomeTtiMilestones and currentValue ~= nil and homePageSession == homePageSession2 then
				currentValue = nil
				homePageSession = nil
				LoggingProtocol.default:logEventOnce("fetch_homepage_data_end")
			end
			if p2 then
				task.defer(function()
					local sduiHomePageCachePayload = SduiHomePageCachePayload.buildSduiHomePageCachePayload(p2)
					if sduiHomePageCachePayload then
						HomeOmniFeedCache.cacheSduiHomePageData(
							SduiHomePageCachePayload.serializeSduiHomePageCache(sduiHomePageCachePayload)
						)
					end
				end)
				setHomePageDataSource("API") -- inferred equivalent call
			end
			if FFlagEnableHomePageSduiPrefetch then
				if FFlagHomePageSduiPrefetchExtendedClientCapabilities then
					writeHomePageSduiPrefetchClientCapabilities(clientCapabilities)
				else
					writeHomePageSduiPrefetchDescriptor(enabledCapabilityNumbersWithoutExtendedMarker)
				end
			end
		end
		homePageRequestConfig.recoverFromError = {
			getDecodedResponse = function()
				return SduiHomePageCachePayload.deserializeSduiHomePageCache(
					HomeOmniFeedCache.getCachedSduiHomePageData()
				)
			end,
			onApplied = function()
				setHomePageDataSource("Cache") -- inferred equivalent call
				setHomePageDataStatuses(retrievalStatus.Done)

				if FFlagLuaAppSduiHomeTtiMilestones and currentValue ~= nil and homePageSession == homePageSession2 then
					currentValue = nil
					homePageSession = nil
					LoggingProtocol.default:logEventOnce("fetch_homepage_data_end")
				end
			end,
		}

		function homePageRequestConfig.refresh(pageTimer)
			local homePage = fetchHomePage(pageTimer, {
				forceRefresh = true,
				contextualFeatures = contextualFeatures,
			})
			return homePage
		end
	end

	local ifNeeded = sduiApiStore.fetchIfNeeded(homePageRequestConfig, if v5 then true else forceRefresh)
	if FFlagLuaAppSduiHomeTtiMilestones and v4 ~= nil and ifNeeded then
		ifNeeded = ifNeeded:andThen(function(p)
			task.defer(function()
				if currentValue == v4 then
					currentValue = nil
					homePageSession = nil
				end
			end)
			return p
		end)
	end

	if v5 then
		return HomePageFocusedFetchUtils.resolve(ifNeeded, v5), configKey
	end

	if ifNeeded then
		ifNeeded = ifNeeded:catch(function(_)
			if FFlagLuaAppSduiHomeTtiMilestones and v4 ~= nil and currentValue == v4 then
				currentValue = nil
				homePageSession = nil
			end
			if not isServingCachedHomePage() then -- inferred equivalent call
				setHomePageDataStatuses(retrievalStatus.Failed)
			end
		end)
	end

	return ifNeeded, configKey
end

return fetchHomePage