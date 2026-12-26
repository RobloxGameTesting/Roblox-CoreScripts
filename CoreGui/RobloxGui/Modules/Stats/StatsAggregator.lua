local CoreGui = game:GetService("CoreGui")

local StatsUtils = require(CoreGui.RobloxGui.Modules.Stats.StatsUtils)

local StatsAggregator = {}
StatsAggregator.__index = StatsAggregator

function StatsAggregator.new(statType, numSamples, pauseBetweenSamples)
	local self = {}
	setmetatable(self, StatsAggregator)

	self._statType = statType
	self._numSamples = numSamples
	self._pauseBetweenSamples = pauseBetweenSamples

	self._statName = StatsUtils.StatNames[self._statType]
	self._statMaxName = StatsUtils.StatMaxNames[self._statType]

	self._samples = {}
	for i = 0, numSamples - 1 do
		self._samples[i] = 0
	end
	self._oldestIndex = 0

	self._listeners = {}

	self._nextListenerId = 1001

	return self
end

function StatsAggregator:AddListener(listener)
	local nextListenerId = self._nextListenerId
	self._nextListenerId += 1
	self._listeners[nextListenerId] = listener
	return nextListenerId
end

function StatsAggregator:RemoveListener(key)
	self._listeners[key] = nil
end

function StatsAggregator:_notifyAllListeners()
	for _, listener in pairs(self._listeners) do
		listener()
	end
end

function StatsAggregator:StartListening()
	if self._listening == true then
		return
	end

	spawn(function()
		self._listening = true
		while self._listening do
			local statValue = self:_getStatValue()
			self:_storeStatValue(statValue)
			self:_notifyAllListeners()
			wait(self._pauseBetweenSamples)
		end
	end)
end

function StatsAggregator:StopListening()
	self._listening = false
end

function StatsAggregator:GetValues()
	local samples = {}

	for i = 0, self._numSamples - 1 do
		local remainder = (self._oldestIndex + i) % self._numSamples
		samples[i + 1] = self._samples[remainder]
	end
	return samples
end

function StatsAggregator:GetAverage()
	local sum = 0
	for i = 0, self._numSamples - 1 do
		sum += self._samples[i]
	end
	return sum / self._numSamples
end

function StatsAggregator:GetLatestValue()
	local remainder = (self._oldestIndex + self._numSamples - 1) % self._numSamples
	return self._samples[remainder]
end

function StatsAggregator:_storeStatValue(statValue)
	self._samples[self._oldestIndex] = statValue
	self._oldestIndex = (self._oldestIndex + 1) % self._numSamples
end

function StatsAggregator:_getStatValue()
	local Stats = game:GetService("Stats")
	if Stats == nil then
		return 0
	end

	local performanceStats = Stats:FindFirstChild("PerformanceStats")
	if performanceStats == nil then
		return 0
	end

	local performanceStat = performanceStats:FindFirstChild(self._statName)
	if performanceStat == nil then
		return 0
	end

	return performanceStat:GetValue()
end

function StatsAggregator:GetTarget()
	local Stats = game:GetService("Stats")
	if Stats == nil then
		return 0
	end

	local performanceStats = Stats:FindFirstChild("PerformanceStats")
	if performanceStats == nil then
		return 0
	end

	local performanceStat = performanceStats:FindFirstChild(self._statMaxName)
	if performanceStat == nil then
		return 0
	end

	return performanceStat:GetValue()
end

return StatsAggregator