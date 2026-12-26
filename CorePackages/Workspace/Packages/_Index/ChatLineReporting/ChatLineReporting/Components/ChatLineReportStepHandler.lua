local ChatLineReporting = script:FindFirstAncestor("ChatLineReporting")
local Players = game:GetService("Players")
local parent = ChatLineReporting.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local FocusRoot = FocusNavigationUtils.FocusRoot
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local ReactOtter = require(parent.ReactOtter)
local GuiService = game:GetService("GuiService")
local DefaultReportDialog = require(parent.GenericAbuseReporting.DefaultReportDialog)
local NotificationModalsManager = require(parent.NotificationModalsManager)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Constants = require(ChatLineReporting.Common.Constants)
local AnalyticsReducer = require(ChatLineReporting.Common.AnalyticsReducer)
local ChatLineReportAnalytics = require(ChatLineReporting.Common.ChatLineReportAnalytics)
local buildReport = require(ChatLineReporting.Common.buildReport)
local isSystemMessage = require(ChatLineReporting.Common.isSystemMessage)
local ChatLineReportSelectionModalOld = require(ChatLineReporting.Components.ChatLineReportSelectionModalOld)
local ChatLineReportVerbatim = require(ChatLineReporting.Components.ChatLineReportVerbatim)
local ChatLineReportCompleteModal = require(ChatLineReporting.Components.ChatLineReportCompleteModal)
local ReportCategories = require(ChatLineReporting.Common.ReportCategories)
local ssuiMetaLua = game:GetEngineFeature("SSUIMetaLua")
local FFlagEnableGlobalChatAbuseReporting = require(parent.SharedFlags).FFlagEnableGlobalChatAbuseReporting

local FFlagGenericAbuseReportingGranularExports = require(parent.SharedFlags).FFlagGenericAbuseReportingGranularExports
local FFlagEnableChatReportingTextChannelTag = require(parent.SharedFlags).FFlagEnableChatReportingTextChannelTag

