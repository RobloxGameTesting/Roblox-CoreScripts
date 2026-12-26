local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")

local parent = SduiSharedUtilities.Parent
local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiLogger = SduiCoreSystem.SduiLogger
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers
local Promise = require(parent.Promise)
local HttpClient = require(parent.HttpClient)
local DataHydration = require(parent.DataHydration)
local createDataCache = DataHydration.createDataCache
local createDataResolver = DataHydration.createDataResolver
local getLocalPlayerUserId = DataHydration.DataHydrationUtils.getLocalPlayerUserId

local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)
local SduiRequestConcurrencyPolicy = SduiIntegrationTypes.SduiRequestConcurrencyPolicy
local SduiRequestStatus = SduiIntegrationTypes.SduiRequestStatus
local SduiLoadTimer = require(SduiSharedUtilities.SduiLoadTimer)
local SduiProtobufResponseHelpers = require(SduiSharedUtilities.SduiProtobufResponseHelpers)
local makeProtoResponseDecoder = SduiProtobufResponseHelpers.makeProtoResponseDecoder
local makeProtobufJsonResponseDecoder = SduiProtobufResponseHelpers.makeProtobufJsonResponseDecoder
local SduiResponseType = SduiIntegrationTypes.SduiResponseType
local handleSduiApiResponse = require(SduiSharedUtilities.handleSduiApiResponse)
local SduiPageAnalytics = require(SduiSharedUtilities.SduiPageAnalytics)
local SduiApiStorePostConfig = require(SduiSharedUtilities.SduiApiStorePostConfig)
local SduiApiRequestConfig = require(SduiSharedUtilities.SduiApiRequestConfig)
local createSduiStreamingResponseHandler = require(SduiSharedUtilities.createSduiStreamingResponseHandler)
local SduiRetryPolicy = require(SduiSharedUtilities.SduiRetryPolicy)
local sendSduiHttpRequest = require(SduiSharedUtilities.sendSduiHttpRequest)
local FFlagSduiAllowNoConfigsBuilt = require(parent.SharedFlags).FFlagSduiAllowNoConfigsBuilt
local FFlagSduiAlwaysCacheWithIdentifier = require(parent.SharedFlags).FFlagSduiAlwaysCacheWithIdentifier
local FFlagSduiDismissPromptAction = require(parent.SharedFlags).FFlagSduiDismissPromptAction
local FFlagPromptsEdpOpenReplaceOnFetch = require(parent.SharedFlags).FFlagPromptsEdpOpenReplaceOnFetch
local FFlagSduiApiStoreUpdateInputData = require(parent.SharedFlags).FFlagSduiApiStoreUpdateInputData
local FFlagSduiRequestCounters = require(SduiSharedUtilities.Flags.FFlagSduiRequestCounters)
local FFlagSduiFreshInputDataSignalOnRebuild = require(parent.SharedFlags).FFlagSduiFreshInputDataSignalOnRebuild
local FFlagLuaAppEnableSduiHomePage = require(parent.SharedFlags).FFlagLuaAppEnableSduiHomePage

local FFlagSduiStreamingRefreshReplacesInputData = require(parent.SharedFlags).FFlagSduiStreamingRefreshReplacesInputData
local FFlagLuaAppSduiSearchAutocomplete = require(parent.SharedFlags).FFlagLuaAppSduiSearchAutocomplete
local FFlagLuaAppEnableSduiApiStoreInFlightFix = require(parent.SharedFlags).FFlagLuaAppEnableSduiApiStoreInFlightFix
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset

local FFlagHomePageRefetchOnDataHydrationAccountReset = require(parent.SharedFlags).FFlagHomePageRefetchOnDataHydrationAccountReset
local FFlagSduiReleaseSearchResultsPageState = require(parent.SharedFlags).FFlagSduiReleaseSearchResultsPageState

local priority = game:DefineFastInt("SduiPageRequestPriority", 1)

local resolveSduiCacheEntry = require(SduiSharedUtilities.resolveSduiCacheEntry)
local accumulateSduiCacheSubEntries = require(SduiSharedUtilities.accumulateSduiCacheSubEntries)

local function shouldApplyResponse(requestConfig, callback) -- 4 equivalent calls inferred from this helper
	return (callback == nil or callback())
		and (requestConfig.isResponseCurrent == nil or requestConfig.isResponseCurrent())
end

local function checkAndReportStaleResponse(dataResolver, data, p): boolean -- 3 equivalent calls inferred from this helper
	if dataResolver.isCurrentRequest(data.accountPlayerId, data.accountGeneration) then
		return false
	end
	local text = data.enableStreaming and "streaming" or "buffered"
	SduiPageAnalytics.sendStaleResponseDiscarded(data.surfaceKey, text, p)
	return true
end

