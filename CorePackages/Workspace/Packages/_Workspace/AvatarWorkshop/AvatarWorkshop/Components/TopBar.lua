local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local FFlagAlignSideSheetWindowCloseRight = require(parent.SharedFlags).FFlagAlignSideSheetWindowCloseRight
local FFlagAvatarWorkshopAlignCloseRight = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopAlignCloseRight)
local FFlagAvatarWorkshopFixHeaderTitleCutoff = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopFixHeaderTitleCutoff)

local function TopBar(props)
	local localization = useLocalization({ headerText = props.titleKey })

	local flexxbetween = (FFlagAlignSideSheetWindowCloseRight or FFlagAvatarWorkshopAlignCloseRight)
		and props.onBack == nil

	return (React.createElement(
		Foundation.View,
		{
			tag = if FFlagAvatarWorkshopFixHeaderTitleCutoff or FFlagAvatarWorkshopAlignCloseRight
				then {
					["row align-y-center gap-medium size-full-1200 padding-x-medium"] = true,
					["flex-x-between"] = flexxbetween,
				}
				else flexxbetween and "row align-y-center gap-medium size-full-1200 padding-x-medium flex-between" or "row align-y-center gap-medium size-full-1200 padding-x-medium",
		},
		{
			BackButton = if props.onBack
				then React.createElement(Foundation.Image, {
					tag = "size-600 radius-small",
					Image = "icons/navigation/pushBack",
					onActivated = props.onBack,
					testId = "avatar-workshop-back-button",
					LayoutOrder = 1,
				})
				else nil,

			CloseButton = if props.onBack or (FFlagAlignSideSheetWindowCloseRight or FFlagAvatarWorkshopAlignCloseRight) and props.hideClose
				then nil
				else React.createElement(Foundation.Image, {
					tag = "size-600 radius-small",
					Image = "icons/navigation/close",
					onActivated = props.onClose,
					testId = "avatar-workshop-close-button",
					LayoutOrder = if flexxbetween then 2 else 1,
				}),

			HeaderText = React.createElement(Foundation.Text, {
				tag = FFlagAvatarWorkshopAlignCloseRight
					and "fill auto-y text-title-large text-align-x-left text-truncate-end"
					or "auto-x text-title-large",

				Text = localization.headerText,
				LayoutOrder = if flexxbetween then 1 else 2,
			}),
		}
	))
end

return TopBar