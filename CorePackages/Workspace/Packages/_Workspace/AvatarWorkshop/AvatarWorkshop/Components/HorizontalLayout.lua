local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local DividerOrientation = Foundation.Enums.DividerOrientation
local FFlagAlignSideSheetWindowCloseRight = require(parent.SharedFlags).FFlagAlignSideSheetWindowCloseRight
local FFlagAvatarWorkshopAlignCloseRight = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopAlignCloseRight)

local function HorizontalLayout(props)
	return (React.createElement(
		Foundation.View,
		{ tag = "size-full-full" },
		{
			LeftPanel = React.createElement(Foundation.View, {
				tag = "col",
				Size = UDim2.fromScale(0.67, 1),
			}, {
				Header = React.createElement(
					Foundation.View,
					{ tag = "size-full-0 auto-y", LayoutOrder = 1 },
					{ HeaderSlot = props.headerSlot }
				),
				LeftItemContainer = React.createElement(
					Foundation.View,
					{ tag = "fill size-full-0", LayoutOrder = 2 },
					{ LeftItem = props.leftItemSlot }
				),
			}),

			RightPanel = React.createElement(Foundation.View, {
				tag = "position-top-right anchor-top-right",
				Size = UDim2.fromScale(0.32999999999999996, 1),
			}, { RightItem = props.rightItemSlot }),

			Divider = React.createElement(Foundation.Divider, {
				Position = UDim2.fromScale(0.67, 0),
				ZIndex = 2,
				orientation = DividerOrientation.Vertical,
			}),

			CloseButtonContainer = if (FFlagAlignSideSheetWindowCloseRight or FFlagAvatarWorkshopAlignCloseRight) and props.onClose
				then React.createElement(
					Foundation.View,
					{
						tag = "row align-y-center position-top-right anchor-top-right size-0-1200 auto-x padding-x-medium",
						ZIndex = 3,
					},
					{
						CloseButton = React.createElement(Foundation.Image, {
							tag = "size-600 radius-small",
							Image = "icons/navigation/close",
							onActivated = props.onClose,
							testId = "avatar-workshop-close-button",
						}),
					}
				)
				else nil,
		}
	))
end

return HorizontalLayout