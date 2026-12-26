local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)

local marqueeEligibility = require(script.Parent.marqueeEligibility)
local scrollPause = require(script.Parent.scrollPause)
local tileVisibility = require(script.Parent.tileVisibility)
local Enums = require(SocialCarousel.Common.Enums)

local function defaultPointerPosition() -- 1 equivalent call inferred from this helper
	return UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
end

local function tileIdUnderPointer(vector: Vector2, callback)
	for _, v in ipairs(callback(vector.X, vector.Y)) do
		local instance = v
		while instance ~= nil do
			local attribute = instance:GetAttribute(Enums.MarqueeFriendIdAttribute)
			if typeof(attribute) == "string" then
				return attribute
			end
			instance = instance.Parent
		end
	end
	return nil
end

local function drawsOnTop(guiObject): boolean
	if not guiObject:IsA("GuiObject") or not guiObject.Visible then
		return false
	end
	if guiObject.BackgroundTransparency < 0.95 then
		return true
	end
	if guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton") then
		return guiObject.Image ~= "" and guiObject.ImageTransparency < 0.95
	end
	return false
end

local function isCoveredAt(current, callback, x: number, p: number): boolean
	for _, instance in callback(x, p) do
		if instance == current or instance:IsDescendantOf(current) then
			return false
		end
		if not current:IsDescendantOf(instance) and drawsOnTop(instance) then
			return true
		end
	end
	return false
end

local function indexOfTileId(tiles, id: string) -- 8 equivalent calls inferred from this helper
	for i, tile in ipairs(tiles) do
		if tile.id == id then
			return i
		end
	end
	return nil
end

local function lastLocationFor(tiles, id: string)
	for _, tile in ipairs(tiles) do
		if tile.id == id then
			local presence = tile.presence
			local lastLocation = if presence ~= nil then presence.lastLocation else nil
			if lastLocation ~= nil and lastLocation ~= "" then
				return lastLocation
			end
			return nil
		end
	end
	return nil
end

