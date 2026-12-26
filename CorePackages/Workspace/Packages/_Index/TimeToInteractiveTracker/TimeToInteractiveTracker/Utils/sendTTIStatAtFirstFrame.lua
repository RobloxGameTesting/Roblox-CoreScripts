local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")

local types = require(TimeToInteractiveTracker.Stores.types)

local now = require(TimeToInteractiveTracker.Utils.now)
local sendTTIStat = require(TimeToInteractiveTracker.Utils.sendTTIStat)
local buildTTIStatArgs = require(TimeToInteractiveTracker.Utils.buildTTIStatArgs)
local frameSignal = require(TimeToInteractiveTracker.Utils.frameSignal)
local getAppLifecycleObserverService = require(TimeToInteractiveTracker.Utils.getAppLifecycleObserverService)
local logTTIDiscard = require(TimeToInteractiveTracker.Utils.logTTIDiscard)
local FFlagTTITrackerDropEventsOnAppHide = require(TimeToInteractiveTracker.Utils.FFlagTTITrackerDropEventsOnAppHide)

local v = require(TimeToInteractiveTracker.Utils.FIntTTIFirstFrameMaxWaitMs) / 1000

local function sendTTIStatAtFirstFrame(p, callback)
	local result = now()
	local onHideConnection
	local connection = frameSignal.once(function()
		local endTime = now()
		if onHideConnection then
			onHideConnection:Disconnect()
		end
		if endTime - result > v then
			logTTIDiscard(p.statName, "lateFrame")
			return
		end

		local ttiStatArgs = buildTTIStatArgs(p, endTime)
		if callback then
			callback(function(byStatName)
				local entry = byStatName[p.statName]
				if entry == nil or entry.startTime ~= p.startTime or not entry.sent then
					return byStatName
				end
				local clone = table.clone(entry)
				clone.endTime = endTime
				clone.deltaMs = ttiStatArgs.deltaMs
				local clone2 = table.clone(byStatName)
				clone2[p.statName] = clone
				return clone2
			end)
		end
		sendTTIStat(ttiStatArgs)
	end)

	if FFlagTTITrackerDropEventsOnAppHide then
		local appLifecycleObserverService = getAppLifecycleObserverService()
		if appLifecycleObserverService then
			onHideConnection = appLifecycleObserverService.OnHide:Once(function()
				connection:Disconnect()
				logTTIDiscard(p.statName, "backgrounded")
			end)
		end
	end
end

return sendTTIStatAtFirstFrame