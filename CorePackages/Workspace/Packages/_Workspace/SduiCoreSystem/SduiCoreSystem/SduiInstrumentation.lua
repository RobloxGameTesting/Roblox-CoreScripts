local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent

local AppLaunchTracker = require(parent.AppLaunchTracker)
local DiscoveryAppLaunchTracker = AppLaunchTracker.DiscoveryAppLaunchTracker

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiErrors = require(SduiCoreSystem.SduiErrors)

local defineFastInt = game:DefineFastInt("DiscoverySduiInstrumentationHundredthsPercent", 0)
local flag = math.random(10000) <= defineFastInt

local SduiInstrumentation = {}
SduiInstrumentation.__index = SduiInstrumentation

function SduiInstrumentation.new(flushDelay: number?, enabled: boolean?)
	local self = {
		startTime = 0,
		openTimerCount = 0,
		openTimers = {},
		closedTimers = {},
		isFlushScheduled = false,
		flushDelay = flushDelay or 0.1,
		enabled = enabled or flag,
	}
	setmetatable(self, SduiInstrumentation)
	return self
end

function SduiInstrumentation:startTimerFlow(key: string)
	if not self.enabled then
		return
	end

	local startTime = 1000 * os.clock()

	if self.openTimerCount == 0 then
		self.startTime = startTime
	end
	self.openTimerCount += 1

	local openTimer = self.openTimers[key]
	if openTimer then
		if openTimer.openCount == 0 then
			openTimer.startTime = startTime
		end
		openTimer.count += 1
		openTimer.openCount += 1
	else
		self.openTimers[key] = {
			startTime = startTime,
			failed = 0,
			count = 1,
			openCount = 1,
		}
	end
end

function SduiInstrumentation:stopTimerFlow(name: string, node, flag: boolean?)
	if not self.enabled then
		return
	end
	self.openTimerCount -= 1

	local openTimer = self.openTimers[name]
	if not openTimer then
		node.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilInstrumentationTimer, {
			name = name,
			message = "Failed to find timer when calling stopTimer",
		}, node.appPage)
	else
		if flag then
			openTimer.failed += 1
		end
		openTimer.openCount -= 1

		if openTimer.openCount == 0 then
			local v = 1000 * os.clock()
			local durationMs = v - openTimer.startTime
			self:aggregateClosedTimer(name, openTimer.count, openTimer.failed, durationMs)
			self.openTimers[name] = nil

			if self.openTimerCount == 0 then
				self:scheduleFlush(node)
				local difference = v - self.startTime
				if DiscoveryAppLaunchTracker.isEnabled() and DiscoveryAppLaunchTracker.default then
					DiscoveryAppLaunchTracker.default:trackSduiDuration(difference)
				end
			elseif self.openTimerCount < 1 then
				node.dependencies.logger.reportError(SduiErrors.SduiErrorType.ImbalancedStartStopTimer, {
					name = name,
					message = `Negative timer count when stopping timer {self.openTimerCount}`,
				}, node.appPage)
			end
		end
	end
end

function SduiInstrumentation:aggregateClosedTimer(name: string, count: number, failed: number, durationMs: number)
	local closedTimer = self.closedTimers[name]
	if closedTimer then
		closedTimer.failed += failed
		closedTimer.count += count
		closedTimer.durationMs += durationMs
	else
		self.closedTimers[name] = {
			failed = failed,
			count = count,
			durationMs = durationMs,
		}
	end
end

function SduiInstrumentation:scheduleFlush(node)
	if self.enabled and not self.isFlushScheduled then
		task.delay(self.flushDelay, function()
			self.isFlushScheduled = false
			self:reportTimers(node)
		end)
		self.isFlushScheduled = true
	end
end

function SduiInstrumentation:reportTimers(node)
	if self.enabled then
		node.dependencies.logger.reportTimers(self.closedTimers, node.appPage)
		self.closedTimers = {}
	end
end

return SduiInstrumentation