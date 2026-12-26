local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local BuilderIcons = require(parent.BuilderIcons)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local FFlagProfileAboutDetailsUseSheet = require(parent.SharedFlags).FFlagProfileAboutDetailsUseSheet
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

local Text = Foundation.Text
local View = Foundation.View
local Icon = Foundation.Icon
local InputSize = Foundation.Enums.InputSize
local IconVariant = Foundation.Enums.IconVariant
local CircleI = BuilderIcons.Icon.CircleI

local useLocalization = Localization.Hooks.useLocalization

local function JoinYear(props)
	local text = FFlagTrustedFriendStarEnabled
		and FFlagProfileAboutDetailsUseSheet
		and props.isUserProfile
		and "text-title-medium"
		or "text-heading-small"

	if not props.joinDateTime or props.joinDateTime == "" then
		return nil
	end

	local year = string.match(props.joinDateTime, "^(%d%d%d%d)")
	if not year then
		return nil
	end

	local localization = useLocalization({
		statistics = TextKeys.Statistics,
		joinedInYear = { TextKeys.JoinedInYear, year = year },
	})

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col size-full-0 auto-y gap-small align-x-left",
	}, {
		Title = React.createElement(Text, {
			LayoutOrder = 1,
			tag = `size-full-0 auto-y text-align-x-left {text}`,
			Text = localization.statistics,
		}),
		Content = React.createElement(View, {
			LayoutOrder = props.layoutOrder,
			tag = "auto-xy size-0 row align-y-center gap-xsmall",
		}, {
			Icon = React.createElement(Icon, {
				LayoutOrder = 1,
				name = CircleI,
				size = InputSize.XSmall,
				variant = IconVariant.Filled,
			}),
			Text = React.createElement(Text, {
				LayoutOrder = 2,
				tag = "auto-xy size-0 text-align-x-left text-body-medium",
				Text = localization.joinedInYear,
			}),
		}),
	})
end

return JoinYear