local IXPService = game:GetService("IXPService")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local useNavigationFocus = require(parent.Navigation).useNavigationFocus
local RoactNavigation = require(parent.RoactNavigation)

local useUserExperiment = require(parent.RoactAppExperiment).useUserExperiment
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local AppPage = require(parent.RobloxAppEnums).AppPage
local default = require(parent.LoggingProtocol).default

local NotificationsUpsell = require(parent.NotificationsUpsell)
local useChatIsVisible = require(AppChat.Hooks.useChatIsVisible)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)
local PushUpsellEventConfig = NotificationsUpsell.PushUpsellEventConfig
local ModalEventConstants = NotificationsUpsell.ModalEventConstants
local setupPushNotificationsUpsell = NotificationsUpsell.setupPushNotificationsUpsell
local NotificationsUpsellConstants = NotificationsUpsell.NotificationsUpsellConstants

local GetFStringPushUpsellChatVariantName = require(parent.SharedFlags).GetFStringPushUpsellChatVariantName

local function CheckAndOpenChatPushUpsell()
	local navigationFocus = useNavigationFocus()
	local navigation = useNavigation()
	local chatIsVisible = useChatIsVisible()
	local isInExperience = useIsInExperience()
	local state, setState = React.useState(false)

	local userExperiment = useUserExperiment({ AppUserLayers.SocialAppChat }, function(pushUpsellChatVariants)
		local pushUpsellChatVariants2 = pushUpsellChatVariants[AppUserLayers.SocialAppChat] or {}
		local fStringPushUpsellChatVariantName = GetFStringPushUpsellChatVariantName()
		return {
			pushUpsellChatVariant = pushUpsellChatVariants2[fStringPushUpsellChatVariantName] or -1,
		}
	end)

	React.useEffect(function()
		local listener = navigation.addListener(RoactNavigation.Events.WillBlur, function(p)
			if p.action.routeName == "ChatConversation" then
				setState(true)
			end
		end)

		return function()
			listener.remove()
		end
	end, {})

	local function showUpsellOnChatLanding() -- 1 equivalent call inferred from this helper
		setupPushNotificationsUpsell.ShouldShowUpsell(NotificationsUpsellConstants.ModalKey.PushUpsellChat):andThen(function(flag)
			if not flag then
				return
			end
			IXPService:LogUserLayerExposure(AppUserLayers.SocialAppChat)
			default:logRobloxTelemetryEvent(PushUpsellEventConfig, {}, {
				[ModalEventConstants.ActionType] = ModalEventConstants.ShouldRequest,
				[ModalEventConstants.EntryPoint] = AppPage.Chat,
			}, ModalEventConstants.ModalContextPushEduUpsell)

			setupPushNotificationsUpsell.OpenModal(
				NotificationsUpsellConstants.ModalKey.PushUpsellChat,
				true,
				AppPage.Chat
			)
		end)
	end

	local function showUpsellWhenReturnFromConversation() -- 1 equivalent call inferred from this helper
		if not state then
			return
		end

		setState(false)
		setupPushNotificationsUpsell.ShouldShowUpsell(NotificationsUpsellConstants.ModalKey.PushUpsellChat):andThen(function(flag)
			if not flag then
				return
			end
			IXPService:LogUserLayerExposure(AppUserLayers.SocialAppChat)
			default:logRobloxTelemetryEvent(PushUpsellEventConfig, {}, {
				[ModalEventConstants.ActionType] = ModalEventConstants.ShouldRequest,
				[ModalEventConstants.EntryPoint] = "ChatConversation",
			}, ModalEventConstants.ModalContextPushEduUpsell)

			setupPushNotificationsUpsell.OpenModal(
				NotificationsUpsellConstants.ModalKey.PushUpsellChat,
				true,
				"ChatConversation"
			)
		end)
	end

	React.useEffect(function()
		if
			not chatIsVisible
			or not navigationFocus
			or isInExperience
			or userExperiment.pushUpsellChatVariant == nil
			or userExperiment.pushUpsellChatVariant < 0
		then
			return
		end

		if userExperiment.pushUpsellChatVariant == 1 then
			showUpsellOnChatLanding() -- inferred equivalent call
		elseif userExperiment.pushUpsellChatVariant == 2 then
			showUpsellWhenReturnFromConversation() -- inferred equivalent call
		end
	end, { chatIsVisible, navigationFocus })
end

return CheckAndOpenChatPushUpsell