local function useMarqueeActiveTiles(p, current, p2, p3, callback, callback2)
	local v
	if current.restoredTileId ~= nil and current.tiles ~= nil then
		v = indexOfTileId(current.tiles, current.restoredTileId) -- inferred equivalent call
	end

	local activeByIndex, setActiveByIndex = React.useState(if v ~= nil then { [v] = true } else {})

	local isPaused, setIsPaused = React.useState(v ~= nil)
	local ref = React.useRef(scrollPause.initialState())

	local ref2 = React.useRef({})
	if current.loopsRemainingStore ~= nil then
		ref2.current = current.loopsRemainingStore.getLoopsRemaining(false)
	end
	local ref3 = React.useRef(current.restoredTileId)

	local ref4 = React.useRef(v)
	local marqueeRunId, setMarqueeRunId = React.useState(0)
	local ref5 = React.useRef(0)
	local ref6 = React.useRef(current)
	ref6.current = current

	local ref7 = React.useRef(function() end)

	local ref8 = React.useRef(if current.restoredTileId ~= nil then 1 else 0)

	local ref9 = React.useRef(current.restoredTileId ~= nil)

	local ref10 = React.useRef(current.restoredTileId ~= nil)

	local ref11 = React.useRef(nil)

	local ref12 = React.useRef(false)

	local function refUserId(userIdRef) -- 2 equivalent calls inferred from this helper
		if userIdRef == nil then
			return nil
		end
		return userIdRef.current
	end

	local function joinCardUserId(data) -- 2 equivalent calls inferred from this helper
		if data.joinPopoverUserId ~= nil then
			return data.joinPopoverUserId
		end
		local current = refUserId(data.joinSheetUserIdRef) -- inferred equivalent call
		if current ~= nil then
			return current
		end
		return refUserId(data.joinPopoverUserIdRef) -- inferred equivalent call
	end

	local function joinCardIsOpen(current): boolean -- 3 equivalent calls inferred from this helper
		if current.homeBlurredOrJoinCardOpen == true then
			return true
		end
		return joinCardUserId(current) ~= nil -- inferred equivalent call
	end

	local function cardHoldsTile(current, current2: string): boolean -- 2 equivalent calls inferred from this helper
		if not joinCardIsOpen(current) then -- inferred equivalent call
			return false
		end
		local joined = joinCardUserId(current) -- inferred equivalent call
		return joined == nil or joined == current2
	end

	local function loopsRemainingMap() -- 5 equivalent calls inferred from this helper
		local loopsRemainingStore = ref6.current.loopsRemainingStore
		if loopsRemainingStore ~= nil then
			return loopsRemainingStore.getLoopsRemaining(false)
		end
		return ref2.current
	end

	local function publishIndex(current: number?) -- 1 equivalent call inferred from this helper
		if ref4.current == current then
			return
		end
		ref4.current = current
		if current == nil then
			setActiveByIndex({})
		else
			setActiveByIndex({ [current] = true })
		end
	end

	local function clearActiveTile() -- 7 equivalent calls inferred from this helper
		ref3.current = nil
		publishIndex(nil) -- inferred equivalent call
	end

	local onMarqueeFinished = React.useCallback(function(id: string)
		ref10.current = false
		local current = ref6.current
		if current.idleSequenceEnabled ~= true then
			return
		end

		local tiles = current.tiles or {}
		local lastLocation = lastLocationFor(tiles, id)
		if lastLocation == nil then
			return
		end
		marqueeEligibility.recordFinishedLoop(loopsRemainingMap(), id, lastLocation) -- inferred equivalent call

		local v = {
			direction = current.direction or Enum.TextDirection.LeftToRight,
			reducedMotion = current.reducedMotion == true,
			interacting = false,
			loopsRemaining = loopsRemainingMap(), -- inferred equivalent call
			canvasX = ref.current.canvasX or 0,
			containerWidth = current.containerWidth,
			tileWidth = current.tileWidth,
			gap = current.columnGap,
		}

		local current2 = marqueeEligibility.resolveActiveTileId(tiles, v, id)
		if current2 ~= id then
			current2 = marqueeEligibility.nextEligibleAfter(tiles, id, v)
		end
		ref3.current = current2
		publishIndex(if current2 ~= nil then indexOfTileId(tiles, current2) else nil) -- inferred equivalent call

		if current2 == nil then
			return
		end
		local lastLocation2 = lastLocationFor(tiles, current2)
		if lastLocation2 == nil then
			return
		end
		local entry = loopsRemainingMap()[marqueeEligibility.loopKey(current2, lastLocation2)] -- inferred equivalent call
		if entry ~= nil and entry < marqueeEligibility.DEFAULT_LOOPS then
			ref5.current += 1
			setMarqueeRunId(ref5.current)
		end
	end, {})

	local function tileById(tiles, id: string) -- 3 equivalent calls inferred from this helper
		for _, tile in ipairs(tiles) do
			if tile.id == id then
				return tile
			end
		end
		return nil
	end

	local onManualMarqueeStart = React.useCallback(function(current: string)
		local refCurrent = ref6.current
		if refCurrent.manualMarqueeEnabled ~= true or refCurrent.reducedMotion == true then
			return
		end

		local tiles = refCurrent.tiles or {}
		local tile = tileById(tiles, current) -- inferred equivalent call
		if tile == nil or not marqueeEligibility.isHoverEligible(tile) then
			return
		end

		ref11.current = nil

		if ref3.current == current and ref4.current ~= nil then
			return
		end

		ref3.current = current
		publishIndex(indexOfTileId(tiles, current)) -- inferred equivalent call

		ref5.current += 1
		setMarqueeRunId(ref5.current)
	end, {})

	local onManualMarqueeEnd = React.useCallback(function(current: string)
		local refCurrent = ref6.current
		if joinCardIsOpen(refCurrent) then -- inferred equivalent call
			if ref3.current == current then
				ref11.current = current
			end
			return
		end
		if refCurrent.manualMarqueeEnabled ~= true then
			return
		end

		if ref3.current ~= current then
			return
		end
		clearActiveTile() -- inferred equivalent call
	end, {})

	local ref13 = React.useRef({})

	React.useEffect(
		function()
			if current.marqueeEnabled == false then
				return
			end
			local current2 = p.current
			if current2 == nil then
				return
			end

			local v = p2 or RunService.Heartbeat
			local v2 = p3 or UserInputService
			local callback3 = callback or function(a: number, b: number)
				local basePlayerGui = current2:FindFirstAncestorWhichIsA("BasePlayerGui")
				if basePlayerGui == nil then
					return {}
				end
				return basePlayerGui:GetGuiObjectsAtPosition(a, b)
			end
			local connection
			local refCurrent = ref13.current
			local v3 = { current = next(refCurrent) ~= nil }

			local apply

			local function stopHeartbeat() -- 4 equivalent calls inferred from this helper
				if connection then
					connection:Disconnect()
					connection = nil
				end
			end

			local function scrollRange(scrollingFrame) -- 1 equivalent call inferred from this helper
				local sum = scrollingFrame.CanvasSize.Y.Offset
					+ scrollingFrame.CanvasSize.Y.Scale * scrollingFrame.AbsoluteSize.Y
				local max = math.max(sum, scrollingFrame.AbsoluteCanvasSize.Y)
				return max - scrollingFrame.AbsoluteSize.Y
			end

			local function verticalPage()
				local foundParent
				local maxScrollRange = 0
				local parent = current2.Parent
				while parent ~= nil do
					if parent:IsA("ScrollingFrame") then
						local scrollRange2 = scrollRange(parent) -- inferred equivalent call
						if scrollRange2 > maxScrollRange then
							foundParent = parent
							maxScrollRange = scrollRange2
						end
					end
					parent = parent.Parent
				end
				return foundParent
			end

			local function verticalCanvasY() -- 1 equivalent call inferred from this helper
				local scrollingFrame = verticalPage()
				if scrollingFrame == nil then
					return nil
				end
				return scrollingFrame.CanvasPosition.Y
			end

			local function rowIsInsidePage() -- 1 equivalent call inferred from this helper
				local foundParent = verticalPage()
				if foundParent == nil then
					return true
				end
				return tileVisibility.isAtLeast70PercentVerticallyVisible(
					current2.AbsolutePosition.Y,
					current2.AbsoluteSize.Y,
					foundParent.AbsolutePosition.Y,
					foundParent.AbsoluteSize.Y
				)
			end

			local function rowIsVerticallyEligible(): boolean
				if not rowIsInsidePage() then -- inferred equivalent call
					return false
				end
				local foundParent = verticalPage()
				if foundParent == nil then
					return true
				end
				local y = current2.AbsolutePosition.Y
				local y2 = current2.AbsoluteSize.Y
				local y3 = foundParent.AbsolutePosition.Y
				local y4 = foundParent.AbsoluteSize.Y

				local x = current2.AbsolutePosition.X + current2.AbsoluteSize.X / 2
				local count = 0
				for i = 1, 20 do
					local sum = y + (i - 0.5) * y2 / 20
					local flag = sum >= y3 and sum <= y3 + y4
					if flag and not isCoveredAt(current2, callback3, x, sum) then
						count += 1
					end
				end
				return count / 20 >= tileVisibility.MIN_VISIBLE_FRACTION
			end

			local function publish(canvasX: number, flag: boolean?)
				local current = ref6.current
				local current3 = joinCardIsOpen(current) -- inferred equivalent call
				local v = ref12.current and not current3
				ref12.current = current3
				local restoredTileId = current.restoredTileId
				if ref10.current and restoredTileId ~= nil then
					local tiles = current.tiles or {}
					local tile = tileById(tiles, restoredTileId) -- inferred equivalent call
					local current4 = if tile ~= nil then indexOfTileId(tiles, restoredTileId) else nil -- inferred equivalent call
					if current4 ~= nil and marqueeEligibility.isHoverEligible(tile) then
						ref3.current = restoredTileId
						if current.homeBlurredOrJoinCardOpen == true then
							setIsPaused(true)
						end
						publishIndex(current4)
						return
					end
					ref10.current = false
				end

				if current.manualMarqueeEnabled == true then
					if v then
						ref11.current = nil

						if current.isDesktop == true then
							local vector
							if callback2 ~= nil then
								vector = callback2()
							else
								vector = defaultPointerPosition() -- inferred equivalent call
							end

							local attribute = tileIdUnderPointer(vector, callback3)
							if attribute == nil then
								clearActiveTile() -- inferred equivalent call
							else
								onManualMarqueeStart(attribute)
								if ref3.current ~= attribute then
									clearActiveTile() -- inferred equivalent call
								end
							end
							return
						end
					end

					local tiles = current.tiles or {}
					local refCurrent = ref3.current
					local v4 = if refCurrent ~= nil then tileById(tiles, refCurrent) else nil -- inferred equivalent call
					if v4 == nil or current.reducedMotion == true then
						clearActiveTile() -- inferred equivalent call
					elseif marqueeEligibility.isHoverEligible(v4) then
						publishIndex(indexOfTileId(tiles, refCurrent)) -- inferred equivalent call
					else
						clearActiveTile() -- inferred equivalent call
					end

					return
				end

				if current.idleSequenceEnabled ~= true then
					local refCurrent = ref3.current
					if refCurrent ~= nil and cardHoldsTile(current, refCurrent) then -- inferred equivalent call
						local current4 = indexOfTileId(current.tiles or {}, refCurrent) -- inferred equivalent call
						if current4 ~= nil then
							publishIndex(current4)
							return
						end
					end
					ref11.current = nil
					setIsPaused(false)
					clearActiveTile() -- inferred equivalent call
					return
				end

				local tiles = current.tiles or {}
				local v4 = {
					direction = current.direction or Enum.TextDirection.LeftToRight,
					reducedMotion = current.reducedMotion == true,
					interacting = false,
					loopsRemaining = loopsRemainingMap(), -- inferred equivalent call
					canvasX = canvasX,
					containerWidth = current.containerWidth,
					tileWidth = current.tileWidth,
					gap = current.columnGap,
				}

				local current4
				if flag then
					current4 = marqueeEligibility.resolveActiveTileId(tiles, v4, ref3.current)
				else
					current4 = marqueeEligibility.leadingEligible(tiles, v4)
				end
				ref3.current = current4

				local current5 = if current4 ~= nil then indexOfTileId(tiles, current4) else nil -- inferred equivalent call
				publishIndex(current5)
			end

			local function startHeartbeat()
				if connection then
					return
				end
				connection = v:Connect(function(p: number)
					local canvasX = ref.current.canvasX
					if canvasX == nil then
						return
					end
					ref8.current = math.max(0, ref8.current - math.max(p, 0))
					apply(canvasX, p)
				end)
			end

			function apply(canvasX: number, p: number, flag: boolean?, flag2: boolean?)
				local current = ref.current
				local current3 = scrollPause.advance(current, canvasX, p, v3.current, verticalCanvasY()) -- inferred equivalent call
				ref.current = current3
				if current3.interacting then
					setIsPaused(true)
					startHeartbeat()
					return
				end

				if not rowIsVerticallyEligible() then
					local refCurrent = ref3.current

					if refCurrent ~= nil and (cardHoldsTile(ref6.current, refCurrent) or ref8.current > 0) then -- inferred equivalent call
						ref9.current = true
						setIsPaused(true)
						local tiles = ref6.current.tiles or {}
						publishIndex(indexOfTileId(tiles, refCurrent)) -- inferred equivalent call

						if ref8.current > 0 then
							startHeartbeat()
						else
							stopHeartbeat() -- inferred equivalent call
						end

						return
					end
					ref9.current = false
					setIsPaused(false)
					clearActiveTile() -- inferred equivalent call
					if ref8.current > 0 then
						startHeartbeat()
					else
						stopHeartbeat() -- inferred equivalent call
					end

					return
				end
				local refCurrent = ref9.current
				ref9.current = false
				ref8.current = 0
				stopHeartbeat() -- inferred equivalent call

				if current.interacting or flag or ref4.current == nil or refCurrent then
					if current.interacting then
						ref10.current = false
					end
					setIsPaused(false)
					publish(canvasX, (flag2 == true or refCurrent) and not current.interacting)
				end
			end

			local function onInputBegan(input)
				if not scrollPause.isPointerHold(input.UserInputType) then
					return
				end

				local foundParent = verticalPage()
				local absolutePosition
				if foundParent ~= nil then
					absolutePosition = foundParent.AbsolutePosition
				else
					absolutePosition = current2.AbsolutePosition
				end
				local absoluteSize = if foundParent ~= nil then foundParent.AbsoluteSize else current2.AbsoluteSize

				if not scrollPause.pointerIsInside(
					absolutePosition,
					absoluteSize,
					Vector2.new(input.Position.X, input.Position.Y)
				) then
					return
				end

				refCurrent[input] = true
				v3.current = true
				apply(current2.CanvasPosition.X, 0)
			end

			local function releaseHold(input) -- 2 equivalent calls inferred from this helper
				if input ~= nil then
					if refCurrent[input] == nil then
						return
					end
					refCurrent[input] = nil
				else
					table.clear(refCurrent)
				end
				v3.current = next(refCurrent) ~= nil
				apply(current2.CanvasPosition.X, 0)
			end

			local function onCanvasPositionChanged()
				apply(current2.CanvasPosition.X, 0)
			end

			function ref7.current()
				ref8.current = 1
				apply(current2.CanvasPosition.X, 0, true)
			end
			local current3 = ref6.current
			if current3.idleSequenceEnabled == true then
				marqueeEligibility.reconcilePresence(loopsRemainingMap(), current3.tiles or {}) -- inferred equivalent call
			end

			apply(current2.CanvasPosition.X, 0, true, true)

			if ref.current.interacting then
				startHeartbeat()
			end

			local lastInstance
			local canvasPositionChangedConnection
			local connections = {}

			local function bindVerticalScroller() -- 2 equivalent calls inferred from this helper
				local foundParent = verticalPage()
				if foundParent == lastInstance then
					return
				end
				if canvasPositionChangedConnection then
					canvasPositionChangedConnection:Disconnect()
					canvasPositionChangedConnection = nil
				end
				lastInstance = foundParent
				if foundParent ~= nil then
					canvasPositionChangedConnection = foundParent:GetPropertyChangedSignal("CanvasPosition")
						:Connect(onCanvasPositionChanged)
				end
			end

			bindVerticalScroller() -- inferred equivalent call

			local parent = current2.Parent
			while parent ~= nil do
				if parent:IsA("ScrollingFrame") then
					table.insert(
						connections,
						parent:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
							local thisInstance = lastInstance
							bindVerticalScroller() -- inferred equivalent call

							if lastInstance ~= thisInstance then
								apply(current2.CanvasPosition.X, 0)
							end
						end)
					)
				end

				parent = parent.Parent
			end

			local canvasPositionChangedConnection2 = current2:GetPropertyChangedSignal("CanvasPosition")
				:Connect(onCanvasPositionChanged)
			local inputBeganConnection = v2.InputBegan:Connect(onInputBegan)
			local inputEndedConnection = v2.InputEnded:Connect(function(input)
				releaseHold(input) -- inferred equivalent call
			end)
			local windowFocusReleasedConnection = if v2.WindowFocusReleased
				then v2.WindowFocusReleased:Connect(function()
					releaseHold(nil) -- inferred equivalent call
				end)
				else nil

			return function()
				function ref7.current() end
				stopHeartbeat() -- inferred equivalent call
				canvasPositionChangedConnection2:Disconnect()
				if canvasPositionChangedConnection then
					canvasPositionChangedConnection:Disconnect()
				end
				for _, connection in connections do
					connection:Disconnect()
				end
				inputBeganConnection:Disconnect()
				inputEndedConnection:Disconnect()
				if windowFocusReleasedConnection then
					windowFocusReleasedConnection:Disconnect()
				end
			end
		end,
		{
			p,
			p2,
			p3,
			callback,
			callback2,
			current.tileCount,
			current.containerWidth,
			current.tileWidth,
			current.columnGap,
			current.tiles,
			current.direction,
			current.reducedMotion,
			current.idleSequenceEnabled,
			current.manualMarqueeEnabled,
			current.joinPopoverUserId,
			current.loopsRemainingStore,
			current.marqueeEnabled,
		}
	)

	React.useEffect(function()
		if current.marqueeEnabled == false then
			return
		end
		local loopsRemainingStore = current.loopsRemainingStore
		local getHomeFocusVersion = if loopsRemainingStore ~= nil then loopsRemainingStore.getHomeFocusVersion else nil
		if getHomeFocusVersion == nil then
			return
		end

		local lastHomeFocusVersion
		return Signals.createEffect(function(p)
			local homeFocusVersion = getHomeFocusVersion(p)
			if lastHomeFocusVersion == homeFocusVersion then
				return
			end
			local flag = lastHomeFocusVersion == nil
			lastHomeFocusVersion = homeFocusVersion
			if flag then
				return
			end
			ref7.current()
		end)
	end, { current.loopsRemainingStore, current.marqueeEnabled })

	return {
		activeByIndex = activeByIndex,
		isPaused = isPaused,
		loopsRemainingRef = ref2,
		onMarqueeFinished = onMarqueeFinished,
		onManualMarqueeStart = onManualMarqueeStart,
		onManualMarqueeEnd = onManualMarqueeEnd,
		marqueeRunId = marqueeRunId,
	}
end

return { useMarqueeActiveTiles = useMarqueeActiveTiles }