local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local React = require(parent.React)
local useDesignTokens = require(parent.Style).useDesignTokens
local InfoCarouselCell = require(script.Parent.InfoCarouselCell)

local function InfoCarousel(props)
	local designTokens = useDesignTokens()
	local padding = props.padding or designTokens.Size.Size_600

	local state, setState = React.useBinding(0)

	local function fn(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end

	local children = {}
	for i, v in props.data do
		children["Cell" .. i] = React.createElement(InfoCarouselCell, {
			LayoutOrder = i * 2,
			headerText = v.headerText,
			bodyText = v.bodyText,
			icon = v.icon,
			iconSize = props.iconSize,
			onActivated = v.onActivated,
			padding = props.cellPadding,
		})
		if i < #props.data then
			children["Divider" .. i] = React.createElement("Frame", {
				LayoutOrder = i * 2 + 1,
				Size = state:map(function(value: number)
					return UDim2.fromOffset(1, value / 2)
				end),
				BorderColor3 = designTokens.Color.Stroke.Emphasis.Color3,
				BackgroundTransparency = designTokens.Color.Stroke.Emphasis.Transparency,
				BorderSizePixel = 0,
			})
		end
	end

	return React.createElement("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = 0,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		[React.Change.AbsoluteSize] = fn,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, padding),
		}),
		Cells = React.createElement(React.Fragment, {}, children),
	})
end

return InfoCarousel