local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local FFlagAlignSideSheetWindowCloseRight = require(parent.SharedFlags).FFlagAlignSideSheetWindowCloseRight

local function TopBar(props)
	local localization = useLocalization({ headerText = "Feature.AvatarSwitcher.Heading.SwitchAvatar" })

	return (React.createElement(Foundation.View, {
		tag = {
			["row flex-x-between align-y-center gap-medium size-full-1200 padding-x-medium"] = FFlagAlignSideSheetWindowCloseRight,
			["row align-y-center gap-medium size-full-1200 padding-x-medium"] = not FFlagAlignSideSheetWindowCloseRight,
		},
	}, {
		CloseButton = if FFlagAlignSideSheetWindowCloseRight and props.hideClose
			then nil
			else React.createElement(Foundation.Image, {
				tag = "size-600 radius-small",
				Image = "icons/navigation/close",
				onActivated = props.onClose,
				LayoutOrder = if FFlagAlignSideSheetWindowCloseRight then 2 else nil,
			}),

		HeaderText = React.createElement(Foundation.Text, {
			tag = "auto-x text-title-large",
			Text = localization.headerText,
			LayoutOrder = if FFlagAlignSideSheetWindowCloseRight then 1 else 2,
		}),
	}))
end

return TopBar