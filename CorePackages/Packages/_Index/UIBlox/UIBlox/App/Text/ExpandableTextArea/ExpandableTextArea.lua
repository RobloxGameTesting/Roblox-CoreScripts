local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local Roact = require(parent5.Roact)
local Cryo = require(parent5.Cryo)
local RoactGamepad = require(parent5.RoactGamepad)
local t = require(parent5.t)
local withStyle = require(parent4.Core.Style.withStyle)

local SpringAnimatedItem = require(parent4.Utility.SpringAnimatedItem)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local Images = require(parent4.App.ImageSet.Images)
local GenericTextLabel = require(parent4.Core.Text.GenericTextLabel.GenericTextLabel)
local ExpandableTextUtils = require(parent4.Core.Text.ExpandableText.ExpandableTextUtils)

local withSelectionCursorProvider = require(parent3.SelectionImage.withSelectionCursorProvider)
local CursorType = require(parent3.SelectionCursor.CursorType)
local useCursorByType = require(parent3.SelectionCursor.useCursorByType)

local y = 30

local x = 5
local udim = UDim2.new(0, 36, 0, 36)
local udim_2 = UDim2.new(1, 0, 0, 36)

local gradientgradient_0_100 = Images["gradient/gradient_0_100"]
local truncate_arrowsactions_truncationExpand = Images["truncate_arrows/actions_truncationExpand"]
local truncate_arrowsactions_truncationCollapse = Images["truncate_arrows/actions_truncationCollapse"]

local springOptions = {
	dampingRatio = 1,
	frequency = 3.5,
}
local springOptions2 = {
	dampingRatio = 1,
	frequency = 3.5,
}

local wrapped = SpringAnimatedItem.wrap(ImageSetComponent.Label)
local ExpandableTextArea = Roact.PureComponent:extend("ExpandableTextArea")

ExpandableTextArea.validateProps = t.strictInterface({
	Text = t.optional(t.string),
	Position = t.optional(t.UDim2),
	compactNumberOfLines = t.optional(t.number),
	LayoutOrder = t.optional(t.number),
	width = t.optional(t.UDim),
	padding = t.optional(t.Vector2),
	onClick = t.optional(t.callback),

	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	frameRef = t.optional(t.table),
	gradientColor = t.optional(t.Color3),

	selectionCursor = t.table,

	isRoactGamepadEnabled = t.optional(t.boolean),
})

ExpandableTextArea.defaultProps = {
	compactNumberOfLines = 2,
	Text = "",
	isRoactGamepadEnabled = true,
}

function ExpandableTextArea:init()
	self.state = {
		isExpanded = false,
		frameWidth = 0,
	}

	function self.onClick()
		self:setState(function(p)
			return {
				isExpanded = not p.isExpanded,
			}
		end)
		if self.props.onClick then
			self.props.onClick(self.state.isExpanded)
		end
	end

	self.ref = Roact.createRef()
	self.layoutRef = Roact.createRef()
end

function ExpandableTextArea:getRef()
	return self.props.frameRef or self.ref
end

function ExpandableTextArea:applyFit(y2)
	local ref = self:getRef()
	if not ref.current then
		return
	end
	local current = ref.current
	local yOffset = y2 + y + x
	local width = self.props.width
	if width then
		current.Size = UDim2.new(width.Scale, width.Offset, 0, yOffset)
	else
		current.Size = UDim2.new(1, 0, 0, yOffset)
	end
end

function ExpandableTextArea:didMount()
	self.isMounted = true
	local current = self.layoutRef.current
	if current then
		local absoluteContentSize = current.AbsoluteContentSize
		self:applyFit(absoluteContentSize.y)
	end
end

function ExpandableTextArea:willUnmount()
	self.isMounted = false
end

