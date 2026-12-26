local AppStorageService = game:GetService("AppStorageService")
local CorePackages = game:GetService("CorePackages")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local ErrorReporters = require(CorePackages.Workspace.Packages.ErrorReporters)
local SentryReporter = ErrorReporters.SentryReporter

local FFlagCoreScriptSentryReportDeviceContext = require(script.Parent.Parent.Flags.FFlagCoreScriptSentryReportDeviceContext)

local systemInfoProtocol = if FFlagCoreScriptSentryReportDeviceContext
	then require(CorePackages.Workspace.Packages.SystemInfoProtocol).SystemInfoProtocol
	else nil

local FFlagCoreScriptSentrySetUser = require(script.Parent.Parent.Flags.FFlagCoreScriptSentrySetUser)
local FFlagCoreScriptSentryReportTags = require(script.Parent.Parent.Flags.FFlagCoreScriptSentryReportTags)

local FFlagCoreScriptSentryReportCountryCode = require(script.Parent.Parent.Flags.FFlagCoreScriptSentryReportCountryCode)

local function getDeviceAttributes(runService)
	local deviceAttributes = {}

	local success, result = pcall(function()
		return systemInfoProtocol.default:getSystemInfo(systemInfoProtocol.ALL_INFO_NAMES)
	end)
	if success and typeof(result) == "table" then
		for k, deviceAttribute in result do
			deviceAttributes[k] = deviceAttribute
		end
	end

	local success2, result2, rolloutFlagsInVariant = pcall(function()
		return runService:GetControlAndVariantRolloutFlags()
	end)
	if success2 then
		if result2 ~= nil and result2 ~= "" then
			deviceAttributes.RolloutFlagsInControl = result2
		end
		if rolloutFlagsInVariant ~= nil and rolloutFlagsInVariant ~= "" then
			deviceAttributes.RolloutFlagsInVariant = rolloutFlagsInVariant
		end
	end

	return deviceAttributes
end

local function getSentryUserId(appStorageService) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return appStorageService:GetItem("AppInstallationId")
	end)
	if success and result ~= nil and result ~= "" then
		return result
	end
	return HttpService:GenerateGUID(false)
end

local function getCountryCode(appStorageService) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return appStorageService:GetItem("CountryCode")
	end)
	if success and result ~= nil and result ~= "" then
		return result
	end
	return "Unknown"
end

local keys = {
	client_platform = "Platform",
	place_id = "PlaceId",
	app_version = "LocalVersion",
	roblox_channel = "RobloxChannel",
}

local function getTags(attributes)
	local texts = {}
	for k, key in keys do
		local attribute = attributes[key]
		if attribute ~= nil then
			texts[k] = tostring(attribute)
		end
	end
	return texts
end

local function createCoreScriptSentryReporter(data)
	local runService = data.runService or RunService
	local appStorageService = data.appStorageService or AppStorageService
	local isStudio = false

	local function processErrorReport(p)
		local result = data.processErrorReportMethod(p)
		result:addCustomMetadata({ CoreScripts = result.attributes })
		if FFlagCoreScriptSentryReportTags then
			result.tags = getTags(result.attributes)
		end
		if FFlagCoreScriptSentryReportCountryCode then
			result.tags = result.tags or {}
			result.tags.country_code = getCountryCode(appStorageService) -- inferred equivalent call
		end
		if FFlagCoreScriptSentryReportDeviceContext then
			result:addAttributes(getDeviceAttributes(runService))
		end
		return result
	end

	local success, result = pcall(function()
		isStudio = runService:IsStudio()

		local sentryReporter = SentryReporter.new({
			httpService = HttpService,
			processErrorReportMethod = processErrorReport,
			dsn = data.dsn,
			environment = isStudio and "development" or "production",
			release = runService:GetCoreScriptVersion() or "unknown",
			disableDevelopmentLogging = true,
		})

		if FFlagCoreScriptSentrySetUser and sentryReporter ~= nil then
			sentryReporter:setUser({ id = getSentryUserId(appStorageService) }) -- inferred equivalent call
		end

		return sentryReporter
	end)

	if not success then
		if isStudio then
			warn(("[CoreScriptSentryReporter] Failed to initialize: %s"):format(tostring(result)))
		end
		return nil
	end

	return result
end

return createCoreScriptSentryReporter