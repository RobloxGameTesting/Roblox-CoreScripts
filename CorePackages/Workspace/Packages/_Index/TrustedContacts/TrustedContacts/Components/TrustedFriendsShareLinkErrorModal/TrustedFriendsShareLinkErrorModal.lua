local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)
local UserProfiles = require(parent.UserProfiles)

local useLocalization = require(parent.Localization).Hooks.useLocalization

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local ButtonVariant = Foundation.Enums.ButtonVariant

local FFlagTCShareLinkErrorModalTextRename = require(parent.SharedFlags).FFlagTCShareLinkErrorModalTextRename
local FFlagTCShareLinkWrongRecipient = require(parent.SharedFlags).FFlagTCShareLinkWrongRecipient

local function TrustedFriendsShareLinkErrorModal(props)
	local navigation = props.navigation
	local param = navigation.getParam("extraProps")

	local username
	if FFlagTCShareLinkWrongRecipient then
		local recipientUserId = param.recipientUserId
		local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
			userIds = if recipientUserId then { recipientUserId } else {},
			query = UserProfiles.Queries.userProfilesCombinedNameAndUsernameByUserIds,
		})
		if recipientUserId and userProfilesFetch.data then
			username = UserProfiles.Selectors.getUsernameFromId(userProfilesFetch.data, recipientUserId)
		else
			username = nil
		end
	end
	local localization = useLocalization({
		expiredTitle = "Feature.Friends.Title.TrustedFriendsExpiredLink",
		expiredDescription = FFlagTCShareLinkErrorModalTextRename
			and "Feature.Friends.Description.TrustedFriendsExpiredLink"
			or "Feature.Friends.Description.TrustedConnectionExpiredLink",
		invalidTitle = "Feature.Friends.Title.TrustedFriendsInvalidLink",
		invalidDescription = "Feature.Friends.Description.TrustedFriendsInvalidLink",

		wrongRecipientDescription =
			if username then { "Feature.Friends.Description.TrustedFriendsWrongAccount", username = username } else nil,
		ok = "CommonUI.Controls.Action.OK",
	})

	local onActivated = React.useCallback(function()
		navigation.pop()
		param.closeModal()
	end, { navigation, param.closeModal })

	return React.createElement(Dialog.Root, { size = DialogSize.Medium }, {
		Title = React.createElement(Dialog.Title, {
			LayoutOrder = 1,
			text = if param.errorType == "Expired" then localization.expiredTitle else localization.invalidTitle,
		}),
		BodyText = React.createElement(Dialog.Text, {
			LayoutOrder = 2,
			Text = if param.errorType == "Expired"
				then localization.expiredDescription
				elseif FFlagTCShareLinkWrongRecipient and username then localization.wrongRecipientDescription
				else localization.invalidDescription,
		}),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = localization.ok,
					variant = ButtonVariant.Emphasis,
					onActivated = onActivated,
				},
			},
		}),
	})
end

return TrustedFriendsShareLinkErrorModal