local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local createNextOrder = require(parent.ReactUtils).createNextOrder

local groupMessages = require(script.Parent.Parent.groupMessages)

local IdentityInline = require(script.Parent.Parent.Parent.Identity.IdentityInline)
local formatIdentityInlinePrefix = require(script.Parent.Parent.Parent.Identity.formatIdentityInlinePrefix)
local getBadgeTextStyle = require(script.Parent.Parent.Parent.Identity.getBadgeTextStyle)
local FFlagExpChatTextChannelWindowPlayerRoles = require(parent.SharedFlags).FFlagExpChatTextChannelWindowPlayerRoles
local InlineAvatarsContext = require(script.Parent.Parent.InlineAvatarsContext)
local MessageInlineItemMetrics = require(script.Parent.MessageInlineItemMetrics)
local Types = require(script.Parent.Parent.Parent.Types)
local ReplyQuote = require(script.Parent.Parent.Reply.ReplyQuote)
local FFlagExpChatMessageListInlineMetrics = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListInlineMetrics)
local useMessageInlineViewModel = require(script.Parent.useMessageInlineViewModel)
local useFinishMessageRenderIntervals = require(script.Parent.Parent.useFinishMessageRenderIntervals)
local FinishMessageRenderIntervals = require(script.Parent.Parent.FinishMessageRenderIntervals)
local MessageRenderedContext = require(script.Parent.Parent.MessageRenderedContext)
local FFlagExpChatMessageListScrollParity = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListScrollParity)
local FFlagExpChatMessageListFinishIntervals = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListFinishIntervals)
local withMessageContent = require(script.Parent.Parent.Parent.ContentKinds.withMessageContent)
local PlainTextContentModel = require(script.Parent.Parent.Parent.ContentKinds.PlainText.PlainTextContentModel)
local PlainTextInline = require(script.Parent.Parent.Parent.ContentKinds.PlainText.PlainTextInline)
local PresetContentModel = require(script.Parent.Parent.Parent.ContentKinds.Preset.PresetContentModel)
local PresetInline = require(script.Parent.Parent.Parent.ContentKinds.Preset.PresetInline)
local EmojiContentModel = require(script.Parent.Parent.Parent.ContentKinds.Emoji.EmojiContentModel)
local EmojiInline = require(script.Parent.Parent.Parent.ContentKinds.Emoji.EmojiInline)

local kindSet = {
	plainText = true,
	preset = true,
	emoji = true,
}

local byKind = {
	plainText = withMessageContent(PlainTextInline, PlainTextContentModel.getDetail),
	preset = withMessageContent(PresetInline, PresetContentModel.getDetail),
	emoji = withMessageContent(EmojiInline, EmojiContentModel.getDetail),
}

local function MessageInlineItem(props)
	local messageInlineViewModel = useMessageInlineViewModel(props.itemSignal)

	local messageRendered
	if FFlagExpChatMessageListFinishIntervals then
		messageRendered = React.useContext(MessageRenderedContext)
	end

	if FFlagExpChatMessageListScrollParity and not FFlagExpChatMessageListFinishIntervals then
		useFinishMessageRenderIntervals(props.itemSignal)
	end
	local nextOrder = createNextOrder()

	local showAvatar
	local v = false
	local yOffset = 0
	local result
	local image
	if FFlagExpChatMessageListInlineMetrics then
		local tokens = Foundation.Hooks.useTokens()
		local inlineAvatars = React.useContext(InlineAvatarsContext)
		showAvatar = inlineAvatars
		local content = messageInlineViewModel.contents[1]
		v = messageInlineViewModel.hasIdentity and content ~= nil and kindSet[content.kind] == true
		local v2 = v
		local size_500 = tokens.Size.Size_500

		local fontSizeDifference
		if content ~= nil and content.kind == "emoji" then
			fontSizeDifference = math.max(
				0,
				tokens.Typography.HeadingSmall.FontSize - tokens.Typography.BodyLarge.FontSize
			)
		else
			fontSizeDifference = 0
		end

		yOffset = (MessageInlineItemMetrics.MIN_HEIGHT - size_500) / 2 + fontSizeDifference
		local getIdentity = messageInlineViewModel.getIdentity

		local v3 = if FFlagExpChatTextChannelWindowPlayerRoles
			then React.useMemo(function()
				return {
					fontSize = tokens.Typography.CaptionMedium.FontSize,
					getTextColor = function(color: Color3)
						local color3 = getBadgeTextStyle(color, tokens).Color3
						return if color3 ~= nil then color3 else color
					end,
				}
			end, { tokens })
			else nil

		result = React.useMemo(function()
			if not v2 then
				return nil
			end

			local size_500_2 = if inlineAvatars then size_500 else nil
			return function(p)
				return formatIdentityInlinePrefix(getIdentity(p), size_500_2, v3)
			end
		end, { v2, inlineAvatars, size_500, getIdentity, v3 })
		local signalBinding = SignalsReact.useSignalBinding(getIdentity)
		image = React.useMemo(function()
			return signalBinding:map(function(value)
				return if value and value.avatarContent then value.avatarContent else ""
			end)
		end, { signalBinding })
	end

	local children = {}
	for layoutOrder, content in messageInlineViewModel.contents do
		local entry = byKind[content.kind]
		if entry then
			children["content" .. layoutOrder] = React.createElement(entry, {
				getContent = content.getContent,
				getMessageId = messageInlineViewModel.getMessageId,
				LayoutOrder = layoutOrder,
				getLeadingText = if layoutOrder == 1 then result else nil,
			})
		end
	end

	local children2 = {}
	if FFlagExpChatMessageListInlineMetrics and v then
		children2.Message = React.createElement(
			Foundation.View,
			{ tag = "col size-full-0 auto-y" },
			children
		)
		if showAvatar then
			children2.Avatar = React.createElement(Foundation.Image, {
				tag = "size-500-500 stroke-standard stroke-default radius-circle",
				testId = "identity-inline-avatar",
				Image = image,
				Position = UDim2.fromOffset(0, yOffset),
				ZIndex = 2,
			})
		end
	else
		if messageInlineViewModel.hasIdentity then
			children2.Identity = React.createElement(IdentityInline, {
				getIdentity = messageInlineViewModel.getIdentity,
				showAvatar = showAvatar,
				LayoutOrder = nextOrder(),
			})
		end
		children2.Message = React.createElement(Foundation.View, {
			tag = "col grow size-0 auto-y",
			LayoutOrder = nextOrder(),
		}, children)
	end

	return React.createElement(
		Foundation.View,
		{ tag = "col size-full-0 auto-y" },
		{
			Reply = if messageInlineViewModel.replyText ~= nil
				then React.createElement(ReplyQuote.Inline, {
					text = messageInlineViewModel.replyText,
					LayoutOrder = 1,
				})
				else nil,

			Row = React.createElement(Foundation.View, {
				tag = {
					["size-full-0 auto-y"] = true,
					["row align-x-left gap-xsmall"] = not (FFlagExpChatMessageListInlineMetrics and v),
				},
				LayoutOrder = 2,
			}, children2),
			Finish = if FFlagExpChatMessageListFinishIntervals and (FFlagExpChatMessageListScrollParity or messageRendered ~= nil)
				then React.createElement(FinishMessageRenderIntervals, { itemSignal = props.itemSignal })
				else nil,
		}
	)
end

return MessageInlineItem