local defineFastInt = game:DefineFastInt("LuaAppSduiGameDwellSendSettleMs", 250)

local function createDeferredDwellSender()
	local dict = {}
	local i = 1
	local i2 = 0
	local thread
	local startTime
	local v = math.max(0, defineFastInt) / 1000

	local function hasQueuedBatches(): boolean -- 4 equivalent calls inferred from this helper
		return i <= i2
	end

	local function dequeueNextBatch() -- 2 equivalent calls inferred from this helper
		local entry = dict[i]
		dict[i] = nil
		i += 1
		if not hasQueuedBatches() then -- inferred equivalent call
			i = 1
			i2 = 0
		end
		return entry
	end

	local function getRemainingSettleSeconds(): number -- 2 equivalent calls inferred from this helper
		if startTime == nil or v <= 0 then
			return 0
		end
		return math.max(0, v - (os.clock() - startTime))
	end

	local callback

	local function scheduleNextDrain() -- 2 equivalent calls inferred from this helper
		if thread ~= nil or not hasQueuedBatches() then -- inferred equivalent call
			return
		end
		local remainingSettleSeconds = math.max(1 / 60, getRemainingSettleSeconds()) -- inferred equivalent call
		thread = task.delay(remainingSettleSeconds, callback)
	end

	callback = function()
		thread = nil
		if not hasQueuedBatches() then -- inferred equivalent call
			return
		end
		local remainingSettleSeconds = getRemainingSettleSeconds() -- inferred equivalent call
		if remainingSettleSeconds > 0 then
			thread = task.delay(remainingSettleSeconds, callback)
			return
		end
		dequeueNextBatch()() -- inferred equivalent call
		scheduleNextDrain() -- inferred equivalent call
	end

	return {
		enqueue = function(p)
			i2 += 1
			dict[i2] = p
			scheduleNextDrain() -- inferred equivalent call
		end,
		recordScrollActivity = function()
			startTime = os.clock()
		end,
		flushAll = function()
			if thread ~= nil then
				task.cancel(thread)
				thread = nil
			end
			while hasQueuedBatches() do -- inferred equivalent call
				dequeueNextBatch()() -- inferred equivalent call
			end
		end,
	}
end

return createDeferredDwellSender