local Package = script.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ValidationModuleLoader = require(Package.validationSystem.ValidationModuleLoader)
local Constants = require(Package.Constants)
local ValidationTestWrapper = require(Package.validationSystem.ValidationTestWrapper)
local FetchAllDesiredData = require(Package.validationSystem.dataFetchModules.FetchAllDesiredData)
local FetchContentIds = require(Package.validationSystem.dataFetchModules.FetchContentIds)
local getUploadCategory = require(Package.util.getUploadCategory)
local RecreateSceneFromEditables = require(Package.util.RecreateSceneFromEditables)
local stripMeshFromGltf = require(Package.util.stripMeshFromGltf)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local R15plusUtils = require(Package.util.R15plusUtils)
local resetPhysicsData = require(Package.util.resetPhysicsData)
local getFFlagDebugAllowHRDUploadOnBundleBackend = require(Package.flags.getFFlagDebugAllowHRDUploadOnBundleBackend)

local getEngineFeatureEngineUGCValidateInstanceTreesEquivalent = require(Package.flags.getEngineFeatureEngineUGCValidateInstanceTreesEquivalent)
local getFFlagUGCValidationAllowFullVaas = require(Package.flags.getFFlagUGCValidationAllowFullVaas)
local getFFlagUGCValidateAQSRequiresOnlySummary = require(Package.flags.getFFlagUGCValidateAQSRequiresOnlySummary)
local getFFlagDebugUGCDisableAssetQualityChecks = require(Package.flags.getFFlagDebugUGCDisableAssetQualityChecks)

local getEngineFeatureEngineDebugUGCValidationViaLocalRCC = require(Package.flags.getEngineFeatureEngineDebugUGCValidationViaLocalRCC)

local getEngineFeatureEngineUGCValidateEmoteAnimationExport = require(Package.flags.getEngineFeatureEngineUGCValidateEmoteAnimationExport)

local HttpService = game:GetService("HttpService")
local TelemetryService = game:GetService("TelemetryService")
local RunService = game:GetService("RunService")
local AssetQualityService = game:GetService("AssetQualityService")

game:DefineFastInt("FullValidationTelemetryThrottleHundrethsPercent", 10000)
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local v = {
	eventName = "UgcFullValidationFinished",
	backends = { "EventIngest" },
	throttlingPercentage = game:GetFastInt("FullValidationTelemetryThrottleHundrethsPercent"),
	lastUpdated = { 26, 9, 4 },
	description = "Report result of ugc validation suite",
	links = "https://create.roblox.com/docs/art/validation-errors",
}

local getFFlagDebugUGCValidationPrintNewStructureResults = require(Package.flags.getFFlagDebugUGCValidationPrintNewStructureResults)

local getFIntUGCValidationFetchQualityMaxRetry = require(Package.flags.getFIntUGCValidationFetchQualityMaxRetry)

local getEngineFeatureEngineAssetQualityV2SummaryFromUrl = require(Package.flags.getEngineFeatureEngineAssetQualityV2SummaryFromUrl)
local getFIntUGCValidationFetchQualityRetryDelayMs = require(Package.flags.getFIntUGCValidationFetchQualityRetryDelayMs)

local ValidationManager = {}
local sourceSet = {
	Publish = true,
	Backend = true,
	Internal = true,
}

local sourceSet2 = {
	InExpServer = true,
	InExpClient = true,
}

local consumerEnvs = {
	Toolbox = ValidationEnums.ConsumerEnv.Studio,
	AutoSetup = ValidationEnums.ConsumerEnv.Studio,
	Publish = ValidationEnums.ConsumerEnv.Backend,
	Backend = ValidationEnums.ConsumerEnv.Backend,
	Internal = ValidationEnums.ConsumerEnv.Backend,
	InExpServer = ValidationEnums.ConsumerEnv.IEC,
	InExpClient = ValidationEnums.ConsumerEnv.IEC,
}

local AssetQualityFetchStatus = ValidationEnums.AssetQualityFetchStatus

local v2 = if getEngineFeatureEngineDebugUGCValidationViaLocalRCC()
	then {
		[ValidationEnums.ValidationModule.DescendantIdsAllowed] = true,
		[ValidationEnums.ValidationModule.DescendantIdsPublished] = true,
	}
	else nil

