local Analytics = require(script.Parent.Analytics)

local list = { 2, 10 }
local delayedTasks = {}
local PageHeartbeatTimer = {}

local function createDelayedTask(duration, p, callback) -- 1 equivalent call inferred from this helper
	local flag = false

	task.delay(duration, function()
		if not flag then
			callback(p)
		end
	end)
	return function()
		flag = true
	end
end

local function cancelTasks()
	for _, delayedTask in ipairs(delayedTasks) do
		if delayedTask ~= nil then
			delayedTask()
		end
	end
	delayedTasks = {}
end

function PageHeartbeatTimer.onPageChanged(p)
	cancelTasks()
	for i, duration in ipairs(list) do
		delayedTasks[i] = createDelayedTask(duration, i, function(p2) -- inferred equivalent call
			Analytics.reportPageHeartbeat(p2, p)
		end)
	end
end

return PageHeartbeatTimer