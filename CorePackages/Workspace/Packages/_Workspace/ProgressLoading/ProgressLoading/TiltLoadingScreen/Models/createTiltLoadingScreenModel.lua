local TiltLoadingScreen = script:FindFirstAncestor("TiltLoadingScreen")
local parent = TiltLoadingScreen.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)
local Http = require(parent2.Http)
local DataHydration = require(parent2.DataHydration)
local QueueExperimentation = require(parent2.SocialExperiments).QueueExperimentation
local CachedPolicyService = require(parent2.CachedPolicyService)

local MarketplaceGetMarketplaceAssetStore = require(parent2.DataHydration.MarketplaceGetMarketplaceAssetStore)
local LoadingScreenTelemetry = require(parent.LoadingScreenTelemetry)
local SharedFlags = require(parent2.SharedFlags)
local Constants = require(TiltLoadingScreen.Constants)

local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local ExperienceService = game:GetService("ExperienceService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local FFlagEnableLuaAppsFollowUserId = SharedFlags.FFlagEnableLuaAppsFollowUserId
local FFlagLoadingScreenSharedUniverseId = SharedFlags.FFlagLoadingScreenSharedUniverseId

local createDataCache = DataHydration.createDataCache
local createDataResolver = DataHydration.createDataResolver
local queuePositionEnabled = game:GetEngineFeature("QueuePositionEnabled")
local v = game:GetEngineFeature("ExperienceServiceFollowUserIdEnabled") and FFlagEnableLuaAppsFollowUserId

local placeJoinStateEnabled = game:GetEngineFeature("PlaceJoinStateEnabled")

local internalWrapper = Http.NetworkLayers.requestInternalWrapper(HttpService)

local function defaultFetchUniverseId(p: number)
	local text = string.format("%suniverses/v1/places/%d/universe", Http.Url.APIS_URL, p)
	local success, result = internalWrapper(text, "GET"):await()
	if not success or not result or not result.responseBody then
		return nil
	end
	return result.responseBody.universeId
end

local function defaultFetchProductInfo(p: number)
	return (MarketplaceService:GetProductInfoAsync(p))
end

local function defaultFetchPlayerLocalizationChoice(universeId: string)
	return internalWrapper(
		string.format(
			"%sv1/user-localization-settings/player-choice/%s",
			Http.Url.GAME_INTERNATIONALIZATION_URL,
			universeId
		),
		"GET"
	):andThen(function(p)
		if not p or not p.responseBody then
			error({
				responseCode = p and p.responseCode,
				errorType = "PlayerLocalizationChoiceResponseError",
				errorMessage = p and "Missing response body" or "No response",
				customFields = { universeId = universeId },
			})
		end

		local responseBody = p.responseBody
		if responseBody.IsPlayerChoiceEnabled == nil then
			error({
				responseCode = p.responseCode,
				errorType = "PlayerLocalizationChoiceMissingKey",
				errorMessage = "Missing IsPlayerChoiceEnabled in response body",
				customFields = { universeId = universeId, responseBody = responseBody },
			})
		end
		return responseBody
	end)
end

local function getQueueTreatment() -- 1 equivalent call inferred from this helper
	if not placeJoinStateEnabled then
		return nil
	end
	if QueueExperimentation.getIsAutoJoinNewServerEnabled() then
		return Constants.AUTO_JOIN_TREATMENT
	end
	if QueueExperimentation.getIsJoinNewServerButtonEnabled() then
		return Constants.JOIN_NEW_SERVER_TREATMENT
	end
	return nil
end

local function createTiltLoadingScreenModel(p: number, data, p2: number?)
	local instance = if data and data.dataModel then data.dataModel else game
	local experienceService = if data and data.experienceService then data.experienceService else ExperienceService

	local guiService = if data and data.guiService then data.guiService else GuiService
	local fetchUniverseId = data and data.fetchUniverseId or defaultFetchUniverseId
	local fetchProductInfo = data and data.fetchProductInfo or defaultFetchProductInfo
	local callback = data and data.fetchIsSubjectToChinaPolicies or function()
		return CachedPolicyService:IsSubjectToChinaPolicies()
	end

	local fetchPlayerLocalizationChoice = data and data.fetchPlayerLocalizationChoice
		or defaultFetchPlayerLocalizationChoice

	local function readServerStatusText() -- 2 equivalent calls inferred from this helper
		if not guiService.GetUiMessage then
			return ""
		end
		local success, uiMessage = pcall(guiService.GetUiMessage, guiService)
		return if success and type(uiMessage) == "string" then uiMessage else ""
	end
	local marketplaceGetMarketplaceAssetStore = MarketplaceGetMarketplaceAssetStore(false)
	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		logError = function(p)
			if type(p) == "table" then
				LoadingScreenTelemetry.countPlayerLocalizationChoiceFailed({
					responseCode = p.responseCode,
					errorType = p.errorType,
				})
			else
				LoadingScreenTelemetry.countPlayerLocalizationChoiceFailed({
					errorType = "PlayerLocalizationChoiceFetchError",
				})
			end
		end,
		fetchFn = function(p: string)
			return fetchPlayerLocalizationChoice(p)
		end,
	})

	local v2 = if p2 ~= nil or p > 0 then p else instance.PlaceId
	local signal, fn = Signals.createSignal(if v2 > 0 then v2 else 0)
	local v3 = if p2 ~= nil then p2 else instance.GameId

	local getJoiningUniverseId = if FFlagLoadingScreenSharedUniverseId and data then data.getJoiningUniverseId else nil

	local signal2, fn2 = Signals.createSignal(if v3 > 0 then v3 else 0)
	local getUniverseId = getJoiningUniverseId or signal2
	local queueTreatment = if p2 == nil then getQueueTreatment() else nil -- inferred equivalent call
	local signal3 = Signals.createSignal(queueTreatment)
	local signal4, fn3 = Signals.createSignal("")
	local signal5, fn4 = Signals.createSignal(nil)

	local signal6, fn5 = Signals.createSignal(p2 ~= nil and "" or readServerStatusText()) -- inferred equivalent call
	local signal7, fn6 = Signals.createSignal(0)
	local signal8, fn7 = Signals.createSignal(false)
	local computed = Signals.createComputed(
		function(p)
			local result = signal(p)
			if result <= 0 then
				return nil
			end
			local data = marketplaceGetMarketplaceAssetStore.getMarketplaceAssetInfo(tostring(result)).data(p)
			if data then
				return {
					name = data.name,
					creatorName = data.creatorName,
					creatorHasVerifiedBadge = data.creatorHasVerifiedBadge,
				}
			end
			return nil
		end
	)
	local flag = false
	local computed2 = Signals.createComputed(function(p)
		local universeId = getUniverseId(p)
		if universeId <= 0 then
			if not flag then
				flag = true
				LoadingScreenTelemetry.countAutoTranslateZeroUniverseId()
			end
			return nil
		end

		local data = dataResolver.getAndFetchItem(tostring(universeId)).data(p)
		return if data then data.IsPlayerChoiceEnabled else nil
	end)

	local done = false
	local flag2 = false
	local placeIdChangedConnection
	local gameIdChangedConnection
	local placeJoinStateChangedConnection
	local queuePositionChangedConnection
	local uiMessageChangedConnection
	local thread
	local thread2
	local done2 = false
	local flag3 = false

	local function cancel(thread: thread?) -- 4 equivalent calls inferred from this helper
		if thread and coroutine.status(thread) ~= "dead" then
			task.cancel(thread)
		end
	end

	local function disconnect(connection) -- 8 equivalent calls inferred from this helper
		if connection then
			connection:Disconnect()
		end
		return nil
	end

	local function readFollowUserId() -- 1 equivalent call inferred from this helper
		if not v or not experienceService.GetFollowUserId then
			return 0
		end
		local success, followUserId = pcall(experienceService.GetFollowUserId, experienceService)
		return if success and type(followUserId) == "number" then followUserId else 0
	end

	local function readExposureFollowUserId() -- 1 equivalent call inferred from this helper
		if not experienceService.GetFollowUserId then
			return 0
		end
		local success, followUserId = pcall(experienceService.GetFollowUserId, experienceService)
		return if success and type(followUserId) == "number" then followUserId else 0
	end

	local function readQueuePosition() -- 1 equivalent call inferred from this helper
		if not queuePositionEnabled or not experienceService.GetQueuePosition then
			return nil
		end
		local success, queuePosition = pcall(experienceService.GetQueuePosition, experienceService)
		return if success and type(queuePosition) == "number" then queuePosition else nil
	end

	local function updateQueuePosition() -- 1 equivalent call inferred from this helper
		fn4(readQueuePosition()) -- inferred equivalent call
	end

	local function logQueueExposureIfNeeded(placeJoinState: string) -- 1 equivalent call inferred from this helper
		if
			done2
			or placeJoinState ~= Constants.QUEUED_STATE
			or signal(false) <= 0
			or readExposureFollowUserId() <= 0 -- inferred equivalent call
			or not QueueExperimentation.isInExperiment()
		then
			return
		end
		done2 = true
		QueueExperimentation.logExposure()
	end

	local function updateJoinState(placeJoinState: string?) -- 1 equivalent call inferred from this helper
		if type(placeJoinState) ~= "string" then
			return
		end
		fn3(placeJoinState)
		if placeJoinState ~= Constants.QUEUED_STATE then
			fn4(nil)
		end
		logQueueExposureIfNeeded(placeJoinState) -- inferred equivalent call
	end

	local function resolveUniverseId(p: number) -- 3 equivalent calls inferred from this helper
		if flag2 or p <= 0 or getUniverseId(false) > 0 then
			return
		end
		fn2(p)
		gameIdChangedConnection = disconnect(gameIdChangedConnection) -- inferred equivalent call
	end

	local function watchUniverseId()
		gameIdChangedConnection = disconnect(gameIdChangedConnection) -- inferred equivalent call
		if flag2 or getJoiningUniverseId or getUniverseId(false) > 0 then
			return
		end
		gameIdChangedConnection = instance:GetPropertyChangedSignal("GameId"):Connect(function()
			resolveUniverseId(instance.GameId) -- inferred equivalent call
		end)
		resolveUniverseId(instance.GameId) -- inferred equivalent call
	end

	local function fetchUniverseIdForPlace(p: number) -- 1 equivalent call inferred from this helper
		if getJoiningUniverseId or getUniverseId(false) > 0 then
			return
		end
		cancel(thread2) -- inferred equivalent call
		thread2 = task.defer(function()
			local success, result = pcall(fetchUniverseId, p)
			if not flag2 and p == signal(false) and success and type(result) == "number" then
				resolveUniverseId(result) -- inferred equivalent call
			end
		end)
	end

	local function fetchGameDataForPlace(p: number) -- 1 equivalent call inferred from this helper
		cancel(thread) -- inferred equivalent call
		thread = task.defer(function()
			local success, result = pcall(fetchProductInfo, p)
			if not success then
				print(string.format("LoadingScreen:GetGameProductInfo: %s", tostring(result)))
				return
			end
			if flag2 or p ~= signal(false) then
				return
			end

			local creator = result.Creator
			marketplaceGetMarketplaceAssetStore.updateMarketplaceAssetInfo(tostring(p), {
				name = result.Name or "",
				creatorName = creator and creator.Name or "",
				creatorHasVerifiedBadge = if creator then creator.HasVerifiedBadge == true else false,
			})
		end)
	end

	local function resolveChinaPolicy() -- 2 equivalent calls inferred from this helper
		task.defer(function()
			local success, result = pcall(callback)
			if not flag2 and success and type(result) == "boolean" then
				fn7(result)
			end
		end)
	end

	local function beginRequests(p: number) -- 3 equivalent calls inferred from this helper
		if p <= 0 then
			return
		end
		fetchGameDataForPlace(p) -- inferred equivalent call
		fetchUniverseIdForPlace(p) -- inferred equivalent call
	end

	local function resolvePlaceId(placeId: number) -- 2 equivalent calls inferred from this helper
		if flag2 or placeId <= 0 or signal(false) == placeId then
			return
		end

		fn(placeId)
		placeIdChangedConnection = disconnect(placeIdChangedConnection) -- inferred equivalent call
		beginRequests(placeId) -- inferred equivalent call
	end

	local function start()
		if done or flag2 then
			return
		end
		done = true
		if p2 ~= nil then
			resolveChinaPolicy() -- inferred equivalent call
			beginRequests(signal(false)) -- inferred equivalent call
			return
		end
		if signal(false) <= 0 then
			placeIdChangedConnection = instance:GetPropertyChangedSignal("PlaceId"):Connect(function()
				resolvePlaceId(instance.PlaceId) -- inferred equivalent call
			end)
		end
		watchUniverseId()
		resolveChinaPolicy() -- inferred equivalent call
		fn6(readFollowUserId()) -- inferred equivalent call
		if guiService.UiMessageChanged then
			uiMessageChangedConnection = guiService.UiMessageChanged:Connect(function(uiMessageType, value)
				if uiMessageType == Enum.UiMessageType.UiMessageInfo and type(value) == "string" then
					fn5(value)
				end
			end)
		end
		fn5(readServerStatusText()) -- inferred equivalent call
		if QueueExperimentation.isInExperiment() then
			if experienceService.GetPlaceJoinState then
				local success, placeJoinState = pcall(experienceService.GetPlaceJoinState, experienceService)
				if success then
					updateJoinState(placeJoinState) -- inferred equivalent call
				end
			end

			if experienceService.PlaceJoinStateChanged then
				placeJoinStateChangedConnection = experienceService.PlaceJoinStateChanged:Connect(updateJoinState)
			end
			if queuePositionEnabled and experienceService.QueuePositionChanged then
				queuePositionChangedConnection = experienceService.QueuePositionChanged:Connect(updateQueuePosition)
			end
			if queuePositionEnabled then
				updateQueuePosition() -- inferred equivalent call
			end
		end

		if signal(false) <= 0 then
			resolvePlaceId(instance.PlaceId) -- inferred equivalent call
		else
			beginRequests(signal(false)) -- inferred equivalent call
		end
	end

	local function destroy()
		if flag2 then
			return
		end
		flag2 = true
		placeIdChangedConnection = disconnect(placeIdChangedConnection) -- inferred equivalent call
		gameIdChangedConnection = disconnect(gameIdChangedConnection) -- inferred equivalent call
		placeJoinStateChangedConnection = disconnect(placeJoinStateChangedConnection) -- inferred equivalent call
		queuePositionChangedConnection = disconnect(queuePositionChangedConnection) -- inferred equivalent call
		uiMessageChangedConnection = disconnect(uiMessageChangedConnection) -- inferred equivalent call
		cancel(thread) -- inferred equivalent call
		cancel(thread2) -- inferred equivalent call
		dataResolver.clear()
		dataCache.clear()
		dataResolver.dispose()
		if flag3 and guiService.CloseStatsBasedOnInputString then
			local inputBeganConnection
			inputBeganConnection = UserInputService.InputBegan:Connect(function()
				if inputBeganConnection then
					inputBeganConnection:Disconnect()
					inputBeganConnection = nil
				end
				guiService:CloseStatsBasedOnInputString("ConnectionHealth")
			end)
		end
	end

	local function launchExperience()
		local placeId = signal(false)
		if placeId > 0 and experienceService.LaunchExperience then
			experienceService:LaunchExperience({ placeId = placeId })
		end
	end

	local function showConnectionHealth()
		if guiService.ShowStatsBasedOnInputString then
			flag3 = true
			guiService:ShowStatsBasedOnInputString("ConnectionHealth")
		end
	end

	local function logQueuedStateButtonClick(buttonName: string, timeElapsedMs: number?)
		if not queueTreatment then
			return
		end
		LoadingScreenTelemetry.logQueuedStateButtonClick({
			buttonName = buttonName,
			joinTargetUserId = if v then signal7(false) else nil,
			placeId = signal(false),
			positionInQueue = if queuePositionEnabled then signal5(false) else nil,
			timeElapsedMs = timeElapsedMs,
			universeId = getUniverseId(false),
		})
	end

	return {
		getAssetInfo = computed,
		getFollowUserId = signal7,
		getIsAutoTranslated = computed2,
		getIsSubjectToChinaPolicies = signal8,
		getJoinState = signal4,
		getQueuePosition = signal5,
		getQueueTreatment = signal3,
		getServerStatusText = signal6,
		getUniverseId = getUniverseId,
		launchExperience = launchExperience,
		logQueuedStateButtonClick = logQueuedStateButtonClick,
		showConnectionHealth = showConnectionHealth,
		start = start,
		destroy = destroy,
	}
end

return createTiltLoadingScreenModel