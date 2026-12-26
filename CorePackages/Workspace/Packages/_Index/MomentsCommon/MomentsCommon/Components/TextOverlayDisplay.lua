local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useCallback = React.useCallback
local useMemo = React.useMemo

local View = Foundation.View

local TextOverlay = require(MomentsCommon.Components.TextOverlay)

local clampOverlayPosition = require(MomentsCommon.Utils.clampOverlayPosition)
local getCropSize = require(MomentsCommon.Utils.getCropSize)
local getFitSize = require(MomentsCommon.Utils.getFitSize)
local getScale = require(MomentsCommon.Utils.getScale)

local MomentsTypes = require(parent.MomentsTypes)

local function getAbsoluteSize(size: UDim2, itemSize: Vector2): Vector2
	return Vector2.new(itemSize.X * size.X.Scale + size.X.Offset, itemSize.Y * size.Y.Scale + size.Y.Offset)
end

local function getVisibleBounds(absoluteSize: Vector2, itemSize: Vector2): (Vector2, Vector2)
	return
		Vector2.new(math.max((absoluteSize.X - itemSize.X) / 2, 0), math.max((absoluteSize.Y - itemSize.Y) / 2, 0)),
		Vector2.new(math.min(absoluteSize.X, itemSize.X), math.min(absoluteSize.Y, itemSize.Y))
end

local function arePositionsEqual(position: UDim2, position2: UDim2): boolean
	return math.abs(position.X.Scale - position2.X.Scale) < 0.0001
		and math.abs(position.X.Offset - position2.X.Offset) < 0.0001
		and math.abs(position.Y.Scale - position2.Y.Scale) < 0.0001
		and math.abs(position.Y.Offset - position2.Y.Offset) < 0.0001
end

local function TextOverlayDisplay(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local state, setState = React.useState(Vector2.new(0, 0))

	local textOverlayEdit = props.textOverlayEdits and props.textOverlayEdits[1] or nil

	local size, v = useMemo(function()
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

	local absoluteSize = useMemo(function()
		return getAbsoluteSize(size, props.itemSize)
	end, { size, props.itemSize })
	local vector, vector_2 = useMemo(function()
		return getVisibleBounds(absoluteSize, props.itemSize)
	end, { absoluteSize, props.itemSize })

	local callback = useCallback(
		function(udim: UDim2)
			if not textOverlayEdit then
				return nil
			end

			local position = udim
			if props.clampToBoundsEnabled == true then
				position = clampOverlayPosition(udim, absoluteSize, state, vector, vector_2)
			end

			return Dash.joinDeep(textOverlayEdit, { position = position })
		end,
		{ textOverlayEdit, props.clampToBoundsEnabled, absoluteSize, state, vector, vector_2 }
	)

	local onDragEnd = useCallback(function()
		if not ref3.current or not props.onTextOverlayDragEnd then
			return
		end

		local result = callback(ref3.current.Position)
		if not result then
			return
		end

		props.onTextOverlayDragEnd({ result })
	end, { props.onTextOverlayDragEnd, callback })

	local callback2 = useCallback(function(guiObject)
		if props.clampToBoundsEnabled ~= true then
			return
		end

		local absoluteSize = guiObject.AbsoluteSize
		setState(function(p)
			if p == absoluteSize then
				return p
			end

			return absoluteSize
		end)
	end, { props.clampToBoundsEnabled })

	React.useEffect(
		function()
			if
				props.clampToBoundsEnabled ~= true
				or not props.onTextOverlayDragEnd
				or not textOverlayEdit
				or absoluteSize.X <= 0
				or absoluteSize.Y <= 0
				or state.X <= 0
				or state.Y <= 0
			then
				return
			end

			local position = clampOverlayPosition(
				textOverlayEdit.position,
				absoluteSize,
				state,
				vector,
				vector_2
			)
			if arePositionsEqual(position, textOverlayEdit.position) then
				return
			end

			props.onTextOverlayDragEnd({
				Dash.joinDeep(textOverlayEdit, { position = position }),
			})
		end,
		{
			props.clampToBoundsEnabled,
			props.onTextOverlayDragEnd,
			textOverlayEdit,
			absoluteSize,
			state,
			vector,
			vector_2,
		}
	)

	local callback3 = useCallback(
		function(textOverlayEdit)
			if not textOverlayEdit then
				return nil
			end

			local clampToBoundsEnabled = props.clampToBoundsEnabled == true
			local visualScale = props.visualScale

			local additionalScale = if visualScale == nil then v
				elseif typeof(visualScale) == "number"
				then v * visualScale
				else visualScale:map(function(value: number)
					return v * value
				end)

			return React.createElement(TextOverlay, {
				additionalScale = additionalScale,
				boundingUI = if props.unboundedDragEnabled == true then nil
					elseif clampToBoundsEnabled then ref2.current
					else ref.current,
				containerRef = ref3,
				draggable = props.draggable,
				editable = props.editable,
				onActivated = props.onTextOverlayActivated,
				onAbsoluteSizeChanged = if clampToBoundsEnabled then callback2 else nil,
				onDragBegin = props.onTextOverlayDragBegin,
				onDragContinue = props.onTextOverlayDragContinue,
				onDragEnd = onDragEnd,
				onRotationChanged = props.onTextOverlayRotationChanged,
				onScaleChanged = props.onTextOverlayScaleChanged,
				referenceUI = if clampToBoundsEnabled or props.unboundedDragEnabled == true then ref.current else nil,

				selected = props.selected,
				textOverlayEdit = textOverlayEdit,
			})
		end,
		{
			props.clampToBoundsEnabled,
			props.draggable,
			props.editable,
			props.onTextOverlayActivated,
			props.onTextOverlayDragBegin,
			props.onTextOverlayDragContinue,
			props.onTextOverlayRotationChanged,
			props.onTextOverlayScaleChanged,
			props.selected,
			props.unboundedDragEnabled,
			props.visualScale,
			v,
			callback2,
			onDragEnd,
		}
	)

	if not props.textOverlayEdits or #props.textOverlayEdits == 0 then
		return nil
	end

	return React.createElement(View, {
		ref = ref,
		Size = size,
		tag = "position-center-center anchor-center-center",
		ZIndex = props.zIndex or 1,
	}, {
		VisibleBounds = if props.clampToBoundsEnabled == true
			then React.createElement("Frame", {
				AnchorPoint = Vector2.zero,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(vector.X, vector.Y),
				ref = ref2,
				Size = UDim2.fromOffset(vector_2.X, vector_2.Y),
			})
			else nil,

		TextOverlay = callback3(textOverlayEdit),
	})
end

return TextOverlayDisplay