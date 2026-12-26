local parent = script.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local LuauPolyfill = require(parent4.LuauPolyfill)
local Object = LuauPolyfill.Object

local useStyle = require(parent3.Core.Style.useStyle)

local Constants = require(script.Parent.Constants)

local Types = require(script.Parent.Types)

return function(props, p)
	local style = useStyle()
	return Roact.createElement("Frame", {
		Size = if props.size then props.size else UDim2.new(1, 0, 1, 0),
		AutomaticSize = props.automaticSize,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
	}, {
		RoundedBackgroundWithTopAlignedToContent = if props.showRoundedBackground
			then Roact.createElement("Frame", {
				Size = props.roundedBackgroundSize or UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = props.roundedBackgroundTransparency or 1,
				BackgroundColor3 = props.roundedBackgroundColor or style.Theme.BackgroundUIDefault.Color,
				Position = props.roundedBackgroundPosition or UDim2.fromOffset(0, 0),
				ZIndex = 1,
			}, {
				Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			})
			else nil,

		Overlay = if props.showOverlay
			then Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 = style.Theme.BackgroundUIDefault.Color,
				BackgroundTransparency = Constants.ICON_TAB_PRESSED_TRANSPARENCY,
				ZIndex = 3,
			}, {
				Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			})
			else nil,

		Content = Roact.createElement(
			"Frame",
			{
				Size = if props.size then props.size else UDim2.new(1, 0, 1, 0),
				AutomaticSize = props.automaticSize,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				ZIndex = 2,
			},
			Object.assign(
				{},
				{
					Layout = Roact.createElement(
						"UIListLayout",
						Object.assign({}, {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = UDim.new(0, props.spacing or 0),
						})
					),
					Padding = if props.padding
						then Roact.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, props.padding.left or 0),
							PaddingRight = UDim.new(0, props.padding.right or 0),
							PaddingTop = UDim.new(0, props.padding.top or 0),
							PaddingBottom = UDim.new(0, props.padding.bottom or 0),
						})
						else nil,
				},
				p
			)
		),
	})
end