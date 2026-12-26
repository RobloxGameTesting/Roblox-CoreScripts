local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local ReactRoblox = require(parent.ReactRoblox)
local useAnimatedBinding = ReactOtter.useAnimatedBinding

local Backdrop = require(Foundation.Components.Backdrop)
local Constants = require(Foundation.Constants)
local OnCloseCallbackReason = require(Foundation.Enums.OnCloseCallbackReason)
local ElevationOwnerScope = require(Foundation.Providers.Elevation.ElevationProvider).ElevationOwnerScope
local InternalDrawerDismissSwipe = require(script.Parent.InternalDrawerDismissSwipe)
local ScrollView = require(Foundation.Components.ScrollView)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local View = require(Foundation.Components.View)
local drawerMotion = require(script.Parent.drawerMotion)
local useInternalDrawerVariants = require(script.Parent.useInternalDrawerVariants)
local useOverlay = require(Foundation.Providers.Overlay.useOverlay)
local usePreferences = require(Foundation.Providers.Preferences.usePreferences)
local useSurfaceWidth = require(script.Parent.useSurfaceWidth)
local useTokens = require(Foundation.Providers.Style.useTokens)

local InternalDrawerBackdrop = require(Foundation.Enums.InternalDrawerBackdrop)
local InternalDrawerOpenPhase = require(Foundation.Enums.InternalDrawerOpenPhase)
local InternalDrawerShadow = require(Foundation.Enums.InternalDrawerShadow)
local InternalDrawerSide = require(Foundation.Enums.InternalDrawerSide)
local Types = require(script.Parent.Types)

local function assignForwardedRef(callback, current) -- 1 equivalent call inferred from this helper
	if typeof(callback) == "function" then
		callback(current)
	elseif callback ~= nil then
		callback.current = current
	end
end

