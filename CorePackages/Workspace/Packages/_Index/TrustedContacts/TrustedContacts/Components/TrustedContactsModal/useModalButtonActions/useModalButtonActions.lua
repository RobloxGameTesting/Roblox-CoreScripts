local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local TFActionsEnum = require(TrustedContacts.TrustedFriendActions.TFActionsEnum)

local useGetTFActionsCallbacks = require(script.Parent.useGetTFActionsCallbacks)

local FFlagTrustedFriendsLinkVPC = require(TrustedContacts.Flags.FFlagTrustedFriendsLinkVPC)

local function useModalButtonActions(p: string, _: string?, key, p2)
	local getTFActionsCallbacks = useGetTFActionsCallbacks(p, p2)

	local localization = useLocalization({
		cancel = "CommonUI.Controls.Action.Cancel",
		add = "Feature.Friends.Action.Add",
		addViaLink = "Feature.Friends.Button.AddViaLink",
		ok = "CommonUI.Controls.Action.OK",
		accept = "CommonUI.Controls.Action.Accept",
	})

	local result = React.useMemo(
		function()
			local v = {
				text = localization.cancel,
				onActivated = getTFActionsCallbacks.onCancelButtonPress,
				icon = nil,
				isLoading = false,
			}

			return {
				[TFActionsEnum.RemoveTrustedConnection] = {
					{
						text = localization.ok,
						onActivated = getTFActionsCallbacks.onOkButtonPress,
					},
				},
				[TFActionsEnum.AddTrustedConnectionViaLink] = {
					{ text = localization.addViaLink, onActivated = getTFActionsCallbacks.onAddViaLinkButtonPress },
					v,
				},
				[TFActionsEnum.AddTrustedFriendDoubleOptin] = {
					{ text = localization.add, onActivated = getTFActionsCallbacks.onSendTrustedConnectionRequest },
					v,
				},
				[TFActionsEnum.AddTrustedFriendWithVpc] = {
					{
						text = localization.add,
						icon = Foundation.Enums.IconName.LockClosed,
						onActivated = getTFActionsCallbacks.onOpenVPCProloguePress,
					},
					v,
				},
				[TFActionsEnum.AcceptTrustedFriendWithVpcRecipient] = {
					{
						text = localization.accept,
						icon = Foundation.Enums.IconName.LockClosed,
						onActivated = getTFActionsCallbacks.onOpenVPCProloguePress,
					},
					v,
				},
				[TFActionsEnum.AcceptTrustedFriendViaLink] = {
					{ text = localization.accept, onActivated = getTFActionsCallbacks.onAddTrustedFriendFromLink },
					v,
				},
				[TFActionsEnum.AcceptTrustedFriend] = {
					{ text = localization.accept, onActivated = getTFActionsCallbacks.onAcceptRequestReceived },
					v,
				},
				[TFActionsEnum.AcceptTrustedFriendViaLinkWithVpcRecipient] = if FFlagTrustedFriendsLinkVPC
					then {
						{
							text = localization.accept,
							icon = Foundation.Enums.IconName.LockClosed,
							onActivated = getTFActionsCallbacks.onAddTrustedFriendFromLinkWithVPC,
						},
						v,
					}
					else nil,

				[TFActionsEnum.AcceptTrustedFriendInvalid] = {
					{
						text = localization.accept,
						onActivated = function() end,
						isDisabled = true,
					},
					v,
				},
				[TFActionsEnum.PendingTrustedConnection] = {
					{
						text = localization.add,
						onActivated = function() end,
						isDisabled = true,
					},
					v,
				},
				[TFActionsEnum.PendingIncomingTrustedConnection] = {
					{
						text = localization.accept,
						onActivated = function() end,
						isDisabled = true,
					},
					v,
				},
			}
		end,
		{
			key,
			localization,
			getTFActionsCallbacks,
		}
	)
	return if key then result[key] else nil
end

return useModalButtonActions