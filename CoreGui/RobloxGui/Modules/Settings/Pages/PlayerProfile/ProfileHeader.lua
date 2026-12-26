local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)

local Foundation = require(CorePackages.Packages.Foundation)
local View = Foundation.View
local Enums = require(CorePackages.Workspace.Packages.ProfilePlatform.Enums)
local useProfileJsonComponent = require(CorePackages.Workspace.Packages.ProfilePlatform.useProfileJsonComponent)
local ProfileWrapperContext = require(CorePackages.Workspace.Packages.ProfilePlatform.ProfileWrapperContext)
local AvatarHeadshotComponent = require(CorePackages.Workspace.Packages.ProfilePlatform.AvatarHeadshotComponent)
local SocialChipCountsRow = require(CorePackages.Workspace.Packages.ProfilePlatform.SocialChipCountsRow)

local function fn(profileJsonComponent, profileWrapper, flag: boolean?) -- 1 equivalent call inferred from this helper
	local primaryName = profileJsonComponent.names.primaryName or ""

	if profileWrapper.profileUserNickname and flag and profileWrapper.profileUserNickname ~= "" then
		return profileWrapper.profileUserNickname .. " (" .. primaryName .. ")"
	end

	return primaryName
end

local function ProfileHeader(props)
	local profileWrapper = React.useContext(ProfileWrapperContext)

	local profileJsonComponent = useProfileJsonComponent(Enums.Components.UserProfileHeader)
	local hasCounts = profileJsonComponent.counts ~= nil

	return React.createElement(View, {
		tag = "size-full-0 auto-y col gap-large",
		LayoutOrder = props.layoutOrder,
	}, {
		AvatarHeadshotComponent = React.createElement(AvatarHeadshotComponent, {
			userId = props.profileId,
			primaryName = fn(profileJsonComponent, profileWrapper), -- inferred equivalent call
			username = profileJsonComponent.names.username,
			isPremium = profileJsonComponent.isPremium,
			isVerified = profileJsonComponent.isVerified,
			isRobloxAdmin = profileJsonComponent.isRobloxAdmin,
			layoutOrder = 1,
		}),
		SocialCountsRow = if hasCounts
			then React.createElement(SocialChipCountsRow, {
				size = UDim2.fromScale(1, 0),
				layoutOrder = 2,
			})
			else nil,
	})
end

return React.memo(ProfileHeader)