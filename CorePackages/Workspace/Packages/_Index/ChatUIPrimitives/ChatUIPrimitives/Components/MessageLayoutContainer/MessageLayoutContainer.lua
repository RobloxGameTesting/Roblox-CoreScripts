local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Foundation = require(parent.Foundation)
local useMessagePool = require(script.Parent.useMessagePool)
local useMessagesMap = require(script.Parent.useMessagesMap)
local BottomLockedScrollView = require(script.Parent.BottomLockedScrollView)
local TextLineEntry = require(script.Parent.TextLineEntry)
local BubbleEntry = require(script.Parent.BubbleEntry)
local Types = require(ChatUIPrimitives.Types)
local FFlagExpChatLatestUsernameWithoutRender = require(ChatUIPrimitives.Flags.FFlagExpChatLatestUsernameWithoutRender)
local FFlagExpChatTCWMessageRowsSubscription = require(ChatUIPrimitives.Flags.FFlagExpChatTCWMessageRowsSubscription)

local function createSlotElementFactory(
	entry,
	getMessagesMap,
	fontFace,
	selectableRows: boolean?,
	selectionCursor,
	isTranslationSettingEnabled: boolean?,
	getLatestMessageId,
	reportLatestUsername
) -- 1 equivalent call inferred from this helper
	return function(p)
		return React.createElement(entry, {
			getMessageId = p.getMessageId,
			getLayoutOrder = p.getLayoutOrder,
			getMessagesMap = getMessagesMap,
			fontFace = fontFace,
			selectableRows = selectableRows,
			selectionCursor = selectionCursor,
			isTranslationSettingEnabled = isTranslationSettingEnabled,
			getLatestMessageId = getLatestMessageId,
			reportLatestUsername = reportLatestUsername,
		})
	end
end

local signal = Signals.createSignal({})

local udims = {
	left = UDim.new(0, 8),
	right = UDim.new(0, 8),
}

local function MessageRows(props)
	local signalState = SignalsReact.useSignalState(props.getChildComponents)

	local clone = React.useMemo(function()
		local clone = table.clone(signalState)
		clone["$layout"] = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 2),
		})
		return clone
	end, { signalState })

	return React.createElement(React.Fragment, nil, clone)
end

local function MessageLayoutContainer(props)
	local messagesSignal = props.messagesSignal or signal

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local result = messagesSignal(p)
			local messageIds = {}
			for _, v in result do
				messageIds[#messageIds + 1] = v.messageId
			end
			return messageIds
		end)
	end, { messagesSignal })

	local computed2 = React.useMemo(function()
		if not props.selectableRows then
			return nil
		end
		return Signals.createComputed(function(p)
			local result = computed(p)
			return result[#result]
		end)
	end, { computed, props.selectableRows })

	if FFlagExpChatLatestUsernameWithoutRender then
		local onLatestUsernameChanged = props.onLatestUsernameChanged
		React.useEffect(function()
			if computed2 == nil or onLatestUsernameChanged == nil then
				return nil
			end
			return Signals.createEffect(function(p)
				if computed2(p) == nil then
					onLatestUsernameChanged(nil)
				end
			end)
		end, { computed2, onLatestUsernameChanged })
	end

	local messagesMap = useMessagesMap(messagesSignal)

	local entry = if props.layoutStyle == "bubble" then BubbleEntry else TextLineEntry

	local slotElementFactory = React.useMemo(
		function()
			return createSlotElementFactory( -- inferred equivalent call
				entry, messagesMap, props.fontFace, props.selectableRows, props.selectionCursor,
				props.isTranslationSettingEnabled, computed2, props.onLatestUsernameChanged
			)
		end,
		{
			entry,
			messagesMap,
			props.fontFace or false,
			props.selectableRows or false,
			props.selectionCursor or false,
			props.isTranslationSettingEnabled or false,
			computed2,
			props.onLatestUsernameChanged or false,
		}
	)

	local getChildComponents = useMessagePool({
		messageIdsSignal = computed,
		createSlotElement = slotElementFactory,
	})

	if FFlagExpChatTCWMessageRowsSubscription then
		local children = React.useMemo(function()
			return {
				rows = React.createElement(MessageRows, { getChildComponents = getChildComponents }),
			}
		end, { getChildComponents })

		return React.createElement(Foundation.View, {
			tag = "fill padding-y-xsmall",
			Size = props.Size or UDim2.fromScale(1, 1),
		}, {
			scrollView = React.createElement(BottomLockedScrollView, {
				Size = UDim2.fromScale(1, 1),
				contentPadding = props.contentPadding or udims,
				children = children,
				onScroll = props.onScroll,
				selectableRows = props.selectableRows,
			}),
		})
	end

	local signalState = SignalsReact.useSignalState(getChildComponents)

	local clone = React.useMemo(function()
		local clone = table.clone(signalState)
		clone["$layout"] = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 2),
		})
		return clone
	end, { signalState })

	return React.createElement(Foundation.View, {
		tag = "fill padding-y-xsmall",
		Size = props.Size or UDim2.fromScale(1, 1),
	}, {
		scrollView = React.createElement(BottomLockedScrollView, {
			Size = UDim2.fromScale(1, 1),
			contentPadding = props.contentPadding or udims,
			children = clone,
			onScroll = props.onScroll,
			selectableRows = props.selectableRows,
		}),
	})
end

return React.memo(MessageLayoutContainer)