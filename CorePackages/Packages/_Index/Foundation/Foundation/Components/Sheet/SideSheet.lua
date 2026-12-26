local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)
local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local ReactRoblox = require(parent.ReactRoblox)
local useAnimatedBinding = ReactOtter.useAnimatedBinding
local ActionAffordanceAction = require(Foundation.Enums.ActionAffordanceAction)
local ActionAffordanceVariant = require(Foundation.Enums.ActionAffordanceVariant)
local CloseAffordanceVariant = require(Foundation.Enums.CloseAffordanceVariant)
local Constants = require(Foundation.Constants)
local Flags = require(Foundation.Utility.Flags)
local InternalDrawer = require(Foundation.Components.InternalDrawer)
local InternalDrawerBackdrop = require(Foundation.Enums.InternalDrawerBackdrop)
local InternalDrawerLayout = require(Foundation.Enums.InternalDrawerLayout)
local InternalDrawerShadow = require(Foundation.Enums.InternalDrawerShadow)
local InternalDrawerSide = require(Foundation.Enums.InternalDrawerSide)
local OnCloseCallbackReason = require(Foundation.Enums.OnCloseCallbackReason)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local useOverlay = require(Foundation.Providers.Overlay.useOverlay)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withDefaults = require(Foundation.Utility.withDefaults)

local SheetContext = require(script.Parent.SheetContext)
local Types = require(script.Parent.Types)

local SheetType = require(script.Parent.SheetType)

local useElevation = require(Foundation.Providers.Elevation.useElevation)
local ElevationOwnerScope = require(Foundation.Providers.Elevation.ElevationProvider).ElevationOwnerScope
local ElevationLayer = require(Foundation.Enums.ElevationLayer)

local DialogSize = require(Foundation.Enums.DialogSize)

local childrenHasFullBleed = require(script.Parent.childrenHasFullBleed)
local useHardwareInsets = require(script.Parent.useHardwareInsets)
local useScreenSize = require(script.Parent.useScreenSize)

local ActionAffordance = require(Foundation.Components.ActionAffordance)
local Backdrop = require(Foundation.Components.Backdrop)
local CloseAffordance = require(Foundation.Components.CloseAffordance)
local Image = require(Foundation.Components.Image)
local View = require(Foundation.Components.View)

local usePreferences = require(Foundation.Providers.Preferences.usePreferences)

local bySize = {
	[DialogSize.Medium] = {
		TARGET_WIDTH = 0.4,
		MIN = 360,
		MAX = 440,
	},
	[DialogSize.Large] = {
		TARGET_WIDTH = 0.5,
		MIN = 440,
		MAX = 640,
	},
}

local v = {
	testId = "--foundation-sheet",
	size = DialogSize.Medium,
}

local SHADOW_IMAGE = Constants.SHADOW_IMAGE
local SHADOW_SIZE = Constants.SHADOW_SIZE

