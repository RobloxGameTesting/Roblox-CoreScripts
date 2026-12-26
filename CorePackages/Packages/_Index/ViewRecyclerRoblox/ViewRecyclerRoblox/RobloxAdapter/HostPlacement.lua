local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact08
local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local AbsolutePlacement = require(ViewRecyclerRoblox.RobloxAdapter.AbsolutePlacement)
local CanvasItemPlacer = require(ViewRecyclerRoblox.RobloxAdapter.CanvasItemPlacer)
local HostMeasurement = require(ViewRecyclerRoblox.RobloxAdapter.HostMeasurement)
local HostPresentationPhase = require(ViewRecyclerRoblox.RobloxAdapter.HostPresentationPhase)
local ReparentableHost = require(ViewRecyclerRoblox.RobloxAdapter.ReparentableHost)
local StackPlacement = require(ViewRecyclerRoblox.RobloxAdapter.StackPlacement)

local VacantHosts = require(ViewRecyclerRoblox.RobloxAdapter.VacantHosts)

local HostPlacement = {}

local function zero(): number
	return 0
end

function HostPlacement.new(options)
	local v = {
		container = options.container,
		viewportContainer = options.viewportContainer,
		axis = options.axis,
		selfSizing = options.selfSizing,
		stackedSpacing = options.stackedSpacing,
	}
	local entries = {}
	local currentStackPlacement
	local v2
	local flag = false
	local count = 0
	local flag2 = false
	local getCanvasOriginOffset = options.getCanvasOriginOffset or zero

	local vacantHosts
	if FFlagViewRecyclerReact084 then
		vacantHosts = options.vacantHosts
	end
	local absolutePlacement = AbsolutePlacement.new(v.axis, v.selfSizing, getCanvasOriginOffset)

	local function commitStack() -- 2 equivalent calls inferred from this helper
		if currentStackPlacement ~= nil and not flag then
			currentStackPlacement.commit()
		end
	end

	local function isUnchanged()
		local currentStackPlacement2 = currentStackPlacement
		local flag = currentStackPlacement2 == nil or not currentStackPlacement2.takeChanged()
		for _, entry in entries do
			local host = entry.host
			if
				entry.measuring
				and host ~= nil
				and (currentStackPlacement2 == nil or not currentStackPlacement2.isStacked(host))
			then
				local absoluteSize = host.AbsoluteSize
				if entry.checkedSize ~= absoluteSize then
					entry.checkedSize = absoluteSize
					flag = false
				end
			end
		end
		return flag
	end

	local hostMeasurement = HostMeasurement.new({
		axis = v.axis,
		isUnchanged = isUnchanged,
		onItemMeasurements = options.onItemMeasurements,
	})

	local function stopMeasuring(p, state) -- 2 equivalent calls inferred from this helper
		state.checkedSize = nil
		if state.measuring then
			state.measuring = false
			hostMeasurement.measure(p, nil, nil)
		end
	end

	local leaveHost, isContainer, detachHost
	if FFlagViewRecyclerReact084 then
		function leaveHost(p, state)
			local host = state.host
			if host ~= nil then
				if currentStackPlacement ~= nil then
					currentStackPlacement.remove(host)
				end
				CanvasItemPlacer.release(host, state.placerState)
				absolutePlacement.remove(host)
				vacantHosts.leave(host)
				state.host = nil
			end
			stopMeasuring(p, state) -- inferred equivalent call
		end

		function isContainer(p)
			return p == v.container
				or p == v.viewportContainer
				or currentStackPlacement ~= nil and currentStackPlacement.isStackFrame(p)
		end
	else
		function detachHost(p, state)
			local host = state.host
			if host ~= nil then
				if currentStackPlacement ~= nil then
					currentStackPlacement.remove(host)
				end
				ReparentableHost.clearSelection(host)
				CanvasItemPlacer.detachForTransfer(host, state.placerState)
				absolutePlacement.remove(host)
				state.host = nil
			end
			stopMeasuring(p, state) -- inferred equivalent call
		end
	end

	local function getEntry(key) -- 1 equivalent call inferred from this helper
		local entry = entries[key]
		if entry == nil then
			entry = {
				placerState = CanvasItemPlacer.createState(),
				host = nil,
				physicalState = nil,
				presentedAssignment = nil,
				measuring = false,
				checkedSize = nil,
			}
			entries[key] = entry
			count += 1
		end
		return entry
	end

	local function reportPresentation(p, state, presentedAssignment) -- 3 equivalent calls inferred from this helper
		if state.presentedAssignment == presentedAssignment then
			return
		end
		state.presentedAssignment = presentedAssignment
		local onItemViewPresentationChanged = options.onItemViewPresentationChanged
		if onItemViewPresentationChanged ~= nil then
			onItemViewPresentationChanged(p, presentedAssignment)
		end
	end

	local function applyPhysical(p, entry)
		local physicalState = entry.physicalState
		if physicalState == nil then
			if FFlagViewRecyclerReact084 then
				leaveHost(p, entry)
			else
				detachHost(p, entry)
			end
			reportPresentation(p, entry) -- inferred equivalent call
			return
		end
		local state = physicalState.state
		local host = physicalState.host
		if entry.host ~= nil and entry.host ~= host then
			if FFlagViewRecyclerReact084 then
				leaveHost(p, entry)
			else
				detachHost(p, entry)
			end
		end

		local v3
		if FFlagViewRecyclerReact084 then
			v3 = state.viewportPlacement ~= nil
		elseif FFlagViewRecyclerReact08 then
			v3 = state.viewportPlacement ~= nil
		else
			v3 = state.viewportPlacement ~= nil and v.viewportContainer ~= nil
		end

		local container = if v3 then v.viewportContainer else v.container
		if container == nil then
			if FFlagViewRecyclerReact084 then
				leaveHost(p, entry)
			else
				detachHost(p, entry)
			end
			reportPresentation(p, entry) -- inferred equivalent call
			return
		end

		if FFlagViewRecyclerReact084 then
			vacantHosts.reclaim(host)
		end
		local currentStackPlacement2 = currentStackPlacement
		local place

		if currentStackPlacement2 ~= nil and not v3 and StackPlacement.isPlacedFromLayoutOffsets(state) then
			place = currentStackPlacement2.place(host, entry.placerState, state, physicalState.phase)
			absolutePlacement.remove(host)
		else
			if currentStackPlacement2 ~= nil then
				currentStackPlacement2.remove(host)
			end

			place = absolutePlacement.place(host, entry.placerState, container, state, not v3, physicalState.phase)
		end
		if not place then
			ReparentableHost.clearSelection(host)
		end
		entry.host = host
		local isPresented = physicalState.phase == HostPresentationPhase.Presented
		local selfSizing = v.selfSizing or state.pinnedPosition ~= nil
		local measuring = isPresented and selfSizing
		entry.measuring = measuring
		if selfSizing and not isPresented then
			hostMeasurement.pause(p, host)
		else
			hostMeasurement.measure(p, host, if measuring then state else nil)
		end
		reportPresentation(p, entry, if isPresented then state.assignment else nil) -- inferred equivalent call
	end

	local function syncStack()
		local container = v.container
		local stackedSpacing = v.stackedSpacing
		local currentStackPlacement2 = currentStackPlacement
		local flag = stackedSpacing ~= nil and container ~= nil
		if
			currentStackPlacement2 ~= nil
			and flag
			and currentStackPlacement2.matches(container, v.axis, stackedSpacing, v.selfSizing)
		then
			return
		end
		if currentStackPlacement2 ~= nil then
			for k, entry in entries do
				if entry.host ~= nil and currentStackPlacement2.isStacked(entry.host) then
					if FFlagViewRecyclerReact084 then
						leaveHost(k, entry)
					else
						detachHost(k, entry)
					end
				end
			end
			currentStackPlacement2.destroy()
			currentStackPlacement = nil
		end
		if flag then
			local stackPlacement = StackPlacement.new(
				container,
				v.axis,
				stackedSpacing,
				v.selfSizing
			)
			if v2 ~= nil then
				stackPlacement.setWindow(v2, getCanvasOriginOffset())
			end
			currentStackPlacement = stackPlacement
		end
	end

	local function releaseEntryIfVacant(key, entry) -- 1 equivalent call inferred from this helper
		if entry.physicalState == nil and entries[key] == entry then
			entries[key] = nil
			count -= 1
		end
	end

	syncStack()

	return {
		apply = function(p, physicalState)
			assert(not flag2, "HostPlacement: cannot apply physical state after destroy")
			local entry = getEntry(p) -- inferred equivalent call
			entry.physicalState = physicalState
			applyPhysical(p, entry)
			releaseEntryIfVacant(p, entry) -- inferred equivalent call
			commitStack() -- inferred equivalent call
		end,
		setConfiguration = function(configuration)
			if not flag2 then
				if
					FFlagViewRecyclerReact084
					and (
						configuration.container ~= v.container
						or configuration.viewportContainer ~= v.viewportContainer
					)
				then
					vacantHosts.evacuate(isContainer)
				end

				v = configuration
				hostMeasurement.setAxis(v.axis)
				absolutePlacement.setConfiguration(v.axis, v.selfSizing)
				syncStack()
				for k, entry in entries do
					applyPhysical(k, entry)
				end
				commitStack() -- inferred equivalent call
			end
		end,
		reposition = function()
			if flag2 then
				return
			end
			local canvasOriginOffset = getCanvasOriginOffset()
			absolutePlacement.setOriginOffset(canvasOriginOffset)
			if currentStackPlacement ~= nil then
				currentStackPlacement.setOriginOffset(canvasOriginOffset)
			end
		end,
		setMountedWindow = function(p, callback)
			if flag2 then
				callback()
				return
			end
			v2 = p
			local thisStackPlacement = currentStackPlacement
			if thisStackPlacement == nil then
				callback()
				return
			end
			thisStackPlacement.setWindow(p, getCanvasOriginOffset())
			flag = true
			local success, result = pcall(callback)
			flag = false
			if currentStackPlacement == thisStackPlacement then
				local staleHostSet = {}
				for _, staleHost in thisStackPlacement.getStaleHosts() do
					staleHostSet[staleHost] = true
				end
				for k, entry in entries do
					if entry.host ~= nil and staleHostSet[entry.host] then
						applyPhysical(k, entry)
					end
				end
				thisStackPlacement.commit()
			end
			if not success then
				error(result, 0)
			end
		end,
		cancelPendingMeasurements = function()
			hostMeasurement.cancelPending()
		end,
		hasDestroyedHost = if FFlagViewRecyclerReact084 then function(): boolean
				for _, entry in entries do
					if entry.host ~= nil and entry.host.Parent == nil then
						return true
					end
				end
				return false
			end
			elseif FFlagViewRecyclerReact08 then function(): boolean
				for _, entry in entries do
					if entry.host ~= nil and entry.host.Parent == nil then
						return true
					end
				end
				return false
			end
			else nil,

		getTrackedItemViewCount = function()
			return count
		end,
		isPrePaintPassConnected = function()
			return hostMeasurement.isPassConnected()
		end,
		getPrePaintReadCount = function()
			return hostMeasurement.getPassReadCount()
		end,
		destroy = function()
			if flag2 then
				return
			end
			flag2 = true
			hostMeasurement.destroy()
			for k, entry in entries do
				if FFlagViewRecyclerReact084 then
					leaveHost(k, entry)
				else
					detachHost(k, entry)
				end
			end

			if FFlagViewRecyclerReact084 then
				vacantHosts.evacuate(isContainer)
			end
			absolutePlacement.destroy()
			if currentStackPlacement ~= nil then
				currentStackPlacement.destroy()
				currentStackPlacement = nil
			end
			table.clear(entries)
			count = 0
		end,
	}
end

return HostPlacement