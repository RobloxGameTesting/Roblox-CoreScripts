local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local default = require(parent.LoggingProtocol).default
local Dash = require(parent.Dash)

local isSpatial = require(parent.AppCommonLib).isSpatial

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXUnifiedEventCounters = AvatarExperienceFlags.FFlagAXUnifiedEventCounters

local function getAXCounterV2Metadata(items)
	local platform = UserInputService:GetPlatform()
	if isSpatial() then
		platform = "VR"
	end
	local v = {
		AppVersion = RunService:GetRobloxVersion(),
		UserAgent = HttpService:GetUserAgent(),
		CoreScriptVersion = RunService:GetCoreScriptVersion(),
		Platform = platform,
	}

	if items and next(items) ~= nil then
		v = Dash.assign({}, v, items)
	end

	return v
end

local function sendAXCounterV2(p: string, items, p2: number?)
	local v = {
		eventName = "AvatarExperience_" .. p,
		backends = { default.TelemetryBackends.Counter },
		lastUpdated = { 2025, 10, 30 },
		description = "Counter to track various Avatar Experience events.",
		links = "",
	}

	local result = getAXCounterV2Metadata(items)
	default:logRobloxTelemetryCounter(
		v,
		FFlagAXUnifiedEventCounters and p2 or 1,
		result
	)
end

return sendAXCounterV2