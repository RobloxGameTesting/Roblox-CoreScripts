local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Roact = require(parent.Roact)
local memoize = require(parent.AppCommonLib).memoize
local GetTextSize = require(parent.Style).GetTextSize
local PlainText = require(script.Parent.PlainText)
local UIBlox = require(parent.UIBlox)

local withStyle = UIBlox.Style.withStyle

local AssetCard = require(script.Parent.AssetCard)
local HiddenMessage = require(script.Parent.HiddenMessage)

local EnumMessageTypes = require(AppChat.Components.ChatConversation.EnumMessageTypes)

local ChatMessageContainer = require(script.Parent.ChatMessageContainer)
local Logger = require(script.Parent.Logger)

local pruneConsecutiveNewLines = require(AppChat.SocialLibraries).Utils.pruneConsecutiveNewLines
local getModeratedMaskText = require(AppChat.Utils.getModeratedMaskText)
local FFlagAppChatEnableAutotranslation = require(AppChat.Flags.FFlagAppChatEnableAutotranslation)
local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)
local FFlagAppChatSkipUnsupportedReplyQuote = require(AppChat.Flags.FFlagAppChatSkipUnsupportedReplyQuote)
local MessageModel = require(AppChat.Models.MessageModel)
local ChatMessageContainerConstants = require(script.Parent.ChatMessageContainerConstants)

local BUBBLE_PADDING = ChatMessageContainerConstants.BUBBLE_PADDING
local TEXT_BUBBLE_X_PADDING = ChatMessageContainerConstants.TEXT_BUBBLE_X_PADDING
local TEXT_BUBBLE_X_WIDE_ADDITIONAL_PADDING = ChatMessageContainerConstants.TEXT_BUBBLE_X_WIDE_ADDITIONAL_PADDING
local byMessageType = {
	[EnumMessageTypes.PlainText] = {
		component = PlainText,
		name = "PlainText",
		paddingOffset = 0,
	},
	[EnumMessageTypes.Link] = {
		component = AssetCard,
		name = "AssetCard",
		paddingOffset = 0,
	},
}

local v = {
	component = HiddenMessage,
	name = "Hidden",
	paddingOffset = 0,
}
local function getMessageComponent(p) -- 3 equivalent calls inferred from this helper
	if p and p.visibility == MessageModel.VisibilityTypes.Hidden then
		return v
	end
	return byMessageType[p.messageType]
end

local useTokens = require(parent.Foundation).Hooks.useTokens

local ChatMessageDeprecated = Roact.PureComponent:extend("ChatMessage")

ChatMessageDeprecated.defaultProps = {
	additionalProps = {
		shareLink = nil,
		placeId = nil,
		universeId = nil,
		senderUserId = nil,
		onDetailsOpened = function() end,
		openGameDetailsPage = function() end,
	},
	conversationId = nil,
	BackgroundColor3 = nil,
	content = "",
	debugElement = nil,
	displayName = nil,
	failed = false,
	filteredForReceivers = false,
	isIncoming = false,
	isNewSender = false,
	isSending = false,
	isUnfiltered = false,
	isLastMessageInMessageGroup = false,
	isLastIncomingChatMessage = false,
	messageType = nil,
	moderated = false,
	parentWidth = 0,
	senderUserId = nil,
	sent = nil,
	showDateTime = false,
	thumbnail = nil,
	Transparency = nil,
	wideMode = false,
	viewProfileOnAvatarPressed = true,
	closeKeyboard = function() end,
	inputBoxRef = nil,
	repliesTo = nil,
	translatedText = nil,
	autotranslationOriginalTextFontSize = 16,

	messageDefaultNoticeText = "PLACEHOLDER Not everyone in this chat can see your message.",
	messageModeratedNoticeText = "PLACEHOLDER Your message was moderated and not sent.",
	messageHiddenNoticeText = "PLACEHOLDER This message is not available",
	unknownUserText = "PLACEHOLDER unknown user",
}

function ChatMessageDeprecated:init()
	function self.getModeratedText(content)
		return getModeratedMaskText(self.props.messageId or content)
	end

	function self.messageMaxWidth(wideMode: boolean, parentWidth: number)
		local v = (TEXT_BUBBLE_X_PADDING + BUBBLE_PADDING) * 2

		if wideMode then
			v += TEXT_BUBBLE_X_WIDE_ADDITIONAL_PADDING
		end

		return parentWidth - v
	end

	if FFlagAppChatEnableAutotranslation then
		self.getBubbleMaxWidth = memoize(function(x, p, p2, p3, p4)
			if p4 then
				local textSize = GetTextSize(
					p,
					self.props.autotranslationOriginalTextFontSize,
					p3,
					Vector2.new(x, 10000)
				)
				local textSize2 = GetTextSize(p4, p2, p3, Vector2.new(x, 10000))
				return math.max(textSize.X, textSize2.X) + BUBBLE_PADDING * 2
			end
			local textSize = GetTextSize(p, p2, p3, Vector2.new(x, 10000))
			return textSize.X + BUBBLE_PADDING * 2
		end)
	else
		self.getBubbleMaxWidth = memoize(function(x, p, p2, p3)
			local textSize = GetTextSize(p, p2, p3, Vector2.new(x, 10000))
			return textSize.X + BUBBLE_PADDING * 2
		end)
	end
end

