local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)

local AppPage = require(parent.RobloxAppEnums).AppPage

local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize

local useNavigation = require(parent.Navigation).useNavigation

local TrustedContactsModalContainer = require(script.Parent.TrustedContactsModalContainer)

local useTrustedFriendAction = require(TrustedContacts.TrustedFriendActions.useTrustedFriendAction)
local TFActionsEnum = require(TrustedContacts.TrustedFriendActions.TFActionsEnum)

local Analytics = require(TrustedContacts.Analytics)
local useTCAnalytics = Analytics.useTCAnalytics
local EventNames = Analytics.EventNames

local FFlagTFUpdateAnalytics = require(TrustedContacts.Flags.FFlagTFUpdateAnalytics)
local FFlagTFPassQRCodeSource = require(TrustedContacts.Flags.FFlagTFPassQRCodeSource)

local Types = require(TrustedContacts.Common.Types)

local function TrustedFriendsCardWithActionsCheck(props)
	local navigation = useNavigation()
	local userId = props.userId

	local trustedFriendAction = useTrustedFriendAction({
		userId = userId,
		tokens = props.tokens,
		sentFromQrCode = if FFlagTFPassQRCodeSource then props.sentFromQrCode else nil,
	})

	local isLoading = trustedFriendAction.isLoading
	local enum = trustedFriendAction.enum

	local fireAnalyticsEvent = if FFlagTFUpdateAnalytics
		then useTCAnalytics({
			friendId = userId,
			source = props.source,
			tfActionsEnum = enum,
		}).fireAnalyticsEvent
		else nil

	local callback = React.useCallback(function()
		if FFlagTFUpdateAnalytics then
			fireAnalyticsEvent(EventNames.TCUpsellAgePrecheckTriggered)
		end

		props.externalNavigation.openFacialAgeEstimationUpsell({
			onSuccess = function()
				if FFlagTFUpdateAnalytics then
					fireAnalyticsEvent(EventNames.TCUpsellAgePrecheckSucceeded)
				end
				navigation.replace(AppPage.TrustedFriendsUserModal, {})
			end,
			onFailure = function()
				if FFlagTFUpdateAnalytics then
					fireAnalyticsEvent(EventNames.TCUpsellAgePrecheckFailed)
				end
				props.externalNavigation.closeModal()
			end,
		})
	end, { navigation, props.externalNavigation, fireAnalyticsEvent })

	local isUnlockTrustedFriendByFAE = enum == TFActionsEnum.UnlockTrustedFriendByFAE

	RoactUtils.Hooks.useEffectOnce(function()
		callback()
	end, isUnlockTrustedFriendByFAE)

	if isUnlockTrustedFriendByFAE then
		return nil
	end

	if isLoading then
		return React.createElement(Foundation.View, { tag = "position-center-center auto-xy" }, {
			LoadingIcon = React.createElement(Foundation.Loading, {
				LayoutOrder = 1,
				size = IconSize.Large,
			}),
		})
	end

	return React.createElement(TrustedContactsModalContainer, {
		userId = props.userId,
		source = props.source,
		tokens = props.tokens,
		sentFromQrCode = props.sentFromQrCode,
		isVerticallyConstrained = props.isVerticallyConstrained,
		onRequestSent = props.onRequestSent,
		onRequestAccepted = props.onRequestAccepted,
		onAcknowledged = props.onAcknowledged,
		externalNavigation = props.externalNavigation,
		tfActionsEnum = enum,
	})
end

return TrustedFriendsCardWithActionsCheck