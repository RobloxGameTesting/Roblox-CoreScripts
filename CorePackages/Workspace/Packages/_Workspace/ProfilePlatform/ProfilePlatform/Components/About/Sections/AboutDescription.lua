local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local Localization = require(parent.Localization)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local useLocalization = Localization.Hooks.useLocalization
local FFlagProfileAboutDetailsUseSheet = require(parent.SharedFlags).FFlagProfileAboutDetailsUseSheet
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

local function AboutDescription(props)
	local text = FFlagTrustedFriendStarEnabled and props.isUserProfile and "text-title-medium" or "text-heading-small"

	local localization = useLocalization({
		about = TextKeys.About,
		aboutHeading = { TextKeys.AboutDetailsHeading, name = props.name },
		noBioYet = TextKeys.NoBioYet,
		bio = if FFlagTrustedFriendStarEnabled then TextKeys.Bio else nil,
	})

	local text2 = props.description
	if text2 == nil or text2 == "" then
		text2 = localization.noBioYet
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col size-full-0 auto-y gap-small align-x-left",
	}, {
		AboutTitle = if not FFlagProfileAboutDetailsUseSheet then React.createElement(Text, {
				LayoutOrder = 1,
				tag = "size-full-0 auto-y text-heading-small text-align-x-left",
				Text = if props.name then localization.aboutHeading else localization.about,
			})
			elseif FFlagTrustedFriendStarEnabled and props.isUserProfile then React.createElement(Text, {
				LayoutOrder = 1,
				tag = `size-full-0 auto-y text-align-x-left {text}`,
				Text = localization.bio,
			})
			else nil,

		AboutDescription = React.createElement(Text, {
			LayoutOrder = 2,
			tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left",
			Text = text2,
		}),
	})
end

return AboutDescription