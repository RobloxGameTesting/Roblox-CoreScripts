local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local Signals = require(parent.Signals)
local getSduiApiStore = require(parent.SduiSharedUtilities).getSduiApiStore
local HomeConstants = require(Home.HomeConstants)
local refreshHomePage = require(Home.refreshHomePage)
local FFlagLuaAppSduiHomeAutoRefreshFailureBackoff = require(Home.Flags.FFlagLuaAppSduiHomeAutoRefreshFailureBackoff)

local timeLeft = game:DefineFastInt("SduiHomePageAutoRefreshIntervalSeconds", 10800)

local function defaultSchedule(timeLeft: number, callback) -- 1 equivalent call inferred from this helper
	local running = true
	local thread = task.defer(function()
		local currentTimeLeft = timeLeft
		while currentTimeLeft > 0 and running do
			local dt = task.wait(math.min(currentTimeLeft, 300))
			currentTimeLeft -= dt
		end
		if running then
			running = false
			callback()
		end
	end)
	return function()
		if running then
			running = false
			task.cancel(thread)
		end
	end
end

local function createHomePageAutoRefreshStore()
	local fn
	local effect
	local now

	local function clearTimer() -- 2 equivalent calls inferred from this helper
		if fn then
			fn()
			fn = nil
		end
	end

	local function stop() -- 1 equivalent call inferred from this helper
		if effect then
			effect()
			effect = nil
		end
		clearTimer() -- inferred equivalent call
	end

	local function scheduleRefresh(timeLeft2: number) -- 1 equivalent call inferred from this helper
		fn = defaultSchedule(timeLeft2, function() -- inferred equivalent call
			fn = nil
			if FFlagLuaAppSduiHomeAutoRefreshFailureBackoff then
				now = os.clock()
			end
			local result = refreshHomePage(HomeConstants.RequestIntent.AutoRefresh, nil, false)
			if result then
				result:catch(function(err)
					warn("We failed to auto-refresh SDUI Home!", err)
					if timeLeft > 0 then
						scheduleRefresh(timeLeft)
					end
				end)
			end
		end)
	end

	local function start()
		stop() -- inferred equivalent call
		effect = Signals.createEffect(function(p)
			local dataUpdatedTimestamp = getSduiApiStore().getDataUpdatedTimestamp(HomeConstants.ConfigKey, p)
			clearTimer() -- inferred equivalent call

			if dataUpdatedTimestamp and timeLeft > 0 then
				local currentDataUpdatedTimestamp = dataUpdatedTimestamp
				if FFlagLuaAppSduiHomeAutoRefreshFailureBackoff and now then
					currentDataUpdatedTimestamp = math.max(currentDataUpdatedTimestamp, now)
				end

				scheduleRefresh(math.max(0, currentDataUpdatedTimestamp + timeLeft - os.clock())) -- inferred equivalent call
			end
		end)
		return stop
	end

	return { start = start }
end

return createHomePageAutoRefreshStore