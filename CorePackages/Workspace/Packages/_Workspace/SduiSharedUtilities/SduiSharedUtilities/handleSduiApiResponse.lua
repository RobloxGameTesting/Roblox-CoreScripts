local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local Signals = require(parent.Signals)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local addSduiErrorContextFields = SduiCoreSystem.addSduiErrorContextFields
local SduiLogger = SduiCoreSystem.SduiLogger
local SduiUsageRecorder = SduiCoreSystem.SduiUsageRecorder
local recordTemplateUsage = SduiCoreSystem.recordTemplateUsage
local getSduiTemplateStore = require(SduiSharedUtilities.getSduiTemplateStore)
local SduiProtobufResponseHelpers = require(SduiSharedUtilities.SduiProtobufResponseHelpers)
local SduiLoadTimer = require(SduiSharedUtilities.SduiLoadTimer)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)
local SduiRequestStatus = SduiIntegrationTypes.SduiRequestStatus
local SduiInputDataMerge = require(SduiSharedUtilities.SduiInputDataMerge)
local processClientHints = require(SduiSharedUtilities.processClientHints)
local getSduiClientBindingBuilder = SduiCoreSystem.getSduiClientBindingBuilder
local createBuilderConfig = SduiCoreSystem.createBuilderConfig
local getSduiDataBinder = SduiCoreSystem.getSduiDataBinder

local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local FFlagSduiAllowNoConfigsBuilt = require(parent.SharedFlags).FFlagSduiAllowNoConfigsBuilt
local FFlagSduiAlwaysCacheWithIdentifier = require(parent.SharedFlags).FFlagSduiAlwaysCacheWithIdentifier
local FFlagLuaAppEnableSduiHomePage = require(parent.SharedFlags).FFlagLuaAppEnableSduiHomePage

local FFlagSduiStreamingRefreshReplacesInputData = require(parent.SharedFlags).FFlagSduiStreamingRefreshReplacesInputData
local FFlagSduiPreloadImageClientHint = require(parent.SharedFlags).FFlagSduiPreloadImageClientHint
local FFlagSduiFreshInputDataSignalOnRebuild = require(parent.SharedFlags).FFlagSduiFreshInputDataSignalOnRebuild
local FFlagSduiSharedLocalizedLiterals = require(parent.SharedFlags).FFlagSduiSharedLocalizedLiterals
local FFlagLuaAppSduiHomePageSupport = require(parent.SharedFlags).FFlagLuaAppSduiHomePageSupport

local Cryo = require(parent.Cryo)

local function mergeTables(dict, items)
	for k, item in items do
		if typeof(item) == "table" then
			if dict[k] == nil then
				dict[k] = {}
			end

			if #item > 0 then
				for _, v in item do
					table.insert(dict[k], v)
				end
			else
				mergeTables(dict[k], item)
			end
		else
			dict[k] = item
		end
	end
end

local function getLocalizedLiteral(key: string)
	return getSduiTemplateStore().getLocalizedLiterals()[key]
end

