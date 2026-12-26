local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FriendsOnlyShareDialog = require(BuildExperience.Components.ShareAudience.FriendsOnlyShareDialog)
local PlaytestersOnlyShareDialog = require(BuildExperience.Components.ShareAudience.PlaytestersOnlyShareDialog)

local useExperienceShareFlow = require(BuildExperience.utils.useExperienceShareFlow)

local function ExperienceShareOverlays(props)
	local localization = useLocalization({
		shareLinkError = LocalizationStrings.PRIVATE_INVITES_SHARE_LINK_ERROR,
	})
	local shareLinkError = localization.shareLinkError

	return React.createElement(React.Fragment, nil, {
		FriendsOnlyShareDialog = if props.activeDialog == "friends"
			then React.createElement(FriendsOnlyShareDialog, {
				onCancel = props.onCancel,
				onShare = props.onConfirmFriends,
			})
			else nil,

		PlaytestersOnlyShareDialog = if props.activeDialog == "playtesters"
			then React.createElement(PlaytestersOnlyShareDialog, {
				onCancel = props.onCancel,
				onShare = props.onConfirmPlaytesters,
				errorText = if props.hasShareError then shareLinkError else nil,
			})
			else nil,
	})
end

return ExperienceShareOverlays