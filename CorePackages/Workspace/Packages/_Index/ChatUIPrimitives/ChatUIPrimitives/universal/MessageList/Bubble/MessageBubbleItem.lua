local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local createNextOrder = require(parent.ReactUtils).createNextOrder

local groupMessages = require(script.Parent.Parent.groupMessages)

local FFlagExpChatMessageAvatarAdornment = require(ChatUIPrimitives.Flags.FFlagExpChatMessageAvatarAdornment)
local MessageAvatar = require(script.Parent.Parent.Parent.Adornments.MessageAvatar)
local BubbleAvatar = require(script.Parent.BubbleAvatar)
local Sizing = require(script.Parent.Parent.Parent.Sizing)
local BubbleStyleContext = require(script.Parent.BubbleStyleContext)
local BubbleUsername = require(script.Parent.BubbleUsername)
local BubbleView = require(script.Parent.BubbleView)
local ReplyQuote = require(script.Parent.Parent.Reply.ReplyQuote)
local getBubbleTone = require(script.Parent.getBubbleTone)
local useMessageBubbleViewModel = require(script.Parent.useMessageBubbleViewModel)
local useFinishMessageRenderIntervals = require(script.Parent.Parent.useFinishMessageRenderIntervals)
local FinishMessageRenderIntervals = require(script.Parent.Parent.FinishMessageRenderIntervals)
local MessageRenderedContext = require(script.Parent.Parent.MessageRenderedContext)
local FFlagExpChatMessageListScrollParity = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListScrollParity)
local FFlagExpChatMessageListFinishIntervals = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListFinishIntervals)
local withMessageContent = require(script.Parent.Parent.Parent.ContentKinds.withMessageContent)
local PlainTextContentModel = require(script.Parent.Parent.Parent.ContentKinds.PlainText.PlainTextContentModel)
local PlainTextBubble = require(script.Parent.Parent.Parent.ContentKinds.PlainText.PlainTextBubble)
local PresetContentModel = require(script.Parent.Parent.Parent.ContentKinds.Preset.PresetContentModel)
local PresetBubble = require(script.Parent.Parent.Parent.ContentKinds.Preset.PresetBubble)
local EmojiContentModel = require(script.Parent.Parent.Parent.ContentKinds.Emoji.EmojiContentModel)
local EmojiBubble = require(script.Parent.Parent.Parent.ContentKinds.Emoji.EmojiBubble)

local byKind = {
	plainText = withMessageContent(PlainTextBubble, PlainTextContentModel.getDetail),
	preset = withMessageContent(PresetBubble, PresetContentModel.getDetail),
	emoji = withMessageContent(EmojiBubble, EmojiContentModel.getDetail),
}

local function MessageBubbleItem(props)
	local messageBubbleViewModel = useMessageBubbleViewModel(props.itemSignal)

	local messageRendered
	if FFlagExpChatMessageListFinishIntervals then
		messageRendered = React.useContext(MessageRenderedContext)
	end

	if FFlagExpChatMessageListScrollParity and not FFlagExpChatMessageListFinishIntervals then
		useFinishMessageRenderIntervals(props.itemSignal)
	end
	local tokens = Foundation.Hooks.useTokens()
	local sizing = Sizing.useSizing()
	local isCompact = sizing.density == "compact"
	local nextOrder = createNextOrder()
	local isSending = messageBubbleViewModel.deliveryState == "sending"
	local result = React.useMemo(function()
		local bubbleTone = getBubbleTone(messageBubbleViewModel.isObservingUser, tokens, isSending)
		return {
			backgroundStyle = bubbleTone.backgroundStyle,
			style = { textStyle = bubbleTone.textStyle },
		}
	end, { messageBubbleViewModel.isObservingUser, tokens, isSending })

	local children = {}

	for layoutOrder, content in messageBubbleViewModel.contents do
		local entry = byKind[content.kind]
		if entry then
			children["content" .. layoutOrder] = React.createElement(entry, {
				getContent = content.getContent,
				getMessageId = messageBubbleViewModel.getMessageId,
				LayoutOrder = layoutOrder,
			})
		end
	end

	local isRight = messageBubbleViewModel.alignment == "right"
	local isFirst = messageBubbleViewModel.groupPosition.isFirst
	local nextOrder2 = createNextOrder()
	local children2 = {}
	if messageBubbleViewModel.replyText ~= nil then
		children2.Reply = React.createElement(ReplyQuote.Bubble, {
			text = messageBubbleViewModel.replyText,
			label = messageBubbleViewModel.replyLabel,
			isObservingUser = messageBubbleViewModel.isObservingUser,
			LayoutOrder = nextOrder2(),
		})
	end
	if messageBubbleViewModel.showUsername then
		children2.Username = React.createElement(BubbleUsername, {
			getIdentity = messageBubbleViewModel.getIdentity,
			LayoutOrder = nextOrder2(),
			testId = "bubble-username",
		})
	end
	children2.Bubble = React.createElement(BubbleView, {
		backgroundStyle = result.backgroundStyle,
		cornerRadii = messageBubbleViewModel.cornerRadii,
		LayoutOrder = nextOrder2(),
		testId = "message-bubble",
	}, children)

	local children3 = {}
	if not messageBubbleViewModel.isObservingUser then
		if FFlagExpChatMessageAvatarAdornment then
			children3.Avatar = React.createElement(MessageAvatar, {
				getIdentity = messageBubbleViewModel.getIdentity,
				visible = messageBubbleViewModel.showAvatar,
				sizeTag = sizing.avatar.tag,
				LayoutOrder = nextOrder(),
				testId = "bubble-avatar",
			})
		else
			children3.Avatar = React.createElement(BubbleAvatar, {
				getIdentity = messageBubbleViewModel.getIdentity,
				visible = messageBubbleViewModel.showAvatar,
				LayoutOrder = nextOrder(),
				testId = "bubble-avatar",
			})
		end
	end
	children3.Stack = React.createElement(Foundation.View, {
		tag = {
			["col align-x-right gap-xxsmall auto-xy"] = isRight,
			["col align-x-left gap-xxsmall auto-xy"] = not isRight,
		},
		LayoutOrder = nextOrder(),
	}, children2)

	return React.createElement(BubbleStyleContext.Context.Provider, { value = result.style }, {
		Row = React.createElement(Foundation.View, {
			tag = {
				["size-full-0 auto-y"] = true,
				["col align-x-right"] = isRight,
				["row align-x-left align-y-bottom"] = not isRight,
				["gap-xsmall"] = not isRight and not isCompact,
				["gap-xxsmall"] = not isRight and isCompact,
				["padding-top-small"] = isFirst,
				["padding-top-xxsmall"] = not isFirst,
			},
			testId = "message-bubble-row",
		}, children3),
		Finish = if FFlagExpChatMessageListFinishIntervals and (FFlagExpChatMessageListScrollParity or messageRendered ~= nil)
			then React.createElement(FinishMessageRenderIntervals, { itemSignal = props.itemSignal })
			else nil,
	})
end

return MessageBubbleItem