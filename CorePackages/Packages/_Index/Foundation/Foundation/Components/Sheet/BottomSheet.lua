local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)
local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local ReactRoblox = require(parent.ReactRoblox)
local ReactUtils = require(parent.ReactUtils)
local useAnimatedBinding = ReactOtter.useAnimatedBinding
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local useElevation = require(Foundation.Providers.Elevation.useElevation)
local useOverlay = require(Foundation.Providers.Overlay.useOverlay)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withDefaults = require(Foundation.Utility.withDefaults)
local ElevationOwnerScope = require(Foundation.Providers.Elevation.ElevationProvider).ElevationOwnerScope
local ElevationLayer = require(Foundation.Enums.ElevationLayer)

local Flags = require(Foundation.Utility.Flags)

local SheetContext = require(script.Parent.SheetContext)
local Types = require(script.Parent.Types)

local SheetType = require(script.Parent.SheetType)

local childrenHasFullBleed = require(script.Parent.childrenHasFullBleed)
local useHardwareInsets = require(script.Parent.useHardwareInsets)
local useScreenHeight = require(script.Parent.useScreenHeight)

local Backdrop = require(Foundation.Components.Backdrop)
local View = require(Foundation.Components.View)

local usePreferences = require(Foundation.Providers.Preferences.usePreferences)

local options = {
	defaultSnapPointIndex = 1,
	testId = "--foundation-sheet",
}

local function advanceCriticalDampedSpring(y: number, current: number, y2: number, dt: number): (number, number) -- 1 equivalent call inferred from this helper
	local difference = y - y2
	local v = 8 * math.pi * dt
	local v2 = math.exp(-v)
	local sum = current + 8 * math.pi * difference

	local product = (difference + sum * dt) * v2
	local product2 = (current - sum * v) * v2

	return y2 + product, product2
end

