local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local ReactRoblox = require(parent.ReactRoblox)
local useAnimatedBinding = ReactOtter.useAnimatedBinding

local ActionAffordance = require(Foundation.Components.ActionAffordance)
local ActionAffordanceAction = require(Foundation.Enums.ActionAffordanceAction)
local ActionAffordanceVariant = require(Foundation.Enums.ActionAffordanceVariant)
local Backdrop = require(Foundation.Components.Backdrop)
local CloseAffordance = require(Foundation.Components.CloseAffordance)
local Constants = require(Foundation.Constants)
local Image = require(Foundation.Components.Image)
local View = require(Foundation.Components.View)

local useOverlay = require(Foundation.Providers.Overlay.useOverlay)

local DialogSize = require(Foundation.Enums.DialogSize)
local OnCloseCallbackReason = require(Foundation.Enums.OnCloseCallbackReason)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)

local Flags = require(Foundation.Utility.Flags)
local useScaledValue = require(Foundation.Utility.useScaledValue)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local usePreferences = require(Foundation.Providers.Preferences.usePreferences)

local Types = require(script.Parent.Types)
local Types2 = require(Foundation.Components.Types)
local useDialogVariants = require(script.Parent.useDialogVariants).useDialogVariants
local DialogProvider = require(script.Parent.DialogProvider)
local useDialog = require(script.Parent.useDialog)
local useDialogResponsiveSize = require(script.Parent.useDialogResponsiveSize)

local useElevation = require(Foundation.Providers.Elevation.useElevation)
local ElevationOwnerScope = require(Foundation.Providers.Elevation.ElevationProvider).ElevationOwnerScope
local ElevationLayer = require(Foundation.Enums.ElevationLayer)

local v = {
	size = DialogSize.Medium,
	disablePortal = true,
	hasBackdrop = false,
	testId = "--foundation-dialog",
}

local SHADOW_IMAGE = Constants.SHADOW_IMAGE
local SHADOW_SIZE = Constants.SHADOW_SIZE

