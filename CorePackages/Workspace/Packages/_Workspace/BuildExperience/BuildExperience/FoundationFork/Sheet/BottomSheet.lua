local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation
local parent = foundation.Parent
local Dash = require(parent.Dash)
local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local ReactRoblox = require(parent.ReactRoblox)
local ReactUtils = require(parent.ReactUtils)
local useAnimatedBinding = ReactOtter.useAnimatedBinding
local StateLayerAffordance = require(foundation.Enums.StateLayerAffordance)
local useElevation = require(foundation.Providers.Elevation.useElevation)
local useOverlay = require(foundation.Providers.Overlay.useOverlay)
local useTokens = require(foundation.Providers.Style.useTokens)
local withDefaults = require(foundation.Utility.withDefaults)
local ElevationOwnerScope = require(foundation.Providers.Elevation.ElevationProvider).ElevationOwnerScope
local ElevationLayer = require(foundation.Enums.ElevationLayer)

local Constants = require(foundation.Constants)
local useScreen = require(foundation.Providers.Overlay.useScreen)
local SheetContext = require(script.Parent.SheetContext)
local Types = require(script.Parent.Types)

local SheetType = require(script.Parent.SheetType)

local childrenHasFullBleed = require(script.Parent.childrenHasFullBleed)
local getHardwareSafeAreaInsets = require(script.Parent.getHardwareSafeAreaInsets)
local useHardwareInsets = require(script.Parent.useHardwareInsets)
local useScreenHeight = require(script.Parent.useScreenHeight)

local Image = require(foundation.Components.Image)
local View = require(foundation.Components.View)

local usePreferences = require(foundation.Providers.Preferences.usePreferences)

local defineFastInt = game:DefineFastInt("FoundationBottomSheetIOSInsetWorkaroundDelayMs", 100)

local defineFastFlag = game:DefineFastFlag("FoundationBottomSheetIOSInsetWorkaround", false)

local options = {
	defaultSnapPointIndex = 1,
	testId = "--foundation-sheet",
}

local SHADOW_IMAGE = Constants.SHADOW_IMAGE
local SHADOW_SIZE = Constants.SHADOW_SIZE

local function advanceCriticalDampedSpring(y: number, current: number, y2: number, dt: number): (number, number) -- 1 equivalent call inferred from this helper
	local difference = y - y2
	local v = 8 * math.pi * dt
	local v2 = math.exp(-v)
	local sum = current + 8 * math.pi * difference

	local product = (difference + sum * dt) * v2
	local product2 = (current - sum * v) * v2

	return y2 + product, product2
end

local function useStableGuiHeight(instance)
	local y = if instance then instance.AbsoluteSize.Y else 0
	local state, setState = React.useState(y)
	local ref = React.useRef(y)
	local ref2 = React.useRef(0)

	local callback = React.useCallback(function(current: number)
		if ref.current == current then
			return
		end

		ref.current = current
		setState(current)
	end, {})

	React.useLayoutEffect(function()
		ref2.current += 1

		if not instance then
			callback(0)
			return function()
				ref2.current += 1
			end
		end

		local function updateHeight()
			local y = instance.AbsoluteSize.Y

			if ref.current <= 0 or y <= ref.current then
				ref2.current += 1
				callback(y)
				return
			end

			ref2.current += 1
			local current = ref2.current

			task.delay(defineFastInt / 1000, function()
				if ref2.current ~= current or instance.AbsoluteSize.Y ~= y then
					return
				end

				callback(y)
			end)
		end

		updateHeight()
		local absoluteSizeChangedConnection = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateHeight)

		return function()
			ref2.current += 1
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { instance, callback })

	return state
end

local function useStableScreenHeight() -- 1 equivalent call inferred from this helper
	local screen = useScreen()
	return useStableGuiHeight(screen)
end

local function useStableBottomSafeAreaPadding(overlay)
	local bottom = getHardwareSafeAreaInsets().bottom
	local state, setState = React.useState(bottom)
	local ref = React.useRef(bottom)
	local ref2 = React.useRef(0)

	local callback = React.useCallback(function(current: number)
		if ref.current == current then
			return
		end

		ref.current = current
		setState(current)
	end, {})

	React.useEffect(function()
		ref2.current += 1

		if not overlay then
			return function()
				ref2.current += 1
			end
		end

		local function updateBottomInset()
			local bottom = getHardwareSafeAreaInsets().bottom

			if bottom >= ref.current then
				ref2.current += 1
				callback(bottom)
				return
			end

			ref2.current += 1
			local current = ref2.current

			task.delay(defineFastInt / 1000, function()
				local bottom2 = getHardwareSafeAreaInsets().bottom
				if ref2.current ~= current or bottom2 ~= bottom then
					return
				end

				callback(bottom)
			end)
		end

		updateBottomInset()
		local absoluteSizeChangedConnection = overlay:GetPropertyChangedSignal("AbsoluteSize")
			:Connect(updateBottomInset)

		return function()
			ref2.current += 1
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { overlay, callback })

	return state
