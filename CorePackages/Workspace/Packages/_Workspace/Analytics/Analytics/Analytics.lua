local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local AnalyticsReporters = script.Parent.AnalyticsReporters

local Diag = require(AnalyticsReporters.Diag)
local EventStream = require(AnalyticsReporters.EventStream)
local GoogleAnalytics = require(AnalyticsReporters.GoogleAnalytics)
local Influx = require(AnalyticsReporters.Influx)

local Analytics = {}
Analytics.__index = Analytics

function Analytics.new(p)
	if not p then
		p = RbxAnalyticsService
	end

	local self = {}

	self.Diag = Diag.new(p)
	self.EventStream = EventStream.new(p)
	self.GoogleAnalytics = GoogleAnalytics.new(p)
	self.InfluxDb = Influx.new(p)

	setmetatable(self, Analytics)

	return self
end

function Analytics.mock()
	local functions = {}
	function functions.ReportCounter() end
	function functions.ReportInfluxSeries() end
	function functions.ReportStats() end
	function functions.SetRBXEvent() end
	function functions.SetRBXEventStream() end
	function functions.TrackEvent() end
	function functions.UpdateHeartbeatObject() end
	function functions.SendEventDeferred() end

	return Analytics.new(functions)
end

return Analytics