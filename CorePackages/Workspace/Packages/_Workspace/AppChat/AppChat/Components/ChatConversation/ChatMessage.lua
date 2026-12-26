local AppChat = script:FindFirstAncestor("AppChat")
local FFlagAppChatRefactorChatMessage = require(AppChat.Flags.FFlagAppChatRefactorChatMessage)
if not FFlagAppChatRefactorChatMessage then
	return require(script.Parent.ChatMessageDeprecated)
end

local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local GetTextSize = require(parent.Style).GetTextSize
local PlainText = require(script.Parent.PlainText)

local AssetCard = require(script.Parent.AssetCard)
local HiddenMessage = require(script.Parent.HiddenMessage)

local EnumMessageTypes = require(AppChat.Components.ChatConversation.EnumMessageTypes)

local ChatMessageContainer = require(script.Parent.ChatMessageContainer)
local Logger = require(script.Parent.Logger)

local pruneConsecutiveNewLines = require(AppChat.SocialLibraries).Utils.pruneConsecutiveNewLines
local getModeratedMaskText = require(AppChat.Utils.getModeratedMaskText)
local FFlagAppChatEnableAutotranslation = require(AppChat.Flags.FFlagAppChatEnableAutotranslation)
local FFlagAppChatSkipUnsupportedReplyQuote = require(AppChat.Flags.FFlagAppChatSkipUnsupportedReplyQuote)
local MessageModel = require(AppChat.Models.MessageModel)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Image = Foundation.Image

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

local v2 = {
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
	visibility = nil,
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

local function ChatMessage(p)
	local union = Cryo.Dictionary.union(v2, p)

	local function getModeratedText(content) -- 1 equivalent call inferred from this helper
		return getModeratedMaskText(union.messageId or content)
	end

	local function messageMaxWidth(wideMode: boolean, parentWidth: number) -- 1 equivalent call inferred from this helper
		local v = (TEXT_BUBBLE_X_PADDING + BUBBLE_PADDING) * 2

		if wideMode then
			v += TEXT_BUBBLE_X_WIDE_ADDITIONAL_PADDING
		end

		return parentWidth - v
	end

	local tokens = useTokens()

	local fn = if FFlagAppChatEnableAutotranslation
		then React.useCallback(
			function(x: number, p: string, p2: number, p3, p4: string?)
				if p4 then
					local textSize = GetTextSize(p, tokens.Typography.BodySmall.FontSize, p3, Vector2.new(x, 10000))

					local textSize2 = GetTextSize(p4, p2, p3, Vector2.new(x, 10000))
					return math.max(textSize.X, textSize2.X) + BUBBLE_PADDING * 2
				end
				local textSize = GetTextSize(p, p2, p3, Vector2.new(x, 10000))
				return textSize.X + BUBBLE_PADDING * 2
			end
		)
		else React.useCallback(
			function(x: number, p: string, p2: number, p3, _: string?)
				local textSize = GetTextSize(p, p2, p3, Vector2.new(x, 10000))
				return textSize.X + BUBBLE_PADDING * 2
			end
		)
	local messageComponent = getMessageComponent(union) -- inferred equivalent call
	local result = React.useMemo(function()
		return messageMaxWidth(union.wideMode, union.parentWidth) -- inferred equivalent call
	end, { messageMaxWidth, union.wideMode, union.parentWidth })

	local content = union.content
	content = pruneConsecutiveNewLines(content)

	local text = union.moderated and getModeratedText(content) or content -- inferred equivalent call

	local content2 = union.repliesTo and union.repliesTo.messageType and union.repliesTo.content
	if FFlagAppChatSkipUnsupportedReplyQuote and content2 and not getMessageComponent(union.repliesTo) then -- inferred equivalent call
		content2 = false
	end

	local bodyLarge = tokens.Typography.BodyLarge
	local fontSize = bodyLarge.FontSize

	local bodySmall = tokens.Typography.BodySmall
	local bodySmallFontSize = bodySmall.FontSize

	if not messageComponent then
		Logger:warning("ChatMessage doesn't support messageType: {}", union.messageType)
		return React.createElement(View, {})
	end

	return React.createElement(
		ChatMessageContainer,
		Cryo.Dictionary.union(union, {
			messageMaxWidth = result,
			messageTypePaddingOffset = messageComponent.paddingOffset,
			messageId = union.messageId,
			isPending = union.isSending or union.moderated or union.failed,
			visibility = union.visibility,

			renderMessage = function(options, data)
				return React.createElement(
					Image,
					Cryo.Dictionary.union({
						tag = {
							["auto-xy gui-object-defaults col align-y-center"] = true,
							["align-x-left"] = union.isIncoming,
							["align-x-right"] = not union.isIncoming,
						},
						layout = {
							FillDirection = Enum.FillDirection.Vertical,
							Padding = UDim.new(0, 10),
						},
					}, options or {}),
					{
						repliesTo = if content2
							then React.createElement(getMessageComponent(union.repliesTo).component, { -- inferred equivalent call
								additionalProps = union.additionalProps,
								font = bodyLarge.Font,
								hasTail = false,
								innerPadding = BUBBLE_PADDING,
								isIncoming = union.isIncoming,
								isPending = false,
								isUnfiltered = union.isUnfiltered,
								isRepliedTo = true,
								isLastMessageInMessageGroup = union.isLastMessageInMessageGroup,
								maxWidth = result,
								messageDefaultNoticeText = union.messageDefaultNoticeText,
								messageModeratedNoticeText = union.messageModeratedNoticeText,
								parentWidth = union.parentWidth,
								text = union.repliesTo.content,
								textSize = bodySmallFontSize,
								wideMode = union.wideMode,
								LayoutOrder = 1,
							})
							else nil,

						mainMessage = React.createElement(View, {
							tag = "row auto-xy align-y-center gap-xxsmall",
							LayoutOrder = 2,
							ref = if data then data.ref else nil,
						}, {
							Icons = if data then data.Icons else nil,
							[messageComponent.name] = React.createElement(messageComponent.component, {
								additionalProps = union.additionalProps,
								font = bodyLarge.Font,
								hasTail = union.isNewSender == true,
								innerPadding = BUBBLE_PADDING,
								isIncoming = union.isIncoming,
								isPending = union.isSending or union.moderated or union.failed,
								isUnfiltered = union.isUnfiltered,
								isLastMessageInMessageGroup = union.isLastMessageInMessageGroup,
								isLastIncomingChatMessage = union.isLastIncomingChatMessage,
								isPressed = if data then data.isPressed else nil,
								bubbleRef = if data then data.bubbleRef else nil,
								maxWidth = if FFlagAppChatEnableAutotranslation
									then fn(
										result,
										text,
										fontSize,
										bodyLarge.Font,
										union.translatedText
									)
									else fn(
										result,
										text,
										fontSize,
										bodyLarge.Font
									),
								messageDefaultNoticeText = union.messageDefaultNoticeText,
								messageModeratedNoticeText = union.messageModeratedNoticeText,
								parentWidth = union.parentWidth,
								text = text,
								textSize = fontSize,
								wideMode = union.wideMode,
								LayoutOrder = if union.isIncoming then 1 else 2,
								translatedText = if FFlagAppChatEnableAutotranslation then union.translatedText else nil,
							}),
						}),
					}
				)
			end,
		})
	)
end

return ChatMessage