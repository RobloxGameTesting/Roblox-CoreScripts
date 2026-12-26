local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

local BlockingUtility = require(parent.BlockingUtility)
local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local React = require(parent.React)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local flaggedMutedError = require(parent.RobloxAppLoggers).flaggedMutedError
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local DialogSize = Foundation.Enums.DialogSize
local Orientation = Foundation.Enums.Orientation
local View = Foundation.View

local AbuseReportAnalyticsContext = require(GenericAbuseReporting.BeduiV2.Analytics.AbuseReportAnalyticsContext)
local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)
local arTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation)
local Footer = require(GenericAbuseReporting.BeduiV2.Components.Footer)
local LayoutSlots = require(GenericAbuseReporting.BeduiV2.Components.LayoutSlots)
local TextLink = require(GenericAbuseReporting.BeduiV2.Components.TextLink)
local TextWithTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.TextWithTranslation)
local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)
local useInExpFocusNavigationRefs = require(GenericAbuseReporting.BeduiV2.Hooks.FocusNavigation.useInExpFocusNavigationRefs)
local useInExpOpenLink = require(GenericAbuseReporting.BeduiV2.Hooks.useInExpOpenLink)
local userBlock = require(GenericAbuseReporting.BeduiV2.Api.userBlock)
local userMute = require(GenericAbuseReporting.BeduiV2.Api.userMute)
local voiceSpeakingSignals = require(GenericAbuseReporting.BeduiV2.Utils.Signals.voiceSpeakingSignals)

local blockUser = userBlock.blockUser
local isBlockedUser = userBlock.isBlockedUser
local isUserMuted = userMute.isUserMuted
local muteUser = userMute.muteUser
local TelemetryEventType = analyticsService.TelemetryEventType
local formatErrorDetailForAnalytics = analyticsService.formatErrorDetailForAnalytics
local useAbuseReportAnalytics = AbuseReportAnalyticsContext.useAbuseReportAnalytics
local useArTranslation = arTranslation.useArTranslation
local useLayoutSlots = LayoutSlots.useLayoutSlots

local FFlagAbuseReportImproveErrorEvents = require(GenericAbuseReporting.Flags.FFlagAbuseReportImproveErrorEvents)

local function computeInitialMuteState(muteToggle): string -- 1 equivalent call inferred from this helper
	if not muteToggle or not muteToggle.userId then
		return "Hidden"
	end
	local userId = tonumber(muteToggle.userId) or 0
	if userId == 0 or isUserMuted(userId) then
		return "Hidden"
	end
	return "Visible"
end

