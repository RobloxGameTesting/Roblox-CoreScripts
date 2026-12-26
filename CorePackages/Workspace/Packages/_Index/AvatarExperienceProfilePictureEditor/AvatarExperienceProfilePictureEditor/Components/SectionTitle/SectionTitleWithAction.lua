local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant

local SectionTitle = require(script.Parent.SectionTitle)
local SectionTitleLabel = require(script.Parent.SectionTitleLabel)

local function SectionTitleWithAction(props)
	local isBack = props.variant == "back"

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
	}, {
		TitleRow = React.createElement(View, {
			tag = "row align-y-center gap-xsmall auto-xy padding-y-xsmall",
			onActivated = props.onActivated,
		}, {
			Label = React.createElement(SectionTitleLabel, {
				title = props.title,
				leadingIconName = props.leadingIconName,
				layoutOrder = if isBack then 2 else 1,
			}),
			Chevron = React.createElement(Icon, {
				name = if isBack then IconName.ChevronLargeLeft else IconName.ChevronLargeRight,
				size = IconSize.Medium,
				variant = IconVariant.Filled,
				LayoutOrder = if isBack then 1 else 2,
			}),
		}),
	})
end

return SectionTitleWithAction