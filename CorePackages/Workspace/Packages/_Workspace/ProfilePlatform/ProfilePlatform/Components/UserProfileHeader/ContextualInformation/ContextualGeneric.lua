local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local useLocalization = require(parent.Localization).Hooks.useLocalization

local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local PlayerContext = UIBlox.App.Indicator.PlayerContext

local TextKeys = require(ProfilePlatform.Common.TextKeys)
local Enums = require(ProfilePlatform.Common.Enums)

local function ContextualInformation(props)
	local localization = useLocalization({
		[Enums.ContextualTypes.AccountDeleted] = TextKeys.AccountDeleted,
		[Enums.ContextualTypes.IsYourself] = TextKeys.ThisIsYou,
		[Enums.ContextualTypes.PreviousUsername] = TextKeys.Previously,
		[Enums.ContextualTypes.YouAreFollowing] = TextKeys.YouAreFollowing,
		[Enums.ContextualTypes.FollowsYou] = TextKeys.FollowsYou,
		[Enums.ContextualTypes.PlayedTogether] = TextKeys.PlayedTogether,
		[Enums.ContextualTypes.OffNetworkFriendRequest] = TextKeys.FriendInvite,
		[Enums.ContextualTypes.SentFromQrCode] = TextKeys.FromQRCode,
		[Enums.ContextualTypes.SentFromExperience] = { TextKeys.SentFromWithContext, gameName = props.experienceName },
	})

	local contextualType = props.contextualType
	local entry = localization[contextualType]

	local iconsstatusplayerfollowing

	if
		contextualType == Enums.ContextualTypes.YouAreFollowing
		or contextualType == Enums.ContextualTypes.FollowsYou
	then
		iconsstatusplayerfollowing = Images["icons/status/player/following"]
	end

	return React.createElement(PlayerContext, {
		text = props.textOverride or entry,
		icon = props.iconOverride or iconsstatusplayerfollowing,
	})
end

return ContextualInformation