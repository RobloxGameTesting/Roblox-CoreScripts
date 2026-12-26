local UserInputService = game:GetService("UserInputService")

local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local ChatUIPrimitives = require(parent.ChatUIPrimitives)
local InputTypeConstants = require(parent.InputType).InputTypeConstants

local ChatInputBoxDisabled = require(parent.AppChat.ChatInputBoxDisabled)
local ConversationChannels = require(parent.AppChat.ConversationChannels)
local MessageCharacterLimit = require(parent.AppChat.MessageCharacterLimit)
local ChatConversationTelemetryLayer = require(parent.AppChat.ChatConversationTelemetryLayer)
local useChatTimeoutDetailsFromHydration = require(parent.AppChat.useChatTimeoutDetailsFromHydration)
local useTelemetry = require(parent.AppChat.useTelemetry)
local InterventionShared = require(parent.InterventionShared)
local interventionTreatmentShownSignal = InterventionShared.Signals.interventionTreatmentShownSignal
local Constants = InterventionShared.Utils.Constants

local FFlagFriendsChatEnforceInputCharacterLimit = require(FriendsChat.Flags.FFlagFriendsChatEnforceInputCharacterLimit)
local FFlagFriendsChatMessageComposer = require(FriendsChat.Flags.FFlagFriendsChatMessageComposer)
local FFlagFriendsChatDictationFadeHold = require(FriendsChat.Flags.FFlagFriendsChatDictationFadeHold)
local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions
local FFlagExpChatComposerFigmaParity = require(parent.SharedFlags).FFlagExpChatComposerFigmaParity
local FFlagExpChatTabShortcutNav = require(parent.SharedFlags).FFlagExpChatTabShortcutNav

local ExpChatConversationListAdapter = require(script.Parent.Parent.ConversationList.ExpChatConversationListAdapter)
local GetFriendsChatNavigationStore = require(FriendsChat.Stores.GetFriendsChatNavigationStore)
local useConsumeFocusInputBarRequest = require(script.Parent.useConsumeFocusInputBarRequest)
local useFocusConversationInput = require(script.Parent.useFocusConversationInput)
local useFocusBackButtonOnUp = require(script.Parent.useFocusBackButtonOnUp)
local FFlagFriendsChatConversationListFocusNav = require(parent.SharedFlags).FFlagFriendsChatConversationListFocusNav
local getConversationInputPlaceholder = require(script.Parent.getConversationInputPlaceholder)
local resolveFade = require(script.Parent.Parent.Utils.resolveFade)
local useInExperienceLocalization = ChatUIPrimitives.Hooks.useInExperienceLocalization
local LayoutConstants = require(FriendsChat.LayoutConstants)
local sendFriendsChatMessage = require(script.Parent.sendFriendsChatMessage)
local useFriendsChatComposerViewModel = require(script.Parent.useFriendsChatComposerViewModel)

local ChatInputBarView = ChatUIPrimitives.ChatInputBarView
local MessageComposer = require(parent.ChatUIPrimitives.MessageComposer)
local useChatInputBarSettings = require(parent.ExpChatIntegration.useChatInputBarSettings)
local useChatInputBarOnFocus = require(parent.ExpChatIntegration.useChatInputBarOnFocus)

local useChatInputBarOnDictationActiveChanged = require(parent.ExpChatIntegration.useChatInputBarOnDictationActiveChanged)
local useChatWindowSettings = require(parent.ExpChatIntegration.useChatWindowSettings)
local useInterpolatedClientSettings = require(parent.ExpChatIntegration.useInterpolatedClientSettings)

local autocomplete = {
	commands = nil,
	emojis = true,
}

