local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)

local AppChatNetworking = require(parent.AppChatNetworking)
local Cryo = require(parent.Cryo)
local LuaAppNavigationContext = require(AppChat.LuaAppNavigationContext)
local React = require(parent.React)
local getDeepValue2 = require(AppChat.Utils.getDeepValue2)
local memo = React.memo
local useCallback = React.useCallback
local useContext = React.useContext
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useEffectOnMount = require(parent.RoactUtils).Hooks.useEffectOnMount
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useNavigation = require(parent.Navigation).useNavigation
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useAnalytics = require(AppChat.Analytics.useAnalytics)

local accessResponseEnum = require(parent.AmpUpsell).AmpEnums.AccessResponseEnum
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateBack = require(parent.NavigationRodux).Thunks.NavigateBack
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch
local FFlagAppChatUseSignalsForModals = require(AppChat.Flags.FFlagAppChatUseSignalsForModals)
local GetModalsStore = if FFlagAppChatUseSignalsForModals then require(AppChat.Stores.GetModalsStore) else nil
local ModalConfiguration = require(AppChat.Models.ModalConfiguration)

local useConversationModal =
	if FFlagAppChatUseSignalsForModals then require(AppChat.Hooks.useConversationModal) else nil

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local refreshAllUnfilteredThreadsDetails = require(AppChat.Conversations.Thunks.refreshAllUnfilteredThreadsDetails)
local UnfilteredThreadsAMPFeatureName = require(AppChat.Components.UnfilteredThreadsAMPFeatureName)

local ConversationModal = require(script.Parent.Parent.ConversationModal.ConversationModal)

local functions = {
	showNetworkErrorToast = function() end,
	onHeightChanged = function() end,
}

local set = {
	pending_state_phone_verify = true,
	pending_state_ineligible = true,
}

local dict = {
	pending_state_phone_verify = "ConversationPvUpsell",
	pending_state_ineligible = "ConversationIneligibleModal",
}

function PendingStateModalContainer(p)
	local union = Cryo.Dictionary.union(functions, p)
	local localUserId = useLocalUserId()
	local analytics = useAnalytics()
	local luaAppNavigation = useContext(LuaAppNavigationContext)
	local navigation = useNavigation()
	local dispatch = useDispatch()

	local v = if FFlagAppChatUseSignalsForModals
		then useConversationModal(GetModalsStore(false).getPendingStateModals, union.conversationId) or ModalConfiguration.defaultPendingStateModal
		else useSelector(function(p)
			return getDeepValue2(p, `ChatAppReducer.Modals.pendingStateModals.{union.conversationId}`)
		end) or {}

	local modal_variant = v.modal_variant
	local deepValue2 = getDeepValue2(v, "modal_layout.id")
	local deepValue2_2 = getDeepValue2(v, "modal_layout.seen_record_action")
	local entry = dict[modal_variant]
	local entry2 = set[modal_variant]
	local deepValue2_3 = getDeepValue2(v, "modal_layout.buttons")
	local v2 = deepValue2_3 and deepValue2_3[1]
	local v3 = deepValue2_3 and deepValue2_3[2]

	useEffectOnMount(function()
		if analytics and entry2 and entry then
			analytics.fireAnalyticsEvent(`{entry}Rendered`, {
				conversationId = union.conversationId,
			})
		end
	end)

	useEffect(
		function()
			if entry2 then
				dispatch(
					AppChatNetworking.rodux.RecordModalSequenceResponse.API(
						deepValue2_2,
						"pending_state_modal",
						deepValue2
					)
				):catch(function(err)
					warn("Error in PendingStateModalContainer -> RecordModalSequenceResponse seen: " .. tostring(err))
				end)
			end
		end,
		{
			dispatch,
			entry2,
			deepValue2_2,
			deepValue2,
			union.conversationId,
		}
	)

	local callback = useCallback(function(a, b)
		return dispatch(AppChatNetworking.rodux.RemoveUserFromConversation.API(b, a))
	end, { dispatch })

	local pending_state_ineligible = useCallback(function()
		if analytics and entry then
			analytics.fireAnalyticsEvent(`{entry}LearnMoreClicked`, {
				conversationId = union.conversationId,
			})
		end
		if navigation then
			luaAppNavigation.navigateToUnfilteredThreadsLearnMore(navigation.navigate)
		else
			luaAppNavigation.navigateToUnfilteredThreadsLearnMore()
		end
	end, { luaAppNavigation, analytics, entry, union.conversationId, navigation })
	local pending_state_phone_verify = useCallback(function()
		if analytics and entry then
			analytics.fireAnalyticsEvent(`{entry}ContinueClicked`, {
				conversationId = union.conversationId,
			})
		end
		local v = {
			name = AppPage.AmpWizardContainer,
			extraProps = {
				featureName = UnfilteredThreadsAMPFeatureName,
				completionCallback = function(granted, _)
					if FFlagSignalsNavP3Dispatch then
						navigationCommands.back(true)
					else
						dispatch(navigateBack(true))
					end
					if granted == accessResponseEnum.Granted then
						if analytics and entry then
							analytics.fireAnalyticsEvent(`{entry}Succeeded`, {
								conversationId = union.conversationId,
							})
						end
						dispatch(refreshAllUnfilteredThreadsDetails(union.conversationId))
					elseif analytics and entry then
						analytics.fireAnalyticsEvent(`{entry}Failed`, {
							conversationId = union.conversationId,
						})
					end
				end,
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
	end, { dispatch, entry, analytics, union.conversationId })
	local onDenied = useCallback(
		function()
			if analytics and entry then
				analytics.fireAnalyticsEvent(`{entry}LeftGroup`, {
					conversationId = union.conversationId,
				})
			end

			if union.conversationId then
				callback(localUserId, union.conversationId):catch(function()
					union.showNetworkErrorToast()
				end)
			end
		end,
		{
			localUserId,
			union.conversationId,
			entry,
			analytics,
			callback,
			union.showNetworkErrorToast,
		}
	)

	local dict2 = {
		pending_state_phone_verify = pending_state_phone_verify,
		pending_state_ineligible = pending_state_ineligible,
	}
	local onAccepted = dict2[modal_variant]

	if entry2 then
		return React.createElement(ConversationModal, {
			bodyText = getDeepValue2(v, "modal_layout.body.text"),
			acceptText = if v3 and onAccepted then v3.text else nil,
			denyText = if v2 then v2.text else nil,

			layoutOrder = union.layoutOrder,

			onAccepted = onAccepted,
			onDenied = onDenied,
			onHeightChanged = union.onHeightChanged,
		})
	end
	if modal_variant ~= "none" and modal_variant ~= nil and not set[modal_variant] then
		warn("Unsupported PendingStateModal variant: " .. modal_variant)
	end
	return nil
end

return memo(PendingStateModalContainer)