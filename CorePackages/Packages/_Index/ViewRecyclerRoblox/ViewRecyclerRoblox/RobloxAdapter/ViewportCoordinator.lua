local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local SignalsExperimental = require(ViewRecyclerRoblox.Parent.SignalsExperimental)
local axisMap = require(ViewRecyclerRoblox.RobloxAdapter.axisMap)
local RunService = game:GetService("RunService")

local ViewportCoordinator = {}

local function disconnectAll(connections) -- 4 equivalent calls inferred from this helper
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
end

function ViewportCoordinator.new(data)
	local axis = data.axis
	local activationMargin = data.activationMargin or 0
	local retentionMargin = data.retentionMargin or activationMargin
	assert(activationMargin >= 0, "activationMargin must be non-negative")
	assert(activationMargin <= retentionMargin, "retentionMargin must be at least activationMargin")

	local lastInstance
	local connections = {}
	local statesByTarget = {}
	local stateSet = {}
	local heartbeatConnection
	local flag = false

	local function updateTargetGeometry(state)
		local lastInstance2 = lastInstance
		if lastInstance2 == nil or not state.target:IsDescendantOf(lastInstance2) then
			state.contentStart = nil
			state.contentEnd = nil
			return
		end
		local main = axisMap.mainOf(lastInstance2.CanvasPosition, axis)
		local main2 = axisMap.mainOf(lastInstance2.AbsolutePosition, axis)

		local contentStart = main + axisMap.mainOf(state.target.AbsolutePosition, axis) - main2

		state.contentStart = contentStart
		state.contentEnd = contentStart + axisMap.mainOf(state.target.AbsoluteSize, axis)
	end

	local function dispatch(a, b) -- 4 equivalent calls inferred from this helper
		if a == nil and b == nil then
			return
		end
		SignalsExperimental.batch(function()
			if a ~= nil then
				for _, value in a do
					value.setActive(false)
				end
			end
			if b ~= nil then
				for _, v in b do
					v.setActive(true)
				end
			end
		end)
	end

	local function deactivateAll()
		local list
		for _, state in statesByTarget do
			if state.active then
				state.active = false
				list = list or {}
				table.insert(list, state)
			end
		end
		dispatch(list) -- inferred equivalent call
	end

	local function evaluate()
		if flag then
			return
		end

		local lastInstance2 = lastInstance
		if lastInstance2 == nil then
			deactivateAll()
			return
		end

		local main = axisMap.mainOf(lastInstance2.CanvasPosition, axis)
		local sum = main + axisMap.mainOf(lastInstance2.AbsoluteWindowSize, axis)
		local list
		local list2

		for _, state in statesByTarget do
			local active = false
			local contentStart = state.contentStart
			local contentEnd = state.contentEnd
			if contentStart ~= nil and contentEnd ~= nil then
				local margin = if state.active then retentionMargin else activationMargin
				active = contentEnd > main - margin and contentStart < sum + margin
			end

			if active ~= state.active then
				state.active = active
				if active then
					list2 = list2 or {}
					table.insert(list2, state)
				else
					list = list or {}
					table.insert(list, state)
				end
			end
		end
		dispatch(list, list2) -- inferred equivalent call
	end

	local function scheduleSettledEvaluation(state) -- 1 equivalent call inferred from this helper
		if flag then
			return
		end
		if state ~= nil then
			stateSet[state] = true
		end
		if heartbeatConnection ~= nil then
			return
		end
		heartbeatConnection = RunService.Heartbeat:Connect(function()
			local connection = heartbeatConnection
			heartbeatConnection = nil
			if connection ~= nil then
				connection:Disconnect()
			end
			if flag then
				return
			end
			for k in stateSet do
				stateSet[k] = nil
				if statesByTarget[k.target] == k then
					updateTargetGeometry(k)
				end
			end
			evaluate()
		end)
	end

	local function setViewport(instance)
		if flag or instance == lastInstance then
			return
		end

		disconnectAll(connections) -- inferred equivalent call
		deactivateAll()
		lastInstance = instance
		if instance == nil then
			return
		end

		table.insert(connections, instance:GetPropertyChangedSignal("CanvasPosition"):Connect(evaluate))
		table.insert(
			connections,
			instance:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(scheduleSettledEvaluation)
		)

		table.insert(
			connections,
			instance.Destroying:Connect(function()
				setViewport(nil)
			end)
		)

		for _, state in statesByTarget do
			updateTargetGeometry(state)
		end
		evaluate()
	end

	local function register(target, setActive)
		if flag then
			return function() end
		end
		assert(statesByTarget[target] == nil, "target is already registered")

		local state = {
			target = target,
			setActive = setActive,
			active = false,
			contentStart = nil,
			contentEnd = nil,
			connections = {},
		}
		statesByTarget[target] = state

		local done = false
		local function unregister()
			if done then
				return
			end
			done = true
			if statesByTarget[target] ~= state then
				return
			end
			statesByTarget[target] = nil
			disconnectAll(state.connections) -- inferred equivalent call
			if state.active then
				state.active = false
				dispatch({ state }) -- inferred equivalent call
			end
		end

		local function updateGeometry()
			scheduleSettledEvaluation(state) -- inferred equivalent call
		end
		table.insert(state.connections, target:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateGeometry))
		table.insert(state.connections, target:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateGeometry))
		table.insert(state.connections, target.Destroying:Connect(unregister))
		updateTargetGeometry(state)
		evaluate()
		return unregister
	end

	local function destroy()
		if flag then
			return
		end
		flag = true
		if heartbeatConnection ~= nil then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
		table.clear(stateSet)
		disconnectAll(connections) -- inferred equivalent call

		local list
		for k, state in statesByTarget do
			statesByTarget[k] = nil
			disconnectAll(state.connections) -- inferred equivalent call
			if state.active then
				state.active = false
				list = list or {}
				table.insert(list, state)
			end
		end
		lastInstance = nil
		dispatch(list) -- inferred equivalent call
	end

	return {
		setViewport = setViewport,
		register = register,
		destroy = destroy,
	}
end

return ViewportCoordinator