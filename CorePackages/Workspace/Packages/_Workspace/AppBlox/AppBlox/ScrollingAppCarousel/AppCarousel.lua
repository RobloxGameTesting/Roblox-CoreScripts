local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local Roact = require(parent.Roact)

local AppCarousel = Roact.PureComponent:extend("AppCarousel")

function AppCarousel:render()
	local carouselHeight = self.props.carouselHeight
	local canvasWidth = self.props.canvasWidth
	local items = self.props.items
	local onChangeCanvasPosition = self.props.onChangeCanvasPosition
	local onRefCallback = self.props.onRefCallback

	local canvasPosition = self.props.canvasPosition
	local scrollingEnabled = not self.props.scrollingAnimationActive
	local shouldExpandToFitContentHeight = self.props.shouldExpandToFitContentHeight

	return Roact.createElement("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, carouselHeight),
		AutomaticSize = if shouldExpandToFitContentHeight then Enum.AutomaticSize.Y else nil,
		ScrollBarThickness = 0,
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		CanvasSize = UDim2.new(0, canvasWidth, 0, carouselHeight),
		AutomaticCanvasSize = if shouldExpandToFitContentHeight then Enum.AutomaticSize.Y else nil,
		CanvasPosition = canvasPosition,
		ScrollingEnabled = scrollingEnabled,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ElasticBehavior = Enum.ElasticBehavior.Always,
		Selectable = false,
		[Roact.Change.CanvasPosition] = onChangeCanvasPosition,
		[Roact.Ref] = onRefCallback,
	}, items)
end

return AppCarousel