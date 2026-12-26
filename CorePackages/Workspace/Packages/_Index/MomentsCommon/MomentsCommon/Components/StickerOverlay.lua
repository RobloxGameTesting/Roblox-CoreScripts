local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local View = Foundation.View

local Image = Foundation.Image

local useCallback = React.useCallback

local MomentsTypes = require(parent.MomentsTypes)

local function StickerOverlay(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local callback = useCallback(function(_, current: Vector2)
		if props.containerRef and props.containerRef.current then
			ref2.current = current
		end
	end, { props.containerRef })

	local callback2 = useCallback(function(_, current: Vector2)
		if ref2.current == current and props.onActivated then
			props.onActivated()
		end

		if props.onDragEnd then
			props.onDragEnd()
		end
	end, { props.onActivated, props.onDragEnd })

	local uiDragDetector = React.useMemo(function()
		if not props.draggable then
			return nil
		end

		return React.createElement("UIDragDetector", {
			BoundingBehavior = Enum.UIDragDetectorBoundingBehavior.EntireObject,
			BoundingUI = props.boundingUI,
			DragStyle = Enum.UIDragDetectorDragStyle.TranslatePlane,
			ref = ref,
			ReferenceUIInstance = props.referenceUI or props.boundingUI,
			ResponseStyle = Enum.UIDragDetectorResponseStyle.Scale,
			[React.Event.DragStart] = callback,
			[React.Event.DragEnd] = callback2,
		})
	end, { props.boundingUI, props.draggable, props.referenceUI, callback, callback2 })

	return React.createElement(View, {
		ref = props.containerRef,
		onActivated = props.onActivated,
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
		Position = props.overlayEdit.position,
		Rotation = props.overlayEdit.rotation,
		scale = props.overlayEdit.scale * (props.additionalScale or 1),
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		tag = "position-center-center anchor-center-center auto-xy",
		ZIndex = props.overlayEdit.zIndex,
	}, {
		UIDragDetector = uiDragDetector,
		StickerImage = React.createElement(Image, {
			Image = props.overlayEdit.stickerURI,
			Size = UDim2.fromOffset(props.overlayEdit.stickerSize, props.overlayEdit.stickerSize),
			ZIndex = props.overlayEdit.zIndex or 1,
		}),
	})
end

return StickerOverlay