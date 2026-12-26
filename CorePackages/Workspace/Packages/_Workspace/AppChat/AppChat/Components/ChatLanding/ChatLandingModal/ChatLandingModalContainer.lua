local HttpService = game:GetService("HttpService")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local types = require(AppChat.types)

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local LuaAppNavigationContext = require(AppChat.LuaAppNavigationContext)
local getDeepValue2 = require(AppChat.Utils.getDeepValue2)
local memo = React.memo
local useAnalytics = require(AppChat.Analytics.useAnalytics)
local useCallback = React.useCallback
local useContext = React.useContext
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useEffectOnMount = require(parent.RoactUtils).Hooks.useEffectOnMount
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)
local useNavigation = require(parent.Navigation).useNavigation
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useState = React.useState
local useRef = React.useRef
local useIsGuiInChatVisible = require(AppChat.Hooks.useIsGuiInChatVisible)
local useRecordModalSeenWithDelay = require(AppChat.Hooks.useRecordModalSeenWithDelay)

local ChatLandingModalTelemetry = require(script.Parent.ChatLandingModalTelemetry)
local ChatLandingTelemetryEvents = require(AppChat.Components.ChatLanding.ChatLandingTelemetryEvents)
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)
local ModalTelemetry = require(AppChat.Components.ModalTelemetry)
local useTelemetry = require(AppChat.Telemetry.useTelemetry)

local UIBlox = require(parent.UIBlox)
local enum = UIBlox.App.Button.Enum

local SocialUpsell = require(parent.SocialUpsell)
local accessResponseEnum = require(parent.AmpUpsell).AmpEnums.AccessResponseEnum
local AppChatNetworking = require(parent.AppChatNetworking)
local ChatLandingModalVariant = AppChatNetworking.Constants.ChatLandingModalVariant
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateBack = require(parent.NavigationRodux).Thunks.NavigateBack
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local refreshAllUnfilteredThreadsDetails = require(AppChat.Conversations.Thunks.refreshAllUnfilteredThreadsDetails)
local UnfilteredThreadsAMPFeatureName = require(AppChat.Components.UnfilteredThreadsAMPFeatureName)
local OpenTcLearnMoreLink = require(AppChat.Conversations.Thunks.OpenTcLearnMoreLink)
local ModalConfiguration = require(AppChat.Models.ModalConfiguration)
local AppChatFAEBanner = require(AppChat.Components.FaeBanner.AppChatFAEBanner)

local FIntAppChatModalSeenImpressionDelayMs = require(AppChat.Flags.FIntAppChatModalSeenImpressionDelayMs)
local FFlagAppChatLandingModalTelemetry = require(AppChat.Flags.FFlagAppChatLandingModalTelemetry)
local FFlagDebugAppChatFae = require(AppChat.Flags.FFlagDebugAppChatFae)
local FFlagAppChatUseSignalsForModals = require(AppChat.Flags.FFlagAppChatUseSignalsForModals)
local GetModalsStore = if FFlagAppChatUseSignalsForModals then require(AppChat.Stores.GetModalsStore) else nil

local useSignalState = if FFlagAppChatUseSignalsForModals then require(parent.SignalsReact).useSignalState else nil

local FStringCanAccessTrustedContactsAmpFeature = require(parent.SharedFlags).FStringCanAccessTrustedContactsAmpFeature

local FStringCanAccessTrustedContactsAmpNameSpace = require(parent.SharedFlags).FStringCanAccessTrustedContactsAmpNameSpace
local FFlagDebugAEGIS1AppChatBanner = require(AppChat.Flags.FFlagDebugAEGIS1AppChatBanner)
local SocialExperiments = require(parent.SocialExperiments)
local FFlagTestDeviceForFAEUpsell = require(parent.SocialExperiments).FFlagTestDeviceForFAEUpsell
local deviceMeetsRequirementsForFAE = SocialExperiments.deviceMeetsRequirementsForFAE
local GetAgeVerifiedChangedSignal = SocialUpsell.Signals.GetAgeVerifiedChangedSignal

local ChatLandingModal = require(script.Parent.ChatLandingModal)

local set = {
	fully_eligible_ftux = true,
	party_only_ftux = true,
	phone_verify = true,
	[ChatLandingModalVariant.AgeAssuranceUpsell] = true,
}