local options = {
	stiffness = 400,
	damping = 40,
	mass = 1,
}

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function ChatLineReportStepHandler(props)
	local state, setState = React.useState(Constants.ReportSteps.SELECT)
	local selectedMessage, setSelectedMessage = React.useState(nil)
	local v, analyticsDispatch = React.useReducer(AnalyticsReducer, Constants.AnalyticsInitialState)
	local state2, setState2 = React.useState(not GuiService.MenuIsOpen)
	local state3, setState3 = React.useState(GuiService.MenuIsOpen)
	local state4, setState4 = React.useState(false)
	local state5, setState5 = React.useState(nil)
	local name, setName = React.useState("")

	local localization = useLocalization(Constants.ChatLineLocalizationKeys)
	local localization2 = useLocalization({
		ChatToastTitleSuccess = { "Feature.ReportAbuse.Label.UserTextMuted", name = name },
		ChatToastTitleError = { "Feature.ReportAbuse.Label.UserTextMutedError", name = name },
		ChatToastDescriptionErrorDoesNotExist = {
			"Feature.ReportAbuse.Message.UserTextMutedErrorDoesNotExist",
			name = name,
		},
	})

	local tokens = useTokens()

	React.useEffect(function()
		analyticsDispatch({
			type = Constants.AnalyticsActions.AccumulateForTimeSpent,
			accumulated_time_ms = workspace:GetServerTimeNow() * 1000,
		})

		analyticsDispatch({
			type = Constants.AnalyticsActions.SetPlaceId,
			place_id = game.PlaceId,
		})

		local currentCamera = game.Workspace.CurrentCamera
		local viewportSize = currentCamera.ViewportSize
		analyticsDispatch({
			type = Constants.AnalyticsActions.SetViewportInformation,
			viewport_size_x = viewportSize.X,
			viewport_size_y = viewportSize.Y,
			is_portrait_mode = viewportSize.X < viewportSize.Y and viewportSize.X < 800,
		})

		local selectable_chat_history_size = 0
		local num_non_general_channel_chats = 0
		for _, message in ipairs(props.messages) do
			if not isSystemMessage(message) then
				selectable_chat_history_size += 1

				local v = (not FFlagEnableGlobalChatAbuseReporting or message.textChannel)
					and message.textChannel.Name ~= Constants.ChannelTypes.General
				if v then
					num_non_general_channel_chats += 1
				end
			end
		end
		analyticsDispatch({
			type = Constants.AnalyticsActions.SetChatHistoryInformation,
			selectable_chat_history_size = selectable_chat_history_size,
			total_chat_history_size = #props.messages,
			num_non_general_channel_chats = num_non_general_channel_chats,
		})

		local menuOpenedConnection = GuiService.MenuOpened:Connect(function()
			setState3(true)
			setState2(false)
		end)
		local menuClosedConnection = GuiService.MenuClosed:Connect(function()
			setState3(false)
			setState2(true)
		end)
		return function()
			menuOpenedConnection:Disconnect()
			menuClosedConnection:Disconnect()
		end
	end, {})

	React.useEffect(function()
		if ssuiMetaLua then
			pcall(function()
				local SafetyService = game:GetService("SafetyService")
				if state2 then
					SafetyService:ReportChatLineReportingOpen()
				else
					SafetyService:ReportChatLineReportingClose()
				end
			end)
		end
	end, { state2 })

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(1, function()
		if not state2 then
			if state4 then
				if state5 and state5.key == Constants.SuccessfulMuteKey then
					NotificationModalsManager.SetUIBloxToast({
						iconImage = Images[Constants.ToastIconImageSuccess],
						toastTitle = localization2.ChatToastTitleSuccess,
						toastSubtitle = localization.ChatToastDescriptionSuccess,

						sequenceNumber = DateTime.now().UnixTimestamp,
						iconColorStyle = {
							Color = tokens.Color.System.Success.Color3,
							Transparency = 0,
						},
					})
				elseif state5 then
					NotificationModalsManager.SetUIBloxToast({
						iconImage = Images[Constants.ToastIconImageError],
						toastTitle = localization2.ChatToastTitleError,
						toastSubtitle = if state5.key == Constants.ErrorSelfMuteKey
							then localization.ChatToastDescriptionErrorSelf
							else localization2.ChatToastDescriptionErrorDoesNotExist,
						sequenceNumber = DateTime.now().UnixTimestamp,
						iconColorStyle = {
							Color = tokens.Color.System.Warning.Color3,
							Transparency = 0,
						},
					})
				end
			end
			props.unmount()
		end
	end)

	local result = React.useMemo(function()
		return if state2 then 0 else 1
	end, { state2 })

	React.useEffect(function()
		fn(ReactOtter.spring(result, options))
	end, { result })

	local onContinue = React.useCallback(function()
		if selectedMessage ~= nil then
			setState(Constants.ReportSteps.SUBMIT)
		end
	end)

	local onBack = React.useCallback(function()
		ChatLineReportAnalytics(v, 2, false)
		setState2(false)
	end, { v })

	local onBackToPreviousStep = React.useCallback(function()
		setState(Constants.ReportSteps.SELECT)
		setSelectedMessage(nil)
	end)

	local onProceedToNextStep = React.useCallback(function(reason_selection, list): boolean
		local list2 = {}

		local report
		if FFlagEnableChatReportingTextChannelTag then
			report = buildReport(
				Players.LocalPlayer.UserId,
				selectedMessage.userId,
				reason_selection,
				list,
				selectedMessage.messageId,
				selectedMessage.presetId,
				selectedMessage.presetChatVersion,
				if selectedMessage.textChannel then selectedMessage.textChannel.Name else nil
			)
		else
			report = buildReport(
				Players.LocalPlayer.UserId,
				selectedMessage.userId,
				reason_selection,
				list,
				selectedMessage.messageId,
				selectedMessage.presetId,
				selectedMessage.presetChatVersion
			)
		end

		Cryo.Dictionary.map(props.messages, function(message)
			if not isSystemMessage(message) then
				list2[#list2 + 1] = {
					channel = message.textChannel,
					messageId = message.messageId,
				}
			end
		end)

		local list3 = {
			{
				channel = selectedMessage.textChannel,
				messageId = selectedMessage.messageId,
			},
		}

		analyticsDispatch({
			type = Constants.AnalyticsActions.SetReasonSelection,
			reason_selection = reason_selection,
		})

		analyticsDispatch({
			type = Constants.AnalyticsActions.SetCommentAdded,
			comment_added = #list > 0,
		})

		Players:ReportChatAbuse(list2, list3, report)
		setState(Constants.ReportSteps.COMPLETE)
		return true
	end, { props.messages, selectedMessage })

	local onDismiss = React.useCallback(function(p)
		if p then
			ChatLineReportAnalytics(v, 1, true)
			setState5(p)
			setName(p.args.RBX_NAME)
			setState4(true)
		else
			ChatLineReportAnalytics(v, 1, false)
		end
		setState2(false)
	end, { v })

	local callback = React.useCallback(function()
		ChatLineReportAnalytics(v, 1, false)
		setState2(false)
	end, { v })

	local fn2 = if state == Constants.ReportSteps.COMPLETE then callback else onBack

	local chatLineReportStepHandler = React.createElement("TextButton", {
		Active = animatedBinding:map(function(value)
			return value == 0
		end),
		AutoButtonColor = false,
		BorderSizePixel = 0,
		BackgroundTransparency = animatedBinding:map(function(value: number)
			return value + 0.3
		end),
		BackgroundColor3 = Color3.fromHex("#000000"),
		Text = "",
		Selectable = false,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		[React.Event.Activated] = fn2,
		ZIndex = 10,
	}, {
		Frame = React.createElement(
			"Frame",
			{
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Position = animatedBinding:map(function(yScale: number): UDim2
					if state3 then
						return UDim2.new(0, 0, -yScale, 0)
					end
					return UDim2.new(0, 0, yScale, 0)
				end),
			},
			{
				ChatLineReportStep = if state == Constants.ReportSteps.SELECT
					then React.createElement(ChatLineReportSelectionModalOld, {
						onContinue = onContinue,
						onBack = onBack,
						messages = props.messages,
						selectedMessage = selectedMessage,
						setSelectedMessage = setSelectedMessage,
						analyticsDispatch = analyticsDispatch,
					})
					elseif state == Constants.ReportSteps.SUBMIT then React.createElement(DefaultReportDialog, {
						analyticsContext = "ReportViaChatLine",
						topCustomComponent = React.createElement(ChatLineReportVerbatim, {
							selectedMessage = selectedMessage,
						}),
						onSubmitProps = {
							hasNextSteps = true,
							onProceedToNextStep = onProceedToNextStep,
						},
						localizationKeys = if FFlagGenericAbuseReportingGranularExports
							then Constants.SubmitDialogLocalizationKeys
							else Constants.GenericAbuseReportingLocalizationKeys,
						onCloseProps = {
							hasPreviousSteps = true,
							onBackToPreviousStep = onBackToPreviousStep,
						},
						reportCategories = ReportCategories,
						onBeforeSubmitAnalytics = function(p)
							return p
						end,
					})
					elseif state == Constants.ReportSteps.COMPLETE
					then React.createElement(ChatLineReportCompleteModal, {
						localizationKeys = if FFlagGenericAbuseReportingGranularExports
							then Constants.CompleteDialogLocalizationKeys
							else Constants.GenericAbuseReportingLocalizationKeys,
						onDismiss = onDismiss,
						selectedMessage = selectedMessage,
					})
					else nil,
			}
		),
	})

	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					fn2()
					object:cancel()
				end),
			},
		}
	end, { fn2 })

	return React.createElement(FocusRoot, {
		eventHandlers = eventHandlers,
		eventMap = eventMap,
		isAutoFocusRoot = true,
		isIsolated = true,
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
	}, { ChatLineReportStepHandler = chatLineReportStepHandler })
end

return ChatLineReportStepHandler