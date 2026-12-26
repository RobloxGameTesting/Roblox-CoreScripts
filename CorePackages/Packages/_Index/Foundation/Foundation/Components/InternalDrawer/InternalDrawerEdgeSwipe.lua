local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local InternalDrawerOpenPhase = require(Foundation.Enums.InternalDrawerOpenPhase)
local InternalDrawerSide = require(Foundation.Enums.InternalDrawerSide)
local Types = require(script.Parent.Types)
local edgeSwipeHandlers = require(script.Parent.edgeSwipeHandlers)
local getTestIdTag = require(Foundation.Utility.getTestIdTag)
local swipeMath = require(script.Parent.swipeMath)
local useHardwareInsets = require(Foundation.Components.Sheet.useHardwareInsets)
local useOverlay = require(Foundation.Providers.Overlay.useOverlay)
local useSwipeSession = require(script.Parent.useSwipeSession)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function InternalDrawerEdgeSwipe(props)
	local overlay = useOverlay()
	local hardwareInsets = useHardwareInsets(overlay)
	local tokens = useTokens()
	local ref = React.useRef(nil)
	local edgeWidth = props.config.edgeWidth
	local thresholds, velocityThreshold = swipeMath.resolveThresholds(props.config)
	local setPhase = props.setPhase

	local v = {
		side = props.side,
		travel = props.travel,
		isOpen = props.isOpen,
		distanceFraction = thresholds,
		velocityThreshold = velocityThreshold,
		onPress = function()
			setPhase(InternalDrawerOpenPhase.Pressed)
		end,
		onPressEnd = function()
			setPhase(InternalDrawerOpenPhase.Idle)
		end,
		onClaim = function()
			setPhase(InternalDrawerOpenPhase.Dragging)
		end,
		onDragCancel = function()
			setPhase(InternalDrawerOpenPhase.Settling)
		end,
		onCommit = function()
			setPhase(InternalDrawerOpenPhase.Requested)
		end,
		setDrag = props.setDrag,
	}
	useSwipeSession(
		v,
		function(latest)
			return {
				gesture = nil,
				latest = latest,
				edgeRef = ref,
			}
		end,
		edgeSwipeHandlers,
		not props.isOpen
	)

	local isEnd = props.side == InternalDrawerSide.End
	local screenGui = if overlay then overlay:FindFirstAncestorWhichIsA("ScreenGui") else nil
	local v2
	if screenGui == nil or screenGui.ScreenInsets ~= Enum.ScreenInsets.DeviceSafeInsets then
		v2 = 0
	elseif isEnd then
		v2 = hardwareInsets.right
	else
		v2 = hardwareInsets.left
	end

	local xOffset = math.max(props.outerBleed, v2)
	local xOffset2 = (if edgeWidth ~= nil then edgeWidth else tokens.Size.Size_600) + xOffset
	local udim = if isEnd then UDim2.new(1, xOffset, 0, 0) else UDim2.fromOffset(-xOffset, 0)
	local props2 = {
		Active = false,
		AnchorPoint = Vector2.new(if isEnd then 1 else 0, 0),
		Size = UDim2.new(0, xOffset2, 1, 0),
		Position = udim,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Selectable = false,
		ZIndex = props.zIndex,
		Visible = not props.isOpen,
		ref = ref,
		[React.Tag] = getTestIdTag(props.testId, "edge"),
	}

	return overlay and ReactRoblox.createPortal(
		React.createElement("Frame", props2),
		overlay
	)
end

return InternalDrawerEdgeSwipe