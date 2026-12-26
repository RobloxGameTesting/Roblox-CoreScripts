local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact08
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)

local Destination = require(script.Parent.Destination)
local ViewRecyclerRoblox = require(ViewRecyclerReact.Parent.ViewRecyclerRoblox)
local HostPresentationPhase = ViewRecyclerRoblox.HostPresentationPhase

local PlacementKind = require(script.Parent.PlacementKind)
local React = require(ViewRecyclerReact.Parent.React)
local RecyclableViewReadiness = require(ViewRecyclerReact.ReactAdapter.RecyclableViewReadiness)
local RecyclableViewRegistry = require(script.Parent.RecyclableViewRegistry)

local ReparentableHost
if not FFlagViewRecyclerReact084 then
	ReparentableHost = nil
	if not FFlagViewRecyclerReact08 then
		ReparentableHost = ViewRecyclerRoblox.ReparentableHost
	end
end
local Signals = require(ViewRecyclerReact.Parent.Signals)
local SignalsExperimental = require(ViewRecyclerReact.Parent.SignalsExperimental)
local SignalsScheduler = require(ViewRecyclerReact.Parent.SignalsScheduler)

if FFlagViewRecyclerReact084 then
	return function(id: number, p, p2, p3)
		local metadata = RecyclableViewRegistry.getMetadata(p)
		assert(metadata ~= nil, "RecyclableView: unknown Recyclable view type")
		local readiness = metadata.readiness
		local hideWhilePending = metadata.hideWhilePending
		local signal, fn = Signals.createSignal(p2)
		local signal2, fn2 = Signals.createSignal(nil)
		local signal3, fn3 = Signals.createSignal(p2)

		local signal4, fn4 = Signals.createSignal(p2 ~= nil)
		local binding, fn5 = React.createBinding(false)
		local v = if p2 == nil then 0 else 1
		local contentRevision, fn6

		if readiness == RecyclableViewReadiness.ReadyOnCommit then
			contentRevision, fn6 = Signals.createSignal(v)
		else
			contentRevision = function(_)
				return v
			end
			fn6 = function(_) end
		end

		local frame = Instance.new("Frame")
		frame.Name = `ListItemViewFrame{id}`
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Position = UDim2.new()
		frame.Size = UDim2.new()

		local destroyingConnection = frame.Destroying:Connect(function() end)

		local currentValue
		local v2

		local v3 = Destination.Kind.List
		local isReadyOnAssignment = true
		local lastContentMounted = false
		local v4
		local v5
		local isHostDestroyed = false
		local flag = false

		local v6

		local function detachState(p) -- 2 equivalent calls inferred from this helper
			if p ~= nil then
				local destination = p.destination
				Destination.behaviors[destination.kind].detach(v6, frame, destination)
			end
		end

		local function resolvePhase() -- 1 equivalent call inferred from this helper
			if v2 == nil then
				return HostPresentationPhase.Hidden
			end
			if not lastContentMounted then
				return HostPresentationPhase.Hidden
			end
			if readiness == RecyclableViewReadiness.ReadyOnAssignment or isReadyOnAssignment then
				return HostPresentationPhase.Presented
			end
			return if hideWhilePending then HostPresentationPhase.Hidden else HostPresentationPhase.Pending
		end

		local function publish(p, p4) -- 2 equivalent calls inferred from this helper
			local destination = p.destination
			Destination.behaviors[destination.kind].present(v6, frame, destination, p4)
			v4 = p
			v5 = p4
		end

		local function fn7()
			flag = false
			local v = v2
			if v == nil or isHostDestroyed then
				return
			end
			local phase = resolvePhase() -- inferred equivalent call
			if v4 == v and v5 == phase then
				return
			end
			publish(v, phase) -- inferred equivalent call
		end

		local function requestPublication() -- 2 equivalent calls inferred from this helper
			if not flag then
				flag = true
				SignalsScheduler.schedule(fn7)
			end
		end

		local function bindHost(p)
			assert(not isHostDestroyed, "RecyclableView: cannot bind a destroyed host")
			assert(currentValue == nil, "RecyclableView: host is already bound")
			currentValue = p
			local flag = true
			return function()
				if flag and currentValue == p then
					flag = false
					currentValue = nil
				end
			end
		end

		local function itemSignal(p)
			local result = signal3(p)
			assert(result ~= nil, "RecyclableView: item read before first Assignment")
			return Destination.behaviors[v3].readItem(result.value, p)
		end

		local function itemKeySignal(p)
			local result = signal3(p)
			assert(result ~= nil, "RecyclableView: item key read before first Assignment")
			return result.key
		end

		local function sameDestinationOwner(destination, destination2) -- 1 equivalent call inferred from this helper
			return destination.kind == destination2.kind
				and Destination.behaviors[destination.kind].sameOwner(destination, destination2)
		end

		local function transition(data)
			if isHostDestroyed then
				assert(data == nil, "RecyclableView: cannot transition an occupied state after destroy")
				return
			end
			local v7 = v2
			local assignment = if v7 ~= nil then v7.assignment else nil
			local assignment2 = if data ~= nil then data.assignment else nil
			local destination = if v7 ~= nil then v7.destination else nil
			local destination2 = if data ~= nil then data.destination else nil
			local flag = destination ~= nil
				and (destination2 == nil or not sameDestinationOwner(destination, destination2)) -- inferred equivalent call
			if flag then
				detachState(v7) -- inferred equivalent call
				v4 = nil
				v5 = nil
			end
			if assignment ~= nil and assignment ~= assignment2 then
				local currentValue2 = currentValue
				if currentValue2 ~= nil then
					currentValue2.clearSelection()
				end
			end
			v2 = data
			if destination2 ~= nil then
				Destination.behaviors[destination2.kind].attach(frame, destination2)
			end

			if data ~= nil and v4 == nil then
				publish(data, HostPresentationPhase.Hidden) -- inferred equivalent call
			end
			local kind = if data ~= nil then data.destination.kind else nil
			local flag2 = assignment2 ~= nil and (assignment ~= assignment2 or v3 ~= kind)
			local flag3 = readiness == RecyclableViewReadiness.ReadyOnCommit
				and assignment2 ~= nil
				and (assignment ~= assignment2 or not isReadyOnAssignment)
			if flag3 then
				v += 1
			end
			isReadyOnAssignment = assignment2 ~= nil
				and (readiness == RecyclableViewReadiness.ReadyOnAssignment or not flag3 and isReadyOnAssignment)

			SignalsExperimental.batch(function()
				if flag2 then
					v3 = kind
					fn3(assignment2)
					if not signal4(false) then
						fn4(true)
					end
				end
				if flag3 then
					fn6(v)
				end
				fn2(if data ~= nil then data.index else nil)
				fn(assignment2)
				if readiness == RecyclableViewReadiness.ReadyOnCommit and (assignment2 == nil or flag3) then
					fn5(assignment2 ~= nil)
				end
				if data ~= nil then
					requestPublication() -- inferred equivalent call
				end
			end)
		end

		local function commitContent(p: number): boolean
			if not isHostDestroyed and readiness == RecyclableViewReadiness.ReadyOnCommit and v2 ~= nil and p == v then
				isReadyOnAssignment = true
				SignalsExperimental.batch(function()
					fn5(false)
					requestPublication() -- inferred equivalent call
				end)
				return true
			end
			return false
		end

		local function setContentMounted(contentMounted: boolean)
			if isHostDestroyed or lastContentMounted == contentMounted then
				return
			end
			lastContentMounted = contentMounted
			if contentMounted and v2 ~= nil then
				SignalsExperimental.batch(requestPublication)
			end
		end

		v6 = {
			id = id,
			viewType = p,
			itemViewType = p,
			signal = signal,
			indexSignal = signal2,
			itemSignal = itemSignal,
			itemKeySignal = itemKeySignal,
			hasItem = signal4,
			transition = transition,
			pending = binding,
			contentRevision = contentRevision,
			commitContent = commitContent,
			setContentMounted = setContentMounted,
			isReadyOnAssignment = function()
				return not isHostDestroyed
					and lastContentMounted
					and readiness == RecyclableViewReadiness.ReadyOnAssignment
			end,
			compositionPlacement = function(_)
				return p3
			end,
			portalFrame = function(_): Instance?
				return if isHostDestroyed then nil else frame
			end,
			bindHost = bindHost,
			isHostDestroyed = function()
				return isHostDestroyed or not destroyingConnection.Connected
			end,
			destroy = function()
				if isHostDestroyed then
					return
				end
				isHostDestroyed = true
				detachState(v2) -- inferred equivalent call
				v2 = nil
				currentValue = nil
				fn5(false)
				destroyingConnection:Disconnect()
				frame.Parent = nil
				frame:Destroy()
			end,
		}
		return v6
	end
