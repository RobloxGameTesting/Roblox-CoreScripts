local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local RoactGamepad = require(parent4.RoactGamepad)
local Roact = require(parent4.Roact)
local React = require(parent4.React)
local Cryo = require(parent4.Cryo)
local t = require(parent4.t)
local withStyle = require(parent3.Core.Style.withStyle)
local useStyle = require(parent3.Core.Style.useStyle)
local validateColorInfo = require(parent3.Core.Style.Validator.validateColorInfo)
local ImageSetComponent = require(parent3.Core.ImageSet.ImageSetComponent)

local validateButtonProps = require(script.Parent.validateButtonProps)

local VerticalScrollView = require(parent2.Container.VerticalScrollView)
local Images = require(parent2.ImageSet.Images)
local withSelectionCursorProvider = require(parent2.SelectionImage.withSelectionCursorProvider)
local CursorKind = require(parent2.SelectionImage.CursorKind)
local setDefault = require(parent3.Utility.setDefault)

local Cell = require(script.Parent.Cell)
local RoundedFrame = require(script.Parent.RoundedFrame)
local StyleDefaults = require(script.Parent.StyleDefaults)

local component_assetsdropshadow_17_8 = Images["component_assets/dropshadow_17_8"]

local BaseMenu = Roact.PureComponent:extend("BaseMenu")

BaseMenu.validateProps = t.strictInterface({
	buttonProps = validateButtonProps,
	width = t.optional(t.UDim),

	position = t.optional(t.union(t.UDim2, t.table)),

	anchorPoint = t.optional(t.Vector2),

	layoutOrder = t.optional(t.number),
	topElementRounded = t.optional(t.boolean),
	bottomElementRounded = t.optional(t.boolean),
	setFirstItemRef = t.optional(t.union(t.callback, t.table)),
	setFrameRef = t.optional(t.union(t.callback, t.table)),
	stayOnActivated = t.optional(t.boolean),
	maxHeight = t.optional(t.number),
	showDropShadow = t.optional(t.boolean),
	fixedListHeight = t.optional(t.number),

	isElementBackgroundVisible = t.optional(t.boolean),

	isElementDividerVisible = t.optional(t.boolean),

	elementHeight = t.optional(t.number),

	borderCornerRadius = t.optional(t.integer),

	background = t.optional(validateColorInfo),

	enableTokenOverride = t.optional(t.boolean),

	renderHeader = t.optional(t.callback),

	headerHeight = t.optional(t.number),

	selectionOrder = t.optional(t.number),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

BaseMenu.defaultProps = {
	width = UDim.new(1, 0),
	position = UDim2.new(0, 0, 0, 0),
	topElementRounded = true,
	bottomElementRounded = true,
	showDropShadow = false,
	fixedListHeight = nil,
	isElementBackgroundVisible = true,
	isElementDividerVisible = true,
	elementHeight = 56,
	borderCornerRadius = 4,
	enableTokenOverride = true,
	headerHeight = 0,
	isRoactGamepadEnabled = true,
}

function BaseMenu:init()
	self.gamepadRefs = self.props.isRoactGamepadEnabled and RoactGamepad.createRefCache() or {}
end

function BaseMenu:renderFixedHeightMenu(props, p, children)
	local fixedListHeight = props.fixedListHeight
	local offset = setDefault(props.borderCornerRadius, 8)
	local backgroundUIDefault = p.Theme.BackgroundUIDefault
	local result = setDefault(props.background, {
		Color = backgroundUIDefault.Color,
		Transparency = backgroundUIDefault.Transparency,
	})
	return Roact.createElement("Frame", {
		AnchorPoint = props.anchorPoint,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(props.width.Scale, props.width.Offset, 0, fixedListHeight),
		Position = props.position,
	}, {
		DropShadow = props.showDropShadow and Roact.createElement(ImageSetComponent.Label, {
			ZIndex = 2,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 16, 1, 16),
			Image = component_assetsdropshadow_17_8,
			ImageColor3 = p.Theme.DropShadow.Color,
			ImageTransparency = p.Theme.DropShadow.Transparency,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(16, 16, 16, 16),
		}) or nil,
		ContentFrame = Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundColor3 = result.Color,
			BackgroundTransparency = result.Transparency,
			ZIndex = 3,
		}, {
			UICorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, offset) }),
			ClippingFrame = Roact.createElement("Frame", {
				ZIndex = 4,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, -offset * 2),
				Position = UDim2.new(0, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				ClipsDescendants = true,
			}, {
				ScrollingFrame = Roact.createElement(VerticalScrollView, {
					canvasSizeY = UDim.new(0, #props.buttonProps * props.elementHeight),
					selectable = false,
				}, children),
			}),
		}),
	})