end

local function getIOSInsetWorkaroundValues(overlay) -- 1 equivalent call inferred from this helper
	return useStableScreenHeight(), useStableGuiHeight(overlay), useStableBottomSafeAreaPadding(overlay) -- inferred equivalent call
end

local function BottomSheet(p, p2)
	local result = withDefaults(p, options)
	local overlay = useOverlay()
	local tokens = useTokens()
	local owner = useElevation(ElevationLayer.Sheet, { stackAboveOwner = false })

	local preferences = usePreferences()
	local reducedMotion = preferences.reducedMotion
	local v, current
	local setState
	local safeAreaPadding
	if defineFastFlag then
		v, current, safeAreaPadding = getIOSInsetWorkaroundValues(overlay) -- inferred equivalent call
	else
		v = useScreenHeight()

		current, setState = React.useState(if overlay then overlay.AbsoluteSize.Y else 0)
	end
	local state, setState2 = React.useState(0)
	local result2 = React.useMemo(function()
		return { state }
	end, { state })
	local snapPoints = result.snapPoints or result2

	local callback = React.useCallback(function(p: number)
		if p > 1 then
			return p
		end
		return p * v
	end, { v })

	local v2 = 0
	for _, snapPoint in snapPoints do
		local result3 = callback(snapPoint)
		if result3 > v2 then
			v2 = result3
		end
	end
	v2 = math.min(v2, v)
	if current > 0 then
		v2 = math.min(v2, current)
	end

	if not defineFastFlag then
		safeAreaPadding = useHardwareInsets(overlay).bottom

		React.useLayoutEffect(function()
			if not overlay then
				setState(0)
				return
			end

			local function updateOverlayAvailableHeight() -- 1 equivalent call inferred from this helper
				setState(overlay.AbsoluteSize.Y)
			end
			updateOverlayAvailableHeight() -- inferred equivalent call

			local absoluteSizeChangedConnection = overlay:GetPropertyChangedSignal("AbsoluteSize")
				:Connect(updateOverlayAvailableHeight)

			return function()
				absoluteSizeChangedConnection:Disconnect()
			end
		end, { overlay })
	end

	local ref = React.useRef(0)
	local ref2 = React.useRef(false)

	local animatedBinding, fn = useAnimatedBinding(1, function()
		if ref2.current then
			result.onClose()
		end
	end)
	local sheetHeightAvailable, setSheetHeightAvailable = React.useBinding(-safeAreaPadding)
	local actionsHeight, setActionsHeight = React.useBinding(0)
	local hasActionsDivider, setHasActionsDivider = React.useBinding(false)
	local hasHeader, setHasHeader = React.useBinding(false)
	local hasFullBleed = childrenHasFullBleed(result.children)
	local fullBleedHeight, setFullBleedHeight = React.useBinding(0)

	local ref3 = React.useRef(0)
	local ref4 = React.useRef(nil)
	local innerScrollY, setInnerScrollY = React.useBinding(0)
	local innerScrollingEnabled, setInnerScrollingEnabled = React.useBinding(false)

	local ref5 = React.useRef(false)
	local ref6 = React.useRef(0)
	local ref7 = React.useRef(nil)
	local ref8 = React.useRef(false)
	local ref9 = React.useRef(0)

	local callback2 = React.useCallback(function()
		if ref7.current then
			ref7.current:Disconnect()
			ref7.current = nil
		end
		ref6.current = 0
		ref8.current = false
	end, {})

	local callback3 = React.useCallback(function(y: number)
		callback2()
		ref8.current = true

		if ref4.current then
			ref4.current:ResetScrollVelocity()
		end

		ref7.current = game:GetService("RunService").Heartbeat:Connect(function(dt)
			if not ref4.current or not ref8.current then
				callback2()
				return
			end

			local y2 = ref4.current.CanvasPosition.Y

			local y3, current = advanceCriticalDampedSpring(y2, ref9.current, y, dt) -- inferred equivalent call

			ref9.current = current
			ref4.current.CanvasPosition = Vector2.new(0, y3)
			local y4 = y - ref4.current.CanvasPosition.Y

			local flag = math.abs(y4) < 0.5 and math.abs(ref9.current) < 1

			if flag then
				ref4.current.CanvasPosition = Vector2.new(0, y)
				callback2()
			end
		end)
	end, { callback2 })

	local callback4 = React.useCallback(function(p: number)
		return math.min(callback(p), v2) + safeAreaPadding
	end, { safeAreaPadding, callback, v2 })

	local callback5 = React.useCallback(function(current: number)
		ref.current = current
		callback3(callback4(snapPoints[current]))
	end, { callback4, snapPoints })

	local callback6 = React.useCallback(function(current: number)
		callback2()
		ref.current = current
		if ref4.current then
			ref4.current.CanvasPosition = Vector2.new(0, callback4(snapPoints[current]))
		end
	end, { callback2, callback4, snapPoints })

	local ref10 = React.useRef(0)
	React.useEffect(
		function()
			if not overlay then
				return
			end

			local refCurrent = ref10.current
			ref10.current = current
			if refCurrent <= 0 or refCurrent == current then
				return
			end

			local v = ref.current
			if v <= 0 or v > #snapPoints then
				v = result.defaultSnapPointIndex
			end

			if reducedMotion then
				callback6(v)
			else
				callback5(v)
			end
		end,
		{
			overlay,
			current,
			callback5,
			callback6,
			reducedMotion,
			result.defaultSnapPointIndex,
			snapPoints,
		}
	)

	local callback7 = React.useCallback(function(flag: boolean?)
		if ref2.current then
			return
		end
		if reducedMotion and not flag then
			ref2.current = true
			callback2()
			if ref4.current then
				ref4.current.CanvasPosition = Vector2.new(0, 0)
			end
			fn((Otter.instant(1)))
		else
			ref9.current = -ref6.current
			callback3(0)
			fn(Otter.ease(1, { duration = tokens.Time.Time_100 }))
			ref2.current = true
		end
	end, { callback3, callback2, reducedMotion })

	local callback8 = React.useCallback(function()
		local flag = innerScrollY:getValue() <= 0
		local flag2 = ref3.current >= math.floor(v2 + safeAreaPadding)

		if ref6.current > 0 and flag and ref5.current then
			setInnerScrollingEnabled(false)
		elseif ref6.current <= 0 and flag2 then
			setInnerScrollingEnabled(true)
		end
	end, { v2, safeAreaPadding })

	local callback9 = React.useCallback(function()
		local current = ref6.current
		local refCurrent = ref3.current

		local difference = refCurrent - current / 2.35

		local list = {
			{ index = 0, position = 0 },
		}
		for index, snapPoint in snapPoints do
			table.insert(list, {
				index = index,
				position = callback4(snapPoint),
			})
		end
		table.sort(list, function(a, b)
			return math.abs(a.position - difference) < math.abs(b.position - difference)
		end)
		local item = list[1]

		if not ref5.current then
			ref9.current = -current
			if item.index == 0 then
				callback7(true)
			else
				callback5(item.index)
			end
		end
	end, { snapPoints, callback5, callback4, callback7 })

	React.useEffect(
		function()
			if overlay then
				if reducedMotion then
					callback6(result.defaultSnapPointIndex)
					fn(Otter.instant(0))
				else
					callback5(result.defaultSnapPointIndex)
					fn(Otter.ease(0, { duration = tokens.Time.Time_100 }))
				end

				local flag = math.min(
					callback(snapPoints[result.defaultSnapPointIndex]),
					v2
				) == v2
				if flag then
					setInnerScrollingEnabled(true)
				end
			end
			return function()
				callback2()
			end
		end,
		{
			overlay,
			snapPoints,
			result.defaultSnapPointIndex,
			callback5,
			callback,
			callback6,
			reducedMotion,
		}
	)

	React.useEffect(function()
		local touchPanConnection = game:GetService("UserInputService").TouchPan:Connect(function(_, _, velocity, _)
			ref6.current = velocity.Y
			callback8()
		end)
		local inputBeganConnection = game:GetService("UserInputService").InputBegan:Connect(function()
			ref5.current = true
			ref6.current = 0
			callback2()
		end)
		local inputEndedConnection = game:GetService("UserInputService").InputEnded:Connect(function()
			if ref5.current == false then
				return
			end

			ref5.current = false

			ref6.current = if ref4.current then ref4.current:GetScrollVelocity().Y else 0

			local v = ref3.current >= math.floor(v2 + safeAreaPadding) or ref2.current

			if v then
				setInnerScrollingEnabled(true)
				return
			end

			callback9()
		end)

		return function()
			touchPanConnection:Disconnect()
			inputBeganConnection:Disconnect()
			inputEndedConnection:Disconnect()
		end
	end, { overlay, callback9, callback8, callback2 })

	local ref11 = React.useRef(nil)
	local contentStartRef, setContentStartRef = React.useState(nil)

	local innerSurface, setInnerSurface = React.useState(nil)
	local ref12 = ReactUtils.useComposedRef(p2, setInnerSurface)

	React.useImperativeHandle(result.sheetRef, function()
		return { close = callback7 }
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
				safeAreaPadding = safeAreaPadding,
				bottomPadding = 200,
				innerScrollingEnabled = innerScrollingEnabled,
				innerScrollY = innerScrollY,
				setInnerScrollY = function(innerScrollY: number)
					setInnerScrollY(innerScrollY)
					callback8()
				end,
				hasHeader = hasHeader,
				setHasHeader = setHasHeader,
				hasFullBleed = hasFullBleed,
				fullBleedHeight = fullBleedHeight,
				setFullBleedHeight = setFullBleedHeight,
				closeSheet = callback7,
				hasRadius = true,
				sheetType = SheetType.Bottom,
				innerSurface = innerSurface,
				testId = result.testId,
				closeAffordanceRef = ref11,
				contentStartRef = contentStartRef,
				setContentStartRef = setContentStartRef,
			}
		end,
		{
			result.testId,
			callback7,
			safeAreaPadding,
			callback8,
			innerSurface,
			ref11,
			contentStartRef,
			hasFullBleed,
		}
	)

	local gripper = React.createElement(View, {
		ZIndex = 3,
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
				ref5.current = false
				if #snapPoints > 1 then
					local v = ref.current % #snapPoints + 1
					if reducedMotion then
						callback6(v)
					else
						callback5(v)
					end
					local flag = math.min(callback(snapPoints[v]), v2) == v2
					if flag then
						setInnerScrollingEnabled(true)
					end
				else
					callback7()
				end
			end,
		}),
	})

	return overlay and ReactRoblox.createPortal(
		React.createElement(
			View,
			{
				ZIndex = owner.zIndex,
				ref = ref12,
				selection = Types.nonSelectable,
				selectionGroup = Types.isolatedSelectionGroup,
				Size = if defineFastFlag then UDim2.new(1, 0, 0, current) else nil,

				tag = if defineFastFlag then nil else "size-full",
				testId = `{result.testId}--surface`,
			},
			React.createElement("ScrollingFrame", {
				Size = if defineFastFlag then UDim2.new(1, 0, 0, current) else UDim2.fromScale(1, 1),
				CanvasSize = UDim2.new(1, 0, 1, v2 + safeAreaPadding),
				ClipsDescendants = false,
				BackgroundTransparency = 1,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollBarThickness = 0,
				ref = ref4,
				[React.Change.CanvasPosition] = function(scrollingFrame)
					ref3.current = scrollingFrame.CanvasPosition.Y
					setSheetHeightAvailable(ref3.current - safeAreaPadding - tokens.Margin.Small)
					callback8()
					if ref3.current <= 0 then
						callback7()
					end
				end,
			}, {
				SheetContainer = React.createElement(View, {
					Size = UDim2.new(1, 0, 1, 200 - v2 - safeAreaPadding),
					Position = UDim2.new(0, 0, 1, -v2),
					ZIndex = 3,
				}, {
					Sheet = React.createElement(View, {
						Size = if result.snapPoints == nil then UDim2.fromScale(1, 0) else UDim2.new(1, 0, 0, v2 + 200),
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
				Shadow = React.createElement(Image, {
					Image = SHADOW_IMAGE,
					Size = UDim2.new(1, SHADOW_SIZE * 2, 0, v2 + 200 + SHADOW_SIZE * 2),
					Position = UDim2.new(-SHADOW_SIZE, 0, 1, -v2 - SHADOW_SIZE),
					ZIndex = 2,
					slice = {
						center = Rect.new(SHADOW_SIZE, SHADOW_SIZE, SHADOW_SIZE + 1, SHADOW_SIZE + 1),
						scale = 2,
					},
					imageStyle = tokens.Color.Extended.Black.Black_10,
				}),
				Backdrop = React.createElement(View, {
					Size = UDim2.fromScale(1, 2),
					Position = UDim2.fromScale(0, -0.5),
					ZIndex = 1,
					stateLayer = { affordance = StateLayerAffordance.None },
					backgroundStyle = animatedBinding:map(function(value: number)
						return {
							Color3 = tokens.Color.Common.Backdrop.Color3,
							Transparency = math.lerp(tokens.Color.Common.Backdrop.Transparency, 1, value),
						}
					end),
					onActivated = function()
						callback7()
					end,
					testId = `{result.testId}--backdrop`,
				}),
			})
		),
		overlay
	)
end

return React.memo(React.forwardRef(BottomSheet))