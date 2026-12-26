local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local Dictionary = require(parent.llama).Dictionary
local ExpChatShared = require(parent.ExpChatShared)

local useStableSignal = require(parent.ChatUIPrimitives).Hooks.useStableSignal
local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)

local ChatWindow = require(script.Parent.ChatWindow)
local createMessageChildren = require(script.Parent.createMessageChildren)
local useV2MessagePool = require(ExpChat.ChatWindow.UI.BottomLockedScrollViewV3.useV2MessagePool)

local FFlagExpChatEnableV2ChatWindow = require(ExpChat.Flags.FFlagExpChatEnableV2ChatWindow)
local FFlagExpChatRewriteInline = require(ExpChat.Flags.FFlagExpChatRewriteInline)

local getFFlagChatWindowUseCallbackOptimizations = require(ExpChat.Flags.getFFlagChatWindowUseCallbackOptimizations)
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local isGlobalChatMessage = require(ExpChat.isGlobalChatMessage)

local function ChatWindowMessageSource(props)
	local messageComponentsSignal, fn = useStableSignal({})
	local ref = React.useRef(nil)

	local onTextMessageLabelButtonActivated = React.useCallback(
		function(p)
			if isGlobalChatMessage(p) then
				return
			end

			props.resetTargetChannel()

			local userId = tonumber(p.userId)
			if userId then
				props.activateWhisperMode(userId)
			end
		end,
		if getFFlagChatWindowUseCallbackOptimizations() then { props.resetTargetChannel, props.activateWhisperMode } else nil
	)

	local messagesStore = GetMessagesStore(false)
	local binding = React.useBinding(0)
	local textTransparency = props.textTransparency or binding
	local children
	if FFlagExpChatEnableV2ChatWindow then
		local v2MessagePool = useV2MessagePool({
			enabled = true,
			visible = props.visible,
			messagesStore = messagesStore,
			textTransparency = textTransparency,
			chatWindowSettings = props.chatWindowSettings or {},
			isSpatialUIEnabled = props.isSpatialUIEnabled or false,
			onTextMessageLabelButtonActivated = onTextMessageLabelButtonActivated,
			targetTextChannel = props.targetTextChannel,
			isChannelBarVisible = props.isChannelBarVisible,
			showTranslationButton = props.showTranslationButton or false,
			chatWindowTransparencyBindable = if FFlagExpChatRewriteInline then props.transparencyValue else nil,
			selectedChannelName = if GetFFlagTextChatEnableUniverseChatTabs() then props.selectedChannelName else nil,
		})
		children = v2MessagePool.children
	end

	local messageChildren = React.useMemo(
		function()
			if FFlagExpChatEnableV2ChatWindow then
				return nil
			end
			return createMessageChildren({
				messages = props.messages or {},
				verifiedUserIds = props.verifiedUserIds or {},
				textTransparency = textTransparency,
				transparencyValue = props.transparencyValue,
				chatWindowSettings = props.chatWindowSettings,
				showTranslationButton = props.showTranslationButton or false,
				isSpatialUIEnabled = props.isSpatialUIEnabled,
				onTextMessageLabelButtonActivated = onTextMessageLabelButtonActivated,
			})
		end,
		{
			props.messages,
			props.verifiedUserIds,
			textTransparency,
			props.transparencyValue,
			props.chatWindowSettings,
			props.showTranslationButton,
			props.isSpatialUIEnabled,
			onTextMessageLabelButtonActivated,
		}
	)

	local current = if FFlagExpChatEnableV2ChatWindow then children else messageChildren
	if ref.current ~= current then
		fn(current or {})
		ref.current = current
	end

	return React.createElement(
		ChatWindow,
		Dictionary.join(props, { messageComponentsSignal = messageComponentsSignal })
	)
end

return ChatWindowMessageSource