local function DrawerSideSheet(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local elevation = useElevation(ElevationLayer.Sheet, { stackAboveOwner = false })
	local screenSize = useScreenSize()

	local overlay = useOverlay()
	local hardwareInsets = useHardwareInsets(overlay)
	local isSmall = result.displaySize == Enum.DisplaySize.Small
	local right = if isSmall then hardwareInsets.right else 0
	local entry = bySize[result.size]
	local width = math.clamp(
		screenSize.X * entry.TARGET_WIDTH,
		entry.MIN * tokens.Config.UI.Scale,
		entry.MAX * tokens.Config.UI.Scale
	)

	local isOpen, setIsOpen = React.useState(true)
	local callback = React.useCallback(function()
		setIsOpen(false)
	end, {})
	local onRequestClose = React.useCallback(function(_)
		callback()
	end, { callback })

	React.useImperativeHandle(result.sheetRef, function()
		return { close = callback }
	end, { callback })

	local hasActionsDivider, setHasActionsDivider = React.useBinding(false)
	local hasHeader, setHasHeader = React.useBinding(false)
	local hasFullBleed = childrenHasFullBleed(result.children)
	local fullBleedHeight, setFullBleedHeight = React.useBinding(0)
	local innerScrollY, setInnerScrollY = React.useBinding(0)

	local ref2 = React.useRef(nil)
	local contentStartRef, setContentStartRef = React.useState(nil)

	local value = React.useMemo(
		function()
			return {
				actionsHeight = 0,
				setActionsHeight = Dash.noop,
				hasActionsDivider = hasActionsDivider,
				setHasActionsDivider = setHasActionsDivider,
				sheetHeightAvailable = 0,
				setSheetHeightAvailable = Dash.noop,
				safeAreaPadding = 0,
				bottomPadding = 0,
				innerScrollingEnabled = true,
				innerScrollY = innerScrollY,
				setInnerScrollY = setInnerScrollY,
				hasHeader = hasHeader,
				setHasHeader = setHasHeader,
				hasFullBleed = hasFullBleed,
				fullBleedHeight = fullBleedHeight,
				setFullBleedHeight = setFullBleedHeight,
				closeSheet = callback,
				hasRadius = not isSmall,
				sheetType = SheetType.Side,
				testId = result.testId,
				closeAffordanceRef = ref2,
				contentStartRef = contentStartRef,
				setContentStartRef = setContentStartRef,
			}
		end,
		{
			result.testId,
			callback,
			contentStartRef,
			ref2,
			hasFullBleed,
			isSmall,
		}
	)

	return React.createElement(InternalDrawer, {
		elevation = elevation,
		isOpen = isOpen,
		onRequestClose = onRequestClose,
		onCloseComplete = result.onClose,
		side = InternalDrawerSide.End,
		backdrop = InternalDrawerBackdrop.Dismissible,
		width = width,
		outerBleed = right,
		layout = if isSmall then InternalDrawerLayout.FullBleed else InternalDrawerLayout.Inset,
		shadow = InternalDrawerShadow.Overlay300,
		backgroundColor = "bg-surface-100",
		scrolls = false,
		testId = result.testId,
		ref = ref,
	}, {
		Content = React.createElement(
			View,
			{ tag = "size-full" },
			{
				Body = React.createElement(
					View,
					{ tag = "col items-center size-full-full clip" },
					React.createElement(SheetContext.Provider, { value = value }, result.children)
				),
				CloseAffordance = if Flags.FoundationDeprecateCloseAffordance
					then React.createElement(ActionAffordance, {
						onActivated = callback,
						action = ActionAffordanceAction.Dismiss,
						ref = ref2,
						NextSelectionDown = contentStartRef,
						variant =
							if hasFullBleed then ActionAffordanceVariant.OverMedia else ActionAffordanceVariant.Utility,
						Position = UDim2.new(1, -tokens.Margin.Small, 0, tokens.Margin.Small),
						AnchorPoint = Vector2.new(1, 0),
						Visible = hasHeader:map(function(flag: boolean)
							return not flag
						end),
						testId = `{result.testId}--close-affordance`,
					})
					else React.createElement(CloseAffordance, {
						onActivated = callback,
						ref = ref2,
						NextSelectionDown = contentStartRef,
						variant =
							if hasFullBleed then CloseAffordanceVariant.OverMedia else CloseAffordanceVariant.Utility,
						Position = UDim2.new(1, -tokens.Margin.Small, 0, tokens.Margin.Small),
						AnchorPoint = Vector2.new(1, 0),
						Visible = hasHeader:map(function(flag: boolean)
							return not flag
						end),
						testId = `{result.testId}--close-affordance`,
					}),
			}
		),
	})
end

local function SideSheet(p, ref)
	local result = withDefaults(p, v)
	local overlay = useOverlay()
	local tokens = useTokens()
	local owner = useElevation(ElevationLayer.Sheet, { stackAboveOwner = false })
	local preferences = usePreferences()
	local reducedMotion = preferences.reducedMotion

	local hardwareInsets = useHardwareInsets(overlay)
	local screenSize = useScreenSize()
	local right = hardwareInsets.right

	local isSmall = result.displaySize == Enum.DisplaySize.Small

	local TARGET_WIDTH = bySize[result.size].TARGET_WIDTH
	local min = bySize[result.size].MIN * tokens.Config.UI.Scale
	local max = bySize[result.size].MAX * tokens.Config.UI.Scale

	local clamped = math.clamp(screenSize.X * TARGET_WIDTH, min, max)
	local medium = tokens.Padding.Medium

	local ref2 = React.useRef(false)
	local transparency, fn = useAnimatedBinding(1, function()
		if ref2.current then
			result.onClose()
		end
	end)

	local v2 = -(right + (isSmall and 0 or medium))
	local animatedBinding, fn2 = useAnimatedBinding(v2)

	local hasActionsDivider, setHasActionsDivider = React.useBinding(false)
	local hasHeader, setHasHeader = React.useBinding(false)
	local hasFullBleed = childrenHasFullBleed(result.children)
	local fullBleedHeight, setFullBleedHeight = React.useBinding(0)

	local innerScrollY, setInnerScrollY = React.useBinding(0)

	local ref3 = React.useRef(nil)
	local contentStartRef, setContentStartRef = React.useState(nil)

	React.useEffect(function()
		if reducedMotion then
			fn2((Otter.instant(clamped)))
			fn((Otter.instant(0)))
		else
			fn2(Otter.ease(clamped, {
				easingStyle = tokens.Ease.StandardOut,
				duration = tokens.Time.Time_300,
			}))
			fn(Otter.ease(0, { duration = tokens.Time.Time_100 }))
		end
	end, { clamped, reducedMotion })

	local callback = React.useCallback(function()
		if ref2.current then
			return
		end
		if reducedMotion then
			ref2.current = true
			fn2(Otter.instant(v2))
			fn(Otter.instant(1))
		else
			fn2(Otter.ease(v2, {
				easingStyle = tokens.Ease.StandardIn,
				duration = tokens.Time.Time_100,
			}))
			fn(Otter.ease(1, { duration = tokens.Time.Time_100 }))
			ref2.current = true
		end
	end, { v2, reducedMotion })

	React.useImperativeHandle(result.sheetRef, function()
		return { close = callback }
	end, {})

	local udim = UDim2.new(
		0,
		clamped + (if isSmall then right else 0),
		1,
		if isSmall then 0 else -medium * 2
	)

	local position = animatedBinding:map(function(value: number)
		return UDim2.new(
			1,
			if isSmall then -value else -(value + medium),
			0,
			if isSmall then 0 else medium
		)
	end)

	local value = React.useMemo(
		function()
			return {
				actionsHeight = 0,
				setActionsHeight = Dash.noop,
				hasActionsDivider = hasActionsDivider,
				setHasActionsDivider = setHasActionsDivider,
				sheetHeightAvailable = 0,
				setSheetHeightAvailable = Dash.noop,
				safeAreaPadding = 0,
				bottomPadding = 0,
				innerScrollingEnabled = true,
				innerScrollY = innerScrollY,
				setInnerScrollY = setInnerScrollY,
				hasHeader = hasHeader,
				setHasHeader = setHasHeader,
				hasFullBleed = hasFullBleed,
				fullBleedHeight = fullBleedHeight,
				setFullBleedHeight = setFullBleedHeight,
				closeSheet = callback,
				hasRadius = not isSmall,
				sheetType = SheetType.Side,
				testId = result.testId,
				closeAffordanceRef = ref3,
				contentStartRef = contentStartRef,
				setContentStartRef = setContentStartRef,
			}
		end,
		{
			result.testId,
			callback,
			contentStartRef,
			ref3,
			hasFullBleed,
			isSmall,
		}
	)

	return overlay and ReactRoblox.createPortal(
		React.createElement(View, {
			ZIndex = owner.zIndex,
			tag = "size-full",
			testId = `{result.testId}--surface`,
		}, {
			Sheet = React.createElement(View, {
				Size = udim,
				Position = position,
				ClipsDescendants = true,
				ZIndex = 3,
				padding = if isSmall and right > 0 then { right = UDim.new(0, right) } else nil,

				stateLayer = { affordance = StateLayerAffordance.None },

				onActivated = Dash.noop,
				ref = ref,
				selection = Types.nonSelectable,
				selectionGroup = Types.isolatedSelectionGroup,
				tag = {
					["stroke-standard stroke-default bg-surface-100"] = true,
					["radius-large"] = not isSmall,
				},
				testId = result.testId,
			}, {
				Content = React.createElement(
					View,
					{ tag = "col items-center size-full-full clip" },
					React.createElement(
						SheetContext.Provider,
						{ value = value },
						React.createElement(ElevationOwnerScope, { owner = owner }, result.children)
					)
				),
				CloseAffordance = if Flags.FoundationDeprecateCloseAffordance
					then React.createElement(ActionAffordance, {
						onActivated = callback,
						action = ActionAffordanceAction.Dismiss,
						ref = ref3,
						NextSelectionDown = contentStartRef,
						variant =
							if hasFullBleed then ActionAffordanceVariant.OverMedia else ActionAffordanceVariant.Utility,
						Position = UDim2.new(1, -tokens.Margin.Small, 0, tokens.Margin.Small),
						AnchorPoint = Vector2.new(1, 0),
						Visible = hasHeader:map(function(flag: boolean)
							return not flag
						end),
						testId = `{result.testId}--close-affordance`,
					})
					else React.createElement(CloseAffordance, {
						onActivated = callback,
						ref = ref3,
						NextSelectionDown = contentStartRef,
						variant =
							if hasFullBleed then CloseAffordanceVariant.OverMedia else CloseAffordanceVariant.Utility,
						Position = UDim2.new(1, -tokens.Margin.Small, 0, tokens.Margin.Small),
						AnchorPoint = Vector2.new(1, 0),
						Visible = hasHeader:map(function(flag: boolean)
							return not flag
						end),
						testId = `{result.testId}--close-affordance`,
					}),
			}),
			Shadow = React.createElement(Image, {
				Image = SHADOW_IMAGE,
				Size = udim + UDim2.fromOffset(SHADOW_SIZE * 2, SHADOW_SIZE * 2),
				Position = position:map(function(udim: UDim2)
					return udim + UDim2.fromOffset(-SHADOW_SIZE, -SHADOW_SIZE)
				end),
				ZIndex = 2,
				slice = {
					center = Rect.new(SHADOW_SIZE, SHADOW_SIZE, SHADOW_SIZE + 1, SHADOW_SIZE + 1),
					scale = 2,
				},
				imageStyle = tokens.Color.Extended.Black.Black_10,
			}),
			Backdrop = if Flags.FoundationSideSheetInternalBackdrop
				then React.createElement(Backdrop, {
					transparency = transparency,
					onActivated = callback,
					ZIndex = 1,
					testId = `{result.testId}--backdrop`,
				})
				else React.createElement(View, {
					Size = UDim2.fromScale(2, 2),
					Position = UDim2.fromScale(-0.5, -0.5),
					ZIndex = 1,
					stateLayer = { affordance = StateLayerAffordance.None },
					backgroundStyle = transparency:map(function(value: number)
						return {
							Color3 = tokens.Color.Common.Backdrop.Color3,
							Transparency = math.lerp(tokens.Color.Common.Backdrop.Transparency, 1, value),
						}
					end),
					onActivated = callback,
					testId = `{result.testId}--backdrop`,
				}),
		}),
		overlay
	)
end

return React.memo(React.forwardRef(if Flags.FoundationSideSheetInternalDrawer then DrawerSideSheet else SideSheet))