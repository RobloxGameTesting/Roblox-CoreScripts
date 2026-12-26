local ExpChat = script:FindFirstAncestor("ExpChat")

local parent = ExpChat.Parent
local Roact = require(parent.Roact)
local List = require(parent.llama).List
local ExpChatShared = require(parent.ExpChatShared)
local ChatBubble = require(ExpChat.BubbleChat.ChatBubble)
local BorderlessBubbleChat = require(ExpChat.BubbleChat.BorderlessBubbleChat)
local isBorderlessBubbleChatMessage = require(ExpChat.BubbleChat.Helpers.isBorderlessBubbleChatMessage)
local getBubbleChatDisplayText = require(ExpChat.BubbleChat.Helpers.getBubbleChatDisplayText)
local getBubbleChatStartTimeMillis = require(ExpChat.BubbleChat.Helpers.getBubbleChatStartTimeMillis)

local applyBubbleChatMessagePropertiesText = require(ExpChat.BubbleChat.Helpers.applyBubbleChatMessagePropertiesText)

local GlobalFlags = require(ExpChat.GlobalFlags)

local BubbleChatList = Roact.PureComponent:extend("BubbleChatList")

local getFFlagChatTranslationUIEnabledBubbleChat = require(ExpChat.Flags.getFFlagChatTranslationUIEnabledBubbleChat)
local getFFlagExpChatUseUpdatedMessageRendered = require(ExpChat.Flags.getFFlagExpChatUseUpdatedMessageRendered)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local isBorderlessBubbleChatEnabled = require(ExpChat.isBorderlessBubbleChatEnabled)

