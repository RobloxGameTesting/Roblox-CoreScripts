local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local FFlagProfileAboutDetailsUseSheet = require(parent.SharedFlags).FFlagProfileAboutDetailsUseSheet
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

local useLocalization = Localization.Hooks.useLocalization
local View = Foundation.View
local Text = Foundation.Text
local Button = Foundation.Button
local InputSize = Foundation.Enums.InputSize
local ButtonVariant = Foundation.Enums.ButtonVariant

local icons = {
	x = "icons/brands/x",
	facebook = "icons/brands/facebook",
	youtube = "icons/brands/youtube",
	twitch = "icons/brands/twitch",
	guilded = "icons/brands/guilded",
}

local list = {
	"facebook",
	"x",
	"youtube",
	"twitch",
	"guilded",
}

local function SocialLinks(props)
	local text = FFlagTrustedFriendStarEnabled
		and FFlagProfileAboutDetailsUseSheet
		and props.isUserProfile
		and "text-title-medium"
		or "text-heading-small"

	local localization = useLocalization({ socialLinks = TextKeys.SocialLinks, noSocialLink = TextKeys.NoSocialLink })

	local children = {}
	if props.socialLinks then
		for layoutOrder, item in ipairs(list) do
			local socialLink = props.socialLinks[item]
			if socialLink and socialLink.target then
				children[item] = React.createElement(Button, {
					LayoutOrder = layoutOrder,
					Selectable = false,
					tag = "auto-y size-full-0 padding-left-small padding-right-small no-hover",
					text = socialLink.target,
					icon = icons[item],
					size = InputSize.Small,
					variant = ButtonVariant.Utility,
					onActivated = function() end,
				})
			end
		end
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col size-full-0 auto-y gap-small align-x-left",
	}, {
		SocialLinksTitle = React.createElement(Text, {
			LayoutOrder = 1,
			tag = `size-full-0 auto-y text-align-x-left {text}`,
			Text = localization.socialLinks,
		}),
		LinksContainer = if props.socialLinks
			then React.createElement(
				View,
				{ LayoutOrder = 2, tag = "row wrap size-full-0 auto-xy gap-small align-x-left" },
				children
			)
			else React.createElement(Text, {
				LayoutOrder = 2,
				tag = "auto-y size-full-0 text-align-x-left text-body-medium",
				Text = localization.noSocialLink,
			}),
	})
end

return SocialLinks