local function getSduiRequestEndpointForCounters(url: string?): string
	if url == nil or url == "" then
		return "unknown"
	end

	local text = string.gsub(url, "^%a[%w+.%-]*://", "")
	local text2 = string.match(text, "^[^?#]*")
	if text2 == nil or text2 == "" then
		return "unknown"
	end

	local match, text3 = string.match(text2, "^([^/]*)(.*)$")
	local list = {}
	for text4 in string.gmatch(text3, "[^/]+") do
		table.insert(list, string.match(text4, "^%d+$") ~= nil and "{id}" or text4)
	end

	return `{match}/{table.concat(list, "/")}`
end

local function createSduiApiStore(p)
	local dataCache = createDataCache(
		nil,
		nil,
		if FFlagDataHydrationAccountReset then { observeLocalUser = false } else nil
	)

	local valuesByKey = {}
	local v = if FFlagLuaAppEnableSduiHomePage then {} else nil
	local dict = {}

	local dict2 = {}

	local function completeActiveRequest(configKey: string, flag: boolean, err, p, flag2: boolean?) -- 3 equivalent calls inferred from this helper
		local entry = dict2[configKey]
		if entry then
			dict2[configKey] = nil
			if flag then
				entry.resolve(err)
			else
				entry.reject(err)
			end
		end

		if flag and flag2 ~= false then
			local value = valuesByKey[configKey]
			if value and value.onSuccess then
				value.onSuccess(err, p)
			end
		end
	end

	local function isInFlight(key: string): boolean
		if dict2[key] ~= nil then
			return true
		end
		if FFlagSduiReleaseSearchResultsPageState then
			local entry = dict[key]
			return entry ~= nil and not entry.released
		end
		return dict[key] == true
	end

	local dict3 = {}
	local dataResolver

	local function getInputDataSignals(key: string) -- 1 equivalent call inferred from this helper
		local inputDataSignals = dict3[key]
		if inputDataSignals == nil then
			local signal, set = Signals.createSignal(nil)
			inputDataSignals = {
				get = signal,
				set = set,
			}
			dict3[key] = inputDataSignals
		end
		return inputDataSignals
	end

	local v2 = if FFlagSduiReleaseSearchResultsPageState then {} else nil

	local function registerInputDataSignalKey(key: string, key2: string) -- 2 equivalent calls inferred from this helper
		local v = v2
		if v == nil then
			return
		end
		local v3 = v[key]
		if v3 == nil then
			v3 = {}
			v[key] = v3
		end
		v3[key2] = true
	end

	local function createGetInputDataSignalsForRequest(configKey: string) -- 2 equivalent calls inferred from this helper
		return function(p: string)
			if FFlagSduiReleaseSearchResultsPageState then
				registerInputDataSignalKey(configKey, p) -- inferred equivalent call
			end

			return getInputDataSignals(p) -- inferred equivalent call
		end
	end

	local inputDataSignalsGenerations = {}

	local function getInputDataSignalsGeneration(key: string) -- 2 equivalent calls inferred from this helper
		local inputDataSignalsGeneration = inputDataSignalsGenerations[key]
		if inputDataSignalsGeneration == nil then
			local signal, set = Signals.createSignal(0)
			inputDataSignalsGeneration = {
				get = signal,
				set = set,
			}
			inputDataSignalsGenerations[key] = inputDataSignalsGeneration
		end
		return inputDataSignalsGeneration
	end

	local function bumpInputDataSignalsGeneration(input: string) -- 2 equivalent calls inferred from this helper
		getInputDataSignalsGeneration(input).set(function(x: number) -- inferred equivalent call
			return x + 1
		end)
	end

	local function setInputDataSignals(key: string, key2: string, value)
		dict3[key2] = value
		if FFlagSduiReleaseSearchResultsPageState then
			registerInputDataSignalKey(key, key2) -- inferred equivalent call
		end
		bumpInputDataSignalsGeneration(key2) -- inferred equivalent call
		if key2 ~= key then
			bumpInputDataSignalsGeneration(key) -- inferred equivalent call
		end
	end

	local seedFromDecodedResponse

	local function fetchFunction(configKey: string, cachedItem, state, fn)
		local v = FFlagLuaAppEnableSduiHomePage and state ~= nil

		local requestConfig = if FFlagLuaAppEnableSduiHomePage and v then state else valuesByKey[configKey]
		if not requestConfig then
			return Promise.reject("No request config for key", configKey)
		end

		local v3
		if FFlagSduiReleaseSearchResultsPageState and not v then
			v3 = { released = false }
			dict[configKey] = v3
		end

		local v4 = completeActiveRequest
		if FFlagLuaAppEnableSduiHomePage and v then
			v4 = function(_, flag, p, p2)
				if flag and requestConfig.onSuccess then
					requestConfig.onSuccess(p, p2)
				end
			end
		end

		local url = requestConfig.url
		local sduiRequestEndpoint = if FFlagSduiRequestCounters then getSduiRequestEndpointForCounters(url) else ""
		local loadTimer = requestConfig.loadTimer

		loadTimer.logUiRequestSent()

		local isProtobufJson = requestConfig.responseType == SduiResponseType.ProtobufJson

		local postConfig = requestConfig.postConfig
		local method = postConfig and "POST" or "GET"
		local enableStreaming = requestConfig.enableStreaming

		local responseDecoder = if isProtobufJson
			then makeProtobufJsonResponseDecoder(requestConfig.apiProto)
			else makeProtoResponseDecoder(requestConfig.apiProto)

		local enableInputDataMerge
		if FFlagSduiStreamingRefreshReplacesInputData then
			enableInputDataMerge = requestConfig.enableInputDataMerge
		end

		local function processSduiResponse(response)
			local paginateResponse = requestConfig.isPaginated and cachedItem.data(false) ~= nil

			local enableInputDataMerge2
			if FFlagLuaAppEnableSduiHomePage or FFlagSduiStreamingRefreshReplacesInputData then
				if enableInputDataMerge ~= nil then
					enableInputDataMerge2 = enableInputDataMerge
				else
					enableInputDataMerge2 = enableStreaming or requestConfig.enableInputDataMerge or nil
				end
			end
			local v, v5 = handleSduiApiResponse({
				response = response,
				loadTimer = loadTimer,
				surfaceKey = requestConfig.surfaceKey,
				configCacheKey = requestConfig.configKey,
				decodeResponse = responseDecoder,
				parseHydrationDataFromResponse = SduiProtobufResponseHelpers.parseHydrationDataFromResponse,
				parseTemplateEntriesFromResponse = requestConfig.parseTemplateEntriesFromResponse
					or SduiProtobufResponseHelpers.parseTemplateEntriesFromResponse,
				parsePageEntriesFromResponse = requestConfig.parsePageEntriesFromResponse
					or SduiProtobufResponseHelpers.parsePageEntriesFromResponse,
				parseLocalizedLiteralsFromResponse = requestConfig.parseLocalizedLiteralsFromResponse
					or SduiProtobufResponseHelpers.parseLocalizedLiteralsFromResponse,
				getInputDataSignalsForRequest = if FFlagSduiReleaseSearchResultsPageState
					then createGetInputDataSignalsForRequest(configKey) -- inferred equivalent call
					else getInputDataSignals,

				setInputDataSignalsForRequest =
					if FFlagSduiFreshInputDataSignalOnRebuild then setInputDataSignals else nil,

				enableStreamingMerge = enableStreaming,
				enableInputDataMerge = enableInputDataMerge2,
				paginateResponse = paginateResponse,
				buildNextPageUrl = requestConfig.buildNextPageUrl,
				buildNextPagePostBody = requestConfig.buildNextPagePostBody,
				allowNoConfigsBuilt = if FFlagSduiAllowNoConfigsBuilt then requestConfig.allowNoConfigsBuilt else nil,
				mergeStrategy = requestConfig.mergeStrategy,
				cacheSingleEntryWithIdentifier =
					if FFlagLuaAppEnableSduiHomePage then requestConfig.cacheSingleEntryWithIdentifier else nil,

				enableTemplateCache = requestConfig.enableTemplateCache,
			})
			if FFlagSduiStreamingRefreshReplacesInputData then
				enableInputDataMerge = nil
			end
			return v, v5
		end

		local function fn2(p)
			local recoverFromError = requestConfig.recoverFromError
			if recoverFromError == nil then
				return nil
			end

			local data = cachedItem.data(false)
			if type(data) == "table" and next(data) ~= nil then
				return data
			end

			local function reportUnusable(message: string) -- 3 equivalent calls inferred from this helper
				SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToApplyFallbackResponse, {
					message = message,
					name = requestConfig.surfaceKey,
				}, requestConfig.surfaceKey)
			end

			local success, result = pcall(recoverFromError.getDecodedResponse, p)
			if not success then
				reportUnusable(`recovery errored: {SduiParseHelpers.stringifyValue(result)}`) -- inferred equivalent call
				return nil
			end
			if result == nil then
				return nil
			end

			local success2, result2 = pcall(seedFromDecodedResponse, {
				surfaceKey = requestConfig.surfaceKey,
				configKey = configKey,
				decodedResponse = result,
				loadTimer = loadTimer,
				apiProto = requestConfig.apiProto,
				requestConfig = requestConfig,
			})
			if not success2 then
				reportUnusable(`recovery errored: {SduiParseHelpers.stringifyValue(result2)}`) -- inferred equivalent call
				return nil
			end

			local data2 = cachedItem.data(false)
			if type(data2) ~= "table" or next(data2) == nil then
				reportUnusable("recovery built no configs") -- inferred equivalent call
				return nil
			end

			loadTimer.updateRequestStatus(SduiRequestStatus.LoadedFromCache)
			if recoverFromError.onApplied ~= nil then
				recoverFromError.onApplied()
			end
			return data2
		end

		local v5

		local sduiStreamingResponseHandler = if enableStreaming
			then createSduiStreamingResponseHandler({
				configKey = configKey,
				loadTimer = loadTimer,
				processFrame = function(str: string)
					if FFlagSduiReleaseSearchResultsPageState and v3 and v3.released then
						return true, nil
					end

					if
						FFlagHomePageRefetchOnDataHydrationAccountReset
						and checkAndReportStaleResponse(dataResolver, requestConfig, "streamFrame") -- inferred equivalent call
					then
						return true, cachedItem.data(false)
					end

					if
						(FFlagLuaAppEnableSduiHomePage or FFlagLuaAppSduiSearchAutocomplete)
						and not shouldApplyResponse(requestConfig, fn) -- inferred equivalent call
					then
						return true, cachedItem.data(false)
					end

					local success, result, v = pcall(processSduiResponse, {
						statusCode = 200,
						responseBody = buffer.fromstring(str),
						stats = {},
					})
					if success then
						v5 = v
						local result2 = accumulateSduiCacheSubEntries(result, cachedItem.data(false))
						dataCache.updateItems({ [configKey] = result2 })
						return true, result2
					end
					return false, result
				end,
			})
			else nil

		local function createRequestPromise(callback)
			return Promise.new(function(resolve, reject, onCancel)
				local previousResolve = resolve
				local previousResolve2 = resolve
				local statusCode
				local httpError
				if FFlagSduiRequestCounters then
					local previousResolve3, previousReject = resolve, reject
					resolve = function(p)
						SduiPageAnalytics.sendRequestOutcomeCounter(
							requestConfig.surfaceKey,
							sduiRequestEndpoint,
							"success",
							statusCode,
							httpError
						)
						return previousResolve3(p)
					end
					reject = function(p)
						SduiPageAnalytics.sendRequestOutcomeCounter(
							requestConfig.surfaceKey,
							sduiRequestEndpoint,
							"failure",
							statusCode,
							httpError
						)
						return previousReject(p)
					end
				end

				local function fn3(p, p2)
					local result = fn2(p)
					if result ~= nil then
						if FFlagSduiRequestCounters then
							SduiPageAnalytics.sendRequestOutcomeCounter(
								requestConfig.surfaceKey,
								sduiRequestEndpoint,
								"failure",
								statusCode,
								httpError
							)
						end
						previousResolve2(result)
						return (if FFlagLuaAppEnableSduiHomePage then v4 else completeActiveRequest)(
							configKey,
							false,
							p
						)
					end
					(if FFlagLuaAppEnableSduiHomePage then v4 else completeActiveRequest)(
						configKey,
						false,
						p
					)
					return reject(if p2 ~= nil then p2 else p)
				end

				local result = callback(function(flag, data)
					if
						FFlagHomePageRefetchOnDataHydrationAccountReset
						and checkAndReportStaleResponse(dataResolver, requestConfig, "response") -- inferred equivalent call
					then
						return previousResolve(nil)
					end

					if FFlagSduiReleaseSearchResultsPageState and v3 and v3.released then
						return previousResolve(nil)
					end

					loadTimer.logUiResponseReceived()

					if not FFlagLuaAppEnableSduiHomePage or not v then
						if FFlagSduiReleaseSearchResultsPageState then
							if v3 and dict[configKey] == v3 then
								dict[configKey] = nil
							end
						else
							dict[configKey] = false
						end
					end

					SduiPageAnalytics.sendPageStatusEvent(
						requestConfig.surfaceKey,
						data.statusCode,
						data.httpError
					)

					if FFlagSduiRequestCounters then
						statusCode = data.statusCode
						httpError = data.httpError
					end

					if flag then
						local statusCode2 = data.statusCode
						local httpError2 = data.httpError
						local v6 = if statusCode2 then tonumber(statusCode2) else nil
						local wasTransportFailure = data.wasTransportFailure == true

						if
							v6 and v6 >= 400
							or httpError2 and httpError2 ~= Enum.HttpError.OK
							or wasTransportFailure
						then
							loadTimer.updateRequestStatus(SduiRequestStatus.FailedToLoad)

							if
								(FFlagLuaAppEnableSduiHomePage or FFlagLuaAppSduiSearchAutocomplete)
								and not shouldApplyResponse(requestConfig, fn) -- inferred equivalent call
							then
								if
									(FFlagLuaAppEnableSduiApiStoreInFlightFix or FFlagLuaAppSduiSearchAutocomplete)
									and not v
								then
									completeActiveRequest(configKey, true, nil, nil, false) -- inferred equivalent call
								end

								return resolve(nil)
							end
							return fn3(data)
						end

						loadTimer.updateRequestStatus(SduiRequestStatus.LoadedFromNetwork)

						if
							(FFlagLuaAppEnableSduiHomePage or FFlagLuaAppSduiSearchAutocomplete)
							and not shouldApplyResponse(requestConfig, fn) -- inferred equivalent call
						then
							if
								(FFlagLuaAppEnableSduiApiStoreInFlightFix or FFlagLuaAppSduiSearchAutocomplete)
								and not v
							then
								completeActiveRequest(configKey, true, nil, nil, false) -- inferred equivalent call
							end

							return resolve(nil)
						end

						local responseBody = data.responseBody

						SduiPageAnalytics.sendPagePayloadSizeEvent(requestConfig.surfaceKey, responseBody)

						if sduiStreamingResponseHandler then
							local finalize = sduiStreamingResponseHandler.finalize(responseBody)
							if finalize.ok then
								(if FFlagLuaAppEnableSduiHomePage then v4 else completeActiveRequest)(
									configKey,
									true,
									finalize.value,
									v5
								)
								return resolve(finalize.value)
							end
							local message = SduiParseHelpers.stringifyValue(finalize.value)
							SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToFetchPage, {
								message = message,
								name = requestConfig.surfaceKey,
							}, requestConfig.surfaceKey)
							loadTimer.updateRequestStatus(SduiRequestStatus.FailedToLoad)
							return fn3(finalize.value)
						end

						local success, result, v7 = pcall(processSduiResponse, data)

						if not success then
							local stringifyValue = SduiParseHelpers.stringifyValue(result)

							SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToFetchPage, {
								message = `handleSduiApiResponse not successful for {url} err {stringifyValue}`,
								name = requestConfig.surfaceKey,
							}, requestConfig.surfaceKey)
							return fn3(result, cachedItem)
						end

						local dict4 = {}

						if FFlagPromptsEdpOpenReplaceOnFetch and requestConfig.replaceOnFetch then
							local data2 = cachedItem.data(false)
							for k, v8 in result do
								dict4[k] = v8
							end
							if data2 then
								for k in data2 do
									if result[k] == nil then
										dict4[k] = Cryo.None
									end
								end
							end
						elseif next(result) then
							local data2 = cachedItem.data(false)
							for k, v8 in result do
								local v9 = data2 and data2[k]
								dict4[k] = if v9 then Cryo.Dictionary.join(v9, v8) else v8
							end
						elseif requestConfig.clearOnEmptyResponse and requestConfig.configKey then
							dict4[requestConfig.configKey] = {}
						end

						(if FFlagLuaAppEnableSduiHomePage then v4 else completeActiveRequest)(
							configKey,
							true,
							dict4,
							v7
						)
						return resolve(dict4)
					end

					if
						(FFlagLuaAppEnableSduiHomePage or FFlagLuaAppSduiSearchAutocomplete)
						and not shouldApplyResponse(requestConfig, fn) -- inferred equivalent call
					then
						if
							(FFlagLuaAppEnableSduiApiStoreInFlightFix or FFlagLuaAppSduiSearchAutocomplete)
							and not v
						then
							completeActiveRequest(configKey, true, nil, nil, false) -- inferred equivalent call
						end

						return resolve(nil)
					end
					return fn3(data)
				end)

				if result ~= nil then
					onCancel(result)
				end
			end)
		end

		local body = if postConfig then SduiApiStorePostConfig.getBodyFromPostConfig(postConfig) else nil

		local contentTypeHeader
		if postConfig then
			contentTypeHeader = SduiApiStorePostConfig.getContentTypeHeaderFromPostConfig(postConfig)
		end

		local resolved = SduiRetryPolicy.resolve(requestConfig.retry)
		if FFlagSduiRequestCounters and resolved ~= nil then
			local onRetry = resolved.onRetry
			resolved = Cryo.Dictionary.join(resolved, {
				onRetry = function(p: number)
					if onRetry ~= nil then
						onRetry(p)
					end
					SduiPageAnalytics.sendRequestRetryCounter(requestConfig.surfaceKey, sduiRequestEndpoint, p)
				end,
			})
		end
		local requestDeadlineSec
		if p and p.requestDeadlineSec then
			requestDeadlineSec = p.requestDeadlineSec
		else
			requestDeadlineSec = SduiRetryPolicy.getRequestDeadlineSec()
		end
		local v6 = {
			url = url,
			method = method,
			body = body,
			contentType = contentTypeHeader,
			accept = isProtobufJson and "application/json" or "application/x-protobuf",
			analyticsKey = requestConfig.surfaceKey,
			priority = priority,
			retry = resolved,
			deadlineSec = requestDeadlineSec,
			network = p and p.network or nil,
			delivery = if sduiStreamingResponseHandler
				then { mode = "streaming", onMessage = sduiStreamingResponseHandler.handleChunk }
				else { mode = "buffered" },
		}
		return createRequestPromise(function(callback)
			local result = sendSduiHttpRequest(v6)
			result:andThen(function(p)
				callback(true, p)
			end, function(err)
				if typeof(err) == "table" and (err.statusCode ~= nil or err.httpError ~= nil) then
					callback(true, err)
				else
					callback(false, err)
				end
			end)
			return function()
				result:cancel()
			end
		end)
	end

	dataResolver = createDataResolver({
		cache = dataCache,
		fetchFn = fetchFunction,
		queueProcessDelaySec = 0,
		supportsMultiGet = false,

		requestTimeoutSec = SduiRetryPolicy.getFetchTimeoutSec(),
		onBeforeClear = if FFlagHomePageRefetchOnDataHydrationAccountReset
			then function()
				local v3 = dict2
				dict2 = {}
				dict = {}
				valuesByKey = {}
				if v ~= nil then
					v = {}
				end

				dict3 = {}
				if FFlagSduiReleaseSearchResultsPageState then
					v2 = {}
				end
				for _, v4 in v3 do
					v4.resolve(nil)
				end
			end
			else nil,
	})

	local function fetchIfNeeded(state, flag: boolean?)
		if state.responseType == nil then
			state.responseType = SduiResponseType.Protobuf
		end

		local configKey = state.configKey or state.url

		local isLatestWins = FFlagLuaAppEnableSduiHomePage
			and state.concurrencyPolicy == SduiRequestConcurrencyPolicy.LatestWins
		state.configKey = configKey
		state.loadTimer.logUiRequestQueued()
		if FFlagHomePageRefetchOnDataHydrationAccountReset then
			state.accountGeneration = dataResolver.getAccountGeneration(false)
			state.accountPlayerId = getLocalPlayerUserId()
		end

		if FFlagLuaAppEnableSduiHomePage and isLatestWins then
			local concurrencyKey = state.concurrencyKey or configKey
			local v3 = v
			local v4 = (v3[concurrencyKey] or 0) + 1
			v3[concurrencyKey] = v4

			return fetchFunction(configKey, dataResolver.getCachedItem(configKey), state, function()
				return v3[concurrencyKey] == v4
			end):andThen(function(p)
				if
					FFlagHomePageRefetchOnDataHydrationAccountReset
					and p ~= nil
					and checkAndReportStaleResponse(dataResolver, state, "cacheCommit") -- inferred equivalent call
				then
					return nil
				elseif p ~= nil and not state.enableInputDataMerge then
					dataCache.updateItems({ [configKey] = p })
				end
				return p
			end)
		end

		valuesByKey[configKey] = state

		local _, v3 = dataResolver.getAndFetchItem(
			configKey,
			if flag then function(): boolean
				return true
			end else nil,
			state.staleTimeSec
		)

		if v3 then
			if not dict2[configKey] then
				local resolve, reject
				local promise = Promise.new(function(resolve2, reject2)
					resolve = resolve2
					reject = reject2
				end)
				promise:catch(function(_) end)
				dict2[configKey] = {
					promise = promise,
					resolve = resolve,
					reject = reject,
				}
			end
			return dict2[configKey].promise
		end
		return Promise.resolve()
	end

	local function getInputData(input: string, kind: string?, p)
		local text = if kind and kind ~= "" then `{input}_{kind}` else nil
		if FFlagSduiFreshInputDataSignalOnRebuild and p then
			getInputDataSignalsGeneration(text or input).get(p) -- inferred equivalent call
		end
		local sduiCacheEntry = resolveSduiCacheEntry(dict3, input, text)
		if sduiCacheEntry == nil then
			return nil
		end
		return sduiCacheEntry.get(p ~= nil and p)
	end

	local function forEachInputData(input: string, callback)
		local data = dataResolver.getCachedItem(input).data(false)
		if data == nil then
			return
		end
		for k in data do
			local entry = dict3[k]
			local v = if entry then entry.get(false) else nil
			if v ~= nil and callback(k, v) then
				return
			end
		end
	end

	local function setInputDataField(input: string, key: string, key2: string, value): boolean
		local data = dataResolver.getCachedItem(input).data(false)
		local entry = dict3[key]
		if data == nil or data[key] == nil or entry == nil then
			return false
		end
		local result = entry.get(false)
		local v = if result then result[key2] else nil
		if v == nil or value == nil or typeof(value) ~= typeof(v) then
			return false
		end

		local clone = table.clone(result)
		clone[key2] = value
		entry.set(clone)
		return true
	end

	local function getRootConfig(p: string, p2, p3: string?)
		local cachedItem = dataResolver.getCachedItem(p)
		local data = cachedItem.data(p2)

		local v
		if FFlagSduiAlwaysCacheWithIdentifier then
			v = resolveSduiCacheEntry(data, p, p3)
		else
			v = data and data[p3 or p]
		end
		if v then
			return v.config
		end
		return nil
	end

	local function getTitle(p: string, p2, p3: string?)
		local cachedItem = dataResolver.getCachedItem(p)
		local data = cachedItem.data(p2)

		local v
		if FFlagSduiAlwaysCacheWithIdentifier then
			v = resolveSduiCacheEntry(data, p, p3)
		else
			v = data and data[p3 or p]
		end
		if v and v.title ~= "" then
			return v.title
		end
		return nil
	end

	local function getDataUpdatedTimestamp(p: string, p2, p3: string?)
		local cachedItem = dataResolver.getCachedItem(p)
		local data = cachedItem.data(p2)

		local v
		if FFlagSduiAlwaysCacheWithIdentifier then
			v = resolveSduiCacheEntry(data, p, p3)
		else
			v = data and data[p3 or p]
		end
		if v then
			return v.dataUpdatedTimestamp
		end
		return nil
	end

	local function getEntrySurfacing(p: string, p2: string?, p3)
		local cachedItem = dataResolver.getCachedItem(p)
		local data = cachedItem.data(p3)

		local v
		if FFlagSduiAlwaysCacheWithIdentifier then
			v = resolveSduiCacheEntry(data, p, p2)
		else
			v = data and data[p2 or p]
		end
		if v then
			return v.surfacing
		end
		return nil
	end

	local function loadMoreFromApi(data)
		local value = valuesByKey[data.configKey]
		if not value then
			SduiLogger.reportError(
				SduiErrors.SduiErrorType.FailedToPaginateRequest,
				{
					message = `No requestData for {data.configKey}`,
				},
				"unknown"
			)
			return Promise.resolve()
		end

		local cachedItem = dataResolver.getCachedItem(data.configKey)
		local data2 = cachedItem.data(false)

		local v
		if FFlagSduiAlwaysCacheWithIdentifier then
			v = resolveSduiCacheEntry(data2, data.configKey, data.identifier)
		else
			v = data2 and data2[data.identifier or data.configKey]
		end
		if not v then
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToPaginateRequest, {
				message = `No entry data for {data.configKey}`,
				name = value.surfaceKey,
			}, value.surfaceKey)
			return Promise.resolve()
		end

		local nextPageUrl = v.nextPageUrl
		if not nextPageUrl or nextPageUrl == "" then
			return Promise.resolve()
		end
		local state = {
			url = nextPageUrl,
			loadTimer = data.loadTimer,
			isPaginated = true,
		}
		if value.postConfig and v.nextPagePostBody then
			state.postConfig = Cryo.Dictionary.join(value.postConfig, { body = v.nextPagePostBody })
		end
		return fetchIfNeeded(Cryo.Dictionary.join(value, state), true)
	end

	local function refreshFromApi(p)
		local value = valuesByKey[p.configKey]
		if not value then
			SduiLogger.reportError(
				SduiErrors.SduiErrorType.FailedToFetchPage,
				{
					message = `No requestData for refresh: {p.configKey}`,
				},
				"unknown"
			)
			return Promise.resolve()
		end
		if value.refresh then
			return value.refresh(p.loadTimer)
		end

		local refreshUrl = if value.buildRefreshUrl then value.buildRefreshUrl() else nil
		local state = {
			url = refreshUrl or value.url,
			loadTimer = p.loadTimer,
			isPaginated = Cryo.None,
		}
		if FFlagSduiStreamingRefreshReplacesInputData and not value.enableInputDataMerge then
			state.enableInputDataMerge = false
		end
		if value.postConfig then
			local refreshPostBody = if value.buildRefreshPostBody then value.buildRefreshPostBody() else nil
			if refreshPostBody then
				state.postConfig = Cryo.Dictionary.join(value.postConfig, { body = refreshPostBody })
			end
		end
		return fetchIfNeeded(Cryo.Dictionary.join(value, state), true)
	end

	seedFromDecodedResponse = function(data)
		local configKey = data.configKey
		local loadTimer = data.loadTimer

		if data.requestConfig ~= nil then
			valuesByKey[configKey] = data.requestConfig
		else
			loadTimer.logUiRequestQueued()
			valuesByKey[configKey] = {
				url = `inline://{configKey}`,
				surfaceKey = data.surfaceKey,
				configKey = configKey,
				loadTimer = loadTimer,
				apiProto = data.apiProto,
				responseType = SduiResponseType.Protobuf,
			}
		end

		local requestConfig = data.requestConfig
		local cachedItem = dataResolver.getCachedItem(configKey)
		local data2 = cachedItem.data(false)

		local success, result = pcall(function()
			return handleSduiApiResponse({
				response = {
					statusCode = 200,
					responseBody = data.decodedResponse,
					stats = {},
				},
				loadTimer = loadTimer,
				surfaceKey = data.surfaceKey,
				configCacheKey = configKey,
				decodeResponse = function(p)
					return p
				end,
				parseHydrationDataFromResponse = SduiProtobufResponseHelpers.parseHydrationDataFromResponse,
				parseTemplateEntriesFromResponse = if requestConfig ~= nil
					then requestConfig.parseTemplateEntriesFromResponse or SduiProtobufResponseHelpers.parseTemplateEntriesFromResponse
					else SduiProtobufResponseHelpers.parseTemplateEntriesFromResponse,
				parsePageEntriesFromResponse = if requestConfig ~= nil
					then requestConfig.parsePageEntriesFromResponse or SduiProtobufResponseHelpers.parsePageEntriesFromResponse
					else SduiProtobufResponseHelpers.parsePageEntriesFromResponse,
				parseLocalizedLiteralsFromResponse = if requestConfig ~= nil
					then requestConfig.parseLocalizedLiteralsFromResponse or SduiProtobufResponseHelpers.parseLocalizedLiteralsFromResponse
					else SduiProtobufResponseHelpers.parseLocalizedLiteralsFromResponse,
				getInputDataSignalsForRequest = if FFlagSduiReleaseSearchResultsPageState
					then createGetInputDataSignalsForRequest(configKey) -- inferred equivalent call
					else getInputDataSignals,

				setInputDataSignalsForRequest =
					if FFlagSduiFreshInputDataSignalOnRebuild then setInputDataSignals else nil,
				paginateResponse = false,

				allowNoConfigsBuilt = if requestConfig ~= nil and FFlagSduiAllowNoConfigsBuilt
					then requestConfig.allowNoConfigsBuilt
					else nil,

				mergeStrategy = if requestConfig ~= nil then requestConfig.mergeStrategy else nil,
				enableTemplateCache = if requestConfig ~= nil then requestConfig.enableTemplateCache else nil,
				cacheSingleEntryWithIdentifier = true,
			})
		end)

		if not success then
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToFetchPage, {
				message = `seedFromDecodedResponse failed for {configKey}: {SduiParseHelpers.stringifyValue(result)}`,
				name = data.surfaceKey,
			}, data.surfaceKey)
			error(result)
		end

		if data.replace then
			dataCache.replaceItems({ [configKey] = result })
		else
			local result2 = accumulateSduiCacheSubEntries(result, data2)
			dataCache.updateItems({ [configKey] = result2 })
		end
	end

	local function dismissEntry(title: string)
		local keys = {}
		if typeof(title) ~= "string" or title == "" then
			return keys
		end

		for key in valuesByKey do
			local data = dataResolver.getCachedItem(key).data(false)
			if data then
				local flag = false
				local dict = {}
				for k, v in data do
					if v and v.category ~= nil and v.title == title then
						flag = true
					else
						dict[k] = v
					end
				end

				if flag then
					dataCache.replaceItems({ [key] = dict })
					table.insert(keys, key)
				end
			end
		end

		return keys
	end

	local function clearConfigEntries(value: string)
		if typeof(value) ~= "string" or value == "" then
			return
		end

		local v = {}
		dataCache.replaceItems({ [value] = v })
	end

	local function releaseConfigKey(key: string)
		if key == "" then
			return
		end
		local v = v2
		local v3 = if v then v[key] else nil
		if v3 ~= nil then
			for k in v3 do
				dict3[k] = nil
				inputDataSignalsGenerations[k] = nil
			end
		end
		if v ~= nil then
			v[key] = nil
		end

		valuesByKey[key] = nil
		local entry = dict[key]
		if entry then
			entry.released = true
			dict[key] = nil
		end
		local entry2 = dict2[key]
		dict2[key] = nil
		if entry2 then
			entry2.resolve(nil)
		end

		dataResolver.releaseItem(key)
	end

	return {
		fetchIfNeeded = fetchIfNeeded,
		releaseConfigKey = if FFlagSduiReleaseSearchResultsPageState then releaseConfigKey else nil,
		isInFlight = isInFlight,
		clearConfigEntries = clearConfigEntries,
		dismissEntry = if FFlagSduiDismissPromptAction then dismissEntry else nil,
		seedFromDecodedResponse = seedFromDecodedResponse,
		getData = dataResolver.getCachedItem,
		getInputData = getInputData,
		forEachInputData = if FFlagSduiApiStoreUpdateInputData then forEachInputData else nil,
		setInputDataField = if FFlagSduiApiStoreUpdateInputData then setInputDataField else nil,
		getRootConfig = getRootConfig,
		getTitle = getTitle,
		getDataUpdatedTimestamp = getDataUpdatedTimestamp,
		getAccountGeneration =
			if FFlagHomePageRefetchOnDataHydrationAccountReset then dataResolver.getAccountGeneration else nil,

		getEntrySurfacing = getEntrySurfacing,
		loadMoreFromApi = loadMoreFromApi,
		refreshFromApi = refreshFromApi,
	}
end

return createSduiApiStore