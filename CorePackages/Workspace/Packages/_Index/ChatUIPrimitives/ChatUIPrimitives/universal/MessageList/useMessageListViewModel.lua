local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ViewRecycler = require(parent.ViewRecycler)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)

local Sizing = require(script.Parent.Parent.Sizing)
local Display = require(script.Parent.Display)
local BubbleItemFrame = require(script.Parent.Bubble.BubbleItemFrame)
local MessageBubbleItem = require(script.Parent.Bubble.MessageBubbleItem)
local DiscussionItemFrame = require(script.Parent.Discussion.DiscussionItemFrame)
local MessageDiscussionItem = require(script.Parent.Discussion.MessageDiscussionItem)
local InlineItemFrame = require(script.Parent.Inline.InlineItemFrame)
local MessageInlineItem = require(script.Parent.Inline.MessageInlineItem)
local SystemInlineItem = require(script.Parent.Inline.SystemInlineItem)
local HeaderItem = require(script.Parent.HeaderItem)
local SystemItem = require(script.Parent.SystemItem)
local TimestampItem = require(script.Parent.TimestampItem)
local groupMessages = require(script.Parent.groupMessages)
local isScrollInput = require(script.Parent.isScrollInput)
local MessageRenderedContext = require(script.Parent.MessageRenderedContext)
local projectMessageEnvelope = require(script.Parent.projectMessageEnvelope)
local useKeepEndOnResize = require(script.Parent.useKeepEndOnResize)
local useMessageListLayout = require(script.Parent.useMessageListLayout)
local usePropSignal = require(ChatUIPrimitives.Hooks.usePropSignal)
local FFlagExpChatMessageListScrollParity = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListScrollParity)
local FFlagExpChatMessageListInlineMetrics = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListInlineMetrics)
local FIntExpChatMessageListOverscanRows = require(ChatUIPrimitives.Flags.FIntExpChatMessageListOverscanRows)
local Types = require(script.Parent.Parent.Types)

local chatPreset = ViewRecycler.ChatPreset.create()
local v = { viewportFraction = 1 }

local function getRowKey(p)
	return p.id
end

local v2 = {
	readiness = ViewRecycler.RecyclableViewReadiness.ReadyOnCommit,
	hideWhilePending = true,
}

local function createItemView(a, b) -- 9 equivalent calls inferred from this helper
	return (ViewRecycler.createRecyclableView(function(p)
		return React.createElement(b, {}, {
			Item = React.createElement(a, { itemSignal = p.itemSignal }),
		})
	end, v2))
end

local function HeaderFrame(props)
	return React.createElement(React.Fragment, nil, props.children)
end

local item = {
	kind = "header",
	id = "$header",
}

local item2 = { kind = "endSpacer", id = "$endSpacer" }

local function EndSpacer()
	return React.createElement(Foundation.View, {
		tag = "size-full-200",
		testId = "message-list-end-spacer",
	})
end

local itemView = createItemView(HeaderItem.Component, HeaderFrame) -- inferred equivalent call

local recyclableView = ViewRecycler.createRecyclableView(EndSpacer, v2)
local byMode = {
	inline = {
		message = createItemView(MessageInlineItem, InlineItemFrame), -- inferred equivalent call
		timestamp = createItemView(TimestampItem, InlineItemFrame), -- inferred equivalent call
		system = createItemView( -- inferred equivalent call
			if FFlagExpChatMessageListInlineMetrics then SystemInlineItem else SystemItem,
			InlineItemFrame
		),

		header = itemView,
	},
	bubble = {
		message = createItemView(MessageBubbleItem, BubbleItemFrame), -- inferred equivalent call
		timestamp = createItemView(TimestampItem, BubbleItemFrame), -- inferred equivalent call
		system = createItemView(SystemItem, BubbleItemFrame), -- inferred equivalent call
		header = itemView,
		endSpacer = recyclableView,
	},
	discussion = {
		message = createItemView(MessageDiscussionItem, DiscussionItemFrame), -- inferred equivalent call
		system = createItemView(SystemItem, DiscussionItemFrame), -- inferred equivalent call
		header = itemView,
		endSpacer = recyclableView,
	},
}