local function FriendsChatInputBarHost(props)
	local tokens = Foundation.Hooks.useTokens()
	local conversationId = props.conversationId
	local friendPlaceholder = ExpChatConversationListAdapter.isFriendPlaceholder(conversationId)
	local hasRealConversation = conversationId ~= nil and conversationId ~= "" and not friendPlaceholder
	local chatTimeoutDetailsFromHydration = useChatTimeoutDetailsFromHydration({
		conversationId = if hasRealConversation then conversationId else nil,
		conversationModerationType = props.conversationModerationType,
	})
	local signalState = SignalsReact.useSignalState(chatTimeoutDetailsFromHydration)
	local isTimedOut = signalState.isTimedOut

	local chatWindowSettings = useChatWindowSettings()

	local result = React.useMemo(function()
		return {
			BackgroundColor3 = chatWindowSettings.ChatWindowBackgroundColor3,
			BackgroundTransparency = chatWindowSettings.ChatWindowBackgroundTransparency,
		}
	end, { chatWindowSettings })

	local canLocalUserChat = not isTimedOut

	local chatInputBarSettings = useChatInputBarSettings()

	local textSize = React.useMemo(function()
		if props.isSpatialUIEnabled and chatInputBarSettings and chatInputBarSettings.SpatialPanelTextSize then
			return chatInputBarSettings.SpatialPanelTextSize
		end
		if chatInputBarSettings then
			return chatInputBarSettings.TextSize
		end
		return nil
	end, { chatInputBarSettings, props.isSpatialUIEnabled })

	local inExperienceLocalization = useInExperienceLocalization()

	local lastInputGroup = ChatUIPrimitives.Hooks.useLastInputGroup()
	local isTouch = lastInputGroup == InputTypeConstants.Touch
	local isGamepad = lastInputGroup == InputTypeConstants.Gamepad

	local v = if chatInputBarSettings and chatInputBarSettings.KeyboardKeyCode
		then chatInputBarSettings.KeyboardKeyCode
		else Enum.KeyCode.Slash

	local conversationInputPlaceholder = React.useMemo(function()
		return getConversationInputPlaceholder(
			{ isGamepad = isGamepad, isTouch = isTouch },
			v,
			inExperienceLocalization,
			UserInputService
		)
	end, { isGamepad, isTouch, v, inExperienceLocalization })

	local disabledChatPlaceholderText = inExperienceLocalization("CoreScripts.TextChat.InputBar.Hint.PrivacySettingsDisabled")
	local localization = useLocalization({ timeoutDisabled = "Feature.Chat.Label.ChatDisabled" })

	local telemetry = useTelemetry(ChatConversationTelemetryLayer.Context)
	local ref = React.useRef(telemetry.emit)
	ref.current = telemetry.emit

	local interpolatedClientSettings = useInterpolatedClientSettings(props.chatWindowSettings or result)

	local chatInputBarOnFocus = useChatInputBarOnFocus()
	local friendsChatNavigationStore = GetFriendsChatNavigationStore(false)

	local onFocusGained = React.useCallback(function()
		if not FFlagFriendsChatConversationListFocusNav then
			friendsChatNavigationStore.setInputBarFocused(true)
		end
		chatInputBarOnFocus.onFocusGained()
	end, { chatInputBarOnFocus.onFocusGained, friendsChatNavigationStore })
	local onFocusLost = React.useCallback(function()
		if not FFlagFriendsChatConversationListFocusNav then
			friendsChatNavigationStore.setInputBarFocused(false)
		end
		chatInputBarOnFocus.onFocusLost()
	end, { chatInputBarOnFocus.onFocusLost, friendsChatNavigationStore })

	local ref2
	if FFlagFriendsChatMessageComposer then
		ref2 = React.useRef(nil)
	end
	local focusConversationInput = useFocusConversationInput(props.rootRef, canLocalUserChat, ref2)
	local ref3 = focusConversationInput.ref
	useConsumeFocusInputBarRequest(focusConversationInput.focus)
	if FFlagExpChatTabShortcutNav then
		ChatUIPrimitives.Hooks.useInputBarTabNavigation(ref3)
	end
	if FFlagFriendsChatConversationListFocusNav then
		useFocusBackButtonOnUp(ref3, props.backButtonRef)
	end

	local selectionImageObject
	if FFlagFriendsChatConversationListFocusNav then
		selectionImageObject = Foundation.Hooks.useCursor(Foundation.Enums.CursorType.RoundedRect)
	end

	local onShown = React.useCallback(function()
		local current = ref3.current
		if current then
			current:ReleaseFocus()
		end
	end, {})

	React.useEffect(function()
		return function()
			onFocusLost()
		end
	end, { onFocusLost })

	React.useEffect(function()
		local connection = interventionTreatmentShownSignal:connect(function(p)
			if
				p == Constants.TreatmentType.PartyChatNudgeDialog
				or p == Constants.TreatmentType.PartyChatTimeoutDialog
			then
				local current = ref3.current
				if current then
					current:ReleaseFocus()
				end
			end
		end)
		return function()
			connection:disconnect()
		end
	end, {})

	local onSend = React.useCallback(
		function(value: string)
			if isTimedOut then
				return
			end
			local text = if typeof(value) == "string" then value else ""
			if text == "" then
				return
			end

			sendFriendsChatMessage({
				text = text,
				conversationId = conversationId,
				isFriendPlaceholder = friendPlaceholder,
				hasRealConversation = hasRealConversation,
				emit = function(a, b)
					ref.current(a, b)
				end,
				onFriendPlaceholderConversationCreated = props.onFriendPlaceholderConversationCreated,
			})
		end,
		{
			conversationId,
			hasRealConversation,
			friendPlaceholder,
			isTimedOut,
			props.onFriendPlaceholderConversationCreated,
		}
	)

	local onActivated = React.useCallback(function()
		local AbuseVector = require(parent.UniversalFeatureRestrictions.AbuseVector)
		local showFeatureRestriction = require(parent.UniversalFeatureRestrictions.showFeatureRestriction)
		local v = {
			onShown = onShown,
			onAppeal = function() end,
		}
		if FFlagAppChatReactiveFeatureRestrictions then
			local partyChatTimeoutReceivedSignal = InterventionShared.Signals.partyChatTimeoutReceivedSignal
			function v.onAcknowledgementSuccess()
				partyChatTimeoutReceivedSignal:fire(nil)
			end
		end
		showFeatureRestriction(AbuseVector.PartyChat, v)
	end, { onShown })

	local contentSize
	if FFlagFriendsChatMessageComposer then
		contentSize = tokens.Typography.BodyMedium.FontSize
	else
		contentSize = textSize or tokens.Typography.CaptionMedium.FontSize
	end
	local yOffset = math.max(tokens.Typography.CaptionMedium.LineHeight, contentSize)

	local element
	if isTimedOut then
		element = React.createElement(Foundation.View, {
			tag = "auto-y",

			Size = UDim2.fromScale(1, 0),
			padding = {
				top = UDim.new(0, contentSize / 2),
				bottom = UDim.new(0, contentSize / 2),
				left = UDim.new(0, tokens.Padding.Large),
				right = UDim.new(0, tokens.Padding.XSmall),
			},
		}, {
			TimeoutContent = React.createElement("CanvasGroup", {
				BackgroundTransparency = 1,
				GroupTransparency = props.transparencyValue or 0,
				Size = UDim2.new(1, 0, 0, yOffset),
				ZIndex = 5,
			}, {
				DisabledInput = React.createElement(ChatInputBoxDisabled, {
					bodyText = localization.timeoutDisabled,
					contentSize = contentSize,
					endTimestamp = signalState.timeoutEndTimestamp,
					font = Enum.Font.BuilderSans,
					onActivated = onActivated,
					contentVerticalAlignment = Enum.VerticalAlignment.Center,
					navigationTargetRef = ref2,
				}),
			}),
		})
	end

	local element2
	if FFlagFriendsChatMessageComposer then
		local onDictationActiveChanged
		if FFlagFriendsChatDictationFadeHold then
			onDictationActiveChanged = useChatInputBarOnDictationActiveChanged()
		end

		local friendsChatComposerViewModel = useFriendsChatComposerViewModel({
			canLocalUserChat = canLocalUserChat,
			timeoutOverlay = element,
			onSend = onSend,
			onFocusGained = onFocusGained,
			onFocusLost = onFocusLost,
			placeholderText = conversationInputPlaceholder,
			maximumCharacterLimit = if FFlagFriendsChatEnforceInputCharacterLimit then MessageCharacterLimit else nil,
			textBoxRef = ref3,
			navigationTargetRef = ref2,
			transparency = props.transparencyValue,
			onDictationActiveChanged = onDictationActiveChanged,
		})
		element2 = React.createElement(MessageComposer, friendsChatComposerViewModel)
	end

	return React.createElement("Frame", {
		Name = "friendsChatInput",
		LayoutOrder = props.LayoutOrder,
		AutomaticSize = Enum.AutomaticSize.Y,

		BackgroundColor3 = interpolatedClientSettings.BackgroundColor3 or chatWindowSettings.ChatWindowBackgroundColor3,
		BackgroundTransparency = resolveFade(interpolatedClientSettings.BackgroundTransparency, props.transparencyValue),
		Active = true,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Size = UDim2.fromScale(1, 0),
		[React.Event.MouseEnter] = props.onHovered,
		[React.Event.MouseLeave] = props.onUnhovered,
		ref = props.rootRef,
	}, {
		bottomCorner = React.createElement("UICorner", {
			BottomLeftRadius = UDim.new(0, LayoutConstants.PanelBottomCornerRadius),
			BottomRightRadius = UDim.new(0, LayoutConstants.PanelBottomCornerRadius),
			TopLeftRadius = UDim.new(0, 0),
			TopRightRadius = UDim.new(0, 0),
		}),
		padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, LayoutConstants.InputBarTopPadding),
			PaddingBottom = UDim.new(
				0,
				LayoutConstants.InputBarBottomPadding + LayoutConstants.PanelBottomCornerRadius
			),
			PaddingLeft = UDim.new(0, LayoutConstants.InputBarSidePadding),
			PaddingRight = UDim.new(0, LayoutConstants.InputBarSidePadding),
		}),
		inputBar = if FFlagFriendsChatMessageComposer
			then element2
			else React.createElement(ChatInputBarView, {
				onSend = onSend,
				canLocalUserChat = canLocalUserChat or false,
				composerLayout = FFlagExpChatComposerFigmaParity,
				disabledOverlay = element,
				textSize = textSize,
				textBoxRef = ref3,
				selectionImageObject = selectionImageObject,
				placeholderText = conversationInputPlaceholder,
				disabledChatPlaceholderText = disabledChatPlaceholderText,
				showSideChip = false,

				autocomplete = autocomplete,
				transparencyValue = props.transparencyValue,
				onFocusGained = onFocusGained,
				onFocusLost = onFocusLost,
				maximumCharacterLimit =
					if FFlagFriendsChatEnforceInputCharacterLimit then MessageCharacterLimit else nil,
			}),
	})
end

return FriendsChatInputBarHost