local function initRunVariables(uploadCategory: string, consumerConfig)
	local names = {}
	local result = {}
	local result2 = {}
	local skipModules = consumerConfig.skipModules

	for name, allModule in ValidationModuleLoader.allModules do
		if
			skipModules[name]
			or getFFlagDebugUGCDisableAssetQualityChecks()
				and consumerConfig.skipAssetQualityChecks
				and allModule.isAssetQualityModule
		then
			continue
		elseif table.find(allModule.categories, uploadCategory) and (allModule.fflag() or allModule.shadowFlag()) then
			local isShadow = allModule.shadowFlag() and not allModule.fflag()
			for _, key in allModule.requiredData do
				result2[key] = true
			end

			for _, key in allModule.conditionalData do
				result2[key] = true
			end

			local isAssetQualityModule = allModule.isAssetQualityModule

			if isAssetQualityModule then
				table.insert(names, name)
			end

			local prereqs = {}
			for _, prereqTest in allModule.prereqTests do
				prereqs[prereqTest] = true
			end

			result[name] = {
				name = name,
				prereqs = prereqs,
				postreqs = {},
				isQuality = isAssetQualityModule,
				isShadow = isShadow,
			}
		end
	end

	if getFFlagUGCValidateAQSRequiresOnlySummary() and #names > 0 and consumerConfig.aqFetchStage == "scene" then
		for _, key in RecreateSceneFromEditables.requiredData do
			result2[key] = true
		end
	end

	for postreq, v in result do
		for k, _ in v.prereqs do
			if result[k] == nil then
				error(string.format(
					"%s is needed for %s to run, but is not an included test",
					k,
					postreq
				))
			end

			table.insert(result[k].postreqs, postreq)
		end
	end

	return names, result, result2
end

local function fetchQualityResults(state, result)
	if not AssetQualityService then
		state.aqsFetchMetrics.fetchStatus = AssetQualityFetchStatus.assetQualityFetchFailure
		state.aqsFetchMetrics.fetchFailureReason = "Not enabled"
		return
	end
	local success
	local result2, v, modelForGltfExport
	if state.consumerConfig.aqFetchStage ~= "scene" then
		if state.consumerConfig.aqFetchStage == "gltf" then
			v = state.consumerConfig.aqFetchData
		end
		success = true
	else
		success, result2 = pcall(function()
			if getFFlagUGCValidateAQSRequiresOnlySummary() then
				for _, v3 in RecreateSceneFromEditables.requiredData do
					if state[v3] == FetchAllDesiredData.DATA_FETCH_FAILURE then
						error(`Missing scene data: {v3}`)
					end
				end
			end
			modelForGltfExport = RecreateSceneFromEditables.createModelForGltfExport(state)
			v = AssetQualityService:GenerateAssetQualityGltfFromInstanceAsync(modelForGltfExport)
		end)

		if
			getEngineFeatureEngineUGCValidateEmoteAnimationExport()
			and success
			and v
			and state.uploadCategory == ValidationEnums.UploadCategory.EMOTE_ANIMATION
		then
			local success2, result3 = pcall(stripMeshFromGltf, v)
			if success2 then
				v = result3
			end
		end
	end

	if success then
		local fIntUGCValidationFetchQualityRetryDelayMs = getFIntUGCValidationFetchQualityRetryDelayMs()
		for i = 1, 1 + getFIntUGCValidationFetchQualityMaxRetry() do
			if i > 1 and fIntUGCValidationFetchQualityRetryDelayMs > 0 then
				task.wait(fIntUGCValidationFetchQualityRetryDelayMs / 1000)
			end
			success, result2 = pcall(function()
				state.aqsFetchMetrics.fetchAttemptCount = i
				local startTime = os.clock()
				local async

				if state.consumerConfig.aqFetchStage == "jobId" then
					local v3
					if getEngineFeatureEngineAssetQualityV2SummaryFromUrl() then
						v3 = state.consumerConfig.aqJobId
					else
						v3 = state.consumerConfig.aqFetchData
					end

					if getFFlagUGCValidationAllowFullVaas() and v3 ~= nil and v3 ~= "" then
						async = AssetQualityService:FetchAssetQualitySummaryFromJobIdV2Async(
							v3,
							result
						)
					else
						async = AssetQualityService:FetchAssetQualitySummaryFromJobIdAsync(
							v3,
							result
						)
					end
				elseif state.consumerConfig.aqFetchStage == "summaryUrl" then
					async = AssetQualityService:FetchAssetQualitySummaryFromUrlAsync(
						state.consumerConfig.aqSummaryUrl,
						state.consumerConfig.aqJobId,
						result
					)
				else
					async = AssetQualityService:FetchAssetQualitySummaryFromGltfAsync(v, result)
				end
				local fetchTimeMs = 1000 * (os.clock() - startTime)
				state.aqsFetchMetrics.visualizationUrl = async.visualizationUrl
				state.aqsFetchMetrics.fetchTimeMs = fetchTimeMs
				state.aqsFetchMetrics.aqJobId = async.aqJobId
				state.aqsSummaryData = HttpService:JSONDecode(async.rawJson)
			end)

			if success then
				break
			end
		end
	end

	if success then
		state.aqsFetchMetrics.fetchStatus = AssetQualityFetchStatus.assetQualityFetchSuccess
		if getFFlagDebugUGCValidationPrintNewStructureResults() then
			print(
				string.format(
					"AQS fetch success: aqJobId=%s attempts=%d fetchTimeMs=%d",
					state.aqsFetchMetrics.aqJobId or "",
					state.aqsFetchMetrics.fetchAttemptCount or 0,
					state.aqsFetchMetrics.fetchTimeMs or 0
				)
			)
			print(state.aqsSummaryData)
		end
	else
		state.aqsFetchMetrics.fetchFailureReason = result2
		state.aqsSummaryData = FetchAllDesiredData.DATA_FETCH_FAILURE
		state.aqsFetchMetrics.fetchStatus = AssetQualityFetchStatus.assetQualityFetchFailure
		if getFFlagDebugUGCValidationPrintNewStructureResults() then
			print("AQS fetch failure:", result2)
		end
	end

	if modelForGltfExport then
		modelForGltfExport:Destroy()
	end
