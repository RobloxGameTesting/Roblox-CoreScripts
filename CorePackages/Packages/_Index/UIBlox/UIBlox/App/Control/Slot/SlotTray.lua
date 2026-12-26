local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local core = parent4.Core

local React = require(parent5.React)
local t = require(parent5.t)
local Otter = require(parent5.Otter)
local Cryo = require(parent5.Cryo)

local RoactGamepad = require(parent5.RoactGamepad)
local Focusable = RoactGamepad.Focusable

local TileSlot = require(script.Parent.TileSlot)
local useStyle = require(core.Style.useStyle)
local CursorKind = require(parent3.SelectionImage.CursorKind)
local useSelectionCursor = require(parent3.SelectionImage.useSelectionCursor)

local options = {
	dampingRatio = 1,
	frequency = 10,
}

local strictInterface = t.strictInterface({
	displayText = t.optional(t.string),
	thumbnail = t.optional(t.string),
	isDisabled = t.optional(t.boolean),
	isLoading = t.optional(t.boolean),
})

local strictInterface2 = t.strictInterface({
	slots = t.array(strictInterface),
	defaultSelectedSlotIndex = t.optional(t.integer),
	onChange = t.callback,
	width = t.optional(t.integer),
	darken = t.optional(t.boolean),

	onInputBegan = t.optional(t.callback),
	onInputEnded = t.optional(t.callback),

	scrollingFrameRef = t.optional(t.table),
	onFocusChanged = t.optional(t.callback),
	inputBindings = t.optional(t.table),
	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

local function useScrollingFrameMotor(ref, value: number?)
	local ref2 = React.useRef(nil)
	if ref2.current == nil then
		ref2.current = Otter.createSingleMotor(value or 0)
	end
	local current = ref2.current
	React.useEffect(function()
		current:onStep(function(x)
			if ref.current ~= nil then
				ref.current.CanvasPosition = Vector2.new(x, 0)
			end
		end)

		return function()
			current:destroy()
		end
	end, {})

	return current
end

local function SlotTray(props)
	local v = props.isRoactGamepadEnabled == nil or props.isRoactGamepadEnabled
	local ref = React.useRef({})
	local refs = if v then RoactGamepad.useRefCache() else ref.current

	local ref2 = React.useRef(nil)
	if props.scrollingFrameRef then
		ref2 = props.scrollingFrameRef
	end

	local width = props.width or 360

	local scrollingFrameMotor = useScrollingFrameMotor(ref2, 0)

	local state, setState = React.useState(props.defaultSelectedSlotIndex or 1)

	React.useEffect(function()
		local current = ref2.current

		if state == 0 or not current then
			return
		end

		local current2 = refs[state] and refs[state].current
		if not current2 then
			return
		end

		local x = current.CanvasPosition.X
		local x2 = current.AbsolutePosition.X
		local sum = x2 + width

		local x3 = current2.AbsolutePosition.X
		local difference = x3 + 48 + 24 - sum
		local difference2 = x3 - 24 - x2

		local sum2 = x + difference
		local sum3 = x + difference2

		if x < sum2 then
			scrollingFrameMotor:setGoal(Otter.spring(sum2, options))
		elseif x > sum3 then
			scrollingFrameMotor:setGoal(Otter.spring(sum3, options))
		end
	end, { state, width, refs, ref2, scrollingFrameMotor })

	local onActivated = React.useCallback(function(p)
		setState(p)
		props.onChange(p)
	end, { props.onChange })

	local xOffset = #props.slots * 48 + (#props.slots - 1) * 12 + 48

	local style = useStyle()
	local selectionImageObject = useSelectionCursor(CursorKind.RoundedSlot)

	assert(strictInterface2(props))
	local theme = style.Theme

	local mapped = Cryo.List.map(props.slots, function(props2, layoutOrder)
		if not v then
			refs[layoutOrder] = refs[layoutOrder] or React.createRef()
		end

		return React.createElement(if v then Focusable.Frame else "Frame", {
			key = "Slot" .. tostring(layoutOrder),
			LayoutOrder = layoutOrder,
			Size = UDim2.fromOffset(48, 48),
			BackgroundTransparency = 1,
			BorderSizePixel = 2,
			ref = refs[layoutOrder],
			NextSelectionRight = layoutOrder < #props.slots and refs[layoutOrder + 1] or nil,
			NextSelectionLeft = layoutOrder > 1 and refs[layoutOrder - 1] or nil,
			onFocusGained = if v
				then function()
					onActivated(layoutOrder)
				end
				else nil,

			SelectionImageObject = selectionImageObject,
		}, {
			Slot = React.createElement(TileSlot, {
				isSelected = state == layoutOrder,
				displayText = props2.displayText,
				thumbnail = props2.thumbnail,
				isLoading = props2.isLoading,
				isDisabled = props2.isDisabled,
				index = layoutOrder,
				onActivated = onActivated,
			}),
		})
	end)

	local element = React.createElement("UIListLayout", {
		key = "Layout",
		VerticalAlignment = Enum.VerticalAlignment.Center,
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 12),
	})
	table.insert(mapped, element)

	return React.createElement(if v then Focusable.ScrollingFrame else "ScrollingFrame", {
		Size = UDim2.fromOffset(width, 72),
		CanvasSize = UDim2.new(0, xOffset, 0, 72),
		BackgroundTransparency = 1,
		ScrollBarImageColor3 = theme.PlaceHolder.Color,
		ScrollBarImageTransparency = theme.PlaceHolder.Transparency,
		ScrollBarThickness = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ElasticBehavior = Enum.ElasticBehavior.Always,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ref = ref2,
		[React.Event.InputBegan] = props.onInputBegan,
		[React.Event.InputEnded] = props.onInputEnded,
		onFocusChanged = if v then props.onFocusChanged else nil,
		inputBindings = if v then props.inputBindings else nil,
		NextSelectionDown = props.NextSelectionDown,
		NextSelectionUp = props.NextSelectionUp,
		NextSelectionLeft = props.NextSelectionLeft,
		NextSelectionRight = props.NextSelectionRight,
		defaultChild = if v then refs[1] else nil,
		restorePreviousChildFocus = if v then true else nil,
	}, {
		SlotContainer = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = if props.darken then theme.Overlay.Color else theme.PlaceHolder.Color,
			BackgroundTransparency = if props.darken then theme.Overlay.Transparency else theme.PlaceHolder.Transparency,
		}, mapped),
	})
end

return SlotTray