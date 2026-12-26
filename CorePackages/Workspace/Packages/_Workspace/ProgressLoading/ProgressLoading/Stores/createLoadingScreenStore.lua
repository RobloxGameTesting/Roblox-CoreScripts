local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local ExperienceService = game:GetService("ExperienceService")
local GuiService = game:GetService("GuiService")

local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)

local createDataCache = DataHydration.createDataCache
local createDataResolver = DataHydration.createDataResolver

local fetchPlayerLocalizationChoice = require(script.Parent.fetchPlayerLocalizationChoice)
local LoadingScreenTelemetry = require(ProgressLoading.LoadingScreenTelemetry)

local QueueExperimentation = require(parent.SocialExperiments).QueueExperimentation

local isJoinNewServerButtonEnabled = game:GetEngineFeature("PlaceJoinStateEnabled")
	and (
		QueueExperimentation.getIsJoinNewServerButtonEnabled()
		or QueueExperimentation.getIsAutoJoinNewServerEnabled()
	)

local function createLoadingScreenStore()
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
		fetchFn = function(universeId: string, _)
			return fetchPlayerLocalizationChoice(universeId)
				:andThen(function(p)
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
				:catch(function(message)
					error(message)
				end)
		end,
	})

	local uiMessageChangedConnection, placeJoinStateChangedConnection, signal, signal2
	if isJoinNewServerButtonEnabled then
		local fn
		signal, fn = Signals.createSignal(ExperienceService:GetPlaceJoinState() or "")
		placeJoinStateChangedConnection = ExperienceService.PlaceJoinStateChanged:Connect(function(p)
			fn(p)
		end)
		local fn2
		signal2, fn2 = Signals.createSignal(GuiService:GetUiMessage() or "")

		uiMessageChangedConnection = GuiService.UiMessageChanged:Connect(function(uiMessageType, p)
			if uiMessageType == Enum.UiMessageType.UiMessageInfo then
				fn2(p)
			end
		end)
	end

	local function clear()
		dataCache.clear()
		dataResolver.clear()
	end

	local function dispose()
		dataResolver.dispose()

		if isJoinNewServerButtonEnabled then
			placeJoinStateChangedConnection:Disconnect()
			uiMessageChangedConnection:Disconnect()
		end
	end

	return {
		getJoinState = signal,
		getServerStatusText = signal2,
		getAndFetchPlayerLocalizationChoice = dataResolver.getAndFetchItem,
		getCachedPlayerLocalizationChoice = dataResolver.getCachedItem,
		clear = clear,
		dispose = dispose,
	}
end

return createLoadingScreenStore