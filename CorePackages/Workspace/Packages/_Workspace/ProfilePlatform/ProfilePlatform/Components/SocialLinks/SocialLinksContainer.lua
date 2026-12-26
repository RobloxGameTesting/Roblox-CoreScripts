local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local SocialLinksCarousel = require(ProfilePlatform.Components.SocialLinks.SocialLinksCarousel)
local Enums = require(ProfilePlatform.Common.Enums)
local TextKeys = require(ProfilePlatform.Common.TextKeys)

local SocialMediaTypes = Enums.SocialMediaTypes

local Images = UIBlox.App.ImageSet.Images

local logos = {
	[SocialMediaTypes.Twitter] = Images["icons/brands/x"],
	[SocialMediaTypes.Facebook] = Images["icons/brands/facebook"],
	[SocialMediaTypes.Discord] = Images["icons/brands/discord"],
	[SocialMediaTypes.YouTube] = Images["icons/brands/youtube"],
	[SocialMediaTypes.Twitch] = Images["icons/brands/twitch"],
	[SocialMediaTypes.Guilded] = Images["icons/brands/guilded"],
	[SocialMediaTypes.X] = Images["icons/brands/x"],
}

local function SocialLinksContainer(p)
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.SocialLinks)
	local localization = useLocalization({
		facebook = TextKeys.Facebook,
		twitter = TextKeys.X,
		youtube = TextKeys.YouTube,
		twitch = TextKeys.Twitch,
		guilded = TextKeys.Guilded,
		discord = TextKeys.Discord,
		x = TextKeys.X,
	})

	local function fn(profileJsonComponent)
		local result = {}
		for key, item in pairs(profileJsonComponent) do
			local name = localization[key]
			local logo = logos[key]
			if item and logo then
				table.insert(result, {
					key = key,
					logo = logos[key],
					url = item.url,
					name = name,
				})
			end
		end
		return result
	end

	local items = React.useMemo(function()
		return fn(profileJsonComponent)
	end, { profileJsonComponent, localization })

	if #items > 0 then
		return React.createElement(SocialLinksCarousel, {
			layoutOrder = p.layoutOrder,
			items = items,
			title = p.title,
		})
	end
	return React.None
end

return SocialLinksContainer