local dict = {
	fully_eligible_ftux = "ChatLandingUnfilteredThreadsFtux",
	phone_verify = "ChatLandingPvUpsell",
}

local function ChatLandingModalContainer(_)
	local dispatch = useDispatch()
	local analytics = useAnalytics()
	local luaAppNavigation = useContext(LuaAppNavigationContext)
	local navigation = useNavigation()
	local state, setState = useState({})
	local isInExperience = useIsInExperience()

	local modalConfiguration = if FFlagAppChatUseSignalsForModals
		then useSignalState(GetModalsStore(false).getChatLandingModal) or ModalConfiguration.defaultChatLandingModal
		else useSelector(function(p)
			local default = ModalConfiguration.default
			return getDeepValue2(p, "ChatAppReducer.Modals.chatLandingModal") or default
		end)

	local modal_variant = modalConfiguration.modal_variant
	local deepValue2 = getDeepValue2(modalConfiguration, "modal_layout.id")
	local deepValue2_2 = getDeepValue2(modalConfiguration, "modal_layout.seen_record_action")
	local deepValue2_3 = getDeepValue2(modalConfiguration, "modal_layout.dismissed_record_action")
	local deepValue2_4 = getDeepValue2(modalConfiguration, "modal_layout.buttons")
	local v = deepValue2_4 and deepValue2_4[1]
	local entry = dict[modal_variant]

	local v2 = (set[modal_variant] or modal_variant == ChatLandingModalVariant.ChatLandingAgeVerifiedCommsUpsellModal)
		and not state[modal_variant]

	local telemetry = useTelemetry(ChatLandingTelemetryLayer.Context)
	useEffectOnMount(function()
		if analytics and entry and v2 then
			analytics.fireAnalyticsEvent(`{entry}Rendered`)
		end
		if FFlagAppChatLandingModalTelemetry and entry and v2 then
			telemetry.emit(ChatLandingTelemetryEvents[`{entry}Rendered`], {})
		end
	end)
	useEffect(function()
		if v2 and modal_variant == ChatLandingModalVariant.AgeAssuranceUpsell then
			telemetry.emit(ChatLandingModalTelemetry.Events.FaeModalShown, {})
		end
		if v2 then
			telemetry.emit(ChatLandingModalTelemetry.Events.ModalRendered, {
				modalVariant = modal_variant,
			})
		end
	end, { modal_variant, v2 })

	local phone_verify = useCallback(
		function()
			if analytics and entry then
				analytics.fireAnalyticsEvent(`{entry}ContinueClicked`)
			end
			if FFlagAppChatLandingModalTelemetry and entry then
				telemetry.emit(ChatLandingTelemetryEvents[`{entry}ContinueClicked`], {})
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
								analytics.fireAnalyticsEvent(`{entry}Succeeded`)
							end
							if FFlagAppChatLandingModalTelemetry and entry then
								telemetry.emit(ChatLandingTelemetryEvents[`{entry}Succeeded`], {})
							end
							dispatch(refreshAllUnfilteredThreadsDetails(nil, isInExperience))
						else
							if analytics and entry then
								analytics.fireAnalyticsEvent(`{entry}Failed`)
							end
							if FFlagAppChatLandingModalTelemetry and entry then
								telemetry.emit(ChatLandingTelemetryEvents[`{entry}Failed`], {})
							end
						end
					end,
				},
			}
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v))
			else
				dispatch(navigateDown(v))
			end
		end,
		{
			dispatch,
			isInExperience,
			analytics,
			entry,
			if FFlagAppChatLandingModalTelemetry then telemetry else false,
		}
	)
	local callback = useCallback(
		function()
			local guid = HttpService:GenerateGUID(false)
			telemetry.emit(ChatLandingModalTelemetry.Events.TelemetryFaeButtonClick, {
				state = guid,
				btn = ChatLandingModalTelemetry.Constants.ConfirmFaeBtn,
			})
			local v = {
				name = AppPage.AmpWizardContainer,
				extraProps = {
					featureName = FStringCanAccessTrustedContactsAmpFeature,
					entryPointEventCtx = ChatLandingModalTelemetry.Constants.EventStreamCtx,
					metadata = { sessionId = guid },
					nameSpace = FStringCanAccessTrustedContactsAmpNameSpace,
					completionCallback = function(granted, _)
						if FFlagSignalsNavP3Dispatch then
							navigationCommands.back(true)
						else
							dispatch(navigateBack(true))
						end

						if granted == accessResponseEnum.Granted then
							telemetry.emit(ChatLandingModalTelemetry.Events.ModalActionResult, {
								modalVariant = modal_variant,
								action = ModalTelemetry.Enums.ModalActions.PrimaryCta,
								actionResult = ModalTelemetry.Enums.ModalActionResults.Success,
							})
							dispatch(refreshAllUnfilteredThreadsDetails(nil, isInExperience))
						else
							telemetry.emit(ChatLandingModalTelemetry.Events.ModalActionResult, {
								modalVariant = modal_variant,
								action = ModalTelemetry.Enums.ModalActions.PrimaryCta,
								actionResult = ModalTelemetry.Enums.ModalActionResults.Failure,
							})
						end
						if FFlagDebugAppChatFae or FFlagDebugAEGIS1AppChatBanner then
							dispatch({ type = "DEBUG_DismissChatLandingModal" })
						end
					end,
				},
			}
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v))
			else
				dispatch(navigateDown(v))
			end
		end,
		{
			dispatch,
			isInExperience,
			telemetry,
			modal_variant,
		}
	)
	local fully_eligible_ftux = useCallback(
		function()
			if analytics and entry then
				analytics.fireAnalyticsEvent(`{entry}LearnMoreClicked`)
			end
			if FFlagAppChatLandingModalTelemetry and entry then
				telemetry.emit(ChatLandingTelemetryEvents[`{entry}LearnMoreClicked`], {})
			end
			local navigate = if navigation then navigation.navigate else nil
			luaAppNavigation.navigateToUnfilteredThreadsLearnMore(navigate)
		end,
		{
			luaAppNavigation,
			analytics,
			navigation,
			entry,
			if FFlagAppChatLandingModalTelemetry then telemetry else false,
		}
	)
	local callback2 = useCallback(function()
		dispatch(OpenTcLearnMoreLink())
	end, { dispatch })
	local callback3 = useCallback(
		function()
			if analytics and entry then
				analytics.fireAnalyticsEvent(`{entry}Dismissed`)
			end
			if FFlagAppChatLandingModalTelemetry and entry then
				telemetry.emit(ChatLandingTelemetryEvents[`{entry}Dismissed`], {})
			end
			if modal_variant == ChatLandingModalVariant.AgeAssuranceUpsell then
				telemetry.emit(ChatLandingModalTelemetry.Events.TelemetryFaeButtonClick, {
					state = HttpService:GenerateGUID(false),
					btn = ChatLandingModalTelemetry.Constants.CancelFaeBtn,
				})
			end
			telemetry.emit(ChatLandingModalTelemetry.Events.ModalAction, {
				modalVariant = modal_variant,
				action = ModalTelemetry.Enums.ModalActions.Dismiss,
			})
			dispatch(
				AppChatNetworking.rodux.RecordModalSequenceResponse.API(
					deepValue2_3,
					"chat_landing_modal",
					deepValue2
				)
			):catch(function(err)
				warn(
					"Error in ChatLandingModalContainer -> RecordModalSequenceResponse dismissed: " .. tostring(err),
					err
				)
			end)

			if
				FFlagDebugAppChatFae and modal_variant == ChatLandingModalVariant.AgeAssuranceUpsell
				or FFlagDebugAEGIS1AppChatBanner
					and modal_variant == ChatLandingModalVariant.ChatLandingAgeVerifiedCommsTimedModal
			then
				dispatch({ type = "DEBUG_DismissChatLandingModal" })
			else
				setState(Cryo.Dictionary.join(state, { [modal_variant] = true }))
			end
		end,
		{
			state,
			setState,
			dispatch,
			analytics,
			entry,
			deepValue2_3,
			modal_variant,
			deepValue2,
			telemetry,
		}
	)

	local dict2 = { [ChatLandingModalVariant.AgeAssuranceUpsell] = callback2 }

	local fn = dict2[modal_variant]
	local onActivated = useCallback(function(...)
		telemetry.emit(ChatLandingModalTelemetry.Events.ModalAction, {
			modalVariant = modal_variant,
			action = ModalTelemetry.Enums.ModalActions.InlineCta,
		})
		fn(...)
	end, { fn, telemetry, modal_variant })

	local additional_content = modalConfiguration
		and modalConfiguration.modal_layout
		and modalConfiguration.modal_layout.body
		and modalConfiguration.modal_layout.body.additional_content
		or {}
	local additionalContent = React.useMemo(function()
		return Cryo.List.map(additional_content, function(p)
			local state = {
				type = p.type,
				text = p.text,
			}
			if p.type == AppChatNetworking.Constants.ModalContentType.Link then
				state.onActivated = onActivated
			end
			return state
		end)
	end, { additional_content, fn, onActivated })
	local dict3 = {
		phone_verify = phone_verify,
		fully_eligible_ftux = fully_eligible_ftux,
		[ChatLandingModalVariant.AgeAssuranceUpsell] = callback,
	}

	local fn2 = dict3[modal_variant]
	local onActivated2 = useCallback(function(...)
		telemetry.emit(ChatLandingModalTelemetry.Events.ModalAction, {
			modalVariant = modal_variant,
			action = ModalTelemetry.Enums.ModalActions.PrimaryCta,
		})
		fn2(...)
	end, { fn2, telemetry, modal_variant })

	local ref = useRef(nil)
	local isGuiInChatVisible = useIsGuiInChatVisible(ref, { ref.current, v2 })
	useRecordModalSeenWithDelay({
		modalSequence = "chat_landing_modal",
		modalId = deepValue2,
		actionToRecord = deepValue2_2,
		delayMs = FIntAppChatModalSeenImpressionDelayMs,
		canRecordAction = isGuiInChatVisible and v2,
	})

	local v3 = if FFlagDebugAppChatFae
		then React.useCallback(function()
			dispatch({ type = "DEBUG_ShowAppChatFaeUpsell" })
		end, { dispatch })
		else function() end

	local v4 = if FFlagDebugAEGIS1AppChatBanner
		then React.useCallback(function()
			dispatch({ type = "DEBUG_ShowChatLandingAgeVerifiedTimedModal" })
		end, { dispatch })
		else nil

	if FFlagTestDeviceForFAEUpsell and not deviceMeetsRequirementsForFAE() then
		return nil
	end

	if v2 then
		if modal_variant == ChatLandingModalVariant.ChatLandingAgeVerifiedCommsUpsellModal then
			return React.createElement(AppChatFAEBanner, {
				modalConfiguration = modalConfiguration,
				onDismiss = callback3,
			})
		end
		return React.createElement(ChatLandingModal, {
			titleLabelText = getDeepValue2(modalConfiguration, "modal_layout.label.text"),
			titleText = getDeepValue2(modalConfiguration, "modal_layout.header.text"),
			bodyText = getDeepValue2(modalConfiguration, "modal_layout.body.text"),
			additionalContent = additionalContent,
			actionText = v and v.text,
			buttonType = if modal_variant == "fully_eligible_ftux"
				then enum.ButtonType.Secondary
				else enum.ButtonType.PrimarySystem,

			onActivated = onActivated2,
			onDismissed = callback3,
			hideActionButton = not v or not fn2,
			ref = ref,
		})
	end
	if modal_variant ~= "none" and modal_variant ~= nil and not set[modal_variant] then
		warn("Unsupported ChatLandingModal variant: " .. modal_variant)
	end
	if FFlagDebugAEGIS1AppChatBanner then
		return React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 200),
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.Name,
				Padding = UDim.new(0, 10),
			}),
			Btn1 = React.createElement("TextButton", {
				Text = "DEBUG Show Chat Landing Age Verfication Timed Modal",
				Size = UDim2.new(0, 200, 0, 50),
				[React.Event.Activated] = v4,
			}),
			Btn2 = React.createElement("TextButton", {
				Text = "DEBUG Fire Age Verified event",
				Size = UDim2.new(0, 200, 0, 50),
				[React.Event.Activated] = function()
					GetAgeVerifiedChangedSignal():fire()
				end,
			}),
		})
	end
	if FFlagDebugAppChatFae then
		return React.createElement("TextButton", {
			Text = "DEBUG Show FAE Upsell",
			Size = UDim2.new(0, 200, 0, 50),
			[React.Event.Activated] = v3,
		})
	end
	return nil
end

return memo(ChatLandingModalContainer)