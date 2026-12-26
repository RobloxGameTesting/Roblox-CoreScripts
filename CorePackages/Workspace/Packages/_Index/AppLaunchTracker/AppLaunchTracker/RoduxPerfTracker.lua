local AppLaunchTrackerTypes = require(script.Parent.AppLaunchTrackerTypes)

local RoduxPerfTracker = {}

RoduxPerfTracker.__className = "Devtools"
RoduxPerfTracker.__index = RoduxPerfTracker

local function createTable() -- 8 equivalent calls inferred from this helper
	return table.create(100)
end

function RoduxPerfTracker.new(reportTopAction: boolean, reportTopThunk: boolean, startImmediately: boolean?)
	return setmetatable({
		reportTopAction = reportTopAction,
		reportTopThunk = reportTopThunk,
		startImmediately = startImmediately,
		shouldTrack = false,
		flushCount = 0,
		totalFlushTimeMs = 0,
		reduceCount = 0,
		totalReduceTimeMs = 0,
		maxListenerCount = 0,
		totalThunkTimeMs = 0,
		thunkCount = 0,

		actionCounts = if reportTopAction then createTable() else nil, -- inferred equivalent call
		actionTotalTimes = if reportTopAction then createTable() else nil, -- inferred equivalent call
		thunkCounts = if reportTopThunk then createTable() else nil, -- inferred equivalent call
		thunkTotalTimes = if reportTopThunk then createTable() else nil, -- inferred equivalent call
	}, RoduxPerfTracker)
end

function RoduxPerfTracker:_hookIntoStore(store)
	self.store = store
	self.originalReducer = store._reducer
	self.originalFlushHandler = store._flushHandler

	if self.startImmediately then
		self:startTracking()
	end
end

function RoduxPerfTracker:trackingReducer(p, p2)
	assert(self.originalReducer, "self.originalReducer must exist")
	local startTime = os.clock()
	local originalReducer = self.originalReducer(p, p2)
	local now = os.clock()

	local v = (now - startTime) * 1000
	self.totalReduceTimeMs += v
	self.reduceCount += 1

	if self.reportTopAction and self.actionCounts and self.actionTotalTimes then
		local kind = p2.type or tostring(p2)
		if kind then
			local actionCount = self.actionCounts[kind] or 0
			actionCount += 1
			self.actionCounts[kind] = actionCount

			local actionTotalTime = self.actionTotalTimes[kind] or 0
			actionTotalTime += v
			self.actionTotalTimes[kind] = actionTotalTime
		end
	end
	return originalReducer
end

function RoduxPerfTracker:trackingFlush(...)
	local startTime = os.clock()
	self.originalFlushHandler(...)
	local now = os.clock()

	local v = (now - startTime) * 1000
	self.totalFlushTimeMs += v
	self.flushCount += 1

	local maxListenerCount = #self.store.changed._listeners
	if maxListenerCount > self.maxListenerCount then
		self.maxListenerCount = maxListenerCount
	end
end

function RoduxPerfTracker:startTracking()
	function self.store._flushHandler(...)
		return self:trackingFlush(...)
	end
	function self.store._reducer(...)
		return self:trackingReducer(...)
	end
	self.shouldTrack = true
end

function RoduxPerfTracker:stopTracking()
	if self.shouldTrack then
		self.shouldTrack = false
		self.store._flushHandler = self.originalFlushHandler
		self.store._reducer = self.originalReducer
	end
end

function RoduxPerfTracker:clear()
	self.flushCount = 0
	self.totalFlushTimeMs = 0
	self.reduceCount = 0
	self.totalReduceTimeMs = 0
	self.maxListenerCount = 0
	self.totalThunkTimeMs = 0
	self.thunkCount = 0

	if self.reportTopAction then
		self.actionCounts = createTable() -- inferred equivalent call
		self.actionTotalTimes = createTable() -- inferred equivalent call
	end
	if self.reportTopThunk then
		self.thunkCounts = createTable() -- inferred equivalent call
		self.thunkTotalTimes = createTable() -- inferred equivalent call
	end
end