local function useBlockMuteActions(blockToggle, muteToggle, onNext)
	local translateIntoString = useArTranslation().translateIntoString
	local voiceChatServiceManager = React.useContext(voiceSpeakingSignals.VoiceChatServiceManagerContext)
	local blockState, setBlockState = React.useState("Hidden")
	local muteState, setMuteState = React.useState(function()
		return computeInitialMuteState(muteToggle) -- inferred equivalent call
	end)
	local state, setState = React.useState(false)
	local sendEvent = useAbuseReportAnalytics().sendEvent
	local roactService = useRoactService(RoactNetworking)

	React.useEffect(
		function()
			if blockToggle and blockToggle.userId then
				isBlockedUser(roactService, blockToggle.userId)
					:andThen(function(p)
						local responseBody = p.responseBody
						setBlockState(responseBody and "Hidden" or "Visible")
						setState(true)
					end)
					:catch(function(err)
						sendEvent({
							sub_event_type = TelemetryEventType.Error,
							error_detail = if FFlagAbuseReportImproveErrorEvents
								then formatErrorDetailForAnalytics("isBlockedUser failed", err, {
									includeResponseBody = true,
								})
								else {
									error_message = "isBlockedUser: " .. Dash.pretty(err, { depth = 10 }),
								},
						})
						setState(true)
					end)
				sendEvent({ sub_event_type = TelemetryEventType.IsUserBlockAvailable })
			end
		end,
		{
			if blockToggle then blockToggle.userId else nil,
			roactService,
			sendEvent,
		}
	)

	local ref = React.useRef(false)
	React.useEffect(function()
		if muteState == "Visible" and not ref.current then
			ref.current = true
			sendEvent({ sub_event_type = TelemetryEventType.IsUserMuteAvailable })
		end
	end, { muteState, sendEvent })

	local onActivated = React.useCallback(function()
		if not muteToggle or not muteToggle.userId then
			return
		end
		local userId = tonumber(muteToggle.userId)
		if userId and LocalPlayer then
			setMuteState("Loading")

			local muteUser2 = muteUser(userId, LocalPlayer, voiceChatServiceManager)
			if muteUser2 then
				sendEvent({ sub_event_type = TelemetryEventType.DidMuteUser })
				onNext({ didBlockUser = false, didMuteUser = true })
			else
				sendEvent({
					sub_event_type = TelemetryEventType.Error,
					error_detail = if FFlagAbuseReportImproveErrorEvents
						then {
							error_message = "muteUser failed",
							error_metadata = { target_user_id = tostring(userId) },
						}
						else { error_message = `muteUser failed for userId: {userId}` },
				})
				onNext({ didBlockUser = false, didMuteUser = false })
			end
		end
	end, { muteToggle, sendEvent, onNext, voiceChatServiceManager })

	local callback = React.useCallback(function(target_user_id: number)
		if not target_user_id or target_user_id == 0 then
			sendEvent({
				sub_event_type = TelemetryEventType.Error,
				error_detail = { error_message = "AddPlayerToBlockList invalid userId" },
			})
			return
		end
		local player = Players:GetPlayerByUserId(target_user_id)
		if player and not BlockingUtility:AddPlayerToBlockList(player) then
			sendEvent({
				sub_event_type = TelemetryEventType.Error,
				error_detail = if FFlagAbuseReportImproveErrorEvents
					then {
						error_message = "AddPlayerToBlockList failed",
						error_metadata = { target_user_id = tostring(target_user_id) },
					}
					else { error_message = `AddPlayerToBlockList failed for userId: {target_user_id}` },
			})
		end
	end, { sendEvent })

	local onActivated2 = React.useCallback(function()
		if not blockToggle or not blockToggle.userId then
			return
		end

		if FFlagAbuseReportImproveErrorEvents then
			setBlockState("Loading")
			blockUser(roactService, blockToggle.userId):andThen(function()
				setBlockState("Hidden")
				local userId = tonumber(blockToggle.userId)
				if userId then
					local success, result = pcall(function()
						callback(userId)
						return nil
					end)
					if not success then
						flaggedMutedError("AbuseReportInExpLocalBlockError", tostring(result))
					end
				end
				onNext({ didBlockUser = true, didMuteUser = false })
			end, function(err)
				setBlockState("Error")
				sendEvent({
					sub_event_type = TelemetryEventType.Error,
					error_detail = formatErrorDetailForAnalytics("blockUser failed", err, {
						includeResponseBody = true,
					}),
				})
			end)
			sendEvent({ sub_event_type = TelemetryEventType.DidBlockUser })
			return
		end

		setBlockState("Loading")
		blockUser(roactService, blockToggle.userId)
			:andThen(function()
				sendEvent({ sub_event_type = TelemetryEventType.DidBlockUser })
				local userId = tonumber(blockToggle.userId)
				if userId then
					callback(userId)
				end
				onNext({ didBlockUser = true, didMuteUser = false })
			end)
			:catch(function()
				setBlockState("Error")
				sendEvent({
					sub_event_type = TelemetryEventType.Error,
					error_detail = { error_message = `blockUser failed for userId: {blockToggle.userId}` },
				})
			end)
	end, { blockToggle, onNext, callback, roactService, sendEvent })

	local hasLoadedActions = blockToggle == nil or state

	local actions = React.useMemo(
		function()
			local list = {}
			if not hasLoadedActions then
				return list
			end
			if blockToggle and blockState ~= "Hidden" then
				table.insert(list, {
					text = translateIntoString(blockToggle.label),
					variant = ButtonVariant.Alert,
					onActivated = onActivated2,
					isLoading = blockState == "Loading",
				})
			end
			if muteToggle and muteState ~= "Hidden" then
				table.insert(list, {
					text = translateIntoString(muteToggle.label),
					variant = ButtonVariant.Alert,
					onActivated = onActivated,
					isLoading = muteState == "Loading",
				})
			end
			return list
		end,
		{
			blockToggle,
			muteToggle,
			onActivated2,
			onActivated,
			translateIntoString,
			blockState,
			muteState,
			hasLoadedActions,
		}
	)

	return {
		actions = actions,
		blockState = blockState,
		muteState = muteState,
		hasActions = blockToggle ~= nil or muteToggle ~= nil,
		hasLoadedActions = hasLoadedActions,
	}
