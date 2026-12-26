local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)

local Sizing = require(script.Parent.Parent.Sizing)
local HeaderItem = require(script.Parent.HeaderItem)
local MessageListClock = require(script.Parent.MessageListClock)
local MessageListView = require(script.Parent.MessageListView)
local MessageRenderedContext = require(script.Parent.MessageRenderedContext)
local ObservingUserContext = require(script.Parent.ObservingUserContext)
local TranslationSettingContext = require(script.Parent.TranslationSettingContext)
local InlineAvatarsContext = require(script.Parent.InlineAvatarsContext)
local Display = require(script.Parent.Display)
local FFlagExpChatMessageListFinishIntervals = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListFinishIntervals)
local FFlagExpChatMessageListInlineMetrics = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListInlineMetrics)
local FFlagExpChatMessageListTranslationAndRephrase = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListTranslationAndRephrase)
local useMessageListViewModel = require(script.Parent.useMessageListViewModel)

local function MessageListContent(props)
	local messageListViewModel = useMessageListViewModel(props)
	local observingUserId = if props.observingUserId ~= "" then props.observingUserId else nil

	local mode
	if FFlagExpChatMessageListInlineMetrics then
		mode = Display.getMode(props.display, props.displayMode)
	else
		mode = props.displayMode
	end

	local sizing = React.createElement(Sizing.Context.Provider, {
		value = messageListViewModel.sizing,
	}, {
		Clock = React.createElement(MessageListClock, { enabled = mode == "discussion" }, {
			Header = React.createElement(HeaderItem.Context.Provider, { value = props.header }, {
				Frame = React.createElement(Foundation.View, { Size = UDim2.fromScale(1, 1) }, {
					ResponsiveContainer = React.createElement(Responsive.ResponsiveContainerFrame),
					MessageListView = if messageListViewModel.isMeasured
						then (if FFlagExpChatMessageListFinishIntervals then React.createElement(
							MessageRenderedContext.Provider,
							{ value = props.onMessageRendered },
							{
								List = React.createElement(MessageListView, {
									listProps = messageListViewModel.listProps,
								}),
							}
						) else React.createElement(MessageListView, {
							listProps = messageListViewModel.listProps,
						}))
						else nil,
				}),
			}),
		}),
	})

	return React.createElement(ObservingUserContext.Context.Provider, { value = observingUserId }, {
		Content = if FFlagExpChatMessageListTranslationAndRephrase
			then React.createElement(TranslationSettingContext.Context.Provider, {
				value = props.isTranslationSettingEnabled == true,
			}, { Sizing = sizing })
			else sizing,
	})
end

local function MessageList(props)
	local content = React.createElement(MessageListContent, props)
	if FFlagExpChatMessageListInlineMetrics then
		content = React.createElement(
			InlineAvatarsContext.Provider,
			{
				value = Display.shouldShowInlineAvatars(props.display),
			},
			{ Content = content }
		)
	end
	return React.createElement(Responsive.ResponsiveProvider, nil, { Content = content })
end

return React.memo(MessageList)