local function getRelevantLineFromTrace(traceback: string)
	local parts = string.split(traceback, "\n")
	for i = 3, #parts do
		local part = parts[i]

		if
			not (
				string.find(part, "AppLaunchTracker")
				or string.find(part, "_Index.Rodux")
				or string.find(part, "_Index.RoactRodux")
				or string.find(part, "_Index.Promise")
				or string.find(part, ".RoactRodux")
			)
		then
			return part
		end
	end
	return nil
end

local function getThunkName(value)
	local relevantLine = getRelevantLineFromTrace(debug.traceback())
	if relevantLine then
		return relevantLine
	end
	return debug.info(value, "slf")
end

function RoduxPerfTracker:makeThunkMiddleware(p)
	local function tracebackReporter(err)
		return debug.traceback(err)
	end
	local function thunkMiddleware(callback, object)
		return function(callback2)
			if typeof(callback2) == "function" then
				local success, result = xpcall(function()
					if self.shouldTrack then
						local startTime = os.clock()
						local result = callback2(object, p)
						local now = os.clock()
						local v = (now - startTime) * 1000
						self.totalThunkTimeMs += v
						self.thunkCount += 1

						if self.reportTopThunk and self.thunkCounts and self.thunkTotalTimes then
							local callback = callback2
							local relevantLine = getRelevantLineFromTrace(debug.traceback())

							local key = relevantLine or debug.info(callback, "slf")

							local thunkCount = self.thunkCounts[key] or 0
							thunkCount += 1
							self.thunkCounts[key] = thunkCount

							local thunkTotalTime = self.thunkTotalTimes[key] or 0
							thunkTotalTime += v
							self.thunkTotalTimes[key] = thunkTotalTime
						end
						return result
					end
					return callback2(object, p)
				end, tracebackReporter)

				if not success then
					object._errorReporter.reportReducerError(object:getState(), callback2, {
						message = "Caught error in thunk",
						thrownValue = result,
					})
					return nil
				end

				return result
			end

			return callback(callback2)
		end
	end

	return thunkMiddleware
end

local function getTopValue(totalTimes) -- 2 equivalent calls inferred from this helper
	local foundTotalTime
	local foundKey
	for k, totalTime in totalTimes do
		if totalTime > (foundTotalTime or -1) then
			foundTotalTime = totalTime
			foundKey = k
		end
	end
	return foundKey, foundTotalTime
end

local function fixThunkName(topValue: string): (string, number) -- 1 equivalent call inferred from this helper
	return topValue:gsub("CoreGui.RobloxGui.Modules.", ""):gsub("CorePackages.Workspace.Packages._Workspace.", "")
end

function RoduxPerfTracker:getStats()
	local topValue
	local topActionDurationMs
	local topActionCount
	local topValue2
	local topThunkDurationMs
	local topThunkCount

	if self.reportTopAction and self.actionCounts and self.actionTotalTimes then
		topValue, topActionDurationMs = getTopValue(self.actionTotalTimes) -- inferred equivalent call
		if topValue then
			topActionCount = self.actionCounts[topValue]
		end
	end

	if self.reportTopThunk and self.thunkCounts and self.thunkTotalTimes then
		topValue2, topThunkDurationMs = getTopValue(self.thunkTotalTimes) -- inferred equivalent call
		if topValue2 then
			topThunkCount = self.thunkCounts[topValue2]
			topValue2 = fixThunkName(topValue2) -- inferred equivalent call
		end
	end

	return {
		flushCount = self.flushCount,
		totalFlushTimeMs = self.totalFlushTimeMs,
		reduceCount = self.reduceCount,
		totalReduceTimeMs = self.totalReduceTimeMs,
		maxListenerCount = self.maxListenerCount,
		totalThunkTimeMs = self.totalThunkTimeMs,
		thunkCount = self.thunkCount,
		topActionName = topValue,
		topActionDurationMs = topActionDurationMs,
		topActionCount = topActionCount,
		topThunkName = topValue2,
		topThunkDurationMs = topThunkDurationMs,
		topThunkCount = topThunkCount,
	}
end

return RoduxPerfTracker