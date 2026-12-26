local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Constants = require(Foundation.Constants)
local Dash = require(parent.Dash)
local Flags = require(Foundation.Utility.Flags)
local PopoverContext = require(script.Parent.Parent.PopoverContext)
local View = require(Foundation.Components.View)
local isPointInGuiObjectBounds = require(Foundation.Utility.isPointInGuiObjectBounds)
local useFloating = require(script.Parent.Parent.useFloating)
local useOverlay = require(Foundation.Providers.Overlay.useOverlay)
local usePointerPosition = require(Foundation.Utility.usePointerPosition)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withDefaults = require(Foundation.Utility.withDefaults)

local PopoverAlign = require(Foundation.Enums.PopoverAlign)
local PopoverSide = require(Foundation.Enums.PopoverSide)
local Radius = require(Foundation.Enums.Radius)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)

local ElevationLayer = require(Foundation.Enums.ElevationLayer)
local Types = require(Foundation.Components.Types)
local useElevation = require(Foundation.Providers.Elevation.useElevation)
local ElevationOwnerScope = require(Foundation.Providers.Elevation.ElevationProvider).ElevationOwnerScope

local v = {
	side = PopoverSide.Bottom,
	align = PopoverAlign.Center,
	hasArrow = true,
	selection = Constants.MODAL.DISABLE_SELECTION,
	selectionGroup = Constants.MODAL.TRAP_FOCUS,
	radius = Radius.Medium,
}

local byRadius = {
	[Radius.Small] = "radius-small",
	[Radius.Medium] = "radius-medium",
	[Radius.Circle] = "radius-circle",
}

local function PopoverContent(p, p2)
	local result = withDefaults(p, v)
	local popover = React.useContext(PopoverContext)
	local isInstance = typeof(popover.anchor) == "Instance"
	local hasArrow = if isInstance then result.hasArrow else false
	local overlay = useOverlay()

	local tokens = useTokens()
	local owner = useElevation(ElevationLayer.Popover, { stackAboveOwner = true })

	local size_200 = tokens.Size.Size_200
	local v2 = size_200 * 1.4142135623730951 / 2
	local backgroundStyle = result.backgroundStyle or tokens.Color.Surface.Surface_100

	local state, ref = React.useState(nil)
	local state2, setState = React.useState(nil)
	local pointerPosition = usePointerPosition(state2)

	React.useImperativeHandle(p2, function()
		return state
	end, { state })

	local floating, visible, size, v3, maxSize, anchorPoint = useFloating(
		popover.isOpen,
		popover.anchor,
		state,
		overlay,
		result.side,
		result.align,
		if hasArrow then v2 else 0
	)

	local ref2 = React.useRef(nil)

	local ref3 = React.useCallback(function(instance)
		if ref2.current then
			ref2.current:Disconnect()
		end
		setState(instance)

		if instance ~= nil and result.onPressedOutside then
			ref2.current = instance:GetPropertyChangedSignal("GuiState"):Connect(function()
				if instance.GuiState == Enum.GuiState.Press then
					if popover.anchor and isInstance then
						local anchor = popover.anchor
						local value = pointerPosition:getValue()
						local pointInGuiObjectBounds = isPointInGuiObjectBounds(anchor, value)

						if pointInGuiObjectBounds then
							return
						end

						if anchor.GuiState ~= Enum.GuiState.Idle then
							return
						end
					end

					result.onPressedOutside()
				end
			end)
		end
	end, { result.onPressedOutside, popover.anchor })

	React.useEffect(function()
		return function()
			if ref2.current then
				ref2.current:Disconnect()
			end
		end
	end, {})

	local mapped
	if Flags.FoundationPopoverContentAnchorFix then
		mapped = React.joinBindings({ floating, anchorPoint, size }):map(function(list): UDim2
			local item = list[1]
			local item2 = list[2]
			local item3 = list[3]
			return UDim2.fromOffset(
				item.X - item2.X * item3.X.Offset,
				item.Y - item2.Y * item3.Y.Offset
			)
		end)
	end

	local isOpen = popover.isOpen

	local element = if isOpen
		then React.createElement(View, {
			ZIndex = owner.zIndex,
			tag = "size-full",
			Visible = visible,
			testId = `{popover.testId}--container`,
		}, {
			Backdrop = if result.onPressedOutside and popover.isOpen
				then React.createElement(View, {
					ZIndex = 1,
					stateLayer = { affordance = StateLayerAffordance.None },
					Size = UDim2.fromScale(2, 2),
					tag = "position-center-center anchor-center-center",
					ref = ref3,
					testId = `{popover.testId}--backdrop`,
				})
				else nil,

			Shadow = React.createElement(View, {
				AnchorPoint = anchorPoint,
				Size = size,
				Position = floating:map(function(vector: Vector2)
					return UDim2.fromOffset(vector.X, vector.Y)
				end),
				ZIndex = 2,
				tag = `shadow-overlay-300 {byRadius[result.radius]}`,
				testId = `{popover.testId}--shadow`,
			}),
			Arrow = if hasArrow
				then React.createElement(View, {
					Size = UDim2.fromOffset(size_200, size_200),
					Position = v3:map(function(vector: Vector2)
						return UDim2.fromOffset(vector.X, vector.Y)
					end),
					Rotation = 45,
					ZIndex = 3,
					backgroundStyle = backgroundStyle,
					tag = "anchor-center-center",
					testId = `{popover.testId}--arrow`,
				})
				else nil,

			Content = React.createElement(View, {
				AnchorPoint = if Flags.FoundationPopoverContentAnchorFix then Vector2.zero else anchorPoint,
				Position = if Flags.FoundationPopoverContentAnchorFix
					then mapped
					else floating:map(function(vector: Vector2)
						return UDim2.fromOffset(vector.X, vector.Y)
					end),
				selection = result.selection,
				selectionGroup = result.selectionGroup,
				sizeConstraint = { MaxSize = maxSize },
				stateLayer = { affordance = StateLayerAffordance.None },
				ZIndex = 4,

				onActivated =
					if result.onPressedOutside or result.DO_NOT_USE_hasContentInputSink then Dash.noop else nil,
				backgroundStyle = backgroundStyle,
				tag = `auto-xy {byRadius[result.radius]}`,
				ref = ref,
				testId = `{popover.testId}--content`,
			}, React.createElement(ElevationOwnerScope, { owner = owner }, result.children)),
		})
		else nil

	if overlay == nil then
		return element
	end

	return ReactRoblox.createPortal(element, overlay)
end

return React.forwardRef(PopoverContent)