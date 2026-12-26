local IXPService = game:GetService("IXPService")
local UserInputService = game:GetService("UserInputService")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local setTimeout = LuauPolyfill.setTimeout
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useStyle = require(parent.UIBlox).Core.Style.useStyle
local useNavigation = require(parent.Navigation).useNavigation
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)
local Options = require(AppChat.Components.ChatConversation.MessageInteraction.Options)
local OptionsEnum = require(AppChat.Components.ChatConversation.MessageInteraction.OptionsEnum)
local ChatMessageContainerConstants = require(script.Parent.ChatMessageContainerConstants)
local EnumScreens = require(AppChat.EnumScreens)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local Skeleton = Foundation.Skeleton
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local GetTextSize = require(parent.Style).GetTextSize

local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local Conversation = require(AppChat.Models.Conversation)
local getReplyLabelDescriptor = require(AppChat.Utils.getReplyLabelDescriptor)
local EventNames = require(AppChat.Analytics.EventNames)

local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)

local Logger = require(script.Parent.Logger)
local NoticeText = require(script.Parent.NoticeText)
local SystemMessage = require(script.Parent.SystemMessage)
local UserProfiles = require(parent.UserProfiles)
local DataStatus = require(parent.DataHydration).DataStatus
local useProfileNames = require(AppChat.Hooks.useProfileNames)
local getCombinedNameFromProfileNames = require(AppChat.Users.getCombinedNameFromProfileNames)
local FFlagAppChatUseUserProfileHydration = require(AppChat.Flags.FFlagAppChatUseUserProfileHydration)
local ChatConversationTelemetryEvents = require(AppChat.Components.ChatConversation.ChatConversationTelemetryEvents)
local ChatConversationTelemetryLayer = require(AppChat.Telemetry.Layers.ChatConversationTelemetryLayer)
local GlobalLongPressSignal = require(AppChat.Components.ChatConversation.Utils.GlobalLongPressSignal)
local MessageFtuxTooltip = require(script.Parent.MessageFtuxTooltip)
local messageFtuxTooltip = MessageFtuxTooltip.MessageFtuxTooltip
local MessageFtuxTooltipVariant = MessageFtuxTooltip.MessageFtuxTooltipVariant
local MessageFtuxTooltipDismissSignal = MessageFtuxTooltip.MessageFtuxTooltipDismissSignal
local SwipeDirection = require(AppChat.Enums.SwipeDirection)

local getFFlagDebugAppChat = require(AppChat.Flags.getFFlagDebugAppChat)
local GetReplyingToStore = require(AppChat.Stores.GetReplyingToStore)
local FFlagAppChatMessageModelOnDemand = require(AppChat.Flags.FFlagAppChatMessageModelOnDemand)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local createTelemetryEmitter = require(AppChat.Telemetry.createTelemetryEmitter)
local InteractionFeedback = require(parent.InteractionFeedback)
local useTriggerFeedback = InteractionFeedback.useTriggerFeedback
local HapticFeedbackContext = require(AppChat.Utils.HapticFeedback).HapticFeedbackContext
local HapticFeedbackType = require(AppChat.Utils.HapticFeedback).HapticFeedbackType
local useSwipeGesture = require(AppChat.Hooks.useSwipeGesture)

local UserTile = require(parent.UserTile).UserTile
local LayoutMode = require(parent.UserTile).LayoutMode
local userPresence = require(parent.Foundation).Enums.UserPresence

local FFlagAppChatEnableMessageContextMenu = require(AppChat.Flags.FFlagAppChatEnableMessageContextMenu)
local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)
local FFlagAppChatAlignAvatarToMessageGroupBottom = require(AppChat.Flags.FFlagAppChatAlignAvatarToMessageGroupBottom)
local useDescendantSelected = require(script.Parent.Hooks.useDescendantSelected).useDescendantSelected

local FFlagAppChatDisableLandingPadWhileDescendantSelected = require(AppChat.Flags.FFlagAppChatDisableLandingPadWhileDescendantSelected)

local useSubtreeSelection = if FFlagAppChatDisableLandingPadWhileDescendantSelected
	then require(script.Parent.Hooks.useSubtreeSelection)
	else nil

