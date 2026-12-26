local RunService = game:GetService("RunService")
local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")

local axisMap = require(ViewRecyclerRoblox.RobloxAdapter.axisMap)

local Measurer = {}

function Measurer.attach(data)
	local instance = data.instance
	local axis = data.axis
	local getState = data.getState
	local onItemMeasured = data.onItemMeasured
	local isRendered = data.isRendered

	local set = {}
	local lastState
	local lastMain
	local connections = {}

	local function publish(state): boolean
		if isRendered ~= nil and not isRendered() then
			return false
		end
		local absoluteSize = instance.AbsoluteSize
		local cross = axisMap.crossOf(absoluteSize, axis)
		if cross <= 0 then
			return true
		end

		local main = axisMap.mainOf(instance.AbsoluteSize, axis)
		if lastState ~= state or lastMain ~= main then
			onItemMeasured(state, main)
			lastState = state
			lastMain = main
		end
		return true
	end

	local function scheduleSettle()
		local state = getState()
		if state == nil or connections[state] ~= nil then
			return
		end

		local heartbeatConnection
		heartbeatConnection = RunService.Heartbeat:Once(function()
			set[heartbeatConnection] = nil
			if connections[state] == heartbeatConnection then
				connections[state] = nil
			end

			local state2 = getState()
			if state2 ~= state then
				return
			end
			if not publish(state2) then
				scheduleSettle()
			end
		end)
		set[heartbeatConnection] = true
		connections[state] = heartbeatConnection
	end

	local absoluteSizeChangedConnection = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(scheduleSettle)

	local function disconnect()
		absoluteSizeChangedConnection:Disconnect()
		for connection in set do
			connection:Disconnect()
		end
		table.clear(set)
		table.clear(connections)
	end

	return {
		scheduleSettle = scheduleSettle,
		measureNow = function()
			local state = getState()
			if state ~= nil then
				publish(state)
			end
		end,
		getPendingCount = function()
			local count = 0
			for _ in set do
				count += 1
			end
			return count
		end,
		disconnect = disconnect,
	}
end

return Measurer