local function handleSduiApiResponse(data)
	local response = data.response
	local decodeResponse = data.decodeResponse
	local parsePageEntriesFromResponse = data.parsePageEntriesFromResponse
	local parseHydrationDataFromResponse = data.parseHydrationDataFromResponse
	local parseTemplateEntriesFromResponse = data.parseTemplateEntriesFromResponse
	local parseLocalizedLiteralsFromResponse = data.parseLocalizedLiteralsFromResponse
	local getInputDataSignalsForRequest = data.getInputDataSignalsForRequest
	local setInputDataSignalsForRequest = data.setInputDataSignalsForRequest
	local loadTimer = data.loadTimer
	local surfaceKey = data.surfaceKey
	local configCacheKey = data.configCacheKey or data.surfaceKey
	local enableTemplateCache = data.enableTemplateCache
	local paginateResponse = data.paginateResponse
	local buildNextPageUrl = data.buildNextPageUrl
	local buildNextPagePostBody = data.buildNextPagePostBody
	local allowNoConfigsBuilt = if FFlagSduiAllowNoConfigsBuilt then data.allowNoConfigsBuilt else nil
	local mergeStrategy = data.mergeStrategy

	local enableInputDataMerge = (FFlagLuaAppEnableSduiHomePage or FFlagSduiStreamingRefreshReplacesInputData)
		and data.enableInputDataMerge
	assert(configCacheKey, "configCacheKey must exist")

	loadTimer.logNetRequestStats(response.stats or {})

	loadTimer.logResponseDecodeBegin()
	local success, result = pcall(function()
		local response2 = decodeResponse(response.responseBody)
		return response2
	end)
	loadTimer.logResponseDecodeEnd()

	if not success then
		loadTimer.updateRequestStatus(SduiRequestStatus.FailedToLoad)

		SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToDecodeResponse, {
			name = configCacheKey,
			message = result,
		}, surfaceKey)
		error("Failed to decode")
	end

	loadTimer.logResponseDataUpdateBegin()

	if parseHydrationDataFromResponse then
		local success2, result2 = pcall(function()
			local hydrationDataFromResponse = parseHydrationDataFromResponse(result)
			if hydrationDataFromResponse ~= nil then
				getSduiDataBinder().updateDataStores(hydrationDataFromResponse)
			end
		end)
		if not success2 then
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToUpdateDataStores, {
				name = configCacheKey,
				message = result2,
			}, surfaceKey)
		end
	end

	local knownTemplates = {}
	local v
	if parseTemplateEntriesFromResponse then
		local success2, result2 = pcall(function()
			local templateEntriesFromResponse, v2, v3 = parseTemplateEntriesFromResponse(
				result,
				if FFlagSduiErrorPaths then true else enableTemplateCache
			)
			knownTemplates = v2

			if FFlagSduiErrorPaths and not enableTemplateCache then
				v = v3
			end

			getSduiTemplateStore().addTemplates(templateEntriesFromResponse)

			if enableTemplateCache then
				getSduiTemplateStore().recordSurfaceTemplates(surfaceKey, v3)
			end

			if templateEntriesFromResponse then
				for _, v4 in templateEntriesFromResponse do
					pcall(recordTemplateUsage, surfaceKey, v4)
				end
				SduiUsageRecorder.scheduleFlush()
			end
		end)
		if not success2 then
			SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToAddTemplates, {
				name = configCacheKey,
				message = result2,
			}, surfaceKey)
		end
	end
	local function getTemplateIdForRCT(rctPath: string) -- 1 equivalent call inferred from this helper
		if enableTemplateCache then
			return getSduiTemplateStore().getCachedRobloxComponentToTemplateId(surfaceKey)[rctPath]
		end
		return v and v[rctPath]
	end

	local function createErrorContextForRCT(rctPath: string?, p) -- 1 equivalent call inferred from this helper
		local fullName
		if p then
			fullName = if rctPath then `{surfaceKey}.{rctPath}` else surfaceKey
			local identifier = p.identifier
			if identifier and identifier ~= "" then
				fullName = `{fullName}[{identifier}]`
			end
		end

		return {
			fullName = fullName,
			rctPath = rctPath,
			templateId = if rctPath then getTemplateIdForRCT(rctPath) else nil, -- inferred equivalent call
		}
	end

	loadTimer.logResponseDataUpdateEnd()

	loadTimer.logSduiTreeBuildBegin()

	local pageEntries = if parsePageEntriesFromResponse then parsePageEntriesFromResponse(result) else {}

	local localizedLiteralsFromResponse = if parseLocalizedLiteralsFromResponse
		then parseLocalizedLiteralsFromResponse(result)
		else SduiProtobufResponseHelpers.parseLocalizedLiteralsFromResponse(result)

	if FFlagSduiSharedLocalizedLiterals and localizedLiteralsFromResponse then
		getSduiTemplateStore().addLocalizedLiterals(localizedLiteralsFromResponse)
	end

	local function resolveTemplateForRobloxComponent(name: string, p)
		local templateForRobloxComponent = knownTemplates[name]
		if templateForRobloxComponent == nil then
			templateForRobloxComponent = getSduiTemplateStore().getTemplateForRobloxComponent(surfaceKey, name)
		end

		if templateForRobloxComponent == nil then
			local v = {
				name = name,
				message = `Backend omitted template for {name} but it could not be resolved from the surface cache + template store`,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v, createErrorContextForRCT(name, p))
			end
			SduiLogger.reportError(SduiErrors.SduiErrorType.MissingCachedTemplate, v, surfaceKey)
		end

		return templateForRobloxComponent
	end

	local result2 = {}

	local inputDataSignals

	local list = if FFlagSduiPreloadImageClientHint and not paginateResponse then {} else nil
	local flag = #pageEntries > 1
	for _, pageEntry in pageEntries do
		local identifier = pageEntry.identifier

		local v2
		if
			(flag or FFlagSduiAlwaysCacheWithIdentifier or data.cacheSingleEntryWithIdentifier)
			and identifier
			and identifier ~= ""
		then
			v2 = `{configCacheKey}_{identifier}`
		else
			v2 = configCacheKey
		end

		local flag2 = false
		local componentInputData = pageEntry.componentInputData
		local inputDataSignals2 = getInputDataSignalsForRequest(v2)
		local inputDataSignal = inputDataSignals2.get(false)
		local enableStreamingMerge = data.enableStreamingMerge

		if not paginateResponse then
			local merge
			if FFlagLuaAppEnableSduiHomePage or FFlagSduiStreamingRefreshReplacesInputData then
				merge = enableInputDataMerge
			else
				merge = enableStreamingMerge
			end

			if not merge then
				flag2 = true
			end
		end

		local flag3 = false

		if not flag2 and inputDataSignal then
			if not componentInputData then
				flag3 = true
			end
			if not flag3 then
				local merged = SduiInputDataMerge.merge(inputDataSignals2.get(false), componentInputData, mergeStrategy)
				inputDataSignals2.set(merged)
				flag3 = true
			end
		end

		if not flag3 then
			if FFlagSduiFreshInputDataSignalOnRebuild and setInputDataSignalsForRequest then
				local signal, set = Signals.createSignal(nil)
				inputDataSignals2 = { get = signal, set = set }
			end
			inputDataSignals2.set(componentInputData)
		end

		local flag4 = not ((paginateResponse or (if FFlagLuaAppEnableSduiHomePage or FFlagSduiStreamingRefreshReplacesInputData then enableInputDataMerge else enableStreamingMerge)) and inputDataSignal)

		if flag4 then
			local robloxComponentType = pageEntry.robloxComponentType
			if not robloxComponentType then
				local v3 = {
					name = configCacheKey,
					message = "Page entry missing robloxComponentType",
				}
				if FFlagSduiErrorPaths then
					addSduiErrorContextFields(v3, createErrorContextForRCT(nil, pageEntry)) -- inferred equivalent call
				end
				SduiLogger.reportError(
					SduiErrors.SduiErrorType.FailedToAddTemplates,
					v3,
					surfaceKey
				)
				continue
			end

			local v3 = if enableTemplateCache
				then resolveTemplateForRobloxComponent(
					robloxComponentType,
					if FFlagSduiErrorPaths then pageEntry else nil
				)
				else knownTemplates[robloxComponentType]
			if not v3 then
				if not enableTemplateCache then
					local v4 = {
						name = robloxComponentType,
						message = `Missing template for robloxComponentType {robloxComponentType}`,
					}
					if FFlagSduiErrorPaths then
						addSduiErrorContextFields(
							v4,
							createErrorContextForRCT(robloxComponentType, pageEntry)
						)
					end
					SduiLogger.reportError(
						SduiErrors.SduiErrorType.FailedToMapRobloxComponentToTemplate,
						v4,
						surfaceKey
					)
				end

				continue
			end

			local success2, result3 = pcall(function()
				local builderConfig = createBuilderConfig({
					appPage = surfaceKey,
					debugName = configCacheKey,
					getTemplateForRobloxComponent = function(name)
						if enableTemplateCache then
							return resolveTemplateForRobloxComponent(name)
						end
						return knownTemplates[name]
					end,
					getTemplateIdForRCT = if FFlagSduiErrorPaths then getTemplateIdForRCT else nil,
					localizedLiterals = if FFlagSduiSharedLocalizedLiterals then nil else localizedLiteralsFromResponse,
					getLocalizedLiteral = if FFlagSduiSharedLocalizedLiterals then getLocalizedLiteral else nil,

					configKey = configCacheKey,
				})
				local configForComponent = getSduiClientBindingBuilder().buildConfigForComponent(
					v3,
					if FFlagLuaAppSduiHomePageSupport and pageEntry.componentInputDataGetter then pageEntry.componentInputDataGetter else inputDataSignals2.get,
					builderConfig,
					nil,
					nil,
					nil,
					nil,
					if FFlagSduiErrorPaths then robloxComponentType else nil,
					if FFlagSduiErrorPaths then identifier else nil
				)
				return configForComponent
			end)

			if success2 then
				if FFlagSduiFreshInputDataSignalOnRebuild and setInputDataSignalsForRequest then
					if inputDataSignals == nil then
						inputDataSignals = {}
					end
					inputDataSignals[v2] = inputDataSignals2
				end
				if result2[v2] then
					local v4 = {
						name = robloxComponentType,
						message = `Existing config found for cacheKey {v2}. Need to specify identifer in page entry for multiple configs`,
					}
					if FFlagSduiErrorPaths then
						addSduiErrorContextFields(v4, result3 and result3.errorContext)
					end
					SduiLogger.reportError(
						SduiErrors.SduiErrorType.DuplicateOrMissingIdentifier,
						v4,
						surfaceKey
					)
				end
				result2[v2] = {
					config = result3,
					dataUpdatedTimestamp = os.clock(),
					identifier = identifier,
					robloxComponentType = robloxComponentType,
					category = pageEntry.category,
					surfacing = pageEntry.surfacing,
				}
				if list then
					table.insert(list, result3)
				end
			else
				local v4 = {
					name = robloxComponentType,
					message = `{result3}`,
				}
				if FFlagSduiErrorPaths then
					addSduiErrorContextFields(v4, createErrorContextForRCT(robloxComponentType, pageEntry))
				end
				SduiLogger.reportError(
					SduiErrors.SduiErrorType.FailedToBuildClientBindingConfig,
					v4,
					surfaceKey
				)
			end

			if pageEntry.title and result2[v2] then
				result2[v2].title = pageEntry.title
			end
		end

		result2[v2] = result2[v2] or {}
		if buildNextPageUrl then
			result2[v2].nextPageUrl = buildNextPageUrl(result) or ""
		else
			result2[v2].nextPageUrl = ""
		end
		if not buildNextPagePostBody then
			continue
		end
		local nextPagePostBody = buildNextPagePostBody(result)
		result2[v2].nextPagePostBody = nextPagePostBody or Cryo.None
	end

	if FFlagSduiFreshInputDataSignalOnRebuild and setInputDataSignalsForRequest and inputDataSignals then
		for k, inputDataSignal in inputDataSignals do
			setInputDataSignalsForRequest(configCacheKey, k, inputDataSignal)
		end
	end

	if not next(result2) and not paginateResponse and (not FFlagSduiAllowNoConfigsBuilt or not allowNoConfigsBuilt) then
		SduiLogger.reportError(SduiErrors.SduiErrorType.NoComponentConfigsBuilt, {
			name = configCacheKey,
			message = `No configs built when handling proto response for {configCacheKey}`,
		}, surfaceKey)
	end

	loadTimer.logSduiTreeBuildEnd()

	local function getTemplateForRobloxComponent(name: string)
		if enableTemplateCache then
			return resolveTemplateForRobloxComponent(name)
		end
		return knownTemplates[name]
	end

	local function getKnownTemplates()
		local templates = {}
		for _, knownTemplate in knownTemplates do
			table.insert(templates, knownTemplate)
		end
		if enableTemplateCache then
			local sduiTemplateStore = getSduiTemplateStore()
			for _, v in sduiTemplateStore.getCachedRobloxComponentToTemplateId(surfaceKey) do
				local template = sduiTemplateStore.getTemplate(v)
				if template ~= nil then
					table.insert(templates, template)
				end
			end
		end
		return templates
	end

	loadTimer.logSduiClientHintsBegin()
	local success2, result3 = pcall(function()
		processClientHints({
			pageEntries = pageEntries,
			getTemplateForRobloxComponent = getTemplateForRobloxComponent,
			getKnownTemplates = getKnownTemplates,
			builtConfigs = if list and #list > 0 then list else nil,
			configKey = configCacheKey,
			surfaceKey = surfaceKey,
		})
	end)
	loadTimer.logSduiClientHintsEnd()
	if not success2 then
		SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToProcessClientHints, {
			name = configCacheKey,
			message = result3,
		}, surfaceKey)
	end
	return result2, result
end

return handleSduiApiResponse