elseif FFlagViewRecyclerReact08 then
	return function(id: number, p, p2, p3)
		local metadata = RecyclableViewRegistry.getMetadata(p)
		assert(metadata ~= nil, "RecyclableView: unknown Recyclable view type")
		local readiness = metadata.readiness
		local hideWhilePending = metadata.hideWhilePending
		local signal, fn = Signals.createSignal(p2)
		local signal2, fn2 = Signals.createSignal(nil)
		local signal3, fn3 = Signals.createSignal(p2)

		local signal4, fn4 = Signals.createSignal(p2 ~= nil)
		local binding, fn5 = React.createBinding(false)
		local v = if p2 == nil then 0 else 1
		local contentRevision, fn6

		if readiness == RecyclableViewReadiness.ReadyOnCommit then
			contentRevision, fn6 = Signals.createSignal(v)
		else
			contentRevision = function(_)
				return v
			end
			fn6 = function(_) end
		end

		local frame = Instance.new("Frame")
		frame.Name = `ListItemViewFrame{id}`
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Position = UDim2.new()
		frame.Size = UDim2.new()

		local destroyingConnection = frame.Destroying:Connect(function() end)

		local currentValue
		local v2

		local v3 = Destination.Kind.List
		local isReadyOnAssignment = true
		local lastContentMounted = false
		local v4
		local v5
		local isHostDestroyed = false
		local flag = false

		local v6

		local function detachState(p) -- 2 equivalent calls inferred from this helper
			if p ~= nil then
				local destination = p.destination
				Destination.behaviors[destination.kind].detach(v6, frame, destination)
			end
		end

		local function resolvePhase() -- 1 equivalent call inferred from this helper
			if v2 == nil then
				return HostPresentationPhase.Hidden
			end
			if not lastContentMounted then
				return HostPresentationPhase.Hidden
			end
			if readiness == RecyclableViewReadiness.ReadyOnAssignment or isReadyOnAssignment then
				return HostPresentationPhase.Presented
			end
			return if hideWhilePending then HostPresentationPhase.Hidden else HostPresentationPhase.Pending
		end

		local function publish(p, p4) -- 2 equivalent calls inferred from this helper
			local destination = p.destination
			Destination.behaviors[destination.kind].present(v6, frame, destination, p4)
			v4 = p
			v5 = p4
		end

		local function fn7()
			flag = false
			local v = v2
			if v == nil or isHostDestroyed then
				return
			end
			local phase = resolvePhase() -- inferred equivalent call
			if v4 == v and v5 == phase then
				return
			end
			publish(v, phase) -- inferred equivalent call
		end

		local function requestPublication() -- 2 equivalent calls inferred from this helper
			if not flag then
				flag = true
				SignalsScheduler.schedule(fn7)
			end
		end

		local function bindHost(p)
			assert(not isHostDestroyed, "RecyclableView: cannot bind a destroyed host")
			assert(currentValue == nil, "RecyclableView: host is already bound")
			currentValue = p
			local flag = true
			return function()
				if flag and currentValue == p then
					flag = false
					currentValue = nil
				end
			end
		end

		local function itemSignal(p)
			local result = signal3(p)
			assert(result ~= nil, "RecyclableView: item read before first Assignment")
			return Destination.behaviors[v3].readItem(result.value, p)
		end

		local function itemKeySignal(p)
			local result = signal3(p)
			assert(result ~= nil, "RecyclableView: item key read before first Assignment")
			return result.key
		end

		local function sameDestinationOwner(destination, destination2) -- 1 equivalent call inferred from this helper
			return destination.kind == destination2.kind
				and Destination.behaviors[destination.kind].sameOwner(destination, destination2)
		end

		local function transition(data)
			if isHostDestroyed then
				assert(data == nil, "RecyclableView: cannot transition an occupied state after destroy")
				return
			end
			local v7 = v2
			local assignment = if v7 ~= nil then v7.assignment else nil
			local assignment2 = if data ~= nil then data.assignment else nil
			local destination = if v7 ~= nil then v7.destination else nil
			local destination2 = if data ~= nil then data.destination else nil
			local flag = destination ~= nil
				and (destination2 == nil or not sameDestinationOwner(destination, destination2)) -- inferred equivalent call
			if flag then
				detachState(v7) -- inferred equivalent call
				v4 = nil
				v5 = nil
			end
			if assignment ~= nil and assignment ~= assignment2 then
				local currentValue2 = currentValue
				if currentValue2 ~= nil then
					currentValue2.clearSelection()
				end
			end
			v2 = data
			if destination2 ~= nil then
				Destination.behaviors[destination2.kind].attach(frame, destination2)
			end

			if data ~= nil and v4 == nil then
				publish(data, HostPresentationPhase.Hidden) -- inferred equivalent call
			end
			local kind = if data ~= nil then data.destination.kind else nil
			local flag2 = assignment2 ~= nil and (assignment ~= assignment2 or v3 ~= kind)
			local flag3 = readiness == RecyclableViewReadiness.ReadyOnCommit
				and assignment2 ~= nil
				and (assignment ~= assignment2 or not isReadyOnAssignment)
			if flag3 then
				v += 1
			end
			isReadyOnAssignment = assignment2 ~= nil
				and (readiness == RecyclableViewReadiness.ReadyOnAssignment or not flag3 and isReadyOnAssignment)

			SignalsExperimental.batch(function()
				if flag2 then
					v3 = kind
					fn3(assignment2)
					if not signal4(false) then
						fn4(true)
					end
				end
				if flag3 then
					fn6(v)
				end
				fn2(if data ~= nil then data.index else nil)
				fn(assignment2)

				if readiness == RecyclableViewReadiness.ReadyOnCommit and (assignment2 == nil or flag3) then
					fn5(assignment2 ~= nil)
				end
				if data ~= nil then
					requestPublication() -- inferred equivalent call
				end
			end)
		end

		local function commitContent(p: number): boolean
			if not isHostDestroyed and readiness == RecyclableViewReadiness.ReadyOnCommit and v2 ~= nil and p == v then
				isReadyOnAssignment = true
				SignalsExperimental.batch(function()
					fn5(false)
					requestPublication() -- inferred equivalent call
				end)
				return true
			end
			return false
		end

		local function setContentMounted(contentMounted: boolean)
			if isHostDestroyed or lastContentMounted == contentMounted then
				return
			end
			lastContentMounted = contentMounted
			if contentMounted and v2 ~= nil then
				SignalsExperimental.batch(requestPublication)
			end
		end

		v6 = {
			id = id,
			viewType = p,
			itemViewType = p,
			signal = signal,
			indexSignal = signal2,
			itemSignal = itemSignal,
			itemKeySignal = itemKeySignal,
			hasItem = signal4,
			transition = transition,
			pending = binding,
			contentRevision = contentRevision,
			commitContent = commitContent,
			setContentMounted = setContentMounted,
			compositionPlacement = function(_)
				return p3
			end,
			portalFrame = function(_): Instance?
				return if isHostDestroyed then nil else frame
			end,
			bindHost = bindHost,
			isHostDestroyed = function()
				return isHostDestroyed or not destroyingConnection.Connected
			end,
			destroy = function()
				if isHostDestroyed then
					return
				end
				isHostDestroyed = true
				detachState(v2) -- inferred equivalent call
				v2 = nil
				currentValue = nil
				fn5(false)
				destroyingConnection:Disconnect()
				frame.Parent = nil
				frame:Destroy()
			end,
		}
		return v6
	end