function ExpandableTextArea:render()
	local text = self.props.Text
	local position = self.props.Position
	local compactNumberOfLines = self.props.compactNumberOfLines
	local layoutOrder = self.props.LayoutOrder
	local width = self.props.width
	local padding = self.props.padding
	local gradientColor = self.props.gradientColor
	local ref = self:getRef()

	y = padding and padding.Y or 30
	x = padding and padding.X or 5

	return withStyle(function(p)
		return withSelectionCursorProvider(function(_)
			local theme = p.Theme
			local font = p.Font
			local textSize = font.BaseSize * font.Body.RelativeSize
			local expandableTextHeights, v = ExpandableTextUtils.getExpandableTextHeights(
				font,
				self.state.frameWidth,
				text,
				compactNumberOfLines
			)

			local udim_3 = UDim2.new(1, 0, 0, v + x)
			local udim_4 = UDim2.new(1, 0, 0, expandableTextHeights + x)
			local flag = expandableTextHeights > v
			local v2 = not flag or self.state.isExpanded
			local udim_5 = v2 and udim_4 or udim_3
			local height = if v2 then 0 else 30

			local frame
			if self.props.isRoactGamepadEnabled and flag then
				frame = RoactGamepad.Focusable.Frame
			else
				frame = "Frame"
			end

			return Roact.createElement(
				frame,
				{
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = layoutOrder,
					Position = position,
					Size = width and UDim2.new(width.Scale, width.Offset, 0, 0) or UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					SelectionImageObject = self.props.selectionCursor,
					[Roact.Ref] = ref,
					[Roact.Change.AbsoluteSize] = function(guiObject)
						if self.state.frameWidth ~= guiObject.AbsoluteSize.X then
							self:setState({ frameWidth = guiObject.AbsoluteSize.X })
						end
					end,
					NextSelectionUp = self.props.NextSelectionUp,
					NextSelectionDown = self.props.NextSelectionDown,
					NextSelectionLeft = self.props.NextSelectionLeft,
					NextSelectionRight = self.props.NextSelectionRight,
					inputBindings = if self.props.isRoactGamepadEnabled and flag
						then {
							Activated = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonA, self.onClick),
						}
						else nil,
				},
				{
					Layout = Roact.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Vertical,
						Padding = UDim.new(0, 10),
						[Roact.Change.AbsoluteContentSize] = function(p)
							self:applyFit(p.AbsoluteContentSize.y)
						end,

						[Roact.Ref] = self.layoutRef,
					}),
					UIPadding = Roact.createElement("UIPadding", { PaddingTop = UDim.new(0, y) }),
					ExpandableContainer = Roact.createElement(SpringAnimatedItem.AnimatedFrame, {
						animatedValues = { height = udim_5.Y.Offset },
						mapValuesToProps = function(props)
							return {
								Size = UDim2.new(1, 0, udim_5.Y.Scale, props.height),
							}
						end,
						regularProps = {
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							ClipsDescendants = true,
							Size = udim_5,
							LayoutOrder = 0,
						},
						springOptions = springOptions,
					}, {
						DescriptionText = Roact.createElement(GenericTextLabel, {
							colorStyle = theme.TextDefault,
							fontStyle = font.Body,
							Size = udim_5,
							Text = text,
							TextSize = textSize,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextWrapped = true,
							BackgroundTransparency = 1,
						}),
						Gradient = flag and Roact.createElement(wrapped, {
							animatedValues = { height = height },
							mapValuesToProps = function(props)
								return {
									Size = UDim2.new(1, 0, 0, props.height),
								}
							end,
							regularProps = {
								Size = UDim2.new(1, 0, 0, 30),
								Position = UDim2.new(0, 0, 1, 0),
								AnchorPoint = Vector2.new(0, 1),
								BackgroundTransparency = 1,
								Image = gradientgradient_0_100,
								ImageColor3 = gradientColor or theme.BackgroundDefault.Color,
							},
							springOptions = springOptions2,
						}),
					}),
					ButtonContainer = flag and Roact.createElement("Frame", {
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 10),
						LayoutOrder = 1,
					}, {
						PressableButton = Roact.createElement("TextButton", {
							Position = UDim2.new(0, 0, 0, -24),
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							Size = udim_2,
							Text = "",
							[Roact.Event.Activated] = self.onClick,
						}, {
							DownArrow = Roact.createElement(ImageSetComponent.Label, {
								AnchorPoint = Vector2.new(0.5, 0),
								BackgroundTransparency = 1,
								BorderSizePixel = 0,
								Position = UDim2.new(0.5, 0, 0, 0),
								Image = udim_5 == udim_4 and truncate_arrowsactions_truncationCollapse
									or truncate_arrowsactions_truncationExpand,
								ImageColor3 = theme.IconEmphasis.Color,
								ImageTransparency = theme.IconEmphasis.Transparency,
								Size = udim,
							}),
						}),
					}),
				}
			)
		end)
	end)
end

return Roact.forwardRef(function(p, frameRef)
	local selectionCursor = useCursorByType(CursorType.RoundedRect)
	p = Cryo.Dictionary.join(p, { selectionCursor = selectionCursor })
	return Roact.createElement(
		ExpandableTextArea,
		Cryo.Dictionary.join(p, { frameRef = frameRef })
	)
end)