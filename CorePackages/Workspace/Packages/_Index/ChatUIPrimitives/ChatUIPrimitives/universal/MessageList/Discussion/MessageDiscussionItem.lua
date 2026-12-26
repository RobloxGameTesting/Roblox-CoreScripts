local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local createNextOrder = require(parent.ReactUtils).createNextOrder

local groupMessages = require(script.Parent.Parent.groupMessages)

local Sizing = require(script.Parent.Parent.Parent.Sizing)
local MessageAvatar = require(script.Parent.Parent.Parent.Adornments.MessageAvatar)
local DiscussionTopLine = require(script.Parent.DiscussionTopLine)
local useMessageDiscussionViewModel = require(script.Parent.useMessageDiscussionViewModel)
local withMessageContent = require(script.Parent.Parent.Parent.ContentKinds.withMessageContent)
local PlainTextContentModel = require(script.Parent.Parent.Parent.ContentKinds.PlainText.PlainTextContentModel)
local PlainTextInline = require(script.Parent.Parent.Parent.ContentKinds.PlainText.PlainTextInline)
local EmojiContentModel = require(script.Parent.Parent.Parent.ContentKinds.Emoji.EmojiContentModel)
local EmojiInline = require(script.Parent.Parent.Parent.ContentKinds.Emoji.EmojiInline)

local byKind = {
	plainText = withMessageContent(PlainTextInline, PlainTextContentModel.getDetail),
	emoji = withMessageContent(EmojiInline, EmojiContentModel.getDetail),
}

local function MessageDiscussionItem(props)
	local messageDiscussionViewModel = useMessageDiscussionViewModel(props.itemSignal)
	local discussion = Sizing.useSizing().discussion
	local nextOrder = createNextOrder()
	local nextOrder2 = createNextOrder()

	local children = {}
	if messageDiscussionViewModel.showIdentity then
		children.TopLine = React.createElement(DiscussionTopLine, {
			getIdentity = messageDiscussionViewModel.getIdentity,
			getSentAtUnixMilliseconds = messageDiscussionViewModel.getSentAtUnixMilliseconds,
			tag = discussion.topLineTag,
			nameTag = discussion.nameTag,
			timestampTag = discussion.timestampTag,
			LayoutOrder = nextOrder2(),
			testId = "discussion-top-line",
		})
	end
	for k, content in messageDiscussionViewModel.contents do
		local entry = byKind[content.kind]
		if entry then
			children["content" .. k] = React.createElement(entry, {
				getContent = content.getContent,
				getMessageId = messageDiscussionViewModel.getMessageId,
				LayoutOrder = nextOrder2(),
			})
		end
	end

	return React.createElement(Foundation.View, {
		tag = if messageDiscussionViewModel.showIdentity then discussion.headRowTag else discussion.continuationRowTag,
		testId = "message-discussion-row",
	}, {
		Avatar = React.createElement(MessageAvatar, {
			getIdentity = messageDiscussionViewModel.getIdentity,
			visible = messageDiscussionViewModel.showIdentity,
			sizeTag = discussion.avatarTag,
			gutterTag = discussion.gutterTag,
			LayoutOrder = nextOrder(),
			testId = "discussion-avatar",
		}),
		Column = React.createElement(Foundation.View, {
			tag = discussion.columnTag,
			LayoutOrder = nextOrder(),
		}, children),
	})
end

return MessageDiscussionItem