function ChatMessageDeprecated:render()
	local messageComponent = getMessageComponent(self.props) -- inferred equivalent call
	local messageMaxWidth = self.messageMaxWidth(self.props.wideMode, self.props.parentWidth)

	if not messageComponent then
		Logger:warning("ChatMessage doesn't support messageType: {}", self.props.messageType)
		return nil
	end

	local content = self.props.content
	content = pruneConsecutiveNewLines(content)

	local text = self.props.moderated and self.getModeratedText(content) or content

	local content2 = self.props.repliesTo and self.props.repliesTo.messageType and self.props.repliesTo.content

	if FFlagAppChatSkipUnsupportedReplyQuote and content2 and not getMessageComponent(self.props.repliesTo) then -- inferred equivalent call
		content2 = false
	end

	return withStyle(function(p)
		local body = p.Font.Body
		local textSize = p.Font.BaseSize * body.RelativeSize

		local bodySmall = p.Font.BodySmall
		local textSize2 = p.Font.BaseSize * bodySmall.RelativeSize

		return Roact.createElement(
			ChatMessageContainer,
			Cryo.Dictionary.join(self.props, {
				messageMaxWidth = messageMaxWidth,
				messageTypePaddingOffset = messageComponent.paddingOffset,
				messageId = self.props.messageId,
				isPending = self.props.isSending or self.props.moderated or self.props.failed,
				visibility = self.props.visibility,

				renderMessage = function(options, data)
					local createElement = React.createElement

					local joined = Cryo.Dictionary.join({
						AutomaticSize = Enum.AutomaticSize.XY,
						BackgroundTransparency = 1,

						Selectable = if FFlagAppChatConsoleFocusFixes then false else nil,
					}, options or {})
					local children = {}
					children.UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						HorizontalAlignment = if self.props.isIncoming
							then Enum.HorizontalAlignment.Left
							else Enum.HorizontalAlignment.Right,
						Padding = UDim.new(0, 10),
					})
					if content2 then
						children.repliesTo = Roact.createElement(getMessageComponent(self.props.repliesTo).component, { -- inferred equivalent call
							additionalProps = self.props.additionalProps,
							font = p.Tokens.Typography.BodyLarge.Font,
							hasTail = false,
							innerPadding = BUBBLE_PADDING,
							isIncoming = self.props.isIncoming,
							isPending = false,
							isUnfiltered = self.props.isUnfiltered,
							isRepliedTo = true,
							isLastMessageInMessageGroup = self.props.isLastMessageInMessageGroup,
							maxWidth = messageMaxWidth,
							messageDefaultNoticeText = self.props.messageDefaultNoticeText,
							messageModeratedNoticeText = self.props.messageModeratedNoticeText,
							parentWidth = self.props.parentWidth,
							text = self.props.repliesTo.content,
							textSize = textSize2,
							wideMode = self.props.wideMode,
							[Roact.Change.AbsoluteSize] = self.messageSizeChanged,
							LayoutOrder = 1,
						})
					else
						children.repliesTo = nil
					end

					children.mainMessage = React.createElement("Frame", {
						AutomaticSize = Enum.AutomaticSize.XY,
						BackgroundTransparency = 1,
						[React.Change.AbsoluteSize] = self.messageSizeChanged,
						LayoutOrder = 2,
						ref = if data then data.ref else nil,
					}, {
						UIListLayout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Left,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = UDim.new(0, p.Tokens.Size.Size_100),
						}),
						Icons = if data then data.Icons else nil,
						[messageComponent.name] = Roact.createElement(messageComponent.component, {
							additionalProps = self.props.additionalProps,
							font = p.Tokens.Typography.BodyLarge.Font,
							hasTail = self.props.isNewSender,
							innerPadding = BUBBLE_PADDING,
							isIncoming = self.props.isIncoming,
							isPending = self.props.isSending or self.props.moderated or self.props.failed,
							isUnfiltered = self.props.isUnfiltered,
							isLastMessageInMessageGroup = self.props.isLastMessageInMessageGroup,
							isLastIncomingChatMessage = self.props.isLastIncomingChatMessage,
							isPressed = if data then data.isPressed else nil,
							bubbleRef = if data then data.bubbleRef else nil,
							maxWidth = if FFlagAppChatEnableAutotranslation
								then self.getBubbleMaxWidth(
									messageMaxWidth,
									text,
									textSize,
									p.Tokens.Typography.BodyLarge.Font,
									self.props.translatedText
								)
								else self.getBubbleMaxWidth(
									messageMaxWidth,
									text,
									textSize,
									p.Tokens.Typography.BodyLarge.Font
								),
							messageDefaultNoticeText = self.props.messageDefaultNoticeText,
							messageModeratedNoticeText = self.props.messageModeratedNoticeText,
							parentWidth = self.props.parentWidth,
							text = text,
							textSize = textSize,
							wideMode = self.props.wideMode,
							[Roact.Change.AbsoluteSize] = self.messageSizeChanged,
							LayoutOrder = if self.props.isIncoming then 1 else 2,
							translatedText =
								if FFlagAppChatEnableAutotranslation then self.props.translatedText else nil,
						}),
					})

					return createElement("ImageButton", joined, children)
				end,
			})
		)
	end)
end

if FFlagAppChatEnableAutotranslation then
	return function(p)
		local tokens = useTokens()
		return React.createElement(
			ChatMessageDeprecated,
			Cryo.Dictionary.union(p, {
				autotranslationOriginalTextFontSize = tokens.Typography.BodySmall.FontSize,
			})
		)
	end
end
return ChatMessageDeprecated