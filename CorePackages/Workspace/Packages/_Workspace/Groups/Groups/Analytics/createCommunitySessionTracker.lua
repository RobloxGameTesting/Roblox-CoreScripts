local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local AppAttention = require(parent.AppAttention)
local Signals = require(parent.Signals)

local EventNames = require(script.Parent.EventNames)

local functions = {
	delay = function(duration, callback): thread
		return task.delay(duration, callback)
	end,
	cancel = function(thread)
		task.cancel(thread)
	end,
}

local function defaultClock()
	return DateTime.now().UnixTimestampMillis
end

local function defaultNewId(): string
	return game:GetService("HttpService"):GenerateGUID(false)
end

local function createCommunitySessionTracker(data)
	local fireEvent = data.fireEvent
	local getIsActive = data.getIsActive
	local inputActivity = data.inputActivity
	local clock = data.clock or defaultClock
	local newId = data.newId or defaultNewId
	local scheduler = data.scheduler or functions
	local onSessionChange = data.onSessionChange

	local function start(data)
		local sessionId = ""
		local result = 0
		local sequenceNumber = 0
		local flag = false
		local result2

		local function withSession(items) -- 3 equivalent calls inferred from this helper
			local result = {
				pageRoute = data.pageRoute,
				groupId = data.groupId,
				locationTab = data.locationTab,
				sessionId = sessionId,
			}
			for k, item in items do
				result[k] = item
			end
			return result
		end

		local function sendHeartbeat() -- 2 equivalent calls inferred from this helper
			sequenceNumber += 1
			fireEvent(
				EventNames.CommunityActivityTimeSlice,
				withSession({ -- inferred equivalent call
					sequenceNumber = sequenceNumber,
					timeSinceLastAction = inputActivity.getTimeSinceLastAction(),
				})
			)
		end

		local function scheduleHeartbeat() -- 1 equivalent call inferred from this helper
			result2 = scheduler.delay(5, function()
				result2 = nil
				sendHeartbeat() -- inferred equivalent call
				scheduleHeartbeat()
			end)
		end

		local function beginSession()
			flag = true
			sessionId = newId()
			if onSessionChange then
				onSessionChange(sessionId)
			end
			result = clock()
			sequenceNumber = 0
			inputActivity.reset()
			fireEvent(EventNames.CommunitySessionStart, withSession({ enterFrom = data.enterFrom })) -- inferred equivalent call
			sendHeartbeat() -- inferred equivalent call
			scheduleHeartbeat() -- inferred equivalent call
		end

		local function endSession()
			flag = false
			if result2 ~= nil then
				scheduler.cancel(result2)
				result2 = nil
			end
			fireEvent(EventNames.CommunitySessionEnd, withSession({ sessionDuration = math.max(0, clock() - result) })) -- inferred equivalent call
		end

		local function getIsInactive(p): boolean
			return not getIsActive(p)
		end

		if getIsActive(false) then
			beginSession()
		end
		local fn = AppAttention.observeAway(getIsInactive, {
			onLeave = function()
				if flag then
					endSession()
				end
			end,
			onReturn = function()
				if not flag then
					beginSession()
				end
			end,
		})

		return function()
			fn()
			if flag then
				endSession()
			end
		end
	end

	return { start = start }
end

return createCommunitySessionTracker