function BubbleChatList.getDerivedStateFromProps(props, p)
	local bubbles = {}
	local message = if isBorderlessBubbleChatEnabled() then props.messages[#props.messages] else nil
	if p.bubbles then
		for _, bubble in ipairs(p.bubbles) do
			if List.findWhere(props.messages, function(message, _)
				return message.messageId == bubble.messageId
			end) or isBorderlessBubbleChatEnabled() and message ~= nil and (bubble.isBorderless or isBorderlessBubbleChatMessage(message)) then
				continue
			end

			table.insert(bubbles, {
				messageId = bubble.messageId,
				fadingOut = true,
				isBorderless = if isBorderlessBubbleChatEnabled() then bubble.isBorderless else nil,
				borderlessText =
					if isBorderlessBubbleChatEnabled() and bubble.isBorderless then bubble.borderlessText else nil,

				borderlessReceivedAtMillis = if isBorderlessBubbleChatEnabled() and bubble.isBorderless
					then bubble.borderlessReceivedAtMillis
					else nil,
			})
		end
	end

	for _, message2 in ipairs(props.messages) do
		local timestamp = tonumber(tostring(message2.timestamp):sub(-9))
		local borderlessBubbleChatMessage
		if isBorderlessBubbleChatEnabled() then
			borderlessBubbleChatMessage = isBorderlessBubbleChatMessage(message2)
		end

		table.insert(bubbles, {
			messageId = message2.messageId,
			fadingOut = false,
			text = message2.text,
			translation = if getFFlagChatTranslationUIEnabledBubbleChat() then message2.translation else nil,
			useTranslation = if getFFlagChatTranslationUIEnabledBubbleChat() then message2.useTranslation else nil,
			timestamp = timestamp or message2.timestamp,
			bubbleChatMessageProperties = message2.bubbleChatMessageProperties,
			presetId = if FFlagExpChatPresetChatEnabled then message2.presetId else nil,
			textChatMessageInstance =
				if getFFlagExpChatUseUpdatedMessageRendered() then message2.textChatMessageInstance else nil,

			isBorderless = borderlessBubbleChatMessage,
			borderlessText = if borderlessBubbleChatMessage then getBubbleChatDisplayText(message2) else nil,
			borderlessReceivedAtMillis =
				if borderlessBubbleChatMessage then getBubbleChatStartTimeMillis(message2) else nil,
		})
	end

	return { bubbles = bubbles }
end

function BubbleChatList:init(p)
	self.state = {}

	if (not p.messages or #p.messages == 0) and p.onLastBubbleFadeOut then
		p.onLastBubbleFadeOut()
	end

	function self.onBubbleFadeOut(messageId)
		local filtered = List.filter(self.state.bubbles, function(bubble)
			return bubble.messageId ~= messageId
		end)
		if #filtered == 0 and self.props.onLastBubbleFadeOut then
			self.props.onLastBubbleFadeOut()
		else
			self:setState({ bubbles = filtered })
		end
	end
end

function BubbleChatList:render()
	local children = {}
	local chatSettings = self.props.chatSettings

	children.Layout = Roact.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, chatSettings.BubblesSpacing),
	})

	children.CaretPadding = self.props.chatSettings.TailVisible
		and (not GlobalFlags.AvatarChatEnabled or self.props.showCaret)
		and Roact.createElement("UIPadding", { PaddingBottom = UDim.new(0, 8) })

	for i, bubble in ipairs(self.state.bubbles) do
		local isMostRecent = i == #self.state.bubbles

		local renderFirstInsert = isMostRecent and self.props.renderFirstInsert or nil
		local insertSize = self.props.insertSize

		local text = bubble.text
		local translation = bubble.translation
		if isBorderlessBubbleChatEnabled() then
			text, translation = applyBubbleChatMessagePropertiesText(
				text,
				translation,
				bubble.bubbleChatMessageProperties
			)
		elseif bubble.bubbleChatMessageProperties then
			local bubbleChatMessageProperties = bubble.bubbleChatMessageProperties
			if bubbleChatMessageProperties:IsA("TextChatMessageProperties") then
				if bubbleChatMessageProperties.Text ~= "" then
					text = bubbleChatMessageProperties.Text
				end
				if bubbleChatMessageProperties.Translation ~= "" then
					translation = bubbleChatMessageProperties.Translation
				end
			end
		end

		if isBorderlessBubbleChatEnabled() and bubble.isBorderless then
			children["Bubble" .. bubble.messageId] = Roact.createElement(BorderlessBubbleChat, {
				messageId = bubble.messageId,
				text = bubble.borderlessText or "",
				timestamp = bubble.timestamp or 0,
				receivedAtMillis = bubble.borderlessReceivedAtMillis,
				isDistant = self.props.isDistant,
				distanceTransparency = self.props.borderlessDistanceTransparency,
				fadingOut = bubble.fadingOut,
				onFadeOut = self.onBubbleFadeOut,
				chatSettings = chatSettings,
				textChatMessageInstance = bubble.textChatMessageInstance,
			})
		else
			children["Bubble" .. bubble.messageId] = Roact.createElement(ChatBubble, {
				messageId = bubble.messageId,
				text = text or "",
				translation = if getFFlagChatTranslationUIEnabledBubbleChat() then translation else nil,
				useTranslation = if getFFlagChatTranslationUIEnabledBubbleChat() then bubble.useTranslation else nil,
				timestamp = bubble.timestamp or 0,
				isMostRecent = isMostRecent,
				theme = self.props.theme,
				fadingOut = bubble.fadingOut,
				onFadeOut = self.onBubbleFadeOut,
				chatSettings = chatSettings,
				renderInsert = renderFirstInsert,
				insertSize = insertSize,
				showCaret = self.props.showCaret,
				clientSettings = self.props.clientSettings,
				bubbleChatMessageProperties = bubble.bubbleChatMessageProperties,
				presetId = if FFlagExpChatPresetChatEnabled then bubble.presetId else nil,
				isTextChatServiceOn = self.props.isTextChatServiceOn,
				textChatMessageInstance =
					if getFFlagExpChatUseUpdatedMessageRendered() then bubble.textChatMessageInstance else nil,
			})
		end
	end

	return Roact.createElement("Frame", {
		Visible = self.props.isVisible,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, children)
end

return BubbleChatList