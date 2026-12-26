local Package = script.Parent.Parent
local dependencies = require(Package.dependencies)
local EventIngestService = game:GetService("EventIngestService")
local eventIngest = dependencies.Analytics.AnalyticsReporters.EventIngest.new(EventIngestService)
local Logging = dependencies.Logging
local parent = Package.Parent
local SharedFlags = require(parent.SharedFlags)
local EventStreamConstants = require(Package.Constants.EventStreamConstants)
local FFlagEnableAuthAnalyticsPrintDebuggingDev = SharedFlags.FFlagEnableAuthAnalyticsPrintDebuggingDev

return function(p: string, p2: string, items)
	local dict = {}
	items[EventStreamConstants.EventTimingKeys.OsClock] = tostring(os.clock())
	items[EventStreamConstants.EventTimingKeys.OsTime] = tostring(os.time())
	for k, item in pairs(items) do
		if type(k) == "string" then
			dict[k] = item
		else
			Logging.warn(
				"Failure logging " .. p2 .. ": Expected " .. k .. " to be a string key but got " .. type(k)
			)
			return
		end
	end

	if FFlagEnableAuthAnalyticsPrintDebuggingDev then
		local text = ""
		for k, v in pairs(dict) do
			text ..= k .. ": " .. tostring(v) .. ", "
		end
		text = string.sub(text, 1, -3)
		print("Emitting EventIngest " .. p2 .. ", context " .. p .. " with args: " .. text)
	end

	eventIngest:sendEventDeferred(p, p2, dict)
end