local function useMessageListViewModel(data)
	local computed = React.useMemo(function()
		local byStableId = {}
		return Signals.createComputed(function(p)
			local byStableId2 = {}
			local result = {}
			for _, source in data.getMessageEnvelopes(p) do
				local entry = byStableId[source.stableId]
				local rendered
				if entry ~= nil and entry.source == source then
					rendered = entry.rendered
				else
					rendered = projectMessageEnvelope(source)
				end
				byStableId2[source.stableId] = {
					source = source,
					rendered = rendered,
				}
				table.insert(result, rendered)
			end
			byStableId = byStableId2
			return result
		end)
	end, { data.getMessageEnvelopes })
	local propSignal = usePropSignal(data.maxGroupSize)
	local propSignal2 = usePropSignal(data.maxGroupGapMs)
	local propSignal3 = usePropSignal(data.groupingEnabled)

	local mode = if FFlagExpChatMessageListInlineMetrics
		then Display.getMode(data.display, data.displayMode)
		else data.displayMode
	local shouldInsertTimestampRows = mode ~= "discussion"

	local computed2 = React.useMemo(
		function()
			local v = {}
			return Signals.createComputed(function(p)
				local result = computed(p)
				local result2 = propSignal3(p)

				local v3
				if result2 == false then
					v3 = groupMessages.ungroupedRows(result, v)
				else
					v3 = groupMessages.groupMessages(
						result,
						propSignal(p),
						propSignal2(p),
						v,
						{ shouldInsertTimestampRows = shouldInsertTimestampRows }
					)
				end

				v = v3
				return v3
			end)
		end,
		{ computed, propSignal, propSignal2, propSignal3, shouldInsertTimestampRows }
	)
	local signalState = SignalsReact.useSignalState(computed2)

	local itemType = React.useCallback(function(p)
		local v
		if mode == "inline" or mode == "bubble" or mode == "discussion" then
			v = byMode[mode]
		end

		if v == nil then
			error("Invalid display mode: " .. tostring(mode))
		end
		local entry = v[p.kind]
		if entry == nil then
			error("Invalid row kind: " .. p.kind)
		end
		return entry
	end, { mode })

	local measured = Sizing.useMeasured()
	local sizing = Sizing.useResolvedSizing(
		if measured then measured.density else "regular",
		if measured then measured.widthUnits else 1
	)

	local layout = useMessageListLayout(if mode == "discussion" then sizing.discussion.estimatedRowHeight else nil)
	local scrollBarThickness = sizing.list.scrollBarThickness
	local scrollBarInset = sizing.list.scrollBarInset
	local scrollBarColor = sizing.list.scrollBarColor

	local onUserScrollInput = data.onUserScrollInput
	local scrollingFrameProps = React.useMemo(function()
		local dict = {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = scrollBarThickness,
			VerticalScrollBarInset = scrollBarInset,
			ScrollBarImageColor3 = scrollBarColor,
		}
		if onUserScrollInput ~= nil then
			local onUserScrollInput2 = onUserScrollInput
			dict[React.Event.InputBegan] = function(_, p)
				if isScrollInput(p, false) then
					onUserScrollInput2()
				end
			end
			dict[React.Event.InputChanged] = function(_, p)
				if isScrollInput(p, true) then
					onUserScrollInput2()
				end
			end
		end
		return dict
	end, { scrollBarThickness, onUserScrollInput, scrollBarInset, scrollBarColor })

	local hasHeader = data.header ~= nil
	local isBubble = mode == "bubble" or mode == "discussion"
	local data2 = React.useMemo(function()
		local items = signalState
		if hasHeader or isBubble then
			items = table.clone(signalState)
		end
		if hasHeader then
			table.insert(items, 1, item)
		end
		if isBubble then
			table.insert(items, item2)
		end
		return {
			items = items,
			getItemKey = getRowKey,
		}
	end, { signalState, hasHeader, isBubble })

	local ref = React.useRef(nil)

	local state, scrollingFrameRef = React.useState(nil)
	local ref2 = React.useRef(data.initialScrollPosition)
	if FFlagExpChatMessageListScrollParity then
		useKeepEndOnResize(state, ref)
	end
	local onNearOldestMessage = data.onNearOldestMessage
	local onNearNewestMessage = data.onNearNewestMessage
	local clone = React.useMemo(function()
		local clone = table.clone(chatPreset)
		if ref2.current == "start" then
			clone.initialScrollAlignment = ViewRecycler.ScrollAlignment.Start
		end
		clone.listRef = ref
		clone.scrollingFrameRef = scrollingFrameRef
		clone.scrollingFrameProps = scrollingFrameProps
		clone.data = data2
		clone.layout = layout
		clone.axis = ViewRecycler.Axis.Y
		clone.itemType = itemType
		clone.overscan = FIntExpChatMessageListOverscanRows
		if onNearOldestMessage ~= nil then
			clone.onStartReached = onNearOldestMessage
			clone.startReachedThreshold = v
		end
		if onNearNewestMessage ~= nil then
			clone.onEndReached = onNearNewestMessage
			clone.endReachedThreshold = v
		end
		return clone
	end, { data2, layout, itemType, scrollingFrameProps, onNearOldestMessage, onNearNewestMessage })

	local ref3 = React.useRef(false)
	React.useEffect(function()
		local current = ref.current
		if ref3.current or current == nil then
			return
		end
		ref3.current = true
		if ref2.current ~= "start" then
			return
		end
		current.scrollToStart()
	end, { state })

	local onCanvasPositionChanged = data.onCanvasPositionChanged
	React.useEffect(function()
		if state == nil or onCanvasPositionChanged == nil then
			return nil
		end
		local state2 = state
		local onCanvasPositionChanged2 = onCanvasPositionChanged
		local function report() -- 1 equivalent call inferred from this helper
			onCanvasPositionChanged2(state2.CanvasPosition)
		end
		report() -- inferred equivalent call
		local canvasPositionChangedConnection = state2:GetPropertyChangedSignal("CanvasPosition"):Connect(report)
		return function()
			canvasPositionChangedConnection:Disconnect()
		end
	end, { state, onCanvasPositionChanged })

	return {
		sizing = sizing,
		isMeasured = measured ~= nil,
		listProps = clone,
	}
end

return useMessageListViewModel