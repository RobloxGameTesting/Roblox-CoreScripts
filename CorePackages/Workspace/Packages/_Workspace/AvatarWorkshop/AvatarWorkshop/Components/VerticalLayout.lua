local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local function VerticalLayout(props)
	return (React.createElement(
		Foundation.View,
		{ tag = "col size-full-full" },
		{
			Header = React.createElement(
				Foundation.View,
				{ tag = "size-full-0 auto-y", LayoutOrder = 1 },
				{ HeaderSlot = props.headerSlot }
			),

			Content = React.createElement(
				Foundation.View,
				{ tag = "col fill size-full-0", LayoutOrder = 2 },
				{
					TopItemContainer = React.createElement(Foundation.View, {
						Size = UDim2.fromScale(1, 0.4),
					}, {
						TopItem = props.topItemSlot,
					}),

					Divider = React.createElement(Foundation.Divider, {
						Position = UDim2.fromScale(0, 0.4),
						ZIndex = 2,
					}),

					BottomItemContainer = React.createElement(Foundation.View, {
						tag = "position-bottom-left anchor-bottom-left",
						Size = UDim2.fromScale(1, 0.6),
					}, { BottomItem = props.bottomItemSlot }),
				}
			),

			Footer = if props.footerSlot
				then React.createElement(
					Foundation.View,
					{ tag = "size-full-0 auto-y", LayoutOrder = 3 },
					{ FooterSlot = props.footerSlot }
				)
				else nil,
		}
	))
end

return VerticalLayout