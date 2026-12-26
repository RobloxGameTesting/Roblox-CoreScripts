local defineFastInt = game:DefineFastInt("ReactPerfTrackerKibana", 0)

function applicationId(): number?
	local AppStorageService = game:GetService("AppStorageService")
	if not AppStorageService then
		return nil
	end

	local appInstallationId = AppStorageService:GetItem("AppInstallationId")
	local typeName = typeof(appInstallationId)

	if typeName == "number" then
		return tonumber(appInstallationId) or nil
	end

	if typeName == "string" then
		if string.len(appInstallationId) <= 0 then
			return nil
		end

		local result = string.len(tostring(1000))

		return tonumber(string.sub(appInstallationId, -result))
	end
	return nil
end

local currentDefineFastInt = defineFastInt
if not (currentDefineFastInt > 0) then
	return nil
end

local v = math.random(0, 1000)
local result = applicationId()
if result ~= nil then
	v = (result + 327) % 1000
end

if not (currentDefineFastInt > v) then currentDefineFastInt = 0 end
if not (currentDefineFastInt > 0) then
	return nil
end

local CorePackages = game:GetService("CorePackages")
local LoggingProtocol = require(CorePackages.Workspace.Packages.LoggingProtocol)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local v2 = {
	eventName = "ReactCoreScriptPerformance",
	backends = { LoggingProtocol.TelemetryBackends.Points },
	throttlingPercentage = 10000,

	lastUpdated = { 24, 10, 4 },
	description = "Reporting the time utilization of React in CoreScripts",
	links = "",
}

local ReactPerfTracker = {}
ReactPerfTracker.__index = ReactPerfTracker

function ReactPerfTracker.new()
	local self = {}
	self.totalTime = 0
	self.componentTotalTime = {}
	self.componentMaxTime = {}
	self.componentCount = {}
	self.sampleCount = 0
	self.loggingProtocol = LoggingProtocol.default
	self.outgoingEvents = {}
	self.nextSendTime = 0
	self.previousSendTime = 0

	return setmetatable(self, ReactPerfTracker)
end

function ReactPerfTracker:start()
	self.eventSender = coroutine.create(function()
		while true do
			local v = table.remove(self.outgoingEvents, 1)
			if v then
				wait()
				self.loggingProtocol:logRobloxTelemetryEvent(v2, {}, v)
			else
				coroutine.yield()
			end
		end
	end)

	ReactRoblox.robloxReactProfiling.startTimerSampling(function(data)
		local id = data.id
		local v = (data.endTime - data.startTime) * 1000

		if not self.componentTotalTime[id] then
			self.componentTotalTime[id] = 0
			self.componentMaxTime[id] = 0
			self.componentCount[id] = 0
		end

		self.componentTotalTime[id] += v
		self.componentCount[id] += 1
		self.sampleCount += 1
		self.totalTime += v
		self.componentMaxTime[id] = math.max(self.componentMaxTime[id], v)

		if data.startTime >= self.nextSendTime then
			if self.nextSendTime > 0 then
				self:sendEvents()
			end
			self.previousSendTime = self.nextSendTime

			if self.previousSendTime == 0 then
				self.previousSendTime = data.startTime
			end
			self.nextSendTime = data.startTime + 30
		end
	end)
end

function ReactPerfTracker:genEvents()
	local summary_num_components = 0
	for component, _ in self.componentCount do
		summary_num_components += 1
		table.insert(self.outgoingEvents, {
			sessionid = if RbxAnalyticsService then RbxAnalyticsService:GetSessionId() else "",
			component = component,
			time_ms_max = self.componentMaxTime[component],
			time_ms_avg = self.componentTotalTime[component] / self.componentCount[component],
			total_time_ms = self.componentTotalTime[component],
			total_time_pct = self.componentTotalTime[component] / self.totalTime,
			count = self.componentCount[component],
			count_pct = self.componentCount[component] / self.sampleCount,
		})
	end
	table.insert(self.outgoingEvents, 1, {
		summary_sessionid = if RbxAnalyticsService then RbxAnalyticsService:GetSessionId() else "",
		summary_total_time_ms = self.totalTime,
		summary_sample_time_s = self.nextSendTime - self.previousSendTime,
		summary_num_components = summary_num_components,
		summary_sample_count = self.sampleCount,
	})
end

function ReactPerfTracker:sendEvents()
	if self.sampleCount == 0 then
		return
	end

	self:genEvents()
	self:resetCounts()

	coroutine.resume(self.eventSender)
end

function ReactPerfTracker:resetCounts()
	self.componentTotalTime = {}
	self.componentMaxTime = {}
	self.componentCount = {}
	self.sampleCount = 0
	self.totalTime = 0
end

return ReactPerfTracker