local MessageReactionChip = require(script.Parent.MessageReactions.MessageReactionChip)
local useMessageHasReactions = require(script.Parent.MessageReactions.useMessageHasReactions)
local GetMessageReactionPickerStore = require(AppChat.Stores.GetMessageReactionPickerStore)
local ReactionTelemetryConstants = require(script.Parent.MessageReactions.ReactionTelemetryConstants)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)
local FFlagAppChatEnableReactions = require(parent.SharedFlags).FFlagAppChatEnableReactions

local defineFastFlag = game:DefineFastFlag("AppChatEnableRepliesUIIxpEnabled2", false)

local defineFastString = game:DefineFastString("AppChatEnableRepliesUIIxpLayer1", "Party.ConversationPage")
local maxDistance = game:DefineFastInt("AppChatMessageLongPressDistanceThreshold", 25)
local MessageModel = require(AppChat.Models.MessageModel)
local defineFastFlag2 = game:DefineFastFlag("AppChatUseSymmetricSwipe", false)
local iconOffset = game:DefineFastInt("AppChatReplyIconSwipeOffset", 25)

local udim = UDim2.new(0, 0, 0.5, 0)
local udim_2 = UDim2.new(1, 0, 0.5, 0)
local vector2 = Vector2.new(0, 0.5)
local vector2_2 = Vector2.new(1, 0.5)

local v = {
	failed = false,
	filteredForReceivers = false,
	Font = Enum.Font.Gotham,
	isIncoming = false,
	isNewSender = false,
	parentWidth = 0,
	messageId = "",
	conversationId = "",
	messageType = nil,
	messageTypePaddingOffset = 0,
	moderated = false,
	messageMaxWidth = 0,
	openViewProfile = function()
		Logger:warning("openViewProfile was not passed to ChatMessage")
	end,
	renderMessage = function()
		Logger:warning("renderMessage was not passed to ChatMessage")
	end,
	closeKeyboard = function() end,
	inputBoxRef = nil,
	viewProfileOnAvatarPressed = true,
	messageDefaultNoticeText = "PLACEHOLDER Not everyone in this chat can see your message.",
	messageModeratedNoticeText = "PLACEHOLDER Your message was moderated and not sent.",
	messageHiddenNoticeText = "PLACEHOLDER This message is not available",
	unknownUserKey = "Feature.Chat.Label.UnknownUser",
	isPending = false,
	visibility = nil,
	unitTestTouchEnabled = false,
}

