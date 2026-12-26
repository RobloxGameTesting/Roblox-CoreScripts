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
local Flags = require(Foundation.Utility.Flags)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local useOverlay = require(Foundation.Providers.Overlay.useOverlay)
local useScaledValue = require(Foundation.Utility.useScaledValue)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withDefaults = require(Foundation.Utility.withDefaults)
local DIALOG_SIZES = require(Foundation.Components.Dialog.useDialogVariants).DIALOG_SIZES
local Constants = require(Foundation.Constants)
local DialogSize = require(Foundation.Enums.DialogSize)

local ElevationLayer = require(Foundation.Enums.ElevationLayer)

local useElevation = require(Foundation.Providers.Elevation.useElevation)
local ElevationOwnerScope = require(Foundation.Providers.Elevation.ElevationProvider).ElevationOwnerScope

local usePreferences = require(Foundation.Providers.Preferences.usePreferences)

local SheetContext = require(script.Parent.SheetContext)
local Types = require(script.Parent.Types)

local SheetType = require(script.Parent.SheetType)

local childrenHasFullBleed = require(script.Parent.childrenHasFullBleed)

local ActionAffordance = require(Foundation.Components.ActionAffordance)
local Backdrop = require(Foundation.Components.Backdrop)
local CloseAffordance = require(Foundation.Components.CloseAffordance)
local Image = require(Foundation.Components.Image)
local View = require(Foundation.Components.View)

local v = {
	size = DialogSize.Medium,
	testId = "--foundation-sheet",
}

local SHADOW_IMAGE = Constants.SHADOW_IMAGE
local SHADOW_SIZE = Constants.SHADOW_SIZE

