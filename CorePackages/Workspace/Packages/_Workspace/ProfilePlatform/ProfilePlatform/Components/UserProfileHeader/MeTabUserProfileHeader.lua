local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local UIBlox = require(parent.UIBlox)
local HorizontalPageMargin = UIBlox.App.Container.HorizontalPageMargin

local UserTile = require(parent.UserTile).UserTile
local LayoutMode = require(parent.UserTile).LayoutMode

local Enums = require(ProfilePlatform.Common.Enums)
local Constants = require(ProfilePlatform.Common.Constants)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)

local SocialChipCountsRowContainer = require(ProfilePlatform.Components.UserProfileHeader.SocialChipCountsRow).SocialChipCountsRowContainer
local CTARow = require(ProfilePlatform.Components.CTARow)

local SharedFlags = require(parent.SharedFlags)

local FFlagEnableFontStylisticAlternativesOnSocialScreens = SharedFlags.FFlagEnableFontStylisticAlternativesOnSocialScreens
local FFlagEnableSocialTabsPage = SharedFlags.FFlagEnableSocialTabsPage

local function MeTabUserProfileHeader(props)
	local tokens = useTokens()
	local profileWrapperContext = useProfileWrapperContext()
	local profileFormFactor = useProfileFormFactor()

	local profileId = profileWrapperContext.profileId
	local isWide = profileFormFactor.formFactor == Enums.ProfileFormFactor.Wide

	local profileJsonComponent = useProfileJsonComponent(Enums.Components.UserProfileHeader) or {}
	local names = profileJsonComponent.names or {}
	local username = names.username or ""
	local hasCounts = profileJsonComponent.counts ~= nil

	local subtitle
	if username ~= "" then
		subtitle = if FFlagEnableFontStylisticAlternativesOnSocialScreens
			then `<font features="zero, ss03">@{username}</font>`
			else "@" .. username
	end

	local AVATAR_HEADSHOT_HEIGHT = if isWide then 128 else Constants.AVATAR_HEADSHOT_HEIGHT
	local identity = React.createElement(View, {
		tag = {
			grow = isWide,
			["size-full-0"] = not isWide,
		},
		Size =
			if isWide then UDim2.fromOffset(0, AVATAR_HEADSHOT_HEIGHT) else UDim2.new(1, 0, 0, AVATAR_HEADSHOT_HEIGHT),
		LayoutOrder = 1,
	}, {
		UserTile = React.createElement(UserTile, {
			userId = profileId,
			title = names.primaryName or "",
			subtitle = subtitle,
			isPremium = profileJsonComponent.isPremium,
			isVerified = profileJsonComponent.isVerified,
			isRobloxAdmin = profileJsonComponent.isRobloxAdmin,
			layoutMode = LayoutMode.wide,
			userPresenceType = nil,

			titleStyle = if isWide then tokens.Typography.HeadingLarge else tokens.Typography.HeadingSmall,
			subtitleStyle = if isWide then tokens.Typography.BodyLarge else tokens.Typography.BodyMedium,
		}),
	})

	local actions = React.createElement(View, {
		tag = {
			["grow auto-y"] = isWide,
			["size-full-0 auto-y"] = not isWide,
		},
		LayoutOrder = 2,
	}, {
		Actions = React.createElement(CTARow, { layoutOrder = 1 }),
	})

	return React.createElement(View, {
		tag = {
			["col size-full-0 auto-y"] = true,

			["gap-xxlarge"] = isWide,
			["gap-large"] = not isWide,
		},
		LayoutOrder = props.layoutOrder,
	}, {
		HeaderBlock = React.createElement(HorizontalPageMargin, {
			size = UDim2.new(1, 0, 0, 0),
			backgroundTransparency = 1,
			useAutomaticSizing = true,
			layoutOrder = 1,
		}, {
			Row = React.createElement(View, {
				tag = {
					["row align-y-center gap-medium size-full-0 auto-y"] = isWide,
					["col gap-medium size-full-0 auto-y"] = not isWide,
				},
			}, {
				Identity = identity,
				Actions = actions,
			}),
		}),
		SocialCountsRow = if hasCounts
			then React.createElement(SocialChipCountsRowContainer, {
				size = UDim2.fromScale(1, 0),
				layoutOrder = 2,
				title = if FFlagEnableSocialTabsPage then `@{username}` else nil,
			})
			else nil,
	})
end

return MeTabUserProfileHeader