end

local function useDelayedTrue(duration: number)
	local state, setState = React.useState(false)
	React.useEffect(function()
		local thread = task.delay(duration, function()
			setState(true)
		end)
		return function()
			task.cancel(thread)
		end
	end, { duration })
	return state
end

local function InExpConfirmationNode(props)
	local translateIntoString = useArTranslation().translateIntoString
	local inExpOpenLink = useInExpOpenLink()

	local sendEvent = useAbuseReportAnalytics().sendEvent

	local blockMuteActions = useBlockMuteActions(props.blockToggle, props.muteToggle, props.onNext)
	local actions = blockMuteActions.actions
	local blockState = blockMuteActions.blockState
	local muteState = blockMuteActions.muteState
	local hasActions = blockMuteActions.hasActions
	local hasLoadedActions = blockMuteActions.hasLoadedActions

	local delayedTrue = useDelayedTrue(0.6)
	local isStoryMode = props.isStoryMode or delayedTrue or not hasActions or hasLoadedActions

	local layoutSlots = useLayoutSlots()
	local layout = layoutSlots.Layout

	React.useEffect(function()
		if sendEvent and isStoryMode and props.helpline and props.helpline.href then
			sendEvent({ sub_event_type = TelemetryEventType.HelplineShown })
		end
	end, { props.helpline and props.helpline.href, isStoryMode })

	local onActivated = React.useCallback(function()
		if props.helpline and props.helpline.href then
			inExpOpenLink(props.helpline.href)
			if sendEvent then
				sendEvent({ sub_event_type = TelemetryEventType.HelplineOpened })
			end
		end
	end, { props.helpline, inExpOpenLink })

	local onClose = React.useCallback(function()
		props.onNext({ didBlockUser = false, didMuteUser = false })
	end, { props.onNext })

	local ref = useInExpFocusNavigationRefs(FocusNavigableSurfaceIdentifierEnum.CentralOverlay, onClose)

	return React.createElement(React.Fragment, nil, {
		Content = React.createElement(layout, { body = nil, actions = nil }),
		ConfirmationDialog = if isStoryMode
			then React.createElement(Dialog.Root, {
				ref = ref,
				size = DialogSize.Small,
				hasBackdrop = not props.isStoryMode,
				disablePortal = if props.isStoryMode then true else false,
				onClose = onClose,
			}, {
				DialogTitle = React.createElement(Dialog.Title, {
					text = translateIntoString(props.title),
				}),
				DialogContent = React.createElement(
					Dialog.Content,
					{ LayoutOrder = 2 },
					{
						DialogContentView = React.createElement(
							View,
							{ tag = "col gap-small size-full-0 auto-y" },
							{
								Message = React.createElement(TextWithTranslation, {
									input = props.message,
									tag = "size-full-0 auto-y text-body-medium",
									layoutOrder = 2,
								}),
								Helpline = props.helpline and React.createElement(
									View,
									{ tag = "col gap-small size-full-0 auto-y", LayoutOrder = 3 },
									{
										Heading = React.createElement(TextWithTranslation, {
											input = props.helpline.heading,
											tag = "size-full-0 auto-y text-body-medium",
											layoutOrder = 1,
										}),
										Link = React.createElement(TextLink, {
											text = translateIntoString(props.helpline.buttonText),
											tag = "auto-xy text-body-medium text-wrap text-align-x-left radius-small content-emphasis",
											onActivated = onActivated,
											layoutOrder = 2,
										}),
									}
								),
								ErrorMessage = if blockState == "Error" or muteState == "Error"
									then React.createElement(TextWithTranslation, {
										input = if blockState == "Error" and props.blockToggle
											then props.blockToggle.errorLabel
											elseif muteState == "Error" and props.muteToggle
											then props.muteToggle.errorLabel
											else "",
										tag = "size-full-0 auto-y text-body-medium content-system-alert",
										layoutOrder = 4,
									})
									else nil,

								Footer = props.footerItems and React.createElement(Footer, {
									footerItems = props.footerItems,
									additionalTag = "padding-top-medium",
									layoutOrder = 5,
								}),
							}
						),
					}
				),
				DialogActions = React.createElement(Dialog.Actions, {
					LayoutOrder = 4,
					actions = actions,
					orientation = Orientation.Vertical,
				}),
			})
			else nil,
	})
end

return React.memo(InExpConfirmationNode)