local function CenterSheet(p, ref)
	local result = withDefaults(p, v)
	local overlay = useOverlay()
	local tokens = useTokens()
	local owner = useElevation(ElevationLayer.Sheet, { stackAboveOwner = false })

	local preferences = usePreferences()
	local reducedMotion = preferences.reducedMotion

	local scaledValue = useScaledValue(DIALOG_SIZES[result.size])
	local scaledValue2 = useScaledValue(600)
	local size_800 = tokens.Size.Size_800

	local state, setState = React.useBinding(scaledValue2)

	local sheetContentHeight = if state
		then state:map(function(value: number)
			if result.centerSheetHeight then
				if result.centerSheetHeight > 0 and result.centerSheetHeight <= 1 then
					return value * result.centerSheetHeight
				elseif result.centerSheetHeight > 1 then
					return math.min(result.centerSheetHeight, value)
				end
			end
			return nil
		end)
		else nil

	local state2, setState2 = React.useState(true)

	local ref2 = React.useRef(false)
	local transparency, fn = useAnimatedBinding(1, function()
		if ref2.current then
			result.onClose()
		end
	end)

	local animatedBinding, fn2 = useAnimatedBinding(size_800, function()
		if Flags.FoundationCenterSheetOverlayShadow and ref2.current then
			return
		end
		setState2(false)
	end)

	local hasActionsDivider, setHasActionsDivider = React.useBinding(false)
	local hasHeader, setHasHeader = React.useBinding(false)
	local hasFullBleed = childrenHasFullBleed(result.children)
	local fullBleedHeight, setFullBleedHeight = React.useBinding(0)

	local innerScrollY, setInnerScrollY = React.useBinding(0)
	local state3, setState3 = React.useBinding(0)

	local ref3 = React.useRef(nil)
	local contentStartRef, setContentStartRef = React.useState(nil)

	local frame = React.useMemo(function()
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.AutomaticSize = Enum.AutomaticSize.XY
		return frame
	end, {})
	React.useEffect(function()
		return function()
			frame:Destroy()
		end
	end, {})

	local ref4 = React.useCallback(function(parent)
		if parent then
			frame.Parent = parent
		else
			frame.Parent = nil
		end
	end, {})

	React.useEffect(function()
		if reducedMotion then
			fn2((Otter.instant(0)))
			fn((Otter.instant(0)))
		else
			fn2(Otter.ease(0, {
				easingStyle = tokens.Ease.StandardOut,
				duration = tokens.Time.Time_300,
			}))
			fn(Otter.ease(0, { duration = tokens.Time.Time_100 }))
		end
	end, {})

	local callback = React.useCallback(function()
		if ref2.current then
			return
		end
		if reducedMotion then
			ref2.current = true
			fn2(Otter.instant(size_800))
			fn(Otter.instant(1))
		else
			fn2(Otter.ease(size_800, {
				easingStyle = tokens.Ease.StandardIn,
				duration = tokens.Time.Time_100,
			}))
			fn(Otter.ease(1, { duration = tokens.Time.Time_100 }))
			setState2(true)
			ref2.current = true
		end
	end, { size_800, reducedMotion })

	React.useImperativeHandle(result.sheetRef, function()
		return { close = callback }
	end, {})

	local value = React.useMemo(
		function()
			return {
				actionsHeight = 0,
				setActionsHeight = Dash.noop,
				hasActionsDivider = hasActionsDivider,
				setHasActionsDivider = setHasActionsDivider,
				sheetContentHeight = sheetContentHeight,
				setSheetContentHeight = Dash.noop,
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
				hasRadius = true,
				sheetType = SheetType.Center,
				testId = result.testId,
				closeAffordanceRef = ref3,
				contentStartRef = contentStartRef,
				setContentStartRef = setContentStartRef,
			}
		end,
		{ result.testId, callback, contentStartRef, ref3, sheetContentHeight, hasFullBleed }
	)

	local sheet = React.createElement(View, {
		ClipsDescendants = true,
		Size = if result.centerSheetHeight and sheetContentHeight
			then sheetContentHeight:map(function(yOffset: number?)
				return if yOffset then UDim2.new(1, 0, 0, yOffset) else nil
			end)
			else nil,

		sizeConstraint = if result.centerSheetHeight and state
			then {
				MaxSize = state:map(function(y: number)
					return Vector2.new(math.huge, y)
				end),
			}
			else nil,

		stateLayer = { affordance = StateLayerAffordance.None },
		ZIndex = 2,

		onActivated = Dash.noop,
		onAbsoluteSizeChanged = function(guiObject)
			setState3(guiObject.AbsoluteSize.Y)
		end,
		ref = ref,
		selection = Types.nonSelectable,
		selectionGroup = Types.isolatedSelectionGroup,
		tag = {
			["bg-surface-100 stroke-default stroke-standard radius-large"] = true,
			["size-full-0 auto-y"] = result.centerSheetHeight == nil,
		},
		testId = result.testId,
	}, {
		Content = React.createElement(
			View,
			{
				Size = if result.centerSheetHeight and sheetContentHeight
					then sheetContentHeight:map(function(yOffset: number?)
						return if yOffset then UDim2.new(1, 0, 0, yOffset) else nil
					end)
					else nil,
				tag = "col items-center size-full-0 auto-y clip",
			},
			React.createElement(SheetContext.Provider, { value = value }, React.createElement(
				ElevationOwnerScope,
				{ owner = owner },
				result.children
			))
		),
		CloseAffordance = if Flags.FoundationDeprecateCloseAffordance
			then React.createElement(ActionAffordance, {
				onActivated = callback,
				action = ActionAffordanceAction.Dismiss,
				ref = ref3,
				NextSelectionDown = contentStartRef,
				variant = if hasFullBleed then ActionAffordanceVariant.OverMedia else ActionAffordanceVariant.Utility,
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
				variant = if hasFullBleed then CloseAffordanceVariant.OverMedia else CloseAffordanceVariant.Utility,
				Position = UDim2.new(1, -tokens.Margin.Small, 0, tokens.Margin.Small),
				AnchorPoint = Vector2.new(1, 0),
				Visible = hasHeader:map(function(flag: boolean)
					return not flag
				end),
				testId = `{result.testId}--close-affordance`,
			}),
	})

	local shadow = if Flags.FoundationCenterSheetOverlayShadow
		then React.createElement(View, {
			tag = "shadow-overlay-300 radius-large",

			Size = state3:map(function(yOffset: number)
				return UDim2.new(1, 0, 0, yOffset)
			end),
			ZIndex = 1,
			testId = `{result.testId}--shadow`,
		})
		else React.createElement(Image, {
			Image = SHADOW_IMAGE,
			Size = state3:map(function(value: number)
				return UDim2.new(1, SHADOW_SIZE * 2, 0, value + SHADOW_SIZE * 2)
			end),
			Position = UDim2.new(0, -SHADOW_SIZE, 0.5, 0),
			ZIndex = 1,
			slice = {
				center = Rect.new(SHADOW_SIZE, SHADOW_SIZE, SHADOW_SIZE + 1, SHADOW_SIZE + 1),
				scale = 2,
			},
			imageStyle = tokens.Color.Extended.Black.Black_10,
			tag = "anchor-center-left",
		})

	return overlay and React.createElement(React.Fragment, nil, {
		OverlayPortal = ReactRoblox.createPortal(
			React.createElement(View, {
				ZIndex = owner.zIndex,
				tag = "size-full",
				testId = `{result.testId}--surface`,
			}, {
				ShadowHost = if Flags.FoundationCenterSheetOverlayShadow
					then React.createElement(View, {
						ZIndex = 2,
						sizeConstraint = {
							MaxSize = Vector2.new(
								scaledValue + math.max(0, tokens.Size.Size_1400 - tokens.Padding.Medium) * 2,
								scaledValue2 + math.max(0, tokens.Size.Size_1400 - tokens.Padding.Medium) + math.max(
									0,
									tokens.Size.Size_1400 + tokens.Size.Size_1200 - tokens.Padding.Medium
								)
							),
						},

						Position = animatedBinding:map(function(yOffset: number)
							return UDim2.new(0.5, 0, 0.5, yOffset)
						end),
						tag = "anchor-center-center size-full",
						testId = `{result.testId}--shadow-host`,

						GroupTransparency = if state2
							then animatedBinding:map(function(value: number)
								return value / size_800
							end)
							else nil,

						Visible = animatedBinding:map(function(value: number)
							return not (ref2.current and value >= size_800)
						end),
					}, {
						SheetContainer = React.createElement(View, {
							ref = ref4,
							ZIndex = 2,
							sizeConstraint = {
								MaxSize = Vector2.new(scaledValue, scaledValue2),
							},
							Position = UDim2.fromScale(0.5, 0.5),
							tag = "col align-y-center anchor-center-center size-full padding-medium",
							testId = `{result.testId}--center-sheet-container`,
							onAbsoluteSizeChanged = function(guiObject)
								local v = tokens.Margin.Medium * 2
								setState(math.min(guiObject.AbsoluteSize.Y - v, scaledValue2))
							end,
						}, nil),
					})
					else nil,

				SheetContainer = if Flags.FoundationCenterSheetOverlayShadow
					then nil
					else React.createElement(View, {
						ref = ref4,
						ZIndex = 2,
						sizeConstraint = {
							MaxSize = Vector2.new(scaledValue, scaledValue2),
						},
						Position = animatedBinding:map(function(yOffset: number)
							return UDim2.new(0.5, 0, 0.5, yOffset)
						end),
						tag = "col align-y-center anchor-center-center size-full padding-medium",
						testId = `{result.testId}--center-sheet-container`,
						GroupTransparency = if state2
							then animatedBinding:map(function(value: number)
								return value / size_800
							end)
							else nil,

						onAbsoluteSizeChanged = function(guiObject)
							local v = tokens.Margin.Medium * 2
							setState(math.min(guiObject.AbsoluteSize.Y - v, scaledValue2))
						end,
					}, nil),
				Backdrop = if Flags.FoundationCenterSheetInternalBackdrop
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
		),
		SheetContent = ReactRoblox.createPortal({
			Sheet = sheet,
			Shadow = shadow,
		}, frame),
	})
end

return React.memo(React.forwardRef(CenterSheet))