end
return function(id: number, p, p2, p3, flag: boolean?)
	local metadata = RecyclableViewRegistry.getMetadata(p)
	assert(metadata ~= nil, "RecyclableView: unknown Recyclable view type")
	local readiness = p3 or metadata.readiness
	local hideWhilePending = if flag == nil then metadata.hideWhilePending else flag

	local signal, fn = Signals.createSignal(p2)
	local signal2, fn2 = Signals.createSignal(nil)
	local signal3, fn3 = Signals.createSignal(p2)

	local signal4, fn4 = Signals.createSignal(p2 ~= nil)
	local signal5, fn5 = Signals.createSignal(nil)
	local binding, fn6 = React.createBinding(false)
	local v = if p2 == nil then 0 else 1
	local contentRevision, fn7

	if readiness == RecyclableViewReadiness.ReadyOnCommit then
		contentRevision, fn7 = Signals.createSignal(v)
	else
		contentRevision = function(_)
			return v
		end
		fn7 = function(_) end
	end

	local frame = Instance.new("Frame")
	frame.Name = `ListItemViewFrame{id}`
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Position = UDim2.new()
	frame.Size = UDim2.new()

	local currentValue
	local v2
	local currentKind
	local isReadyOnAssignment = true
	local lastContentMounted = false
	local v3
	local currentPhase
	local flag2 = false
	local flag3 = false

	local function resetCompositionHost() -- 1 equivalent call inferred from this helper
		ReparentableHost.detach(frame)
		frame.AnchorPoint = Vector2.zero
		frame.Position = UDim2.new()
		frame.Size = UDim2.new()
		frame.AutomaticSize = Enum.AutomaticSize.None
	end

	local function detachState(p) -- 2 equivalent calls inferred from this helper
		if p == nil then
			return
		end
		local destination = p.destination
		if destination.kind == PlacementKind.List then
			destination.sink.apply(nil)
		else
			resetCompositionHost() -- inferred equivalent call
		end
	end

	local function resolvePhase() -- 1 equivalent call inferred from this helper
		if v2 == nil then
			return HostPresentationPhase.Hidden
		end
		if not lastContentMounted then
			return HostPresentationPhase.Hidden
		end
		if readiness == RecyclableViewReadiness.ReadyOnAssignment or isReadyOnAssignment then
			return HostPresentationPhase.Presented
		end
		return if hideWhilePending then HostPresentationPhase.Hidden else HostPresentationPhase.Pending
	end

	local function publish(p, phase)
		local destination = p.destination
		if destination.kind == PlacementKind.List then
			destination.sink.apply({
				host = frame,
				phase = phase,
				state = destination.state,
			})
		else
			if frame.Parent ~= destination.placeholder or frame.AutomaticSize ~= destination.automaticSize then
				ReparentableHost.place(frame, destination)
			end
			frame.Visible = phase ~= HostPresentationPhase.Hidden
		end
		v3 = p
		currentPhase = phase
	end

	local function fn8()
		flag3 = false
		local v = v2
		if v == nil or flag2 then
			return
		end
		local phase = resolvePhase() -- inferred equivalent call
		if v3 == v and currentPhase == phase then
			return
		end
		publish(v, phase)
	end

	local function requestPublication() -- 2 equivalent calls inferred from this helper
		if not flag3 then
			flag3 = true
			SignalsScheduler.schedule(fn8)
		end
	end

	local function bindHost(p)
		assert(not flag2, "RecyclableView: cannot bind a destroyed host")
		assert(currentValue == nil, "RecyclableView: host is already bound")
		currentValue = p
		local flag = true
		return function()
			if flag and currentValue == p then
				flag = false
				currentValue = nil
			end
		end
	end

	local function itemSignal(p)
		local result = signal3(p)
		assert(result ~= nil, "RecyclableView: item read before first Assignment")
		if currentKind == PlacementKind.Composition then
			return (result.value(p))
		end
		return result.value
	end

	local function itemKeySignal(p)
		local result = signal3(p)
		assert(result ~= nil, "RecyclableView: item key read before first Assignment")
		return result.key
	end

	local function transition(data)
		if flag2 then
			assert(data == nil, "RecyclableView: cannot transition an occupied state after destroy")
			return
		end
		local v4 = v2
		local assignment = if v4 ~= nil then v4.assignment else nil
		local assignment2 = if data ~= nil then data.assignment else nil
		local destination = if v4 ~= nil then v4.destination else nil
		local destination2 = if data ~= nil then data.destination else nil
		local flag = destination ~= nil
			and (
				destination2 == nil
				or destination.kind ~= destination2.kind
				or destination.kind == PlacementKind.List and destination.sink ~= destination2.sink
				or destination.kind == PlacementKind.Composition and destination.placementId ~= destination2.placementId
			)

		if flag then
			detachState(v4) -- inferred equivalent call
			v3 = nil
			currentPhase = nil
		end
		if assignment ~= nil and assignment ~= assignment2 then
			local currentValue2 = currentValue
			if currentValue2 ~= nil then
				currentValue2.clearSelection()
			end
		end
		v2 = data

		if data ~= nil and v3 == nil then
			publish(data, HostPresentationPhase.Hidden)
		end
		local kind = if data ~= nil then data.destination.kind else nil
		local flag4 = assignment2 ~= nil and (assignment ~= assignment2 or currentKind ~= kind)
		local flag5 = readiness == RecyclableViewReadiness.ReadyOnCommit
			and assignment2 ~= nil
			and (assignment ~= assignment2 or not isReadyOnAssignment)
		if flag5 then
			v += 1
		end
		isReadyOnAssignment = assignment2 ~= nil
			and (readiness == RecyclableViewReadiness.ReadyOnAssignment or not flag5 and isReadyOnAssignment)

		SignalsExperimental.batch(function()
			if flag4 then
				currentKind = kind
				fn3(assignment2)
				if not signal4(false) then
					fn4(true)
				end
			end
			if flag5 then
				fn7(v)
			end
			fn2(if data ~= nil then data.index else nil)
			fn(assignment2)
			fn5(if data ~= nil then data.destination.compositionPlacement else nil)

			if readiness == RecyclableViewReadiness.ReadyOnCommit and (assignment2 == nil or flag5) then
				fn6(assignment2 ~= nil)
			end
			if data ~= nil then
				requestPublication() -- inferred equivalent call
			end
		end)
	end

	local function commitContent(p: number): boolean
		if not flag2 and readiness == RecyclableViewReadiness.ReadyOnCommit and v2 ~= nil and p == v then
			isReadyOnAssignment = true
			SignalsExperimental.batch(function()
				fn6(false)
				requestPublication() -- inferred equivalent call
			end)
			return true
		end
		return false
	end

	local function setContentMounted(contentMounted: boolean)
		if flag2 or lastContentMounted == contentMounted then
			return
		end
		lastContentMounted = contentMounted
		if contentMounted and v2 ~= nil then
			SignalsExperimental.batch(requestPublication)
		end
	end

	return {
		id = id,
		viewType = p,
		itemViewType = p,
		signal = signal,
		indexSignal = signal2,
		itemSignal = itemSignal,
		itemKeySignal = itemKeySignal,
		hasItem = signal4,
		transition = transition,
		pending = binding,
		contentRevision = contentRevision,
		commitContent = commitContent,
		setContentMounted = setContentMounted,
		readiness = readiness,
		hideWhilePending = hideWhilePending,
		compositionPlacement = signal5,
		portalFrame = function(_): Instance?
			return if flag2 then nil else frame
		end,
		bindHost = bindHost,
		clearSelection = function()
			local currentValue2 = currentValue
			if currentValue2 ~= nil then
				currentValue2.clearSelection()
			end
		end,
		detachFromPlaceholder = function(p)
			local currentValue2 = currentValue
			if currentValue2 ~= nil then
				currentValue2.detachFromPlaceholder(p)
			end
		end,
		destroy = function()
			if flag2 then
				return
			end
			flag2 = true
			detachState(v2) -- inferred equivalent call
			v2 = nil
			currentValue = nil
			fn6(false)
			frame.Parent = nil
			frame:Destroy()
		end,
	}
end