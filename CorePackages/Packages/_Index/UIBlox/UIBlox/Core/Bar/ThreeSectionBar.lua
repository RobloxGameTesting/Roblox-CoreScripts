local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local t = require(parent4.t)
local Cryo = require(parent4.Cryo)
local Roact = require(parent4.Roact)
local FitFrame = require(parent4.FitFrame)
local bindingValidator = require(parent2.Utility.bindingValidator)

local ThreeSectionBar = Roact.PureComponent:extend("ThreeSectionBar")
ThreeSectionBar.validateProps = t.strictInterface({
	BackgroundColor3 = t.optional(t.Color3),
	BackgroundTransparency = t.optional(t.union(t.number, bindingValidator(t.number))),
	barHeight = t.optional(t.number),
	contentPaddingLeft = t.optional(t.UDim),
	contentPaddingRight = t.optional(t.UDim),
	estimatedCenterWidth = t.optional(t.number),
	marginLeft = t.optional(t.number),
	marginRight = t.optional(t.number),
	onWidthChange = t.optional(t.callback),
	renderCenter = t.optional(t.callback),
	renderLeft = t.optional(t.callback),
	renderRight = t.optional(t.callback),

	automaticHeight = t.optional(t.boolean),

	sectionSpacing = t.optional(t.number),
})

ThreeSectionBar.defaultProps = {
	barHeight = 32,
	BackgroundTransparency = 0,
	marginLeft = 0,
	marginRight = 0,

	contentPaddingLeft = UDim.new(0, 0),
	contentPaddingRight = UDim.new(0, 0),
	renderLeft = nil,
	renderRight = nil,
	renderCenter = nil,

	onWidthChange = function()
		return nil
	end,
	estimatedCenterWidth = math.huge,
	automaticHeight = false,
	sectionSpacing = 8,
}

function ThreeSectionBar:init()
	self.leftWidth, self.updateLeftWidth = Roact.createBinding(0)
	self.rightWidth, self.updateRightWidth = Roact.createBinding(0)
	self.fullWidth, self.updateFullWidth = Roact.createBinding(0)

	function self.computeCenteredSize(list): UDim2
		local item, item2, item3 = list[1], list[2], list[3]

		local maxItem = math.max(item, item2)

		local vector2 = Vector2.new(item3 / 2, 0)
		local vector2_2 = Vector2.new(maxItem, 0)

		local distance = (vector2 - vector2_2).magnitude

		if not self.props.renderLeft or not self.props.renderRight then
			return UDim2.new(1, -maxItem, 1, 0)
		end

		return UDim2.new(0, distance * 2, 1, 0)
	end

	function self.computeBumpedPosition(list): UDim2
		local item, item2, item3 = list[1], list[2], list[3]

		local v = (item3 - item - item2) / 2

		return UDim2.new(0, item + v, 0.5, 0)
	end

	function self.computeBumpedSize(list): UDim2
		local item, item2 = list[1], list[2]

		return UDim2.new(1, -item - item2, 1, 0)
	end
end

function ThreeSectionBar:didUpdate()
	if not self.props.renderLeft then
		self.updateLeftWidth(0)
	end
	if not self.props.renderRight then
		self.updateRightWidth(0)
	end
end

function ThreeSectionBar:render()
	local vector2 = Vector2.new(0.5, 0.5)

	local udim = if not self.props.renderLeft and self.props.renderRight
		then UDim2.fromScale(0, 0.5)
		elseif self.props.renderLeft and not self.props.renderRight
		then UDim2.fromScale(1, 0.5)
		else UDim2.fromScale(0.5, 0.5)

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, self.props.barHeight),
		BackgroundColor3 = self.props.BackgroundColor3,
		BackgroundTransparency = self.props.BackgroundTransparency,
		BorderSizePixel = 0,
		AutomaticSize = if self.props.automaticHeight then Enum.AutomaticSize.Y else nil,

		[Roact.Change.AbsoluteSize] = function(guiObject)
			self.props.onWidthChange(guiObject.AbsoluteSize.X)
			self.updateFullWidth(guiObject.AbsoluteSize.X)
		end,
	}, {
		leftFrame = self.props.renderLeft and Roact.createElement(FitFrame.FitFrameHorizontal, {
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromScale(0, 0),
			BackgroundTransparency = 1,

			minimumSize = UDim.new(0, 200),
			height = UDim.new(1, 0),
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			contentPadding = self.props.contentPaddingLeft,
			margin = {
				top = 0,
				left = self.props.marginLeft,
				right = self.props.sectionSpacing,
				bottom = 0,
			},
			[Roact.Change.AbsoluteSize] = function(guiObject)
				self.updateLeftWidth(guiObject.AbsoluteSize.X)
			end,
		}, {
			leftContent = self.props.renderLeft(Cryo.Dictionary.join(self.props, {
				[Roact.Children] = {
					sizeConstraint = Roact.createElement("UISizeConstraint", {
						MaxSize = Roact.joinBindings({ self.leftWidth, self.rightWidth, self.fullWidth }):map(function(list): Vector2
							local _, item, item2 = list[1], list[2], list[3]

							local x = math.max(0, item2 - item - self.props.marginLeft)

							return Vector2.new(x, math.huge)
						end),
					}),
				},
			})),
		}),

		centerFrame = self.props.renderCenter and Roact.createElement(
			"Frame",
			{
				AnchorPoint = vector2,
				BackgroundTransparency = 1,

				Position = Roact.joinBindings({ self.leftWidth, self.rightWidth, self.fullWidth }):map(function(value)
					local centeredSize = self.computeCenteredSize(value)

					if math.abs(centeredSize.X.Offset) <= self.props.estimatedCenterWidth then
						return self.computeBumpedPosition(value)
					end
					return udim
				end),

				Size = Roact.joinBindings({ self.leftWidth, self.rightWidth, self.fullWidth }):map(function(value)
					local centeredSize = self.computeCenteredSize(value)

					if math.abs(centeredSize.X.Offset) <= self.props.estimatedCenterWidth then
						return self.computeBumpedSize(value)
					end
					return centeredSize
				end),
			},
			{
				UIPadding = Roact.createElement("UIPadding", {
					PaddingLeft = self.props.renderLeft and UDim.new(0, 0) or UDim.new(0, self.props.marginLeft),
					PaddingRight = self.props.renderRight and UDim.new(0, 0) or UDim.new(0, self.props.marginRight),
				}),
				["$layout"] = Roact.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				centerContent = self.props.renderCenter(self.props),
			}
		),

		rightFrame = self.props.renderRight and Roact.createElement(FitFrame.FitFrameHorizontal, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,

			minimumSize = UDim.new(0, 200),
			height = UDim.new(1, 0),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			contentPadding = self.props.contentPaddingRight,
			margin = {
				top = 0,
				left = self.props.sectionSpacing,
				right = self.props.marginRight,
				bottom = 0,
			},
			[Roact.Change.AbsoluteSize] = function(guiObject)
				self.updateRightWidth(guiObject.AbsoluteSize.X)
			end,
		}, {
			rightContent = self.props.renderRight(self.props),
		}),
	})
end

return ThreeSectionBar