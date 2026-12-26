local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local sources = require(parent.SocialLuaAnalytics).Analytics.Enums.Sources

local Enums = require(TrustedContacts.Enums)
local TrustedConnectionStatus = Enums.TrustedConnectionStatus
local useModalTexts = require(script.Parent.useModalTexts)
local useModalButtonActions = require(script.Parent.useModalButtonActions)

local TFActionsEnum = require(TrustedContacts.TrustedFriendActions.TFActionsEnum)

local Analytics = require(script.Parent.Parent.Parent.Analytics)
local useTCAnalytics = Analytics.useTCAnalytics
local EventNames = Analytics.EventNames

local TrustedContactsModal = require(script.Parent.TrustedContactsModal)

local normalizeTFActionsEnumToModalVariant = require(TrustedContacts.TrustedFriendActions.normalizeTFActionsEnumToModalVariant)

local FFlagTCLearnMoreLink = require(TrustedContacts.Flags.FFlagTCLearnMoreLink)
local FFlagTFUpdateAnalytics = require(TrustedContacts.Flags.FFlagTFUpdateAnalytics)

local FFlagEnableTrustedFriendsWizardVPCPrologue = require(TrustedContacts.Flags.FFlagEnableTrustedFriendsWizardVPCPrologue)
local FFlagLuaAppTrustedContactsVpcUseUfo = require(TrustedContacts.Flags.FFlagLuaAppTrustedContactsVpcUseUfo)

local Types = require(TrustedContacts.Common.Types)

local defineFastString = game:DefineFastString(
	"TrustedConnectionsLearnMoreLink",
	"https://help.roblox.com/hc/articles/37725513985812"
)

local list = {
	TrustedConnectionStatus.Friends,
	TrustedConnectionStatus.RequestReceived,
	TrustedConnectionStatus.TrustedFriends,
}

local function TrustedContactsModalContainer(props)
	local tfActionsEnum = props.tfActionsEnum
	local tfActionsEnumToModalVariant = React.useMemo(function()
		return if tfActionsEnum then normalizeTFActionsEnumToModalVariant(tfActionsEnum) else nil
	end, { tfActionsEnum })

	local fireAnalyticsEvent = useTCAnalytics({
		friendId = props.userId,
		modalVariant = tfActionsEnumToModalVariant,
		source = props.source,
		tfActionsEnum = if FFlagTFUpdateAnalytics then tfActionsEnum else nil,
	}).fireAnalyticsEvent

	local callback = React.useCallback(function()
		fireAnalyticsEvent(EventNames.TCUpsellCloseClicked)
		props.externalNavigation.closeModal()
	end, { fireAnalyticsEvent, props.externalNavigation })

	local localization = useLocalization({
		somethingIsWrongToast = "Feature.Toast.NetworkingError.SomethingIsWrong",
		linkCopiedToast = "Feature.Catalog.Toast.LinkCopied",
		learnMoreText = FFlagTCLearnMoreLink and "Feature.Friends.LinkText.LearnMore" or nil,
	})

	React.useEffect(function()
		if tfActionsEnumToModalVariant then
			fireAnalyticsEvent(EventNames.TCUpsellModalSeen)
		end
	end, { tfActionsEnumToModalVariant, fireAnalyticsEvent })

	local showGenericErrorModal = React.useCallback(function()
		props.externalNavigation.showToast(localization.somethingIsWrongToast)
	end, { localization.somethingIsWrongToast, props.externalNavigation })
	local flag = not (tfActionsEnumToModalVariant and table.find(list, tfActionsEnumToModalVariant))

	RoactUtils.Hooks.useEffectOnce(function()
		if FFlagTFUpdateAnalytics then
			fireAnalyticsEvent(EventNames.TCUpsellInvalidTrustedFriendState)
		end
		callback()
		showGenericErrorModal()
	end, flag)

	local modalTexts = useModalTexts(tfActionsEnumToModalVariant)

	local modalButtonActions = useModalButtonActions(props.userId, props.source, tfActionsEnum, {
		closeModal = callback,
		onRequestSent = props.onRequestSent,
		onRequestAccepted = props.onRequestAccepted,
		onAcknowledged = props.onAcknowledged,
		sentFromQrCode = props.sentFromQrCode,
		tokens = props.tokens,
		showGenericErrorModal = showGenericErrorModal,
		isShareLinkSender = props.modalVariantOverride == sources.ShareLinkSender,
		showToast = props.externalNavigation.showToast,
		shareUrl = props.externalNavigation.shareUrl,
		openAmpWizard =
			if FFlagEnableTrustedFriendsWizardVPCPrologue then props.externalNavigation.openAmpWizard else nil,

		openVpc = if FFlagLuaAppTrustedContactsVpcUseUfo then props.externalNavigation.openVpc else nil,
		dismissModal = if FFlagEnableTrustedFriendsWizardVPCPrologue then props.externalNavigation.closeModal else nil,

		fireAnalyticsEvent = fireAnalyticsEvent,
	})

	local v = if FFlagTCLearnMoreLink
		then React.useCallback(function()
			fireAnalyticsEvent(EventNames.TCUpsellLearnMoreClicked)
			props.externalNavigation.openWebView(defineFastString, "")
		end, { fireAnalyticsEvent, props.externalNavigation })
		else nil

	return tfActionsEnumToModalVariant
		and table.find(list, tfActionsEnumToModalVariant)
		and React.createElement(TrustedContactsModal, {
			isVerticallyConstrained = props.isVerticallyConstrained,
			userId = props.userId,
			source = props.source,
			headerText = modalTexts.header,
			descriptionText = modalTexts.description,
			modalButtonActions = modalButtonActions,
			onCloseModal = callback,
			learnMoreText = if FFlagTCLearnMoreLink then localization.learnMoreText else nil,
			onLearnMoreClick = if FFlagTCLearnMoreLink then v else nil,
		})
end

return TrustedContactsModalContainer