local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact08
local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local MeasurementBatcher = require(ViewRecyclerRoblox.RobloxAdapter.MeasurementBatcher)
local Measurer = require(ViewRecyclerRoblox.RobloxAdapter.Measurer)

local axisMap = require(ViewRecyclerRoblox.RobloxAdapter.axisMap)

local RunService = game:GetService("RunService")

local HostMeasurement = {}

function HostMeasurement.new(data)
	local axis = data.axis
	local statesByItemView = {}
	local count = 0
	local flag = false

	local flag2 = true
	local preRenderConnection
	local count2 = 0
	local v, deliver, queue, reportedState, publish, measureNow, scheduleRead, disconnect
	local measurementBatcher
	if FFlagViewRecyclerReact084 then
		v = nil

		function deliver()
			local v2 = v
			if flag or v2 == nil then
				return nil
			end
			v = nil
			data.onItemMeasurements(v2)
			return v2
		end

		function queue(p)
			local list = v
			if list == nil then
				list = {}
				v = list
				task.defer(function()
					if v == list then
						deliver()
					end
				end)
			end
			table.insert(list, p)
		end

		function reportedState(data)
			return if statesByItemView[data.itemView] == data and not data.paused then data.state else nil
		end

		function publish(state, lastPublishedState): boolean
			if lastPublishedState.assignment ~= state.renderedAssignment then
				return false
			end
			local host = state.host
			if axisMap.crossOf(host.AbsoluteSize, axis) <= 0 then
				return true
			end

			local lastPublishedLength = axisMap.mainOf(host.AbsoluteSize, axis)
			if state.lastPublishedState ~= lastPublishedState or state.lastPublishedLength ~= lastPublishedLength then
				state.lastPublishedState = lastPublishedState
				state.lastPublishedLength = lastPublishedLength
				queue({
					itemView = state.itemView,
					state = lastPublishedState,
					length = lastPublishedLength,
				})
			end
			return true
		end

		function measureNow(p)
			local result = reportedState(p)
			if result ~= nil then
				publish(p, result)
			end
		end

		function scheduleRead(p)
			local result = reportedState(p)
			if result == nil or p.pendingReads[result] ~= nil then
				return
			end
			p.pendingReads[result] = RunService.Heartbeat:Once(function()
				p.pendingReads[result] = nil
				if reportedState(p) == result and not publish(p, result) then
					scheduleRead(p)
				end
			end)
		end

		function disconnect(p)
			p.sizeConnection:Disconnect()
			for _, pendingRead in p.pendingReads do
				pendingRead:Disconnect()
			end
			table.clear(p.pendingReads)
		end
	else
		v = nil
		deliver = nil
		measureNow = nil
		scheduleRead = nil
		disconnect = nil
		measurementBatcher = nil
		if FFlagViewRecyclerReact08 then
			v = nil

			function deliver()
				local v2 = v
				if flag or v2 == nil then
					return nil
				end
				v = nil
				data.onItemMeasurements(v2)
				return v2
			end

			function queue(p)
				local list = v
				if list == nil then
					list = {}
					v = list
					task.defer(function()
						if v == list then
							deliver()
						end
					end)
				end
				table.insert(list, p)
			end

			function reportedState(data)
				return if statesByItemView[data.itemView] == data and not data.paused then data.state else nil
			end

			function publish(state, lastPublishedState): boolean
				if lastPublishedState.assignment ~= state.renderedAssignment then
					return false
				end
				local host = state.host
				if axisMap.crossOf(host.AbsoluteSize, axis) <= 0 then
					return true
				end

				local lastPublishedLength = axisMap.mainOf(host.AbsoluteSize, axis)
				if
					state.lastPublishedState ~= lastPublishedState
					or state.lastPublishedLength ~= lastPublishedLength
				then
					state.lastPublishedState = lastPublishedState
					state.lastPublishedLength = lastPublishedLength
					queue({
						itemView = state.itemView,
						state = lastPublishedState,
						length = lastPublishedLength,
					})
				end
				return true
			end

			function measureNow(p)
				local result = reportedState(p)
				if result ~= nil then
					publish(p, result)
				end
			end

			function scheduleRead(p)
				local result = reportedState(p)
				if result == nil or p.pendingReads[result] ~= nil then
					return
				end
				p.pendingReads[result] = RunService.Heartbeat:Once(function()
					p.pendingReads[result] = nil
					if reportedState(p) == result and not publish(p, result) then
						scheduleRead(p)
					end
				end)
			end

			function disconnect(p)
				p.sizeConnection:Disconnect()
				for _, pendingRead in p.pendingReads do
					pendingRead:Disconnect()
				end
				table.clear(p.pendingReads)
			end
		else
			measurementBatcher = MeasurementBatcher.new(data.onItemMeasurements)
		end
	end

	local function measureRounds()
		for _ = 1, 4 do
			if flag then
				return
			end
			local unchanged = data.isUnchanged()
			if unchanged and not flag2 then
				return
			end
			flag2 = false
			for _, state in statesByItemView do
				count2 += 1

				if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
					measureNow(state)
				else
					state.measurer.measureNow()
				end
			end

			local result = (if FFlagViewRecyclerReact084 then deliver elseif FFlagViewRecyclerReact08 then deliver else measurementBatcher.flush)()
			local found = false
			for _, v in result or {} do
				if v.length ~= v.state.itemLayout.length then
					found = true
					break
				end
			end
			if not found then
				return
			end
		end
	end

	local function measureBeforePaint()
		measureRounds()
		if flag then
			return
		end

		for _, state in statesByItemView do
			local assignment = state.state.assignment
			if state.renderedAssignment ~= assignment then
				state.renderedAssignment = assignment
				flag2 = true
			end
		end
	end

	local function syncConnection() -- 3 equivalent calls inferred from this helper
		local flag3 = not flag and count > 0
		if flag3 and preRenderConnection == nil then
			flag2 = true
			preRenderConnection = RunService.PreRender:Connect(measureBeforePaint)
		elseif not flag3 and preRenderConnection ~= nil then
			preRenderConnection:Disconnect()
			preRenderConnection = nil
		end
	end

	local function stop(key) -- 2 equivalent calls inferred from this helper
		local state = statesByItemView[key]
		if state ~= nil then
			statesByItemView[key] = nil
			count -= 1

			if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
				disconnect(state)
			else
				state.measurer.disconnect()
			end
			syncConnection() -- inferred equivalent call
		end
	end

	local function setState(state, state2) -- 2 equivalent calls inferred from this helper
		state.state = state2

		if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
			scheduleRead(state)
		else
			state.measurer.scheduleSettle()
		end
	end

	local function measure(itemView, instance, state)
		if flag then
			return
		end
		local state2 = statesByItemView[itemView]
		if state2 ~= nil and (instance == nil or state == nil or state2.host ~= instance) then
			stop(itemView) -- inferred equivalent call
			state2 = nil
		end
		if instance == nil or state == nil then
			return
		end
		if state2 ~= nil then
			if state2.paused then
				state2.paused = false
				flag2 = true
				setState(state2, state) -- inferred equivalent call
			elseif state2.state ~= state then
				setState(state2, state) -- inferred equivalent call
			end
			return
		end
		local state3 = {
			itemView = if FFlagViewRecyclerReact084 then itemView elseif FFlagViewRecyclerReact08 then itemView else nil,

			host = instance,
			state = state,
			paused = false,
			renderedAssignment = nil,
			sizeConnection = if FFlagViewRecyclerReact084 then nil elseif FFlagViewRecyclerReact08 then nil else nil,

			pendingReads = if FFlagViewRecyclerReact084 then {} elseif FFlagViewRecyclerReact08 then {} else nil,
			lastPublishedState = if FFlagViewRecyclerReact084 then nil elseif FFlagViewRecyclerReact08 then nil else nil,

			lastPublishedLength = if FFlagViewRecyclerReact084 then nil
				elseif FFlagViewRecyclerReact08 then nil
				else nil,

			measurer = if FFlagViewRecyclerReact084 then nil else nil,
		}

		if FFlagViewRecyclerReact084 then
			state3.sizeConnection = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				scheduleRead(state3)
			end)
		elseif FFlagViewRecyclerReact08 then
			state3.sizeConnection = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				scheduleRead(state3)
			end)
		else
			state3.measurer = Measurer.attach({
				instance = instance,
				axis = axis,
				getState = function()
					return if statesByItemView[itemView] == state3 and not state3.paused then state3.state else nil
				end,
				isRendered = function(): boolean
					return state3.state.assignment == state3.renderedAssignment
				end,
				onItemMeasured = function(state, length)
					measurementBatcher.add({
						itemView = itemView,
						state = state,
						length = length,
					})
				end,
			})
		end

		statesByItemView[itemView] = state3
		count += 1
		flag2 = true
		syncConnection() -- inferred equivalent call

		if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
			scheduleRead(state3)
		else
			state3.measurer.scheduleSettle()
		end
	end

	return {
		measure = measure,
		pause = function(itemView, host)
			local state = statesByItemView[itemView]
			if not flag and state ~= nil and state.host == host then
				state.paused = true
			else
				measure(itemView, host, nil)
			end
		end,
		setAxis = function(axis2)
			if axis2 == axis then
				return
			end
			axis = axis2
			local keys = {}
			for key in statesByItemView do
				table.insert(keys, key)
			end
			for _, key in keys do
				stop(key) -- inferred equivalent call
			end
		end,
		cancelPending = function()
			if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
				v = nil
			else
				measurementBatcher.cancelPending()
			end
		end,
		isPassConnected = function(): boolean
			return preRenderConnection ~= nil
		end,
		getPassReadCount = function()
			return count2
		end,
		getPendingReadCount = if FFlagViewRecyclerReact084 then function()
				local count = 0
				for _, state in statesByItemView do
					for _ in state.pendingReads do
						count += 1
					end
				end
				return count
			end
			elseif FFlagViewRecyclerReact08 then function()
				local count = 0
				for _, state in statesByItemView do
					for _ in state.pendingReads do
						count += 1
					end
				end
				return count
			end
			else nil,

		destroy = function()
			if flag then
				return
			end
			flag = true

			if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
				v = nil
			else
				measurementBatcher.destroy()
			end

			for _, state in statesByItemView do
				if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
					disconnect(state)
				else
					state.measurer.disconnect()
				end
			end

			table.clear(statesByItemView)
			count = 0
			syncConnection() -- inferred equivalent call
		end,
	}
end

return HostMeasurement