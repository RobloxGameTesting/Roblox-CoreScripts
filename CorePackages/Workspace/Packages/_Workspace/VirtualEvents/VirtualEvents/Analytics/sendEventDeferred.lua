local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local EventIngestService = game:GetService("EventIngestService")
local HttpService = game:GetService("HttpService")

local getPlatformTarget = require(VirtualEvents.Parent.Analytics).getPlatformTarget
local logger = require(VirtualEvents.logger)

local function sendEventDeferred(p: string, value)
	logger:debug(string.format("Fired %q with payload %s", p, HttpService:JSONEncode(value)))
	EventIngestService:SendEventDeferred(getPlatformTarget(), "virtualEvents", p, value)
end

return sendEventDeferred