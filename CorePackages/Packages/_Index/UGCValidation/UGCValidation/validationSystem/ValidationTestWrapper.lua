local Package = script.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ValidationModuleLoader = require(Package.validationSystem.ValidationModuleLoader)
local FetchAllDesiredData = require(Package.validationSystem.dataFetchModules.FetchAllDesiredData)
local ValidationReporter = require(Package.validationSystem.ValidationReporter)

local getFFlagDebugUGCValidationPrintNewStructureResults = require(Package.flags.getFFlagDebugUGCValidationPrintNewStructureResults)
local getFFlagUGCValidationFetchErrorMethod = require(Package.flags.getFFlagUGCValidationFetchErrorMethod)
local ValidationConstants = require(Package.validationSystem.ValidationConstants)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local TelemetryService = game:GetService("TelemetryService")
game:DefineFastInt("SingleValidationTelemetryThrottleHundrethsPercent", 10000)

local v = {
	eventName = "UgcSingleValidationFinished",
	backends = { "EventIngest" },
	throttlingPercentage = game:GetFastInt("SingleValidationTelemetryThrottleHundrethsPercent"),
	lastUpdated = { 25, 9, 24 },
	description = "Report single ugc validation result to EventIngest backend.",
	links = "https://create.roblox.com/docs/art/validation-errors",
}

local function reportSingleResult(
	validationEnum: string,
	p,
	status: string,
	additional_info: string,
	durationMs: number
)
	TelemetryService:LogEvent(v, {
		customFields = {
			validationJobId = p.jobId,
			validationSource = p.consumerConfig.source,
			validationEnum = validationEnum,
			status = status,
			durationMs = durationMs,
			additional_info = additional_info,
		},
	})
end

local function getMissingData(dict, items)
	local missingData = {}
	for _, item in items do
		if dict[item] == nil or dict[item] == FetchAllDesiredData.DATA_FETCH_FAILURE then
			table.insert(missingData, item)
		end
	end

	return missingData
end

local function complete(validationEnum: string, p, validationReporter) -- 7 equivalent calls inferred from this helper
	local result = validationReporter:complete()
	reportSingleResult(validationEnum, p, result.status, result.telemetryContext, result.duration)
	return result
end

local function ValidationTestWrapper(validationEnum: string, p, byPrereqTest)
	local validationModule = ValidationModuleLoader.getValidationModule(validationEnum)
	local validationReporter = ValidationReporter.new(validationEnum, p)

	for _, prereqTest in validationModule.prereqTests do
		if byPrereqTest[prereqTest] ~= ValidationEnums.Status.PASS then
			return complete(validationEnum, p, validationReporter) -- inferred equivalent call
		end
	end

	local missingData = getMissingData(p, validationModule.requiredData)
	if #missingData > 0 then
		local text = table.concat(missingData, ", ")
		validationReporter:err(`Missing required data: {text}`)
		return complete(validationEnum, p, validationReporter) -- inferred equivalent call
	elseif validationModule.isAssetQualityModule then
		local entry = p.aqsSummaryData[validationEnum]

		if entry and entry.Error then
			local flag = false
			for _, v in entry.Error do
				if validationModule.knownAqsUserErrors[v] ~= nil then
					validationReporter:fail(validationModule.knownAqsUserErrors[v])
				elseif table.find(ValidationConstants.AQSInternalErrorEnum, v) ~= nil and flag == false then
					validationReporter:fail(ErrorSourceStrings.Keys.AQSInternalError)
					flag = true
				else
					validationReporter:err(`Unexpected error enum {v}`)
					return complete(validationEnum, p, validationReporter) -- inferred equivalent call
				end
			end

			return complete(validationEnum, p, validationReporter) -- inferred equivalent call
		end
	end

	validationReporter:begin()
	if #getMissingData(p, validationModule.conditionalData) > 0 then
		return complete(validationEnum, p, validationReporter) -- inferred equivalent call
	end

	local success, result = pcall(function()
		validationModule.run(validationReporter, p)
	end)

	if not success then
		if type(result) == "table" and result.__forceError then
			error(result.message, 0)
		end

		if getFFlagUGCValidationFetchErrorMethod() and type(result) == "table" and result.__fetchError then
			local v = validationModule.shadowFlag() and not validationModule.fflag()
			if p.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.Backend and not v then
				error(result.message, 0)
			end
			validationReporter:err(result.message)
			return complete(validationEnum, p, validationReporter) -- inferred equivalent call
		end

		if getFFlagDebugUGCValidationPrintNewStructureResults() then
			print("Validation error:", result)
			print("As this is in debug mode, we will re-call the function for a full error trace: ")
			validationModule.run(validationReporter, p)
		end
		validationReporter:err(result)
	end

	return complete(validationEnum, p, validationReporter) -- inferred equivalent call
end

return ValidationTestWrapper