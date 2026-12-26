local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local Cryo = require(parent.Cryo)
local mutedError = require(parent.Loggers).mutedError
local unifiedLoggingSurface = require(parent.AvatarExperienceNavigation).Enums.UnifiedLoggingSurface
local FFlagAXInExperienceNotificationsPassthrough = require(script.Parent.FFlagAXInExperienceNotificationsPassthrough)
local UnifiedEventTypes = require(script.Parent.Generated.UnifiedEventTypes)
local sendUnifiedEventLog = require(script.Parent.sendUnifiedEventLog)
local sendUnifiedEventLogForInstance = require(script.Parent.sendUnifiedEventLogForInstance)

local FFlagAXUnifiedEventStrictPayloads = require(parent.AvatarExperienceFlags).FFlagAXUnifiedEventStrictPayloads

local function toUnifiedEventFields(p) -- 2 equivalent calls inferred from this helper
	return p
end

local function reportIfNotPassthrough(p: string, p2)
	local passthroughSurface = (
		p2.surface ~= unifiedLoggingSurface.IN_EXPERIENCE_NOTIFICATIONS
		or not not FFlagAXInExperienceNotificationsPassthrough
	)
		and UnifiedEventTypes.PassthroughSurfaces[p2.surface]
	if not passthroughSurface then
		mutedError(p .. ": surface is not on the passthrough route", {
			surface = tostring(p2.surface),
		})
	end
end

local function send(p, p2, options)
	local v = options
	if FFlagAXUnifiedEventStrictPayloads then
		v = Cryo.Dictionary.join(options or {}, { skipConformanceCheck = true })
	end
	sendUnifiedEventLog(toUnifiedEventFields(p), p2, v) -- inferred equivalent call
	reportIfNotPassthrough("sendPassthroughUnifiedEventLog", p)
end

local function sendForInstance(p, p2, options)
	local v = options
	if FFlagAXUnifiedEventStrictPayloads then
		v = Cryo.Dictionary.join(options or {}, { skipConformanceCheck = true })
	end
	sendUnifiedEventLogForInstance(p, toUnifiedEventFields(p2), v) -- inferred equivalent call
	reportIfNotPassthrough("sendPassthroughUnifiedEventLogForInstance", p2)
end

return {
	send = send,
	sendForInstance = sendForInstance,
}