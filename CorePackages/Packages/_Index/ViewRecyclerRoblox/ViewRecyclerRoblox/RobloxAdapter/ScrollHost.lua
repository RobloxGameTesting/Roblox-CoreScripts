local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact08
local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ScrollHostLifecyclePhase = require(ViewRecyclerRoblox.RobloxAdapter.ScrollHostLifecyclePhase)
local axisMap = require(ViewRecyclerRoblox.RobloxAdapter.axisMap)

local ScrollHost = {}

local function normalizeScrollOffset(value: number, viewportLength: number, contentLength: number): number -- 1 equivalent call inferred from this helper
	return math.clamp(value, 0, math.max(0, contentLength - viewportLength))
end

function ScrollHost.new(data)
	local getCurrent = data.getCurrent
	local configuration = data.getConfiguration()
	local axis = configuration.axis
	local v = ScrollHostLifecyclePhase.Disconnected
	local count = 0
	local lastScrollingFrame

	local canvasSize

	if FFlagViewRecyclerReact084 then
		canvasSize = nil
	else
		canvasSize = nil
		if FFlagViewRecyclerReact08 then
			canvasSize = nil
		end
	end
	local connections = {}
	local count2 = 0
	local scrollOffset
	local v2

	local scrollOffset2
	if FFlagViewRecyclerReact084 then
		scrollOffset2 = nil
	end
	local lastValue
	local canvasOriginOffset = 0
	local count3 = 0
	local heartbeatConnection
	local set = {}
	local flag = false
	local count4 = 0
	local heartbeatConnection2
	local lastInstance
	local configurationAxis
	local v3

	local viewportLength, heartbeatConnection3
	if FFlagViewRecyclerReact084 then
		viewportLength = nil

		heartbeatConnection3 = nil
	end

	local function sampleConfiguration() -- 8 equivalent calls inferred from this helper
		configuration = data.getConfiguration()
		return configuration
	end

	local function resolveInstance(value) -- 5 equivalent calls inferred from this helper
		return value or data.getInstance()
	end

	local function getViewportState(p)
		local instance = resolveInstance(p) -- inferred equivalent call
		if instance == nil then
			return nil
		end
		local axis = configuration.axis
		return {
			scrollOffset = axisMap.mainOf(instance.CanvasPosition, axis),
			viewportLength = axisMap.mainOf(instance.AbsoluteWindowSize, axis),
			crossAxisLength = axisMap.crossOf(instance.AbsoluteWindowSize, axis),
		}
	end

	local function setHostScrollOffset(hostScrollOffset: number): boolean
		local instance = resolveInstance() -- inferred equivalent call
		if instance == nil then
			return false
		end
		local canvasPosition = instance.CanvasPosition
		if configuration.axis == ViewRecycler.Axis.X then
			instance.CanvasPosition = Vector2.new(hostScrollOffset, canvasPosition.Y)
		else
			instance.CanvasPosition = Vector2.new(canvasPosition.X, hostScrollOffset)
		end
		return true
	end

	local function observeHostOffset(kind, offset: number) -- 2 equivalent calls inferred from this helper
		data.observeScrollOffset({
			kind = kind,
			offset = offset,
		})
	end

	local function getLogicalScrollOffset(p) -- 4 equivalent calls inferred from this helper
		return normalizeScrollOffset(p.scrollOffset - canvasOriginOffset, p.viewportLength, getCurrent().contentLength) -- inferred equivalent call
	end

	local function notifyLogicalScrollOffset(p: number) -- 4 equivalent calls inferred from this helper
		local onScrollOffsetChanged = configuration.onScrollOffsetChanged
		if onScrollOffsetChanged ~= nil and p ~= lastValue then
			onScrollOffsetChanged(p)
			lastValue = p
		end
	end

	local function setCanvasOriginOffset(p: number, canvasOriginOffset2: boolean?) -- 2 equivalent calls inferred from this helper
		if canvasOriginOffset == p then
			return
		end
		canvasOriginOffset = p
		local onCanvasOriginMoved = data.onCanvasOriginMoved
		if onCanvasOriginMoved ~= nil and canvasOriginOffset2 ~= false then
			onCanvasOriginMoved()
		end
	end

	local function reportHostWrite(p) -- 5 equivalent calls inferred from this helper
		local logicalScrollOffset = getLogicalScrollOffset(p) -- inferred equivalent call
		observeHostOffset(ViewRecycler.ScrollObservationKind.Programmatic, logicalScrollOffset) -- inferred equivalent call

		scrollOffset = p.scrollOffset
		v2 = logicalScrollOffset

		if FFlagViewRecyclerReact084 then
			scrollOffset2 = p.scrollOffset
			notifyLogicalScrollOffset(logicalScrollOffset) -- inferred equivalent call
		end
	end

	local function publishCanvas(): number
		local clamped = math.max(0, getCurrent().contentLength + canvasOriginOffset)
		local instance = data.getInstance()
		if instance ~= nil then
			local v4 = if lastInstance == instance and configurationAxis == configuration.axis then v3 else nil

			if v4 == clamped then
				return clamped
			elseif v ~= ScrollHostLifecyclePhase.Synchronized or v4 == nil then
				instance.CanvasSize = axisMap.canvasSizeFor(clamped, configuration.axis)
			elseif clamped >= v4 then
				count2 += 1
				instance.CanvasSize = axisMap.canvasSizeFor(clamped, configuration.axis)
				count2 -= 1
			else
				local viewportState = getViewportState(instance)
				count2 += 1
				instance.CanvasSize = axisMap.canvasSizeFor(clamped, configuration.axis)
				if viewportState ~= nil then
					local scrollOffset = math.clamp(
						viewportState.scrollOffset,
						0,
						math.max(0, clamped - viewportState.viewportLength)
					)
					if scrollOffset ~= viewportState.scrollOffset then
						setHostScrollOffset(scrollOffset)
						reportHostWrite({ -- inferred equivalent call
							scrollOffset = scrollOffset,
							viewportLength = viewportState.viewportLength,
							crossAxisLength = viewportState.crossAxisLength,
						})
					end
				end
				count2 -= 1
			end
			lastInstance = instance
			configurationAxis = configuration.axis
			v3 = clamped
		end
		return clamped
	end

	local publishViewportSize
	if FFlagViewRecyclerReact084 then
		function publishViewportSize(viewportState)
			viewportLength = viewportState.viewportLength
			data.setViewportSize(viewportState.viewportLength, viewportState.crossAxisLength)
		end
	end

	local function applyProgrammaticScrollOffset(hostScrollOffset: number)
		if v ~= ScrollHostLifecyclePhase.Synchronized then
			return
		end
		assert(
			hostScrollOffset == hostScrollOffset and hostScrollOffset ~= math.huge and hostScrollOffset ~= -math.huge,
			"ScrollHost: invalid offset"
		)
		count2 += 1
		setHostScrollOffset(hostScrollOffset)
		local instance = resolveInstance() -- inferred equivalent call
		local viewportState = getViewportState(instance)

		if viewportState ~= nil then
			reportHostWrite(viewportState) -- inferred equivalent call
		end
		count2 -= 1
	end

	local function stopIdleObservation() -- 3 equivalent calls inferred from this helper
		if heartbeatConnection ~= nil then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
		count3 = 0
	end

	local function stopRecentHostScroll() -- 2 equivalent calls inferred from this helper
		flag = false
		if heartbeatConnection2 ~= nil then
			heartbeatConnection2:Disconnect()
			heartbeatConnection2 = nil
		end
	end

	local syncAnimationClock, stopAnimation
	if FFlagViewRecyclerReact084 then
		local function stopAnimationClock()
			if heartbeatConnection3 ~= nil then
				heartbeatConnection3:Disconnect()
				heartbeatConnection3 = nil
			end
		end

		function syncAnimationClock(data2)
			if data2.animatedScrollTarget == nil or v ~= ScrollHostLifecyclePhase.Synchronized then
				stopAnimationClock()
			elseif heartbeatConnection3 == nil then
				heartbeatConnection3 = RunService.Heartbeat:Connect(function(dt)
					data.stepAnimatedScroll(dt)
				end)
			end
		end

		function stopAnimation()
			if heartbeatConnection3 ~= nil then
				data.stopAnimatedScroll()
			end
		end
	end

	local function markRecentHostScroll() -- 1 equivalent call inferred from this helper
		flag = true
		count4 = 0
		if heartbeatConnection2 == nil then
			heartbeatConnection2 = RunService.Heartbeat:Connect(function()
				count4 += 1
				if count4 >= 2 then
					stopRecentHostScroll() -- inferred equivalent call
				end
			end)
		end
	end

	local function getScrollVelocity(object) -- 1 equivalent call inferred from this helper
		return axisMap.mainOf(object:GetScrollVelocity(), configuration.axis)
	end

	local function isHostScrolling() -- 2 equivalent calls inferred from this helper
		if next(set) ~= nil then
			return true
		end
		local instance = resolveInstance() -- inferred equivalent call
		if instance == nil then
			return false
		end
		if math.abs(getScrollVelocity(instance)) >= 0.5 then -- inferred equivalent call
			return true
		end
		return flag
	end

	local function isAtLeadingScrollBoundary(): boolean -- 1 equivalent call inferred from this helper
		local instance = resolveInstance() -- inferred equivalent call
		return instance ~= nil and axisMap.mainOf(instance.CanvasPosition, configuration.axis) <= 0.5
	end

	local function settleCanvasOriginOffset(p: number?)
		if canvasOriginOffset == 0 then
			stopIdleObservation() -- inferred equivalent call
			return
		end
		local viewportState = getViewportState(nil)
		if viewportState == nil then
			return
		end

		local hostScrollOffset = p or getLogicalScrollOffset(viewportState) -- inferred equivalent call
		local flag = canvasOriginOffset > 0
		setCanvasOriginOffset(0) -- inferred equivalent call

		if flag then
			applyProgrammaticScrollOffset(hostScrollOffset)
			publishCanvas()
		else
			publishCanvas()
			applyProgrammaticScrollOffset(hostScrollOffset)
		end
		notifyLogicalScrollOffset(hostScrollOffset) -- inferred equivalent call
		stopIdleObservation() -- inferred equivalent call
	end

	local function observeUntilIdle() -- 1 equivalent call inferred from this helper
		if heartbeatConnection ~= nil or canvasOriginOffset == 0 then
			return
		end
		heartbeatConnection = RunService.Heartbeat:Connect(function()
			if isHostScrolling() then -- inferred equivalent call
				count3 = 0
				return
			end
			count3 += 1
			if count3 >= 2 then
				settleCanvasOriginOffset(nil)
			end
		end)
	end

	local function disconnectHost()
		if FFlagViewRecyclerReact084 then
			stopAnimation()
		end
		stopIdleObservation() -- inferred equivalent call
		stopRecentHostScroll() -- inferred equivalent call

		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		table.clear(set)
		local currentScrollingFrame, canvasSize2

		if FFlagViewRecyclerReact084 then
			currentScrollingFrame = lastScrollingFrame
			canvasSize2 = canvasSize
		else
			currentScrollingFrame = nil
			canvasSize2 = nil
		end
		if if FFlagViewRecyclerReact084 then currentScrollingFrame ~= nil and canvasSize2 ~= nil else FFlagViewRecyclerReact08 then
			if FFlagViewRecyclerReact084 then
				currentScrollingFrame.CanvasSize = canvasSize2
			else
				local currentScrollingFrame2 = lastScrollingFrame
				local canvasSize3 = canvasSize
				if currentScrollingFrame2 ~= nil and canvasSize3 ~= nil then
					currentScrollingFrame2.CanvasSize = canvasSize3
				end
				canvasSize = nil
			end
		end

		if FFlagViewRecyclerReact084 then
			canvasSize = nil
		end
		lastScrollingFrame = nil
		lastInstance = nil
		configurationAxis = nil
		v3 = nil

		if FFlagViewRecyclerReact084 then
			viewportLength = nil
		end
		scrollOffset = nil
		v2 = nil

		if FFlagViewRecyclerReact084 then
			scrollOffset2 = nil
		end
		lastValue = nil
		setCanvasOriginOffset(0) -- inferred equivalent call
	end

	local function synchronizeViewport(p)
		if v ~= ScrollHostLifecyclePhase.Synchronized then
			return
		end
		local viewportState = getViewportState(p)
		if viewportState == nil then
			return
		end

		if FFlagViewRecyclerReact084 then
			publishViewportSize(viewportState)
		else
			data.setViewportSize(viewportState.viewportLength, viewportState.crossAxisLength)

			local viewportState2
			if not FFlagViewRecyclerReact08 then
				viewportState2 = getViewportState(p)
			end

			if if FFlagViewRecyclerReact08 then count2 == 0 else viewportState2 ~= nil then
				if FFlagViewRecyclerReact08 then
					local viewportState3 = getViewportState(p)
					if viewportState3 ~= nil then
						viewportState = viewportState3
					end
					reportHostWrite(viewportState) -- inferred equivalent call
				else
					viewportState = viewportState2
				end
			end
		end

		if if FFlagViewRecyclerReact084 then count2 == 0 else not FFlagViewRecyclerReact08 then
			if FFlagViewRecyclerReact084 then
				local viewportState2 = getViewportState(p)
				if viewportState2 ~= nil then
					viewportState = viewportState2
				end
			end
			reportHostWrite(viewportState) -- inferred equivalent call
		end
		local onViewportChanged = configuration.onViewportChanged
		if onViewportChanged ~= nil then
			onViewportChanged(p.AbsoluteWindowSize)
		end
	end

	local function synchronizeScrollOffset(scrollingFrame, flag: boolean?)
		if v ~= ScrollHostLifecyclePhase.Synchronized then
			return
		end
		local viewportState = getViewportState(scrollingFrame)
		if viewportState == nil then
			return
		end
		local logicalScrollOffset = getLogicalScrollOffset(viewportState) -- inferred equivalent call
		if FFlagViewRecyclerReact084 then
			scrollOffset2 = viewportState.scrollOffset
		end
		local flag2 = count2 == 0
		if flag2 and scrollOffset ~= nil then
			local currentScrollOffset = scrollOffset
			if math.abs(viewportState.scrollOffset - currentScrollOffset) < 0.5 then
				flag2 = false
			else
				scrollOffset = nil
			end
		end

		if FFlagViewRecyclerReact084 then
			local currentViewportLength = viewportLength
			if flag2 and currentViewportLength ~= nil and viewportState.viewportLength ~= currentViewportLength then
				local clamped = math.max(
					0,
					axisMap.mainOf(scrollingFrame.AbsoluteCanvasSize, configuration.axis) - viewportState.viewportLength
				)
				local flag3 = currentViewportLength < viewportState.viewportLength
					and math.abs(viewportState.scrollOffset - clamped) < 0.5
				local difference = viewportState.scrollOffset - canvasOriginOffset
				publishViewportSize(viewportState)
				viewportState = getViewportState(scrollingFrame) or viewportState
				if flag3 then
					reportHostWrite(viewportState) -- inferred equivalent call
					flag2 = false
				elseif viewportState.scrollOffset ~= difference + canvasOriginOffset then
					count2 += 1
					setHostScrollOffset(difference + canvasOriginOffset)
					count2 -= 1
					viewportState = getViewportState(scrollingFrame) or viewportState
					scrollOffset = viewportState.scrollOffset
				end
				logicalScrollOffset = getLogicalScrollOffset(viewportState) -- inferred equivalent call
			end
		end
		if flag2 and flag == true then
			markRecentHostScroll() -- inferred equivalent call
		end

		if flag2 and logicalScrollOffset ~= v2 then
			observeHostOffset(ViewRecycler.ScrollObservationKind.User, logicalScrollOffset) -- inferred equivalent call
			v2 = logicalScrollOffset
		end
		if flag2 and canvasOriginOffset ~= 0 then
			count3 = 0
			if viewportState.scrollOffset <= 0.5 then
				settleCanvasOriginOffset(nil)
			end
		end
		notifyLogicalScrollOffset(logicalScrollOffset) -- inferred equivalent call
	end

	local function isPointerInput(input): boolean -- 2 equivalent calls inferred from this helper
		return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
	end

	local function connectHost(scrollingFrame)
		if lastScrollingFrame == scrollingFrame then
			return
		end
		disconnectHost()
		lastScrollingFrame = scrollingFrame
		if scrollingFrame == nil or typeof(scrollingFrame) ~= "Instance" then
			return
		end

		if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
			canvasSize = scrollingFrame.CanvasSize
		end

		table.insert(
			connections,
			scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
				sampleConfiguration() -- inferred equivalent call
				publishCanvas()
				synchronizeViewport(scrollingFrame)
			end)
		)

		table.insert(
			connections,
			scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				sampleConfiguration() -- inferred equivalent call
				synchronizeScrollOffset(scrollingFrame, true)
			end)
		)

		table.insert(
			connections,
			(if FFlagViewRecyclerReact084 then RunService.RenderStepped else scrollingFrame.InputBegan):Connect(
				if FFlagViewRecyclerReact084 then function()
					if
						v == ScrollHostLifecyclePhase.Synchronized
						and axisMap.mainOf(scrollingFrame.CanvasPosition, configuration.axis) ~= scrollOffset2
					then
						sampleConfiguration() -- inferred equivalent call

						synchronizeScrollOffset(scrollingFrame, true)
					end
				end else function(key)
					if isPointerInput(key) then -- inferred equivalent call
						set[key] = true
					end
				end
			)
		)

		if FFlagViewRecyclerReact084 then
			table.insert(
				connections,
				scrollingFrame.InputBegan:Connect(function(input)
					if isPointerInput(input) then -- inferred equivalent call
						set[input] = true
						stopAnimation()
					end
				end)
			)

			table.insert(
				connections,
				scrollingFrame.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseWheel then
						stopAnimation()
					end
				end)
			)
		end

		table.insert(
			connections,
			scrollingFrame.InputEnded:Connect(function(input)
				set[input] = nil
			end)
		)

		table.insert(
			connections,
			UserInputService.InputEnded:Connect(function(input)
				set[input] = nil
			end)
		)
	end

	local function scrollingFrameChanged()
		if v == ScrollHostLifecyclePhase.Disconnected then
			return
		end
		sampleConfiguration() -- inferred equivalent call
		local instance = data.getInstance()
		connectHost(instance)
		if instance ~= nil then
			publishCanvas()
			synchronizeViewport(instance)
			synchronizeScrollOffset(instance)
		end
	end

	local function configurationChanged()
		local configuration = sampleConfiguration() -- inferred equivalent call
		local flag = configuration.axis ~= axis
		axis = configuration.axis
		if v ~= ScrollHostLifecyclePhase.Disconnected and flag then
			local instance = data.getInstance()
			if instance ~= nil then
				publishCanvas()
				synchronizeViewport(instance)
				synchronizeScrollOffset(instance)
			end
		end
	end

	local function connect()
		assert(v == ScrollHostLifecyclePhase.Disconnected, "ScrollHost: already connected")
		count += 1
		local thisCount = count
		sampleConfiguration() -- inferred equivalent call

		axis = configuration.axis
		v = ScrollHostLifecyclePhase.Priming
		connectHost(data.getInstance())
		local success, result = pcall(function()
			v = ScrollHostLifecyclePhase.Synchronized
			publishCanvas()
			local instance = data.getInstance()
			if instance ~= nil then
				synchronizeViewport(instance)
				synchronizeScrollOffset(instance)
			end
		end)
		if not success then
			v = ScrollHostLifecyclePhase.Disconnected
			disconnectHost()
			error(result, 0)
		end
		local done = false
		return function()
			if done then
				return
			end
			done = true
			if v ~= ScrollHostLifecyclePhase.Disconnected and count == thisCount then
				v = ScrollHostLifecyclePhase.Disconnected
				disconnectHost()
			end
		end
	end

	local function applyRecord(data2, callback)
		if FFlagViewRecyclerReact084 then
			syncAnimationClock(data2)
		end
		if v == ScrollHostLifecyclePhase.Disconnected then
			callback()
			return
		end
		sampleConfiguration() -- inferred equivalent call
		local scrollCorrection = data2.scrollCorrection
		local scrollOffset = if data2.scrollPositionChanged then data2.scrollState.scrollOffset else nil
		local hostScrolling = (scrollCorrection ~= 0 or canvasOriginOffset ~= 0) and isHostScrolling() -- inferred equivalent call

		local v4 = scrollCorrection ~= 0
			and data2.scrollPositionFollowsCorrection
			and hostScrolling
			and not isAtLeadingScrollBoundary() -- inferred equivalent call
		if v4 then
			local difference = canvasOriginOffset - scrollCorrection
			if canvasOriginOffset ~= difference then
				canvasOriginOffset = difference
				local _onCanvasOriginMoved = data.onCanvasOriginMoved
			end

			callback()

			if data.onCanvasOriginMoved ~= nil then
				data.onCanvasOriginMoved()
			end
			publishCanvas()
			count3 = 0
			observeUntilIdle() -- inferred equivalent call
			if scrollOffset ~= nil then
				v2 = scrollOffset
				notifyLogicalScrollOffset(scrollOffset) -- inferred equivalent call
			end
		else
			callback()

			if canvasOriginOffset ~= 0 and (scrollOffset ~= nil or not hostScrolling) then
				settleCanvasOriginOffset(scrollOffset)
			else
				if data2.scrollPositionChanged or data2.contentLengthChanged then
					publishCanvas()
				end
				if scrollOffset ~= nil then
					applyProgrammaticScrollOffset(scrollOffset)
				end
			end
		end
		if data2.contentLengthChanged then
			local onContentLengthChanged = configuration.onContentLengthChanged
			if onContentLengthChanged ~= nil then
				onContentLengthChanged(data2.contentLength)
			end
		end

		if data2.startReached and configuration.onStartReached ~= nil then
			configuration.onStartReached()
		end
		if data2.endReached and configuration.onEndReached ~= nil then
			configuration.onEndReached()
		end
	end

	return {
		connect = connect,
		scrollingFrameChanged = scrollingFrameChanged,
		configurationChanged = configurationChanged,
		applyRecord = applyRecord,
		getCanvasOriginOffset = function()
			return canvasOriginOffset
		end,
		isReady = function(): boolean
			sampleConfiguration() -- inferred equivalent call
			return getViewportState(nil) ~= nil
		end,
	}
end

return ScrollHost