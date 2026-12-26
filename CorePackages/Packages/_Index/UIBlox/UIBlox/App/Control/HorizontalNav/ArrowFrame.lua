local Package = script.Parent.Parent
local parent = Package.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)
local t = require(parent3.t)
local ArrowNav = require(Package.HorizontalNav.ArrowNav)
local NavigationDirection = require(Package.HorizontalNav.NavigationDirection)
local Images = require(parent.ImageSet.Images)

local iconsactionscycleLeft = Images["icons/actions/cycleLeft"]
local iconsactionscycleRight = Images["icons/actions/cycleRight"]

local ArrowFrame = Roact.PureComponent:extend("ArrowFrame")

ArrowFrame.validateProps = t.strictInterface({
	ZIndex = t.optional(t.number),
	isVisibleLeft = t.optional(t.union(t.boolean, t.table)),
	isVisibleRight = t.optional(t.union(t.boolean, t.table)),
	onPressHoldInputBegan = t.optional(t.callback),
	onPressHoldInputEnded = t.optional(t.callback),

	defaultUseProps = t.optional(t.strictInterface({
		scrollingFrameRef = t.table,
		buttonRefs = t.optional(t.table),
		buttonWidth = t.optional(t.number),
		padOutsideEdges = t.optional(t.boolean),
		numButtons = t.optional(t.number),
		buttonPadding = t.number,
		updateCanvasPosition = t.callback,
	})),
})

ArrowFrame.defaultProps = {
	ZIndex = 1,
	isVisibleRight = true,
	isVisibleLeft = true,
}

function ArrowFrame:init()
	self.state = { isHovered = false }

	function self.onMouseEnter()
		self:setState({ isHovered = true })
	end

	function self.onMouseLeave()
		self:setState({ isHovered = false })
	end
end

function ArrowFrame:render()
	local isVisibleLeft = self.props.isVisibleLeft
	local isVisibleRight = self.props.isVisibleRight
	local defaultUseProps = self.props.defaultUseProps
	local onPressHoldInputBegan = self.props.onPressHoldInputBegan
	local onPressHoldInputEnded = self.props.onPressHoldInputEnded

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = self.props.ZIndex,
		[Roact.Event.MouseEnter] = self.onMouseEnter,
		[Roact.Event.MouseLeave] = self.onMouseLeave,
	}, {
		ArrowLeft = Roact.createElement(ArrowNav, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, -6, 0.5, 0),
			Image = iconsactionscycleLeft,
			Visible = self.state.isHovered and isVisibleLeft,
			navDirection = NavigationDirection.IsLeft,
			defaultUseProps = defaultUseProps,
			onPressHoldInputBegan = onPressHoldInputBegan,
			onPressHoldInputEnded = onPressHoldInputEnded,
		}),

		ArrowRight = Roact.createElement(ArrowNav, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(1, -30, 0.5, 0),
			Image = iconsactionscycleRight,
			Visible = self.state.isHovered and isVisibleRight,
			navDirection = NavigationDirection.IsRight,
			defaultUseProps = defaultUseProps,
			onPressHoldInputBegan = onPressHoldInputBegan,
			onPressHoldInputEnded = onPressHoldInputEnded,
		}),
	})
end

return ArrowFrame