local CoreScriptsProfiler = require(script.Parent.CoreScriptsProfiler)
local ProfilerDataParser = require(script.Parent.ProfilerDataParser)
local TelemetryService = game:GetService("TelemetryService")

local coreScriptsProfiler = script:FindFirstAncestor("CoreScriptsProfiler")
local parent = coreScriptsProfiler.Parent
local DeviceTier = require(parent.Devices).DeviceTier

game:DefineFastInt("CoreScriptsProfilerSamplingHundredthsPercentv1", 0)

local duration = game:DefineFastInt("CoreScriptsProfilerDelaySeconds", 5)
local duration2 = game:DefineFastInt("CoreScriptsProfilerDurationSeconds", 10)
local defineFastInt = game:DefineFastInt("CoreScriptsProfilerTelemetryLimit", 20)

if not (math.random(0, 10000) <= game:GetFastInt("CoreScriptsProfilerSamplingHundredthsPercentv1")) then
	return nil
end

local v = {
	eventName = "CorescriptPackageStats",
	backends = { "RobloxTelemetryStat" },
	lastUpdated = { 2025, 11, 25 },
	description = "Task stats for each corescript package, all in milliseconds",
	links = "https://roblox.atlassian.net/wiki/spaces/APEX/pages/4084400405/Lua+time+break-down+CoreScriptsProfiler",
}

local class = {}
class.__index = class

function class.new(context: string?)
	return setmetatable({
		profiler = nil,
		profilingActive = false,
		context = context,
	}, class)
end

function class:start()
	self.profiler = CoreScriptsProfiler.new(function(_: boolean, p: string)
		self:reportResults(p)

		self:cleanup()
	end)

	task.delay(duration, function()
		self:startProfilingSession()
	end)
end

function class:startProfilingSession()
	if self.profilingActive then
		return
	end

	if not self.profiler then
		return
	end

	self.profilingActive = true
	self.profiler:ClientStart()

	task.delay(duration2, function()
		self:stopProfilingSession()
	end)
end

function class:stopProfilingSession()
	if not self.profilingActive then
		return
	end

	if not self.profiler then
		return
	end

	self.profiler:ClientStop()
	self.profilingActive = false
end

local function sortPackageStatsByDuration(packageStatistics)
	local result = {}

	for packageName, packageStatistic in packageStatistics do
		table.insert(result, {
			packageName = packageName,
			count = packageStatistic.count,
			totalDuration = packageStatistic.totalDuration,
		})
	end

	table.sort(result, function(a, b)
		return a.totalDuration > b.totalDuration
	end)

	return result
end

function class:reportResults(p: string)
	local profilerDataParser = ProfilerDataParser.new(p)
	local packageStatistics = profilerDataParser:getPackageStatistics()

	local sortedPackageStats = sortPackageStatsByDuration(packageStatistics)

	local count = math.min(#sortedPackageStats, defineFastInt)

	local deviceMemoryTier = DeviceTier.GetDeviceMemoryTier()

	for i = 1, count do
		local sortedPackageStat = sortedPackageStats[i]

		local customFields = {
			packageName = sortedPackageStat.packageName,
			context = self.context,
		}
		customFields.deviceTier = deviceMemoryTier

		TelemetryService:LogStat(
			v,
			{ customFields = customFields },
			sortedPackageStat.totalDuration * 1000
		)
	end
end

function class:cleanup()
	if self.profiler then
		self.profiler:Disconnect()
		self.profiler = nil
		self.profilingActive = false
	end
end

local object

return function(context: string?)
	if not object then
		object = class.new(context)
	end

	return object
end