local text = getFFlagDebugAppChat() and "TextButton" or "Frame"
function ChatMessageContainer(p)
	local joined = Cryo.Dictionary.join(v, p)

	local isHidden = if joined.visibility then joined.visibility == MessageModel.VisibilityTypes.Hidden else false

	local v2 = if FFlagAppChatEnableReactions then not useIsInExperience() else false
	local messageHasReactions = if FFlagAppChatEnableReactions then useMessageHasReactions(joined.messageId) else false

	local onActivated = React.useCallback(function()
		if joined.viewProfileOnAvatarPressed then
			joined.openViewProfile(joined.senderUserId)
		end
	end, {
		joined.senderUserId,

		if FFlagAppChatConsoleFocusFixes then joined.openViewProfile else nil,
		if FFlagAppChatConsoleFocusFixes then joined.viewProfileOnAvatarPressed else nil,
	})
	local style = useStyle()
	local shouldShowName = joined.shouldShowName
	local chatPagePadding = useChatPagePadding()

	local tokens = Foundation.Hooks.useTokens()

	local result = React.useMemo(function()
		local v

		if defineFastFlag2 then
			v = {
				direction = if joined.isIncoming then SwipeDirection.Right else SwipeDirection.Left,
				iconName = if joined.isIncoming
					then Foundation.Enums.IconName.ArrowThickToRight
					else Foundation.Enums.IconName.ArrowThickToLeft,
				messagePosition = if joined.isIncoming then udim else udim_2,
				iconOffset = if joined.isIncoming then iconOffset else -iconOffset,
				iconAnchorPoint = if joined.isIncoming then vector2 else vector2_2,
			}
		else
			v = {
				direction = SwipeDirection.Right,
				iconName = Foundation.Enums.IconName.ArrowThickToRight,
				messagePosition = udim,
				iconOffset = iconOffset,
				iconAnchorPoint = vector2,
			}
		end

		return v
	end, { joined.isIncoming })

	local callback
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(Vector2.zero)

	local v3

	if FFlagAppChatMessageModelOnDemand then
		local context = React.useContext(ChatConversationTelemetryLayer.Context)
		v3 = React.useMemo(function()
			return createTelemetryEmitter(context)
		end, { context })
	else
		v3 = useTelemetry(ChatConversationTelemetryLayer.Context)
	end
	local triggerFeedback = useTriggerFeedback()

	local ref4
	local callback2
	local y
	local ref5
	local ref6
	if FFlagAppChatEnableReactions then
		ref6 = React.useRef(false)

		ref5 = React.useRef(nil)
		ref4 = React.useRef(nil)
		local state, setState = React.useState(nil)
		y = state
		local ref7 = React.useRef(joined.renderMessage)
		ref7.current = joined.renderMessage
		callback2 = React.useCallback(function(openSource)
			local current = if ref4 then ref4.current else nil
			if current == nil then
				return
			end
			triggerFeedback(HapticFeedbackContext.Default, HapticFeedbackType.Press)
			GetMessageReactionPickerStore(false).openPicker({
				conversationId = joined.conversationId,
				messageId = joined.messageId,
				isIncoming = joined.isIncoming,
				openSource = openSource,
				bubble = current,
				renderBubble = function()
					return ref7.current(nil, nil)
				end,
				onShownEnded = function()
					setState(nil)
				end,
			})
			setState(current.AbsoluteSize.Y)
		end, { joined.conversationId, joined.messageId, joined.isIncoming, triggerFeedback })

		React.useEffect(function()
			local messageId = joined.messageId
			return function()
				GetMessageReactionPickerStore(false).closePickerForMessage(messageId)
			end
		end, { joined.messageId })

		React.useEffect(function()
			if isHidden then
				GetMessageReactionPickerStore(false).closePickerForMessage(joined.messageId)
			end
		end, { isHidden, joined.messageId })
	end
	local flag = y ~= nil
	if ref6 then
		ref6.current = flag
	end

	local isPressed, setIsPressed = React.useState(false)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)
	local v4
	local isDescendant = false
	local v5
	if FFlagAppChatConsoleFocusFixes then
		if FFlagAppChatDisableLandingPadWhileDescendantSelected then
			local subtreeSelection
			subtreeSelection, v5 = useSubtreeSelection()
			v4 = subtreeSelection ~= "none"
			isDescendant = subtreeSelection == "descendant"
		else
			v4, v5 = useDescendantSelected()
		end
	end

	local callback3
	if FFlagAppChatConsoleFocusFixes then
		local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()

		callback3 = React.useCallback(function()
			local current = ref2.current
			if current then
				focusGuiObject(current)
			end
		end, { ref2, focusGuiObject })
	end
	React.useEffect(function()
		local dismissedConnection = GlobalLongPressSignal.dismissed:connect(function()
			setState2(false)
		end)
		return function()
			dismissedConnection:disconnect()
		end
	end)

	local result2 = React.useMemo(
		function()
			return {
				conversationId = joined.conversationId,
				targetMessageSenderId = joined.senderUserId,
				targetMessageId = joined.messageId,
				targetMessageSentAt = if joined.sent then joined.sent.dateTime else nil,
				targetMessageLength = if joined.content then #joined.content else nil,
				targetMessageVisibility = joined.visibility,
			}
		end,
		{
			joined.conversationId,
			joined.senderUserId,
			joined.messageId,
			joined.sent,
			joined.content,
			joined.visibility,
		}
	)

	local v6 = if FFlagAppChatConsoleFocusFixes
		then React.useMemo(function()
			return not isHidden and (state or v4)
		end, { state, isHidden, v4 })
		else React.useMemo(function()
			return not isHidden and state
		end, { state, isHidden })

	React.useEffect(function()
		if v6 and joined.isLastIncomingChatMessage then
			MessageFtuxTooltipDismissSignal.dismiss(MessageFtuxTooltipVariant.Replies)
		end
	end, { v6, joined.isLastIncomingChatMessage })
	local emitImpressionTelemetryEvent = React.useCallback(function()
		v3.emit(ChatConversationTelemetryEvents.ConversationMessageReplyIconImpression, result2)
	end, { v3, result2 })
	local navigation = useNavigation()
	local getConversationFromId = useGetConversationFromId(joined.conversationId)

	local replyingToStore = GetReplyingToStore(false)
	local localUserId = useLocalUserId()

	local onSwipeThresholdReached = React.useCallback(function()
		if not isHidden then
			triggerFeedback(HapticFeedbackContext.Default, HapticFeedbackType.Press)
		end
	end, { isHidden, triggerFeedback })

	local onSwipeComplete = React.useCallback(
		function()
			if ref6 and ref6.current then
				return
			end
			v3.emit(ChatConversationTelemetryEvents.ConversationMessageSwiped, result2)
			if not isHidden then
				replyingToStore.setReplyingTo(joined.messageId)
			end
		end,
		{
			v3,
			result2,
			isHidden,
			replyingToStore,
			joined.messageId,
		}
	)

	local swipeGesture = useSwipeGesture({
		onSwipeThresholdReached = onSwipeThresholdReached,
		onSwipeComplete = onSwipeComplete,
		direction = result.direction,
	})

	local callback4 = React.useCallback(function()
		navigation.navigate(EnumScreens.MessageContextMenu, {
			messageId = joined.messageId,
			conversationId = joined.conversationId,
			inputBoxRef = joined.inputBoxRef,
		})
	end, { navigation.navigate, joined.messageId, joined.conversationId, joined.inputBoxRef })

	local callback5 = React.useCallback(
		function(p, input, p2: number)
			if input then
				ref3.current = Vector2.new(input.Position.X, input.Position.Y)
			end
			setTimeout(function()
				local distance = 0
				if input then
					local current = ref3.current
					local vector2 = Vector2.new(input.Position.X, input.Position.Y)
					distance = (vector2 - current).Magnitude
				end

				if
					input
					and (
						input.UserInputState == Enum.UserInputState.Begin
						or input.UserInputState == Enum.UserInputState.Change
					)
					and distance < maxDistance
				then
					local fn = if ref5 and ref5.current then ref5.current else callback

					fn(p, input)
				end
			end, p2)
		end,
		{ callback }
	)

	callback = React.useCallback(
		function(p, input, p2: string?)
			if joined.isPending then
				return
			end

			if UserInputService.MouseEnabled then
				if p == React.Event.MouseEnter then
					setState(true)
				end

				if p == React.Event.MouseLeave then
					setState(false)
				end

				if p == React.Event.MouseButton1Down then
					joined.closeKeyboard()
				end
			end

			if UserInputService.GamepadEnabled or UserInputService.TouchEnabled or joined.unitTestTouchEnabled then
				if p == React.Event.TouchLongPress then
					v3.emit(ChatConversationTelemetryEvents.ConversationMessageLongPressed, result2)

					if not isHidden then
						setState2(true)

						local isTouch = FFlagAppChatEnableReactions
							and v2
							and input ~= nil
							and input.UserInputType == Enum.UserInputType.Touch

						if FFlagAppChatEnableMessageContextMenu and not isTouch then
							callback4()
						end
						if isTouch and callback2 then
							callback2(ReactionTelemetryConstants.OpenSource.LongPress)
						end
						callback5(
							React.Event.InputEnded,
							input,
							ChatMessageContainerConstants.PEEK_VIEW_ANIMATION_MILLISEC
						)
					end
				end

				if p == React.Event.InputBegan and input then
					v3.emit(ChatConversationTelemetryEvents.ConversationMessagePressed, result2)
					if not isHidden and not state2 then
						GlobalLongPressSignal.dismiss()
					end

					callback5(
						React.Event.TouchLongPress,
						input,
						ChatMessageContainerConstants.LONG_PRESS_DELAY_MILLISEC
					)
				end

				if p == React.Event.TouchTap then
					joined.closeKeyboard()
				end
			end
			if p == React.Event.Activated then
				GlobalLongPressSignal.dismiss()
				if p2 == OptionsEnum.MessageContextMenu then
					if ChatConversationTelemetryEvents.ConversationMessageOpenMenuIconClicked then
						v3.emit(
							ChatConversationTelemetryEvents.ConversationMessageOpenMenuIconClicked,
							result2
						)
					end
					callback4()
				end

				if p2 == OptionsEnum.Reaction and callback2 then
					callback2(ReactionTelemetryConstants.OpenSource.ReactionButton)
				end

				if p2 == OptionsEnum.Reply then
					v3.emit(
						ChatConversationTelemetryEvents.ConversationMessageReplyIconClicked,
						result2
					)
					triggerFeedback(HapticFeedbackContext.Default, HapticFeedbackType.Press)
					replyingToStore.setReplyingTo(joined.messageId)
				end
			end
		end,
		{
			joined.isPending,
			joined.unitTestTouchEnabled,
			UserInputService.MouseEnabled,
			UserInputService.TouchEnabled,
			callback5,
			setState,
			setState2,
			setIsPressed,
			v3,
			callback4,
			triggerFeedback,
			isHidden,
			replyingToStore,
			joined.messageId,
			if FFlagAppChatMessageModelOnDemand then result2 else nil,
			if FFlagAppChatMessageModelOnDemand then joined.closeKeyboard else nil,
			if FFlagAppChatEnableReactions then callback2 else nil,
			if FFlagAppChatEnableReactions then v2 else nil,
		}
	)
	if ref5 then
		ref5.current = callback
	end

	local callback6 = React.useCallback(function(p, p2)
		if UserInputService.TouchEnabled and swipeGesture then
			swipeGesture.onInputBegan(p, p2)

			MessageFtuxTooltipDismissSignal.dismiss(MessageFtuxTooltipVariant.Replies)
		end
		callback5(React.Event.InputBegan, p2, ChatMessageContainerConstants.INPUT_BEGAN_DELAY_MILLISEC)
	end, { callback5, swipeGesture })

	local callback7 = React.useCallback(function(_)
		callback(React.Event.InputEnded)
	end, { callback })

	local callback8 = React.useCallback(function(_)
		callback(React.Event.MouseEnter)
	end, { callback })

	local callback9 = React.useCallback(function(_)
		callback(React.Event.MouseLeave)
	end, { callback })

	local callback10 = React.useCallback(function(_)
		callback(React.Event.TouchTap)
	end, { callback })

	local callback11 = React.useCallback(function(_)
		callback(React.Event.MouseButton1Down)
	end, { callback })

	local senderTargetId = joined.repliesTo and joined.repliesTo.senderTargetId

	local function getDisplayNameText(senderName: string, repliedToName: string)
		local senderIsLocalUser = localUserId == joined.senderUserId
		local senderRepliedToSelf = joined.senderUserId == joined.repliesTo.senderTargetId
		local senderRepliedToLocalUser = localUserId == joined.repliesTo.senderTargetId

		if not senderTargetId then
			return senderName
		end

		local conversationType = getConversationFromId and getConversationFromId.conversationType

		if
			conversationType == Conversation.Type.ONE_TO_ONE_CONVERSATION
			or conversationType == Conversation.Type.MULTI_USER_CONVERSATION
		then
			return getReplyLabelDescriptor({
				senderIsLocalUser = senderIsLocalUser,
				senderRepliedToSelf = senderRepliedToSelf,
				senderRepliedToLocalUser = senderRepliedToLocalUser,
				isGroup = conversationType == Conversation.Type.MULTI_USER_CONVERSATION,
				senderName = senderName,
				repliedToName = repliedToName,
			})
		end

		return joined.unknownUserKey
	end

	local userIds = { joined.senderUserId }

	if senderTargetId then
		table.insert(userIds, joined.repliesTo.senderTargetId)
	end

	local userProfilesFetch, profileNames
	if FFlagAppChatUseUserProfileHydration then
		profileNames = useProfileNames(userIds)
	else
		userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
			userIds = userIds,
			query = UserProfiles.Queries.userProfilesCombinedNameAndUsernameByUserIds,
		})
	end

	local displayName, v7

	if FFlagAppChatUseUserProfileHydration then
		local combinedName = getCombinedNameFromProfileNames(profileNames, joined.senderUserId)

		local combinedName2
		if senderTargetId then
			combinedName2 = getCombinedNameFromProfileNames(profileNames, joined.repliesTo.senderTargetId)
		end

		v7 = profileNames ~= nil
			and profileNames.status ~= DataStatus.Ready
			and (combinedName == nil or senderTargetId and combinedName2 == nil)
		if v7 then
			displayName = nil
		elseif senderTargetId then
			displayName = getDisplayNameText(
				combinedName or joined.unknownUserKey,
				combinedName2 or joined.unknownUserKey
			)
		else
			displayName = combinedName or joined.unknownUserKey
		end
	elseif userProfilesFetch.data then
		v7 = false
		local combinedName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, joined.senderUserId)
			or joined.unknownUserKey

		if senderTargetId then
			local combinedName2 = UserProfiles.Selectors.getCombinedNameFromId(
				userProfilesFetch.data,
				joined.repliesTo.senderTargetId
			) or joined.unknownUserKey

			displayName = getDisplayNameText(combinedName, combinedName2)
		else
			displayName = combinedName
		end
	else
		v7 = true
		displayName = nil
	end

	local displayName2 = useLocalization(if senderTargetId then { displayName = displayName } else {}).displayName

	local text2 = displayName2 or displayName

	local callback12 = React.useCallback(function(): UDim2
		local vector2 = Vector2.new(
			math.max(1, joined.messageMaxWidth - ChatMessageContainerConstants.TAIL_WIDTH),
			math.huge
		)
		local textSize = GetTextSize(
			text2,
			style.Font.BaseSize * style.Font.Footer.RelativeSize,
			tokens.Typography.CaptionSmall.Font,
			vector2,
			{ addTemporaryPadding = false }
		)
		return UDim2.new(0, textSize.X, 0, textSize.Y)
	end, {
		style.Font.BaseSize * style.Font.Footer.RelativeSize,
		style.Font.Footer.Font,
		joined.messageMaxWidth - ChatMessageContainerConstants.TAIL_WIDTH,
		text2,
		tokens.Typography.CaptionSmall.Font,
	})

	local offset = 0
	if not joined.showDateTime then
		local space
		if joined.isNewSender or senderTargetId then
			space = ChatMessageContainerConstants.CHAT_MESSAGE_MAX_SPACE
		else
			space = ChatMessageContainerConstants.CHAT_MESSAGE_MIN_SPACE
		end
		offset = space + joined.messageTypePaddingOffset
	end
	local left = chatPagePadding.left
	local sum = left + tokens.Size.Size_700
	local horizontalAlignment = joined.isIncoming and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right

	local state3, setState3 = React.useState(false)
	local callback13 = React.useCallback(function()
		if getFFlagDebugAppChat() then
			setState3(function(flag)
				return not flag
			end)
		end
	end, { setState3 })

	local v8 = state3 or joined.moderated or joined.filteredForReceivers or isHidden

	local text3
	if state3 then
		text3 = joined.messageId
	elseif isHidden then
		text3 = joined.messageHiddenNoticeText
	else
		text3 = joined.moderated and joined.messageModeratedNoticeText or joined.messageDefaultNoticeText
	end

	local element = React.useMemo(function()
		return React.createElement(Foundation.Icon, {
			name = Foundation.Enums.IconName.TriangleExclamation,
			size = Foundation.Enums.IconSize.Large,
			style = tokens.Color.System.Alert,
			LayoutOrder = if joined.isIncoming then 0 else 3,
		})
	end, { tokens, style, joined.isIncoming })

	local icons = if joined.failed or joined.moderated then element
		elseif v6 then React.createElement(Options, {
			LayoutOrder = if joined.isIncoming then 2 else 1,
			isIncoming = joined.isIncoming,
			handleEvent = callback,
			emitImpressionTelemetryEvent = emitImpressionTelemetryEvent,
			showReactionButton = if FFlagAppChatEnableReactions then v2 else nil,
		})
		else nil

	local isIncoming = joined.isIncoming

	local style2 = if swipeGesture and swipeGesture.swipeProgress
		then swipeGesture.swipeProgress:map(function(base: number)
			local v = math.pow(base, 3)
			return {
				Color3 = tokens.Color.Content.Default.Color3,
				Transparency = 1 - v,
			}
		end)
		else nil

	local position = if swipeGesture and swipeGesture.swipeOffset
		then swipeGesture.swipeOffset:map(function(value: number): UDim2
			local xOffset = if result.direction == SwipeDirection.Right then value else -value
			return UDim2.new(0, xOffset, 0, 0)
		end)
		else nil

	local position2 = if swipeGesture and swipeGesture.swipeProgress
		then swipeGesture.swipeProgress:map(function(value: number)
			return result.messagePosition + UDim2.new(0, value * result.iconOffset, 0, 0)
		end)
		else nil

	local function renderMessage()
		local content = React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			Position = position,
			[React.Event.MouseEnter] = callback8,
			[React.Event.MouseLeave] = callback9,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, offset),
				PaddingLeft = UDim.new(0, joined.thumbnail and left or sum),
				PaddingRight = UDim.new(0, chatPagePadding.right - 0),
			}),
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = horizontalAlignment,
			}),
			AvatarContainer = if joined.thumbnail
				then React.createElement(
					Foundation.View,
					{
						tag = {
							["col auto-x size-0-full"] = true,
							["align-y-top"] = false,
							["align-y-bottom"] = FFlagAppChatAlignAvatarToMessageGroupBottom,
						},
						LayoutOrder = 1,
						padding =
							if v2 and messageHasReactions then { bottom = UDim.new(0, tokens.Size.Size_600) } else nil,
					},
					{
						Avatar = React.createElement(
							Foundation.View,
							{ tag = "size-700-700" },
							{
								AvatarCircle = React.createElement(UserTile, {
									userId = joined.senderUserId,
									layoutMode = LayoutMode.compact,
									userPresenceType = userPresence.None,
									layoutOrder = 1,
									onActivated = onActivated,
								}),
							}
						),
					}
				)
				else nil,

			MessageWithDisplayName = React.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 2,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, joined.isIncoming and -sum or 0, 0, 0),
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = horizontalAlignment,
					SortOrder = if FFlagAppChatEnableReactions then Enum.SortOrder.LayoutOrder else nil,
				}),
				Padding = React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, joined.isIncoming and tokens.Size.Size_200 or 0),
				}),
				DisplayNameContainer = shouldShowName and React.createElement("Frame", {
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(0, joined.messageMaxWidth - ChatMessageContainerConstants.TAIL_WIDTH, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 1,
				}, {
					Padding = React.createElement("UIPadding", {
						PaddingLeft = UDim.new(
							0,
							ChatMessageContainerConstants.GROUPED_MESSAGE_DISPLAY_NAME_LEFT_PADDING
						),
						PaddingRight =
							if isIncoming then UDim.new(0, 0) else UDim.new(0, ChatMessageContainerConstants.TAIL_WIDTH),
						PaddingBottom = if senderTargetId
							then UDim.new(0, ChatMessageContainerConstants.REPLIED_DISPLAY_NAME_BOTTOM_PADDING)
							else UDim.new(0, ChatMessageContainerConstants.GROUPED_MESSAGE_DISPLAY_NAME_BOTTOM_PADDING),
					}),
					DisplayName = if not v7
						then React.createElement("TextLabel", {
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							FontFace = normalizeFontFace(tokens.Typography.CaptionSmall.Font),
							Size = callback12(),
							AnchorPoint = if isIncoming then Vector2.new(0, 0) else Vector2.new(1, 0),
							Position = if isIncoming then UDim2.fromScale(0, 0) else UDim2.fromScale(1, 0),
							Text = text2,
							TextColor3 = style.Theme.TextDefault.Color,
							TextSize = style.Font.BaseSize * style.Font.Footer.RelativeSize,
							TextTransparency = style.Theme.TextDefault.Transparency,
							TextXAlignment = if isIncoming then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right,
							TextYAlignment = Enum.TextYAlignment.Top,
						})
						else nil,

					ShimmerName = if v7
						then React.createElement(Skeleton, {
							AnchorPoint = if isIncoming then Vector2.new(0, 0) else Vector2.new(1, 0),
							Position = if isIncoming then UDim2.fromScale(0, 0) else UDim2.fromScale(1, 0),
							Size = UDim2.new(
								0,
								ChatMessageContainerConstants.SHIMMER_WIDTH,
								0,
								ChatMessageContainerConstants.SHIMMER_HEIGHT
							),
							LayoutOrder = 2,
						})
						else nil,
				}),

				MessageWithIcons = React.createElement("Frame", {
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = 2,
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = if FFlagAppChatConsoleFocusFixes
						then UDim2.new(1, 0, 0, 0)
						else UDim2.new(1, joined.isIncoming and -sum or 0, 0, 0),
					Selectable = if FFlagAppChatConsoleFocusFixes then not isHidden and not isDescendant else nil,

					ref = if FFlagAppChatConsoleFocusFixes then v5 else nil,
					[React.Event.SelectionGained] = if FFlagAppChatConsoleFocusFixes then callback3 else nil,
				}, {
					Layout = React.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = horizontalAlignment,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 10),
						ItemLineAlignment = Enum.ItemLineAlignment.Center,
					}),
					PickerBubbleSpace =
						if y then React.createElement("UISizeConstraint", {
							MinSize = Vector2.new(0, y),
						}) else nil,

					Message = joined.renderMessage({
						LayoutOrder = if joined.isIncoming then 1 else 2,
						[React.Event.InputBegan] = callback6,
						[React.Event.InputEnded] = callback7,
						[React.Event.TouchTap] = callback10,
						[React.Event.MouseButton1Down] = callback11,
						ref = if FFlagAppChatEnableReactions then ref4 else nil,
						Visible = if FFlagAppChatEnableReactions then not flag else nil,
					}, {
						isPressed = isPressed,
						Icons = icons,
						bubbleRef = if FFlagAppChatConsoleFocusFixes then ref2 else nil,
						ref = ref,
					}),
					MessageFtuxTooltip = if joined.isLastIncomingChatMessage and not isHidden
						then React.createElement(messageFtuxTooltip, {
							variant = MessageFtuxTooltipVariant.Replies,
							messageRef = ref,
							isReversed = joined.isIncoming,
						})
						else nil,
				}),

				MessageReactionChip = if v2
					then React.createElement(MessageReactionChip, {
						conversationId = joined.conversationId,
						messageId = joined.messageId,
						isIncoming = joined.isIncoming,
						layoutOrder = 3,
						isHidden = flag,
					})
					else nil,
			}),
		})

		if not isHidden then
			return React.createElement(
				Foundation.View,
				{ tag = "size-full-0 auto-y", ClipsDescendants = false, LayoutOrder = 2, ZIndex = 2 },
				{
					ReplyIconFilled = React.createElement(Foundation.Icon, {
						name = result.iconName,
						size = Foundation.Enums.IconSize.Medium,
						variant = Foundation.Enums.IconVariant.Filled,
						AnchorPoint = result.iconAnchorPoint,
						Position = position2,
						style = style2,
						ZIndex = 1,
					}),
					Content = content,
				}
			)
		end
		return content
	end

	React.useEffect(function()
		if defineFastFlag and joined.isLastIncomingChatMessage then
			IXPService:LogFlagLinkedUserLayerExposure(defineFastString)
		end
	end, { joined.isLastIncomingChatMessage })
	return React.createElement(text, {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		Text = getFFlagDebugAppChat() and "" or nil,
		[React.Event.Activated] = if getFFlagDebugAppChat() then callback13 else nil,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = horizontalAlignment,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		DateTime = joined.showDateTime and React.createElement(SystemMessage, {
			LayoutOrder = 1,
			Text = joined.sent:GetLongRelativeTime(),

			maxWidth = ChatMessageContainerConstants.DATETIME_MAX_WIDTH,
		}),
		MessageWithAvatar = renderMessage(),
		Notice = v8 and React.createElement(NoticeText, {
			Font = joined.Font,
			HorizontalAlignment = horizontalAlignment,
			LayoutOrder = 3,
			Text = text3,
			TextColor3 = if isHidden
				then tokens.Color.Content.Muted.Color3
				else joined.moderated and style.Theme.Alert.Color or style.Theme.UIDefault.Color,
			TextTransparency = if isHidden
				then tokens.Color.Content.Muted.Transparency
				else joined.moderated and style.Theme.Alert.Transparency or style.Theme.UIDefault.Transparency,
			TextXAlignment = joined.isIncoming and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right,
			TextSize = tokens.Typography.CaptionSmall.FontSize,

			margin = {
				top = tokens.Padding.Small,
				left = joined.isIncoming and sum + ChatMessageContainerConstants.NOTICE_HORIZONTAL_PADDING or 0,
				right = not joined.isIncoming and chatPagePadding.right or 0,
				bottom = 0,
			},
			maxWidth = joined.parentWidth,
			width = UDim.new(1, joined.isIncoming and -sum or 0),
		}),
		debug = joined.debugElement or nil,
	})
end

return ChatMessageContainer