end

function BaseMenu:render()
	local headerHeight = self.props.headerHeight
	local sum = self.props.elementHeight * 7.5 + headerHeight
	local yOffset = #self.props.buttonProps * self.props.elementHeight + headerHeight
	local flag = false
	if yOffset >= sum then
		yOffset = sum
		flag = true
	end

	local maxHeight = self.props.maxHeight
	if maxHeight and maxHeight > 0 and maxHeight < yOffset then
		local difference = maxHeight - self.props.elementHeight * 0.5 - headerHeight
		local v = math.floor(difference / self.props.elementHeight)
		v = math.max(v, 1)
		yOffset = (v + 0.5) * self.props.elementHeight + headerHeight
		flag = true
	end

	local children = {}
	for layoutOrder, buttonProp in ipairs(self.props.buttonProps) do
		local joined = Cryo.Dictionary.join(buttonProp, {
			elementHeight = self.props.elementHeight,
			hasRoundTop = self.props.topElementRounded and layoutOrder == 1 and not flag,
			hasRoundBottom = self.props.bottomElementRounded and layoutOrder == #self.props.buttonProps and not flag,
			hasDivider = if self.props.isElementDividerVisible then layoutOrder < #self.props.buttonProps else false,
			layoutOrder = layoutOrder,
			inputBindingKey = Cryo.None,
			setButtonRef = layoutOrder == 1 and self.props.setFirstItemRef or nil,
			isElementBackgroundVisible = self.props.isElementBackgroundVisible,
			borderCornerRadius = self.props.borderCornerRadius,
			background = self.props.background,
		})
		if not self.props.isRoactGamepadEnabled then
			self.gamepadRefs[layoutOrder] = self.gamepadRefs[layoutOrder] or Roact.createRef()
		end

		local cursorKind = if joined.hasRoundBottom and joined.hasRoundTop
			then CursorKind.RoundedRectNoInset
			elseif joined.hasRoundBottom
			then CursorKind.BulletDown
			elseif joined.hasRoundTop
			then CursorKind.BulletUp
			else CursorKind.Square

		joined = Cryo.Dictionary.join(joined, {
			cursorKind = cursorKind,
			selectionOrder = self.props.selectionOrder,
		})

		children["cell " .. layoutOrder] = withSelectionCursorProvider(function(callback)
			return Roact.createElement(
				if self.props.isRoactGamepadEnabled then RoactGamepad.Focusable.Frame else "Frame",
				{
					Size = UDim2.new(self.props.width, UDim.new(0, self.props.elementHeight)),
					BackgroundTransparency = 1,
					LayoutOrder = layoutOrder,
					[Roact.Ref] = self.gamepadRefs[layoutOrder],
					NextSelectionUp = layoutOrder > 1 and self.gamepadRefs[layoutOrder - 1] or nil,
					NextSelectionDown = layoutOrder < #self.props.buttonProps and self.gamepadRefs[layoutOrder + 1]
						or nil,
					inputBindings = if self.props.isRoactGamepadEnabled
						then {
							Activated = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonA, buttonProp.onActivated, {
								key = buttonProp.inputBindingKey,
							}),
						}
						else nil,

					SelectionImageObject = callback(cursorKind),
				},
				{
					Cell = Roact.createElement(Cell, joined),
				}
			)
		end)
	end

	children.layout = Roact.createElement("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	return withStyle(function(p)
		local theme = p.Theme
		local backgroundUIDefault = theme.BackgroundUIDefault
		local background = setDefault(self.props.background, {
			Color = backgroundUIDefault.Color,
			Transparency = backgroundUIDefault.Transparency,
		})

		local isElementBackgroundVisible = self.props.isElementBackgroundVisible
		local v = flag and self.props.topElementRounded and isElementBackgroundVisible
		local v2 = flag and self.props.bottomElementRounded and isElementBackgroundVisible
		local sum = (v and 1 or 0) + (v2 and 1 or 0)

		local renderHeader = self.props.renderHeader
		local clipsDescendants = if not v and renderHeader then true else false

		if self.props.fixedListHeight then
			return self:renderFixedHeightMenu(self.props, p, children)
		end

		return Roact.createElement("Frame", {
			AnchorPoint = self.props.anchorPoint,
			BackgroundTransparency = 1,
			LayoutOrder = self.props.layoutOrder,
			Size = UDim2.new(self.props.width.Scale, self.props.width.Offset, 0, yOffset),
			Position = self.props.position,
		}, {
			DropShadow = self.props.showDropShadow and Roact.createElement(ImageSetComponent.Label, {
				ZIndex = 2,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 16, 1, 16),
				Image = component_assetsdropshadow_17_8,
				ImageColor3 = p.Theme.DropShadow.Color,
				ImageTransparency = p.Theme.DropShadow.Transparency,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(16, 16, 16, 16),
			}) or nil,

			Background = if v or v2
				then Roact.createElement(RoundedFrame, {
					zIndex = -1,
					background = background,
					topCornerRadius = if v then UDim.new(0, self.props.borderCornerRadius) else nil,
					bottomCornerRadius = if v2 then UDim.new(0, self.props.borderCornerRadius) else nil,
				})
				else nil,

			ClippingFrame = Roact.createElement("Frame", {
				ZIndex = 3,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, -(self.props.borderCornerRadius * sum)),
				Position = UDim2.fromScale(0, if v then 0.5 else 0),
				AnchorPoint = Vector2.new(0, if v then 0.5 else 0),
				ClipsDescendants = true,
			}, {
				HeaderFrame = if clipsDescendants
					then Roact.createElement("Frame", {
						Selectable = false,
						Size = UDim2.new(1, 0, 0, headerHeight),
						Position = UDim2.fromOffset(0, 0),
						AnchorPoint = Vector2.new(0, 0),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
					}, { Header = renderHeader() })
					else nil,

				ScrollingFrame = Roact.createElement("ScrollingFrame", {
					[Roact.Ref] = self.props.setFrameRef,
					Selectable = false,
					BackgroundTransparency = 1,
					Size = UDim2.new(
						1,
						if v then -4 else 0,
						1,
						if clipsDescendants then -headerHeight else 0
					),
					Position = if clipsDescendants then UDim2.fromOffset(0, headerHeight) else nil,
					BorderSizePixel = 0,
					ScrollBarThickness = if flag then 4 else 0,
					ScrollBarImageColor3 = theme.UIEmphasis.Color,
					ScrollBarImageTransparency = theme.UIEmphasis.Transparency,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					CanvasSize = UDim2.new(1, 0, 0, #self.props.buttonProps * self.props.elementHeight),
					ClipsDescendants = clipsDescendants,
				}, children),
			}),
		})
	end)
end

local function BaseMenuFn(props)
	local props2 = props
	if props.enableTokenOverride then
		local style = useStyle()
		local buttonProps = {}
		for i, buttonProp in ipairs(props.buttonProps) do
			buttonProps[i] = Cryo.Dictionary.join(buttonProp, StyleDefaults.getCellDefaultTokens(style))
		end
		props2 = Cryo.Dictionary.join(props2, StyleDefaults.getBaseMenuDefaultTokens(style), {
			buttonProps = buttonProps,
		})
	end
	return React.createElement(BaseMenu, props2)
end

return BaseMenuFn