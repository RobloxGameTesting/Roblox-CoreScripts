local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local MessageComposer = require(script.Parent.MessageComposer)
local Types = require(script.Parent.Parent.Types)
local PlainTextContentModel = require(script.Parent.Parent.ContentKinds.PlainText.PlainTextContentModel)
local PresetContentModel = require(script.Parent.Parent.ContentKinds.Preset.PresetContentModel)
local EmojiContentModel = require(script.Parent.Parent.ContentKinds.Emoji.EmojiContentModel)

local StorySupport = {}

StorySupport.noopDelivery = {
	sendMessageDraft = function(_) end,
}

function StorySupport.draftLabel(p): string
	local texts = {}
	for _, content in p.contents do
		local draft = PlainTextContentModel.getDraft(content)
		if draft then
			table.insert(texts, `plainText "{draft.text}"`)
		end
		local draft2 = PresetContentModel.getDraft(content)
		if draft2 then
			table.insert(texts, `preset "{draft2.presetId}" "{draft2.displayText}"`)
		end
		local draft3 = EmojiContentModel.getDraft(content)
		if draft3 then
			table.insert(texts, `emoji "{draft3.emojiId}" {draft3.unicode}`)
		end
	end
	if #texts == 0 then
		return "(no content)"
	end
	return table.concat(texts, ", ")
end

function StorySupport.useEventLog()
	local state, setState = React.useState({})
	local callback = React.useCallback(function(p: string)
		setState(function(p2)
			local clone = table.clone(p2)
			table.insert(clone, p)
			return clone
		end)
	end, {})
	return state, callback
end

function StorySupport.useDeliveryLog()
	local entries, callback = StorySupport.useEventLog()

	local sendMessageDraft = React.useCallback(function(p)
		callback(`sent: {StorySupport.draftLabel(p)}`)
	end, { callback })

	local messageDelivery = React.useMemo(function()
		return { sendMessageDraft = sendMessageDraft }
	end, { sendMessageDraft })

	return {
		messageDelivery = messageDelivery,
		entries = entries,
	}
end

function StorySupport.LogPanel(props)
	local children = {}
	local layoutOrder = 0
	local header = props.header or {}
	for k, text in header do
		layoutOrder += 1
		children[`header-{k}`] = React.createElement(Foundation.Text, {
			tag = "size-full-0 auto-y text-wrap text-align-x-left text-caption-medium",
			Text = text,
			LayoutOrder = layoutOrder,
		})
	end
	if #props.lines == 0 then
		layoutOrder += 1
		children.empty = React.createElement(Foundation.Text, {
			tag = "content-muted size-full-0 auto-y text-wrap text-align-x-left text-caption-medium",
			Text = props.emptyText,
			LayoutOrder = layoutOrder,
		})
	else
		for k, text in props.lines do
			layoutOrder += 1
			children[`line-{k}`] = React.createElement(Foundation.Text, {
				tag = "size-full-0 auto-y text-wrap text-align-x-left text-caption-medium",
				Text = text,
				LayoutOrder = layoutOrder,
			})
		end
	end

	return React.createElement(Foundation.View, {
		tag = "col gap-xsmall auto-y",
		Size = UDim2.fromOffset(300, 0),
		LayoutOrder = props.LayoutOrder,
	}, children)
end

function StorySupport.Layout(props)
	return React.createElement(
		Foundation.View,
		{ tag = "row gap-large auto-xy" },
		{
			composerColumn = React.createElement(Foundation.View, {
				tag = "col gap-medium auto-y",
				Size = UDim2.fromOffset(400, 0),
				LayoutOrder = 1,
			}, {
				toolbar = if props.toolbar
					then React.createElement(
						Foundation.View,
						{ tag = "size-full-0 auto-y", LayoutOrder = 1 },
						props.toolbar
					)
					else nil,

				composer = React.createElement(
					Foundation.View,
					{ tag = "size-full-0 auto-y", LayoutOrder = 2 },
					props.composer
				),
			}),
			panel = if props.panel
				then React.createElement(
					Foundation.View,
					{ tag = "auto-xy", LayoutOrder = 2 },
					props.panel
				)
				else nil,
		}
	)
end

return StorySupport