end

local function getNextLayer(items, flag: boolean)
	local nextLayer = {}

	for k, item in items do
		if next(item.prereqs) == nil and (flag or not item.isQuality) then
			table.insert(nextLayer, k)
		end
	end

	return nextLayer
end

local function populateRelevantSourceStrings(data)
	local function capture(failureStringKey: string) -- 2 equivalent calls inferred from this helper
		local parts = failureStringKey:split(".")
		local part = parts[#parts]
		local value = ErrorSourceStrings.Values[part]
		if value then
			data.relevantSourceStrings[failureStringKey] = value
		end
	end

	for _, failure in data.failureMap do
		for _, v in failure do
			capture(v.failureStringKey) -- inferred equivalent call
		end
	end
	for _, warning in data.warningMap do
		for _, v in warning do
			capture(v.failureStringKey) -- inferred equivalent call
		end
	end
end

local function getDebugLabel(p) -- 2 equivalent calls inferred from this helper
	local uploadEnum = p.uploadEnum
	if uploadEnum.assetType then
		return uploadEnum.assetType.Name
	elseif uploadEnum.bundleType then
		return uploadEnum.bundleType.Name
	end
	return "?"
end

local function reportFullResult(data, data2, durationMs: number)
	local flag = data2.aqsFetchMetrics.fetchStatus ~= AssetQualityFetchStatus.assetQualityFetchNA
	local customFields = {
		validationJobId = data2.jobId,
		bundleJobId = data2.consumerConfig.telemetryBundleId,
		rootInstanceId = data2.consumerConfig.telemetryRootId,
		studioSid = RbxAnalyticsService:GetSessionId(),
		clientId = RbxAnalyticsService:GetClientId(),
		placeId = game.PlaceId,
		validationSource = data2.consumerConfig.source,
		assetType = data2.uploadEnum.assetType and data2.uploadEnum.assetType.Value or 0,
		bundleType = data2.uploadEnum.bundleType and data2.uploadEnum.bundleType.Value or 0,
		numFailures = data.numFailures,
		passed = data.pass,
		durationMs = durationMs,
		uploadCategory = data2.uploadCategory,
		aqFetchStatus = data2.aqsFetchMetrics.fetchStatus,
		aqFetchAttemptCount = flag and data2.aqsFetchMetrics.fetchAttemptCount or 0,
		aqFetchTimeMs = flag and data2.aqsFetchMetrics.fetchTimeMs or 0,
		aqFetchFailureReason = flag and data2.aqsFetchMetrics.fetchFailureReason or "",
		aqJobId = data2.aqsFetchMetrics.aqJobId or "",
	}

	if getFFlagUGCValidationAllowFullVaas() then
		customFields.isVaas = data2.consumerConfig.isVaaS or false
		customFields.aqFetchStage = data2.consumerConfig.aqFetchStage
	end

	TelemetryService:LogEvent(v, { customFields = customFields })

	if getFFlagDebugUGCValidationPrintNewStructureResults() then
		print(
			string.format(
				"==== %s Validation end ==== pass=%s numFailures=%d numWarnings=%d durationMs=%d",
				getDebugLabel(data2), -- inferred equivalent call
				tostring(data.pass),
				data.numFailures,
				data.numWarnings,
				durationMs
			)
		)
		for k, failure in data.failureMap do
			for _, v3 in failure do
				print(
					string.format(
						"  FAIL %s: %s @ %s",
						k,
						v3.failureStringKey,
						if v3.instancePath ~= "" then v3.instancePath else "<root>"
					)
				)
			end
		end
		print(data)
	end
end

local function updateResultData(state, result, validationTestWrapper, _: string, enforceShadowValidations: boolean)
	local validationEnum = validationTestWrapper.validationEnum
	if enforceShadowValidations or not result[validationEnum].isShadow then
		state.states[validationEnum] = validationTestWrapper.status

		if validationTestWrapper.status ~= ValidationEnums.Status.PASS then
			state.pass = false
			state.numFailures += math.max(1, #validationTestWrapper.failures)
		end

		if #validationTestWrapper.failures > 0 then
			state.failureMap[validationEnum] = validationTestWrapper.failures
		end

		if #validationTestWrapper.warnings > 0 then
			state.warningMap[validationEnum] = validationTestWrapper.warnings
			state.numWarnings += #validationTestWrapper.warnings
		end

		if validationTestWrapper.status == ValidationEnums.Status.ERROR then
			state.ranIntoInternalError = true
		end
	end

	for _, postreq in result[validationEnum].postreqs do
		result[postreq].prereqs[validationEnum] = nil
	end

	result[validationEnum] = nil
end

local function createConsumerConfigWithDefaults(p)
	local clone = table.clone(p)

	if clone.enforceR15FolderStructure == nil then
		clone.enforceR15FolderStructure = true
	end
	if clone.enforceShadowValidations == nil then
		clone.enforceShadowValidations = false
	end

	clone.telemetryBundleId = clone.telemetryBundleId or ""
	clone.telemetryRootId = clone.telemetryRootId or ""
	clone.preloadedEditableMeshes = clone.preloadedEditableMeshes or {}
	clone.preloadedEditableImages = clone.preloadedEditableImages or {}
	clone.preloadedHsrAssets = clone.preloadedHsrAssets or {}
	clone.preloadedCurveAnimations = clone.preloadedCurveAnimations or {}
	clone.skipModules = clone.skipModules or {}
	if v2 then
		clone.skipModules = table.clone(clone.skipModules)
		for k in v2 do
			clone.skipModules[k] = true
		end
	end
	clone.skipAssetQualityChecks = clone.skipAssetQualityChecks or false
	clone.skipPhysicsDataReset = clone.skipPhysicsDataReset or false
	clone.isVaaS = clone.isVaaS or false

	clone.consumerEnv = consumerEnvs[clone.source]
	assert(clone.consumerEnv ~= nil, `unknown consumer source: {tostring(clone.source)}`)

	if getFFlagUGCValidationAllowFullVaas() and clone.isVaaS then
		clone.validationEnv = ValidationEnums.ValidationEnv.Backend
	else
		clone.validationEnv = clone.consumerEnv
	end

	clone.backendConfigs = clone.backendConfigs or {}
	clone.iecConfigs = clone.iecConfigs or {}

	clone.aqFetchStage = clone.aqFetchStage or "scene"
	clone.aqFetchData = clone.aqFetchData or ""
	local v = clone.aqFetchData
	if getEngineFeatureEngineAssetQualityV2SummaryFromUrl() then
		clone.aqJobId = clone.aqJobId or ""
		clone.aqSummaryUrl = clone.aqSummaryUrl or ""
		if clone.aqFetchStage == "jobId" then
			v = clone.aqJobId
		elseif clone.aqFetchStage == "summaryUrl" then
			v = clone.aqSummaryUrl
		end
	else
		assert(
			clone.aqFetchStage ~= "summaryUrl",
			'aqFetchStage "summaryUrl" requires EngineAssetQualityV2SummaryFromUrl'
		)
	end

	assert(
		(clone.aqFetchStage == "scene") == (v == ""),
		`aqFetchData/aqJobId/aqSummaryUrl (per stage) must be non-empty iff aqFetchStage is not "scene" (got stage="{clone.aqFetchStage}")`
	)

	return clone
end

local function runValidationOnRootInstance(state)
	local startTime = os.clock()

	local rootInstance = state.rootInstance
	local assetType = state.uploadEnum.assetType
	local bundleType = state.uploadEnum.bundleType
	local consumerConfig = state.consumerConfig

	if getFFlagDebugUGCValidationPrintNewStructureResults() then
		print(
			string.format(
				"==== %s Validation begin ==== jobId=%s source=%s",
				getDebugLabel(state), -- inferred equivalent call
				state.jobId,
				state.consumerConfig.source
			)
		)
	end

	local state2 = {
		validationJobId = state.jobId,
		telemetryBundleId = if getFFlagUGCValidationAllowFullVaas() then consumerConfig.telemetryBundleId else nil,
		pass = true,
		numFailures = 0,
		numWarnings = 0,
		states = {},
		ranIntoInternalError = false,
		failureMap = {},
		warningMap = {},
		relevantSourceStrings = {},
		aqJobId = "",
	}

	local uploadCategory = getUploadCategory(rootInstance, assetType, bundleType)

	local names, result, result2 = initRunVariables(uploadCategory, consumerConfig)
	state.uploadCategory = uploadCategory
	state.aqsFetchMetrics = {
		fetchStatus = AssetQualityFetchStatus.assetQualityFetchNA,
		aqJobId = if getEngineFeatureEngineAssetQualityV2SummaryFromUrl()
			then consumerConfig.aqJobId
			elseif consumerConfig.aqFetchStage == "jobId" then consumerConfig.aqFetchData
			else nil,
	}

	local validationTestWrapper = ValidationTestWrapper(
		ValidationEnums.ValidationModule.ExpectedRootSchema,
		state,
		state2.states
	)
	updateResultData(state2, result, validationTestWrapper, state.jobId, consumerConfig.enforceShadowValidations)
	if state2.states[ValidationEnums.ValidationModule.ExpectedRootSchema] ~= ValidationEnums.Status.PASS then
		populateRelevantSourceStrings(state2)
		state2.aqJobId = state.aqsFetchMetrics.aqJobId or ""
		reportFullResult(state2, state, -1)
		return state2
	end

	local descendantIdsPublished = ValidationEnums.ValidationModule.DescendantIdsPublished
	if result[descendantIdsPublished] then
		state.contentIds = FetchContentIds.getData(state)
		local validationTestWrapper2 = ValidationTestWrapper(descendantIdsPublished, state, state2.states)
		updateResultData(state2, result, validationTestWrapper2, state.jobId, consumerConfig.enforceShadowValidations)
		local state3 = state2.states[descendantIdsPublished]
		if state3 ~= nil and state3 ~= ValidationEnums.Status.PASS then
			populateRelevantSourceStrings(state2)
			state2.aqJobId = state.aqsFetchMetrics.aqJobId or ""
			reportFullResult(state2, state, 1000 * (os.clock() - startTime))
			return state2
		end
	end

	if
		getFFlagUGCValidationAllowFullVaas()
		and state.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.Backend
	then
		local bypassFlags = { skipPhysicsDataReset = state.consumerConfig.skipPhysicsDataReset }
		resetPhysicsData({ state.rootInstance }, { isServer = true, bypassFlags = bypassFlags })
	end

	local isBackend = sourceSet[consumerConfig.source]
		or consumerConfig.validationEnv == ValidationEnums.ValidationEnv.Backend

	FetchAllDesiredData.storeDesiredData(state, result2)
	if #names > 0 then
		state.aqsFetchMetrics.fetchStatus = AssetQualityFetchStatus.assetQualityFetchInProgress
		if isBackend then
			RunService:Run()
			fetchQualityResults(state, names)
			RunService:Pause()
		else
			task.spawn(fetchQualityResults, state, names)
		end
	end

	while next(result) ~= nil do
		local flag = state.aqsFetchMetrics.fetchStatus == AssetQualityFetchStatus.assetQualityFetchInProgress
		local nextLayer = getNextLayer(result, not flag)

		if #nextLayer == 0 and not flag then
			error("Impossible to complete all layers")
		end

		for _, v in nextLayer do
			local validationTestWrapper2 = ValidationTestWrapper(v, state, state2.states)
			updateResultData(
				state2,
				result,
				validationTestWrapper2,
				state.jobId,
				consumerConfig.enforceShadowValidations
			)
			if sourceSet2[consumerConfig.source] and not isBackend then
				task.wait()
			end
		end

		if flag and not isBackend then
			task.wait()
		end
	end

	populateRelevantSourceStrings(state2)
	state2.aqJobId = state.aqsFetchMetrics.aqJobId or ""
	reportFullResult(state2, state, 1000 * (os.clock() - startTime))
	return state2
end

local function getRootInstance(list) -- 3 equivalent calls inferred from this helper
	if #list == 0 then
		return nil
	end

	for _, item in list do
		if item.Name == Constants.FOLDER_NAMES.R15ArtistIntent then
			return item
		end
	end

	return list[1]
end

local function findFolderByName(list, name: string, flag: boolean) -- 2 equivalent calls inferred from this helper
	for _, item in list do
		if item.Name == name then
			return item
		end
	end

	if flag then
		return list[1]
	end
	return nil
end

local function synthesizeRootFromFolders(entrypointInput, name: string, flag: boolean)
	local folder = Instance.new("Folder")
	for _, item in entrypointInput do
		local folder2 = findFolderByName(item.allSelectedInstances, name, flag) -- inferred equivalent call
		if folder2 ~= nil then
			if folder2:IsA("Folder") or folder2:IsA("Model") then
				for _, child in folder2:GetChildren() do
					child:Clone().Parent = folder
				end
			else
				folder2:Clone().Parent = folder
			end
		end
	end

	return folder
end

function ValidationManager.ValidateAsset(entrypointInput, assetType, p)
	local state = {
		jobId = HttpService:GenerateGUID(),
		entrypointInput = entrypointInput,
		rootInstance = getRootInstance(entrypointInput), -- inferred equivalent call
		r15LegacyDuplicateRoot = if getEngineFeatureEngineUGCValidateInstanceTreesEquivalent()
			then findFolderByName(entrypointInput, Constants.FOLDER_NAMES.R15Fixed) -- inferred equivalent call
			else nil,

		uploadEnum = { assetType = assetType },
		consumerConfig = createConsumerConfigWithDefaults(p),
		hsrAssets = {},
	}

	return runValidationOnRootInstance(state)
end

function ValidationManager.ValidateFinalizedBundle(entrypointInput, bundleType, p)
	if getFFlagDebugAllowHRDUploadOnBundleBackend() then
		R15plusUtils.setIsBackendBundleUpload(p.source == "Publish" or p.source == "Backend")
	end

	local rootInstance
	local r15LegacyDuplicateRoot
	if bundleType == Enum.BundleType.Animations then
		local model = Instance.new("Model")
		for _, v in entrypointInput do
			local rootInstance2 = getRootInstance(v.allSelectedInstances) -- inferred equivalent call
			if rootInstance2 ~= nil then
				rootInstance2:Clone().Parent = model
			end
		end
		rootInstance = model
	elseif getEngineFeatureEngineUGCValidateInstanceTreesEquivalent() then
		rootInstance = synthesizeRootFromFolders(entrypointInput, Constants.FOLDER_NAMES.R15ArtistIntent, true)
		r15LegacyDuplicateRoot = synthesizeRootFromFolders(entrypointInput, Constants.FOLDER_NAMES.R15Fixed, true)
	else
		local folder = Instance.new("Folder")
		for _, v in entrypointInput do
			local rootInstance2 = getRootInstance(v.allSelectedInstances) -- inferred equivalent call
			if rootInstance2 ~= nil then
				if rootInstance2:IsA("Folder") or rootInstance2:IsA("Model") then
					for _, child in rootInstance2:GetChildren() do
						child:Clone().Parent = folder
					end
				else
					rootInstance2:Clone().Parent = folder
				end
			end
		end
		rootInstance = folder
	end

	local state = {
		jobId = HttpService:GenerateGUID(),
		entrypointInput = entrypointInput,
		rootInstance = rootInstance,
		r15LegacyDuplicateRoot = r15LegacyDuplicateRoot,
		uploadEnum = { bundleType = bundleType },
		consumerConfig = createConsumerConfigWithDefaults(p),
		hsrAssets = {},
	}

	local state2 = runValidationOnRootInstance(state)

	if getFFlagDebugAllowHRDUploadOnBundleBackend() then
		R15plusUtils.setIsBackendBundleUpload(false)
	end

	return state2
end

return ValidationManager