local function BottomSheet(p, p2)
	local result = withDefaults(p, options)
	local overlay = useOverlay()
	local tokens = useTokens()
	local owner = useElevation(ElevationLayer.Sheet, { stackAboveOwner = false })

	local preferences = usePreferences()
	local reducedMotion = preferences.reducedMotion

	local screenHeight = useScreenHeight()

	local state, setState = React.useState(if overlay then overlay.AbsoluteSize.Y else 0)
	local state2, setState2 = React.useState(0)
	local result2 = React.useMemo(function()
		return { state2 }
	end, { state2 })
	local snapPoints = result.snapPoints or result2

	local callback = React.useCallback(function(p: number)
		if p > 1 then
			return p
		end
		return p * screenHeight
	end, { screenHeight })

	local max = 0
	local minValue = math.huge
	for _, snapPoint in snapPoints do
		local result3 = callback(snapPoint)
		if result3 > max then
			max = result3
		end
		minValue = math.min(minValue, result3)
	end
	max = math.min(max, screenHeight)
	if state > 0 then
		max = math.min(max, state)
	end
	minValue = math.min(minValue, max)

	local bottom = useHardwareInsets(overlay).bottom

	local ref = React.useRef(0)
	local ref2 = React.useRef(false)

	local ref3 = React.useRef(result.onSnapPointChanged)
	ref3.current = result.onSnapPointChanged

	local transparency, fn = useAnimatedBinding(1, function()
		if ref2.current then
			result.onClose()
		end
	end)
	local sheetHeightAvailable, setSheetHeightAvailable = React.useBinding(-bottom)
	local actionsHeight, setActionsHeight = React.useBinding(0)
	local hasActionsDivider, setHasActionsDivider = React.useBinding(false)
	local hasHeader, setHasHeader = React.useBinding(false)
	local hasFullBleed = childrenHasFullBleed(result.children)
	local fullBleedHeight, setFullBleedHeight = React.useBinding(0)

	local ref4 = React.useRef(0)
	local ref5 = React.useRef(nil)
	local innerScrollY, setInnerScrollY = React.useBinding(0)
	local ref6 = React.useRef(nil)
	local innerScrollingEnabled, setInnerScrollingEnabled = React.useBinding(false)

	local ref7 = React.useRef(false)
	local setIsContentReversed = React.useCallback(function(current: boolean)
		ref7.current = current
	end, {})

	local contentRevealOffset = React.useMemo(
		function()
			if result.snapPoints == nil then
				return nil
			end
			return sheetHeightAvailable:map(function(value: number)
				local value2 = value + tokens.Margin.Small
				return max - math.clamp(value2, minValue, max)
			end)
		end,
		{ result.snapPoints == nil, sheetHeightAvailable, minValue, max, tokens.Margin.Small }
	)

	local ref8 = React.useRef(false)
	local ref9 = React.useRef(0)
	local ref10 = React.useRef(nil)
	local ref11 = React.useRef(false)
	local ref12 = React.useRef(0)

	local ref13 = React.useRef(false)
	local isVerticalSheetGesture, setIsVerticalSheetGesture = React.useState(false)
	local callback2 = React.useCallback(function(current: boolean)
		if ref13.current == current then
			return
		end
		ref13.current = current
		setIsVerticalSheetGesture(current)
	end, {})

	local callback3 = React.useCallback(function()
		if ref10.current then
			ref10.current:Disconnect()
			ref10.current = nil
		end
		ref9.current = 0
		ref11.current = false
	end, {})

	local callback4 = React.useCallback(function(y: number)
		callback3()
		ref11.current = true

		if ref5.current then
			ref5.current:ResetScrollVelocity()
		end

		ref10.current = game:GetService("RunService").Heartbeat:Connect(function(dt)
			if not ref5.current or not ref11.current then
				callback3()
				return
			end

			local y2 = ref5.current.CanvasPosition.Y

			local y3, current = advanceCriticalDampedSpring(y2, ref12.current, y, dt) -- inferred equivalent call

			ref12.current = current
			ref5.current.CanvasPosition = Vector2.new(0, y3)
			local y4 = y - ref5.current.CanvasPosition.Y

			local flag = math.abs(y4) < 0.5 and math.abs(ref12.current) < 1

			if flag then
				ref5.current.CanvasPosition = Vector2.new(0, y)
				callback3()
			end
		end)
	end, { callback3 })

	local callback5 = React.useCallback(
		function(p: number)
			return math.min(callback(p), max) + bottom
		end,
		{
			bottom,
			callback,
			max,
		}
	)

	local callback6 = React.useCallback(function(current: number)
		ref.current = current
		callback4(callback5(snapPoints[current]))
		if ref3.current then
			ref3.current(snapPoints[current], current)
		end
	end, { callback5, snapPoints })

	local callback7 = React.useCallback(function(current: number)
		callback3()
		ref.current = current
		if ref5.current then
			ref5.current.CanvasPosition = Vector2.new(0, callback5(snapPoints[current]))
		end
		if ref3.current then
			ref3.current(snapPoints[current], current)
		end
	end, { callback3, callback5, snapPoints })

	local callback8 = React.useCallback(function(flag: boolean?)
		if ref2.current then
			return
		end
		if reducedMotion and not flag then
			ref2.current = true
			callback3()
			if ref5.current then
				ref5.current.CanvasPosition = Vector2.new(0, 0)
			end
			fn((Otter.instant(1)))
		else
			ref12.current = -ref9.current
			callback4(0)
			fn(Otter.ease(1, { duration = tokens.Time.Time_100 }))
			ref2.current = true
		end
	end, { callback4, callback3, reducedMotion })

	local callback9 = React.useCallback(function(): boolean
		local rounded = math.floor(max + bottom)
		return ref4.current >= rounded - 0.01
	end, { max, bottom })

	local callback10 = React.useCallback(function()
		local flag = innerScrollY:getValue() <= 0
		local result = callback9()

		if ref7.current then
			if ref8.current and not innerScrollingEnabled:getValue() and not result then
				return
			end
			local current = ref6.current
			local flag2 = current == nil
				or innerScrollY:getValue() >= current.AbsoluteCanvasSize.Y - current.AbsoluteWindowSize.Y - 1
			local refCurrent = ref9.current
			local flag3 = ref8.current and (refCurrent > 0 and flag or refCurrent < 0 and flag2 and not result)

			setInnerScrollingEnabled(not flag3)
			return
		end
		if not result and ref9.current < 0 or ref9.current > 0 and flag and ref8.current then
			setInnerScrollingEnabled(false)
		elseif (ref9.current < 0 or ref9.current == 0) and result then
			setInnerScrollingEnabled(true)
		end
	end, { callback9 })

	local callback11 = React.useCallback(function()
		local current = ref9.current
		local refCurrent = ref4.current

		local difference = refCurrent - current / 2.35

		local list = {
			{ index = 0, position = 0 },
		}
		for index, snapPoint in snapPoints do
			table.insert(list, {
				index = index,
				position = callback5(snapPoint),
			})
		end
		table.sort(list, function(a, b)
			return math.abs(a.position - difference) < math.abs(b.position - difference)
		end)
		local item = list[1]

		if not ref8.current then
			ref12.current = -current
			if item.index == 0 then
				callback8(true)
			else
				callback6(item.index)
			end
		end
	end, { snapPoints, callback6, callback5, callback8 })

	local fn2 = if Flags.FoundationBottomSheetKeepsSnapPoint
		then React.useCallback(function()
			local snapPoint = snapPoints[ref.current]
			if snapPoint == nil or callback(snapPoint) >= max then
				return
			end
			local current = 1
			for k, snapPoint2 in snapPoints do
				if callback(snapPoint2) > callback(snapPoints[current]) then
					current = k
				end
			end
			ref.current = current
			if ref3.current then
				ref3.current(snapPoints[current], current)
			end
		end, { snapPoints, callback, max })
		else nil

	React.useEffect(
		function()
			if overlay then
				local v
				if Flags.FoundationBottomSheetKeepsSnapPoint and snapPoints[ref.current] ~= nil then
					v = ref.current
				else
					v = result.defaultSnapPointIndex
				end
				if reducedMotion then
					callback7(v)
					fn(Otter.instant(0))
				else
					callback6(v)
					fn(Otter.ease(0, { duration = tokens.Time.Time_100 }))
				end

				setInnerScrollingEnabled(callback(snapPoints[v]) >= max or ref7.current)
			end
			return function()
				callback3()
			end
		end,
		{
			overlay,
			snapPoints,
			result.defaultSnapPointIndex,
			callback6,
			callback,
			callback7,
			reducedMotion,
		}
	)
	React.useLayoutEffect(function()
		if not overlay then
			return
		end
		setState(overlay.AbsoluteSize.Y)
		local absoluteSizeChangedConnection = overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			setState(overlay.AbsoluteSize.Y)
		end)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { overlay })

	React.useEffect(
		function()
			local touchPanConnection = game:GetService("UserInputService").TouchPan:Connect(function(
				_,
				totalTranslation,
				velocity,
				_
			)
				ref9.current = velocity.Y
				if
					ref8.current
					and totalTranslation
					and math.abs(totalTranslation.Y) > math.abs(totalTranslation.X)
				then
					callback2(true)
				end

				callback10()
			end)
			local inputBeganConnection = game:GetService("UserInputService").InputBegan:Connect(function()
				ref8.current = true
				ref9.current = 0
				callback2(false)
				callback3()
			end)
			local inputEndedConnection = game:GetService("UserInputService").InputEnded:Connect(function()
				if ref8.current == false then
					return
				end

				ref8.current = false
				callback2(false)
				local y = if ref5.current then ref5.current:GetScrollVelocity().Y else 0

				ref9.current = y

				if ref7.current then
					setInnerScrollingEnabled(true)
				end

				if callback9() or ref2.current then
					setInnerScrollingEnabled(true)
					if Flags.FoundationBottomSheetKeepsSnapPoint and not ref2.current then
						fn2()
					end
					return
				end

				callback11()
			end)

			return function()
				callback2(false)
				touchPanConnection:Disconnect()
				inputBeganConnection:Disconnect()
				inputEndedConnection:Disconnect()
			end
		end,
		{
			overlay,
			callback11,
			callback10,
			callback3,
			callback9,
			callback2,
			fn2,
		}
	)

	local ref14 = React.useRef(nil)
	local contentStartRef, setContentStartRef = React.useState(nil)

	local innerSurface, setInnerSurface = React.useState(nil)
	local ref15 = ReactUtils.useComposedRef(p2, setInnerSurface)

	React.useImperativeHandle(result.sheetRef, function()
		return { close = callback8 }
	end, {})

	local value = React.useMemo(
		function()
			return {
				actionsHeight = actionsHeight,
				setActionsHeight = setActionsHeight,
				hasActionsDivider = hasActionsDivider,
				setHasActionsDivider = setHasActionsDivider,
				sheetHeightAvailable = sheetHeightAvailable,
				setSheetHeightAvailable = setSheetHeightAvailable,
				safeAreaPadding = bottom,
				bottomPadding = 200,
				innerScrollingEnabled = innerScrollingEnabled,
				innerScrollY = innerScrollY,
				innerScrollingRef = ref6,
				setInnerScrollY = function(innerScrollY: number)
					setInnerScrollY(innerScrollY)
					callback10()
				end,
				hasHeader = hasHeader,
				setHasHeader = setHasHeader,
				hasFullBleed = hasFullBleed,
				fullBleedHeight = fullBleedHeight,
				setFullBleedHeight = setFullBleedHeight,
				closeSheet = callback8,
				hasRadius = true,
				sheetType = SheetType.Bottom,
				innerSurface = innerSurface,
				testId = result.testId,
				closeAffordanceRef = ref14,
				contentStartRef = contentStartRef,
				setContentStartRef = setContentStartRef,
				isVerticalSheetGesture = isVerticalSheetGesture,
				contentRevealOffset = contentRevealOffset,
				setIsContentReversed = setIsContentReversed,
			}
		end,
		{
			result.testId,
			callback8,
			bottom,
			callback10,
			innerSurface,
			ref14,
			contentStartRef,
			hasFullBleed,
			isVerticalSheetGesture,
			contentRevealOffset,
			setIsContentReversed,
		}
	)

	local gripper = React.createElement(View, {
		ZIndex = 5,
		backgroundStyle = tokens.Color.Content.Muted,
		Position = UDim2.new(0.5, 0, 0, if hasFullBleed then tokens.Padding.Small else -tokens.Padding.XSmall),
		AnchorPoint = Vector2.new(0.5, 0),
		tag = "align-y-center size-1000-100 padding-y-small radius-small",
		testId = `{result.testId}--gripper`,
	}, {
		TouchTarget = React.createElement(View, {
			tag = "size-1000-600",
			stateLayer = { affordance = StateLayerAffordance.None },
			onActivated = function()
				ref8.current = false
				if ref7.current and ref6.current then
					local current = ref6.current

					local dy = math.max(0, current.AbsoluteCanvasSize.Y - current.AbsoluteWindowSize.Y)
					setInnerScrollY(dy)
					current.CanvasPosition = Vector2.new(0, dy)
					current:ResetScrollVelocity()
				elseif ref6.current then
					setInnerScrollY(0)
					ref6.current.CanvasPosition = Vector2.new(0, 0)
					ref6.current:ResetScrollVelocity()
				end
				if #snapPoints > 1 then
					local v = ref.current % #snapPoints + 1
					if reducedMotion then
						callback7(v)
					else
						callback6(v)
					end
					setInnerScrollingEnabled(callback(snapPoints[v]) >= max or ref7.current)
				else
					callback8()
				end
			end,
		}),
	})

	return overlay and ReactRoblox.createPortal(
		React.createElement(
			View,
			{
				ZIndex = owner.zIndex,
				ref = ref15,
				selection = Types.nonSelectable,
				selectionGroup = Types.isolatedSelectionGroup,
				tag = "size-full",
				testId = `{result.testId}--surface`,
			},
			React.createElement("ScrollingFrame", {
				Size = UDim2.fromScale(1, 1),
				CanvasSize = UDim2.new(1, 0, 1, max + bottom),
				ClipsDescendants = false,
				BackgroundTransparency = 1,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollBarThickness = 0,
				ref = ref5,
				[React.Change.CanvasPosition] = function(scrollingFrame)
					ref4.current = scrollingFrame.CanvasPosition.Y
					local value = if contentRevealOffset then contentRevealOffset:getValue() else nil
					setSheetHeightAvailable(ref4.current - bottom - tokens.Margin.Small)

					if contentRevealOffset and value then
						local current = ref6.current
						local difference = contentRevealOffset:getValue() - value
						if ref7.current and current and difference ~= 0 then
							current.CanvasPosition = Vector2.new(0, current.CanvasPosition.Y + difference)
						end
					end
					callback10()
					if ref4.current <= 0 then
						callback8()
					end
				end,
			}, {
				SheetContainer = React.createElement(View, {
					Size = UDim2.new(1, 0, 1, 200 - max - bottom),
					Position = UDim2.new(0, 0, 1, -max),
					ZIndex = 3,
				}, {
					Sheet = React.createElement(View, {
						Size = if result.snapPoints == nil then UDim2.fromScale(1, 0) else UDim2.new(1, 0, 0, max + 200),
						AutomaticSize = if result.snapPoints == nil then Enum.AutomaticSize.Y else nil,
						onAbsoluteSizeChanged = if result.snapPoints == nil
							then function(guiObject)
								setState2(guiObject.AbsoluteSize.Y - 200)
							end
							else nil,

						stateLayer = { affordance = StateLayerAffordance.None },

						onActivated = Dash.noop,
						testId = result.testId,
						tag = {
							["col items-center radius-large clip bg-surface-100"] = true,
							["padding-top-medium"] = not hasFullBleed,
						},
					}, {
						GripperContainer = React.createElement("Folder", nil, { Gripper = gripper }),
						Content = React.createElement(
							SheetContext.Provider,
							{ value = value },
							React.createElement(ElevationOwnerScope, { owner = owner }, result.children)
						),
					}),
				}),
				Shadow = React.createElement(View, {
					tag = "shadow-overlay-300 radius-large",

					Size = UDim2.new(1, 0, 0, max + 200),
					Position = UDim2.new(0, 0, 1, -max),
					ZIndex = 2,
					testId = `{result.testId}--shadow`,
				}),
				Backdrop = if Flags.FoundationBottomSheetInternalBackdrop
					then React.createElement(Backdrop, {
						transparency = transparency,
						onActivated = function()
							callback8()
						end,
						Size = UDim2.fromScale(1, 2),
						ZIndex = 1,
						testId = `{result.testId}--backdrop`,
					})
					else React.createElement(View, {
						Size = UDim2.fromScale(1, 2),
						Position = UDim2.fromScale(0, -0.5),
						ZIndex = 1,
						stateLayer = { affordance = StateLayerAffordance.None },
						backgroundStyle = transparency:map(function(value: number)
							return {
								Color3 = tokens.Color.Common.Backdrop.Color3,
								Transparency = math.lerp(tokens.Color.Common.Backdrop.Transparency, 1, value),
							}
						end),
						onActivated = function()
							callback8()
						end,
						testId = `{result.testId}--backdrop`,
					}),
			})
		),
		overlay
	)
end

return React.memo(React.forwardRef(BottomSheet))