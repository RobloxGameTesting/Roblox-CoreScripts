local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local FFlagProfileAboutDetailsUseSheet = require(parent.SharedFlags).FFlagProfileAboutDetailsUseSheet
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

local Text = Foundation.Text
local View = Foundation.View
local useLocalization = Localization.Hooks.useLocalization

local function NameHistory(props)
	local text = FFlagTrustedFriendStarEnabled
		and FFlagProfileAboutDetailsUseSheet
		and props.isUserProfile
		and "text-title-medium"
		or "text-heading-small"

	local localization = useLocalization({
		previousNames = TextKeys.PreviousNames,
		noPreviousName = TextKeys.NoPreviousName,
	})

	local text2
	if not props.nameHistory or #props.nameHistory == 0 then
		text2 = localization.noPreviousName
	else
		text2 = table.concat(props.nameHistory, ", ")
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col size-full-0 auto-y gap-small align-x-left",
	}, {
		Title = React.createElement(Text, {
			LayoutOrder = 1,
			tag = `size-full-0 auto-y text-align-x-left {text}`,
			Text = localization.previousNames,
		}),
		Content = React.createElement(Text, {
			LayoutOrder = 2,
			tag = "auto-y size-full-0 text-align-x-left text-body-medium text-wrap",
			Text = text2,
			RichText = true,
		}),
	})
end

return NameHistory