local function Dialog(p)
	local result = Dash.assign({}, p, { LayoutOrder = 1 })
	local dialogVariants = useDialogVariants()
	local scaledValue = useScaledValue(dialogVariants.inner.maxWidth)

	local state, setState = React.useBinding(Vector2.new(0, 0))

	local overlay = useOverlay()
	local owner = useElevation(ElevationLayer.Dialog, { stackAboveOwner = false })
	local dialog = useDialog()

	useDialogResponsiveSize(result.size)

	local tokens = useTokens()
	local preferences = usePreferences()
	local reducedMotion = preferences.reducedMotion

	local size_800 = tokens.Size.Size_800
	local state2, setState2 = React.useState(true)

	local ref = React.useRef(false)
	local ref2 = React.useRef(nil)

	local animatedBinding, fn = useAnimatedBinding(1)

	local animatedBinding2, fn2 = useAnimatedBinding(size_800, function()
		if ref.current then
			if result.onClose then
				result.onClose(ref2.current)
			end
		else
			setState2(false)
		end
	end)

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

	local callback = React.useCallback(function(current)
		if ref.current then
			return
		end
		ref2.current = current
		if reducedMotion then
			ref.current = true
			fn2(Otter.instant(size_800))
			fn(Otter.instant(1))
		else
			fn2(Otter.ease(size_800, {
				easingStyle = tokens.Ease.StandardIn,
				duration = tokens.Time.Time_200,
			}))
			fn(Otter.ease(1, { duration = tokens.Time.Time_100 }))
			setState2(true)
			ref.current = true
		end
	end, { size_800, reducedMotion })

	local folder = React.useMemo(function()
		return Instance.new("Folder")
	end, {})

	React.useEffect(function()
		return function()
			folder:Destroy()
		end
	end, { folder })

	local state3, setState3 = React.useState(false)

	local callback2 = React.useCallback(function(parent)
		if parent then
			folder.Parent = parent
			setState3(true)
		else
			folder.Parent = nil
			setState3(false)
		end
	end, { folder })

	local dialogShadowWrapper = React.createElement(View, {
		tag = dialogVariants.container.tag,
		ZIndex = 2,
	}, {
		Shadow = if Flags.FoundationDialogOverlayShadow
			then React.createElement(View, {
				tag = "shadow-overlay-300 radius-large",

				Size = state:map(function(vector: Vector2)
					return UDim2.fromOffset(vector.X, vector.Y)
				end),
				testId = `{result.testId}--shadow`,
			})
			else React.createElement(Image, {
				Image = SHADOW_IMAGE,
				Size = state:map(function(vector: Vector2)
					return UDim2.fromOffset(vector.X + SHADOW_SIZE * 2, vector.Y + SHADOW_SIZE * 2)
				end),
				slice = {
					center = Rect.new(SHADOW_SIZE, SHADOW_SIZE, SHADOW_SIZE, SHADOW_SIZE),
					scale = 2,
				},
				imageStyle = dialogVariants.shadow.imageStyle,
				testId = `{result.testId}--shadow`,
			}),
	})

	local dialog2 = React.createElement(View, {
		tag = dialogVariants.container.tag,
		ZIndex = 3,
	}, {
		DialogInner = React.createElement(
			View,
			withCommonProps(result, {
				tag = dialogVariants.inner.tag,
				ref = result.forwardRef,
				sizeConstraint = {
					MaxSize = Vector2.new(scaledValue, math.huge),
				},
				stateLayer = { affordance = StateLayerAffordance.None },
				selection = Types.nonSelectable,
				selectionGroup = Types.isolatedSelectionGroup,

				onActivated = Dash.noop,
			}),
			{
				CloseAffordance = if result.onClose
					then (if Flags.FoundationDeprecateCloseAffordance then React.createElement(ActionAffordance, {
						onActivated = if callback and not reducedMotion then callback else result.onClose,
						action = ActionAffordanceAction.Dismiss,
						variant = if dialog.hasHeroMedia
							then ActionAffordanceVariant.OverMedia
							else ActionAffordanceVariant.Utility,
						ref = dialog.closeAffordanceRef,
						NextSelectionDown = dialog.contentStartRef,
						Position = UDim2.new(
							1,
							-dialogVariants.closeAffordance.offset,
							0,
							dialogVariants.closeAffordance.offset
						),
						AnchorPoint = Vector2.new(1, 0),
						ZIndex = 2,
						testId = `{result.testId}--close-affordance`,
					}) else React.createElement(CloseAffordance, {
						onActivated = if callback and not reducedMotion then callback else result.onClose,
						ref = dialog.closeAffordanceRef,
						NextSelectionDown = dialog.contentStartRef,
						Position = UDim2.new(
							1,
							-dialogVariants.closeAffordance.offset,
							0,
							dialogVariants.closeAffordance.offset
						),
						AnchorPoint = Vector2.new(1, 0),
						ZIndex = 2,
						testId = `{result.testId}--close-affordance`,
					}))
					else nil,

				DialogBody = React.createElement(View, {
					tag = dialogVariants.body.tag,
					onAbsoluteSizeChanged = function(guiObject)
						local absoluteSize = guiObject.AbsoluteSize
						if absoluteSize.X > 0 and absoluteSize.Y > 0 then
							setState(absoluteSize)
						end
					end,
					testId = `{result.testId}--body`,
				}, React.createElement(ElevationOwnerScope, { owner = owner }, result.children)),
			}
		),
	})

	local createElement = React.createElement
	local props = {
		ZIndex = owner.zIndex,
		tag = "size-full padding-y-xlarge",
		testId = `{result.testId}--container`,
	}
	local backdrop = if result.hasBackdrop
		then (if Flags.FoundationDialogInternalBackdrop then React.createElement(Backdrop, {
			transparency = if reducedMotion then nil else animatedBinding,
			onActivated = function()
				if result.onClose then
					if callback and not reducedMotion then
						callback(OnCloseCallbackReason.BackdropClick)
					else
						result.onClose(OnCloseCallbackReason.BackdropClick)
					end
				end
			end,
			ZIndex = 2,
			testId = `{result.testId}--backdrop`,
		}) else React.createElement(View, {
			tag = "position-center-center anchor-center-center",
			Size = UDim2.fromScale(2, 2),
			stateLayer = { affordance = StateLayerAffordance.None },
			onActivated = function()
				if result.onClose then
					if callback and not reducedMotion then
						callback(OnCloseCallbackReason.BackdropClick)
					else
						result.onClose(OnCloseCallbackReason.BackdropClick)
					end
				end
			end,
			backgroundStyle = if not reducedMotion and animatedBinding
				then animatedBinding:map(function(value: number)
					return {
						Color3 = dialogVariants.backdrop.backgroundStyle.Color3,
						Transparency = math.lerp(
							dialogVariants.backdrop.backgroundStyle.Transparency,
							1,
							value
						),
					}
				end)
				else dialogVariants.backdrop.backgroundStyle,
			ZIndex = 2,
			testId = `{result.testId}--backdrop`,
		}))
		else nil

	local reactCreateElement = React.createElement

	local position = if not reducedMotion and animatedBinding2
		then animatedBinding2:map(function(yOffset: number)
			return UDim2.new(0.5, 0, 0.5, yOffset)
		end)
		else nil
	local sizeConstraint

	if reducedMotion then
		sizeConstraint = nil
	else
		sizeConstraint = {
			MaxSize = Vector2.new(
				scaledValue
					+ (if Flags.FoundationDialogOverlayShadow then tokens.Size.Size_1400 * 2 else SHADOW_SIZE * 2),
				math.huge
			),
		}
	end

	local props2 = {
		ref = if not reducedMotion then callback2 else nil,
		Position = position,
		sizeConstraint = sizeConstraint,
		testId = `{result.testId}--content-wrapper`,
		tag = {
			["anchor-center-center size-full"] = not reducedMotion,
			["size-full"] = reducedMotion,
		},
		ZIndex = 2,
		GroupTransparency = if not reducedMotion and state2
			then animatedBinding2:map(function(value: number)
				return value / size_800
			end)
			else nil,
	}

	local children = {
		Backdrop = backdrop,
		DialogContentWrapper = reactCreateElement(
			View,
			props2,
			if reducedMotion then {
				DialogShadowWrapper = dialogShadowWrapper,
				Dialog = dialog2,
			} else nil
		),
	}
	local element = createElement(View, props, children)

	if not reducedMotion then
		local main
		if result.disablePortal or overlay == nil then
			main = element
		else
			main = ReactRoblox.createPortal(element, overlay)
		end

		return React.createElement(React.Fragment, nil, {
			Main = main,
			StableContent = if state3
				then ReactRoblox.createPortal(
					React.createElement(React.Fragment, nil, {
						DialogShadowWrapper = dialogShadowWrapper,
						Dialog = dialog2,
					}),
					folder
				)
				else nil,
		})
	end

	if result.disablePortal or overlay == nil then
		return element
	end

	return ReactRoblox.createPortal(element, overlay)
end

local function DialogContainer(p, forwardRef)
	local result = withDefaults(p, v)

	return React.createElement(DialogProvider, {
		size = result.size,
		responsiveSize = result.size,
		testId = result.testId,
	}, {
		Dialog = React.createElement(
			Dialog,
			Dash.assign({}, result, { forwardRef = forwardRef })
		),
	})
end

return React.memo(React.forwardRef(DialogContainer))