local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo
local useAnalytics = require(AppChat.Analytics.useAnalytics)
local useCallback = React.useCallback
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useEffectOnMount = require(parent.RoactUtils).Hooks.useEffectOnMount
local useIsLocalPlayerPartyVoiceEligible = require(parent.SquadsCore.Hooks).useIsLocalPlayerPartyVoiceEligible
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local useState = React.useState

local AppChatNetworking = require(parent.AppChatNetworking)
local EventNames = require(AppChat.Analytics.EventNames)

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector

local PartialModal = require(script.Parent.PartialModal)

local v = {
	conversationId = "",
	onDismissed = function() end,
	navigateToConversation = function(_) end,
	navigateToToast = function(_) end,
	titleKey = "Feature.Chat.Heading.CreateUnfilteredChatDialog",
	bodyKey = "Feature.Chat.Description.CreateUnfilteredChatDialog",
	bodyKeyWithVoice = "Feature.Chat.Description.CreateUnfilteredChatWithVoice",
	networkErrorTextKey = "Feature.Toast.NetworkingError.SomethingIsWrong",
	actionKey = "Feature.Chat.Action.Create",
	cancelAlertKey = "Feature.Chat.Action.Cancel",
}

local function CreateUnfilteredChatPartialModalContainer(p)
	local union = Cryo.Dictionary.union(v, p)
	local style = useStyle()
	local screenSize = useScreenSize()
	local layerCollector = useLayerCollector()
	if layerCollector and layerCollector.absoluteSize then
		screenSize = layerCollector.absoluteSize
	end
	local isButtonDisabled, setIsButtonDisabled = useState(false)
	local dispatch = useDispatch()
	local analytics = useAnalytics()
	local isLocalPlayerPartyVoiceEligible = useIsLocalPlayerPartyVoiceEligible()

	useEffectOnMount(function()
		if analytics then
			analytics.fireAnalyticsEvent(EventNames.ConversationUpgradeDialogRendered, {
				conversationId = union.conversationId,
			})
		end
	end)

	local localization = useLocalization({
		networkErrorText = union.networkErrorTextKey,
		titleText = union.titleKey,
		bodyText = union.bodyKey,
		bodyTextWithVoice = union.bodyKeyWithVoice,
		actionText = union.actionKey,
		cancelAlertText = union.cancelAlertKey,
	})

	local callback = useCallback(function()
		union.navigateToToast(localization.networkErrorText)
	end, { union.navigateToToast, localization.networkErrorText })

	local onActivated = useCallback(
		function()
			if analytics then
				analytics.fireAnalyticsEvent(EventNames.ConversationUpgradeDialogActionClicked, {
					conversationId = union.conversationId,
				})
			end
			setIsButtonDisabled(true)
			dispatch(AppChatNetworking.rodux.DuplicateConversation.API(union.conversationId, "trusted_comms"))
				:andThen(function(p)
					local responseBody = p.responseBody

					local id = responseBody
						and responseBody.conversations
						and responseBody.conversations[1]
						and responseBody.conversations[1].id
					if id then
						union.navigateToConversation(id)
					else
						callback()
					end
				end)
				:catch(function()
					callback()
				end)
				:finally(function()
					setIsButtonDisabled(false)
				end)
		end,
		{ dispatch, setIsButtonDisabled, callback, union.navigateToConversation, union.conversationId, analytics }
	)
	local onDismissed = useCallback(function()
		if analytics then
			analytics.fireAnalyticsEvent(EventNames.ConversationUpgradeDialogDismissed, {
				conversationId = union.conversationId,
			})
		end
		union.onDismissed()
	end, { union.onDismissed, analytics, union.conversationId })

	return React.createElement(PartialModal, {
		titleText = localization.titleText,
		bodyText = if isLocalPlayerPartyVoiceEligible then localization.bodyTextWithVoice else localization.bodyText,
		actionText = localization.actionText,
		cancelAlertText = localization.cancelAlertText,
		isButtonDisabled = isButtonDisabled,
		screenSize = screenSize,
		onActivated = onActivated,
		onDismissed = onDismissed,
		style = style,
	})
end

return memo(CreateUnfilteredChatPartialModalContainer)