local function InternalDrawerOverlay(props, callback)
	local overlay = useOverlay()
	local tokens = useTokens()
	local internalDrawerVariants = useInternalDrawerVariants(props.layout, props.side)
	local isOverlay300 = props.shadow == InternalDrawerShadow.Overlay300
	local elevation = props.elevation
	local reducedMotion = usePreferences().reducedMotion

	local surface = internalDrawerVariants.surface
	local outerBleed = props.outerBleed or 0
	local surfaceWidth, travel = useSurfaceWidth(props.width, surface.margin, outerBleed)
	local padding
	if outerBleed > 0 then
		padding = if props.side == InternalDrawerSide.End
			then { right = UDim.new(0, outerBleed) }
			else { left = UDim.new(0, outerBleed) }
	end

	local ref = React.useRef(props.isOpen)
	ref.current = props.isOpen
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)

	local callback2 = React.useCallback(function(current)
		ref2.current = current
		assignForwardedRef(callback, current) -- inferred equivalent call
	end, { callback })

	local ref5 = React.useRef(true)
	local ref6 = React.useRef(true)
	local ref7 = React.useRef(0)
	local ref8 = React.useRef(1)
	local ref9 = React.useRef(false)
	local ref10 = React.useRef(props.onExited)
	ref10.current = props.onExited
	local ref11 = React.useRef(props.onOpenComplete)
	ref11.current = props.onOpenComplete
	local ref12 = React.useRef(false)
	local flag = props.openPhase == InternalDrawerOpenPhase.Pressed and not props.isOpen

	local current = (
		props.openPhase == InternalDrawerOpenPhase.Dragging
		or props.openPhase == InternalDrawerOpenPhase.Requested
	)
		and not props.isOpen
	ref12.current = current or flag

	local function notifySettled()
		if not ref.current and not ref12.current and ref5.current and ref6.current then
			ref10.current()
		elseif ref9.current and ref5.current and ref6.current and ref7.current == 1 and ref8.current == 0 then
			ref9.current = false
			local current = ref11.current
			if current then
				current()
			end
		end
	end

	local animatedBinding, setPanelGoal = useAnimatedBinding(0, function(current: number)
		ref7.current = current
		ref5.current = true
		notifySettled()
	end)
	local animatedBinding2, setBackdropGoal = useAnimatedBinding(1, function(current: number)
		ref8.current = current
		ref6.current = true
		notifySettled()
	end)

	local drag = props.drag
	local setDrag = props.setDrag
	local motion = React.useMemo(function()
		return {
			panelProgress = animatedBinding,
			backdropTransparency = animatedBinding2,
			setPanelGoal = setPanelGoal,
			setBackdropGoal = setBackdropGoal,
			drag = drag,
			setDrag = setDrag,
		}
	end, { animatedBinding, animatedBinding2, setPanelGoal, setBackdropGoal, drag, setDrag })

	local result = React.useMemo(function()
		return React.joinBindings({ animated = animatedBinding, dragged = drag }):map(function(value)
			return if value.dragged ~= nil then value.dragged else value.animated
		end)
	end, { animatedBinding, drag })
	local transparency = React.useMemo(function()
		return React.joinBindings({ animated = animatedBinding2, dragged = drag }):map(function(value)
			return if value.dragged ~= nil then 1 - value.dragged else value.animated
		end)
	end, { animatedBinding2, drag })

	React.useEffect(function()
		if current then
			drawerMotion.hold(motion)
			return
		end
		if flag then
			return
		end

		ref5.current = false
		ref6.current = false
		ref9.current = props.isOpen and ref11.current ~= nil
		drawerMotion.animate(motion, props.isOpen, tokens, reducedMotion)
	end, { props.isOpen, current, flag, reducedMotion })

	local onActivated = React.useCallback(function()
		if props.backdrop == InternalDrawerBackdrop.Dismissible and ref.current then
			props.onRequestClose(OnCloseCallbackReason.BackdropClick)
		end
	end, { props.backdrop, props.onRequestClose })

	local udim = UDim2.new(0, surfaceWidth + outerBleed, 1, -surface.margin * 2)
	local side = props.side
	local position = React.useMemo(function()
		return result:map(function(value: number): UDim2
			local xOffset
			local product = (1 - value) * outerBleed
			if side == InternalDrawerSide.End then
				xOffset = -value * (surfaceWidth + surface.margin) + product
			else
				local product2 = (1 - value) * surfaceWidth
				local product3 = surface.openOffsetSign * surface.margin * value
				xOffset = product3 + surface.hiddenOffsetSign * (product2 + outerBleed + product)
			end
			return UDim2.new(surface.anchorScaleX, xOffset, 0, surface.margin)
		end)
	end, { result, side, surfaceWidth, outerBleed, surface })

	return overlay and ReactRoblox.createPortal(
		React.createElement(View, {
			Visible = props.openPhase ~= InternalDrawerOpenPhase.Pressed,
			ZIndex = elevation.zIndex,
			tag = "size-full",
			testId = `{props.testId}--container`,
		}, {
			Surface = React.createElement(View, {
				Size = udim,
				Position = position,
				ClipsDescendants = true,
				ZIndex = if isOverlay300 then 3 else 2,
				stateLayer = { affordance = StateLayerAffordance.None },

				onActivated = Dash.noop,
				selection = Constants.MODAL.DISABLE_SELECTION,
				selectionGroup = Constants.MODAL.TRAP_FOCUS,
				tag = `{surface.tag} {props.backgroundColor}`,
				ref = if props.swipeToDismiss ~= nil then callback2 else callback,
				testId = props.testId,
			}, {
				Content = React.createElement(
					View,
					{
						tag = "col size-full",
						padding = padding,
						testId = `{props.testId}--column`,
					},
					React.createElement(ElevationOwnerScope, { owner = elevation }, {
						Header = if props.header ~= nil
							then React.createElement(View, {
								LayoutOrder = 1,
								tag = "col size-full-0 auto-y",
								testId = `{props.testId}--header`,
							}, props.header)
							else nil,

						Body = if props.scrolls == false
							then React.createElement(View, {
								LayoutOrder = 2,
								tag = "fill size-full-0",
								testId = `{props.testId}--body`,
							}, props.children)
							else React.createElement(ScrollView, {
								LayoutOrder = 2,
								selection = { Selectable = false },
								scroll = {
									AutomaticCanvasSize = Enum.AutomaticSize.Y,
									CanvasSize = UDim2.fromScale(1, 0),
									ScrollingDirection = Enum.ScrollingDirection.Y,
									scrollBarVisibility = props.scrollBarVisibility,
								},
								tag = "fill size-full-0",
								scrollingFrameRef = if props.swipeToDismiss ~= nil then ref4 else nil,
								testId = `{props.testId}--body`,
							}, {
								Children = React.createElement(View, {
									tag = "col size-full-0 auto-y",
									testId = `{props.testId}--body-content`,
								}, props.children),
							}),
						Footer = if props.footer ~= nil
							then React.createElement(View, {
								LayoutOrder = 3,
								tag = "col size-full-0 auto-y",
								testId = `{props.testId}--footer`,
							}, props.footer)
							else nil,
					})
				),

				InnerEdge = if internalDrawerVariants.innerEdge.isVisible
					then React.createElement(View, {
						Size = UDim2.new(0, internalDrawerVariants.innerEdge.thickness, 1, 0),
						backgroundStyle = internalDrawerVariants.innerEdge.backgroundStyle,
						ZIndex = 2,
						tag = internalDrawerVariants.innerEdge.tag,
						testId = `{props.testId}--inner-edge`,
					})
					else nil,
			}),

			Shadow = if isOverlay300
				then React.createElement(View, {
					Size = udim,
					Position = position,
					ZIndex = 2,
					tag = internalDrawerVariants.shadow.tag,
					testId = `{props.testId}--shadow`,
				})
				else nil,

			Backdrop = React.createElement(Backdrop, {
				ZIndex = 1,
				transparency = transparency,
				onActivated = onActivated,
				ref = if props.swipeToDismiss ~= nil then ref3 else nil,
				testId = `{props.testId}--backdrop`,
			}),

			Swipe = if props.swipeToDismiss ~= nil
				then React.createElement(InternalDrawerDismissSwipe, {
					config = props.swipeToDismiss,
					panelRef = ref2,
					backdropRef = ref3,
					scrollingFrameRef = ref4,
					travel = travel,
					side = props.side,
					isOpen = props.isOpen,
					motion = motion,
					onRequestClose = props.onRequestClose,
					testId = props.testId,
				})
				else nil,
		}),
		overlay
	)
end

return React.memo(React.forwardRef(InternalDrawerOverlay))