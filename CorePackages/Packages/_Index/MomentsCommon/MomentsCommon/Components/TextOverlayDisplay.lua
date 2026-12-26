local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useCallback = React.useCallback
local useMemo = React.useMemo

local View = Foundation.View

local TextOverlay = require(MomentsCommon.Components.TextOverlay)

local getCropSize = require(MomentsCommon.Utils.getCropSize)
local getFitSize = require(MomentsCommon.Utils.getFitSize)
local getScale = require(MomentsCommon.Utils.getScale)

local Types = require(MomentsCommon.Types)

local function TextOverlayDisplay(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local textOverlayEdit = props.textOverlayEdits and props.textOverlayEdits[1] or nil

	local size, additionalScale = useMemo(function()
		if not props.itemResolution then
			return UDim2.fromScale(1, 1), 1
		end

		local fitSize = getFitSize(props.itemSize, props.itemResolution)
		local cropSize = getCropSize(props.itemSize, props.itemResolution)
		local scale = getScale(props.itemSize, props.itemResolution, props.scaleType)

		if props.scaleType == Enum.ScaleType.Fit then
			return fitSize, scale
		end
		return cropSize, scale
	end, { props.scaleType, props.itemResolution, props.itemSize })

	local onDragEnd = useCallback(function()
		if not ref2.current or not props.onTextOverlayDragEnd then
			return
		end
		local joined = Dash.joinDeep(textOverlayEdit, { position = ref2.current.Position })
		props.onTextOverlayDragEnd({ joined })
	end, { props.onTextOverlayDragEnd, textOverlayEdit })

	local callback = useCallback(function(textOverlayEdit)
		return React.createElement(TextOverlay, {
			additionalScale = additionalScale,
			boundingUI = ref.current,
			containerRef = ref2,
			draggable = props.draggable,
			onActivated = props.onTextOverlayActivated,
			onDragEnd = onDragEnd,
			textOverlayEdit = textOverlayEdit,
		})
	end, { props.draggable, props.onTextOverlayActivated, additionalScale })

	if not props.textOverlayEdits or #props.textOverlayEdits == 0 then
		return nil
	end

	return React.createElement(View, {
		ref = ref,
		Size = size,
		tag = "anchor-center-center position-center-center",
		ZIndex = props.zIndex or 1,
	}, { TextOverlay = callback(textOverlayEdit) })
end

return TextOverlayDisplay