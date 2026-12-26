local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize

local Analytics = require(script.Parent.Parent.Parent.Analytics)
local useTCAnalytics = Analytics.useTCAnalytics
local EventNames = Analytics.EventNames

local contexts = require(parent.SocialLuaAnalytics).Analytics.Enums.Contexts

local FStringConnectionGraphCoreAmpNameSpace = require(parent.SharedFlags).FStringConnectionGraphCoreAmpNameSpace

local FFlagTCUpdateProfileCTAButton = require(parent.SharedFlags).FFlagTCUpdateProfileCTAButton

local Types = require(TrustedContacts.Common.Types)

local function TrustedFriendsVPCPrologue(props)
	local localization = useLocalization({
		cancel = "CommonUI.Controls.Action.Cancel",
		ask = "Feature.Friends.Label.Ask",
		askYourParent = "Feature.Friends.Label.AskYourParent",
		vpcRequired = "Feature.Friends.Label.AddFriendVPC",
	})

	local fireAnalyticsEvent = useTCAnalytics({ friendId = props.userId }).fireAnalyticsEvent

	local callback = React.useCallback(function()
		props.externalNavigation.closeModal()
	end, { props.externalNavigation })

	local onActivated = React.useCallback(function()
		fireAnalyticsEvent(EventNames.TrustedFriendsVPCCancelClicked)
		callback()
	end, { callback, fireAnalyticsEvent })

	local completionCallback = React.useCallback(function(_, _)
		if FFlagTCUpdateProfileCTAButton and props.completionCallback then
			props.completionCallback()
		end
	end, { if FFlagTCUpdateProfileCTAButton then props.completionCallback else nil })

	local onActivated2 = React.useCallback(
		function()
			fireAnalyticsEvent(EventNames.TrustedFriendsVPCAskClicked)
			callback()

			props.externalNavigation.openAmpWizard({
				featureName = "TriggerTrustedFriendVPCRecourse",
				completionCallback = completionCallback,
				recourseData = { targetUserId = props.userId },
				entryPointEventCtx = contexts.TrustedFriendsVPCPrologue,
				extraParameters = { { name = "targetUser", type = "UserId", value = props.userId } },
				nameSpace = FStringConnectionGraphCoreAmpNameSpace,
			})
		end,
		{
			fireAnalyticsEvent,
			callback,
			props.externalNavigation,
			props.userId,
			completionCallback,
		}
	)

	return React.createElement(Dialog.Root, { size = DialogSize.Small }, {
		Title = React.createElement(Dialog.Title, {
			LayoutOrder = 1,
			text = localization.askYourParent,
		}),
		Content = React.createElement(Dialog.Content, { LayoutOrder = 2 }, {
			Text = React.createElement(Dialog.Text, { Text = localization.vpcRequired }),
		}),
		Buttons = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = localization.ask,
					variant = ButtonVariant.Emphasis,
					onActivated = onActivated2,
				},
				{
					text = localization.cancel,
					variant = ButtonVariant.Standard,
					onActivated = onActivated,
				},
			},
		}),
	})
end

local function screen(p)
	return React.createElement(TrustedFriendsVPCPrologue, {
		userId = p.navigation.getParam("userId"),
		completionCallback = p.navigation.getParam("completionCallback"),
		externalNavigation = p.screenProps.externalNavigation,
	})
end

return { Screen = screen }