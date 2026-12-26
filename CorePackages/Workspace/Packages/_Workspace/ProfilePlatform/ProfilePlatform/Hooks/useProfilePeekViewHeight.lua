local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local Constants = require(ProfilePlatform.Common.Constants)
local Enums = require(ProfilePlatform.Common.Enums)
local useAboutSectionHeight = require(ProfilePlatform.Hooks.useAboutSectionHeight)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useDynamicSizeMargin = require(ProfilePlatform.Hooks.useDynamicSizeMargin)
local useCurrentlyPlayingSectionHeight = require(ProfilePlatform.Hooks.useCurrentlyPlayingSectionHeight)

local FFlagProfilePlatformAddCurrentlyPlaying = require(ProfilePlatform.Flags.FFlagProfilePlatformAddCurrentlyPlaying)

return function(p: number, flag: boolean)
	local tokens = useTokens()
	local dynamicSizeMargin = useDynamicSizeMargin()

	local profileJsonComponent = useProfileJsonComponent(Enums.Components.About)
	local description = React.useMemo(function()
		return profileJsonComponent.description
	end, { profileJsonComponent, profileJsonComponent.description })

	local aboutSectionHeight = useAboutSectionHeight(description, p, dynamicSizeMargin)

	local currentlyPlayingSectionHeight
	if FFlagProfilePlatformAddCurrentlyPlaying then
		local profileJsonComponent2 = useProfileJsonComponent(Enums.Components.CurrentlyPlaying)
		currentlyPlayingSectionHeight = useCurrentlyPlayingSectionHeight(profileJsonComponent2)
	end

	local result = React.useMemo(
		function()
			local sum = Constants.AVATAR_HEADSHOT_HEIGHT / 2 + tokens.Gap.Large

			local v = if flag then Constants.CONTEXTUAL_INFORMATION_HEIGHT + tokens.Gap.XXLarge else 0

			local SOCIAL_ROW_HEIGHT = Constants.SOCIAL_ROW_HEIGHT
			local CTA_BUTTON_HEIGHT = Constants.CTA_BUTTON_HEIGHT
			local v2 = (if aboutSectionHeight ~= 0 then tokens.Gap.XXLarge else 0) + 10
			if FFlagProfilePlatformAddCurrentlyPlaying then
				v2 += if currentlyPlayingSectionHeight ~= 0 then tokens.Gap.XXLarge else 0
			end
			return p * 0.75
				+ sum
				+ v
				+ SOCIAL_ROW_HEIGHT
				+ aboutSectionHeight
				+ CTA_BUTTON_HEIGHT
				+ v2
				+ (if FFlagProfilePlatformAddCurrentlyPlaying then currentlyPlayingSectionHeight else 0)
		end,
		{ p, flag, aboutSectionHeight, currentlyPlayingSectionHeight or 0 }
	)

	return result
end