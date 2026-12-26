local Package = script.Parent.Parent

local React = require(Package.React)
local Signals = require(Package.Signals)
local ChatUIPrimitives = require(Package.ChatUIPrimitives)
local MessageList = require(Package.ChatUIPrimitives.MessageList)
local FFlagExpChatMessageListInlineMetrics = ChatUIPrimitives.Flags.FFlagExpChatMessageListInlineMetrics

local createProjector = require(script.Parent.toMessageEnvelopes).createProjector
local TextChannelWindowPerfTracker = ChatUIPrimitives.Telemetry.TextChannelWindowPerfTracker

local signal = Signals.createSignal({})

local function useMessageListViewModel(data)
	local messagesSignal = data.messagesSignal or signal
	local computed = React.useMemo(function()
		local projector = createProjector()
		return Signals.createComputed(function(p)
			return projector(messagesSignal(p))
		end)
	end, { messagesSignal })

	return {
		displayMode = "inline",
		getMessageEnvelopes = computed,
		groupingEnabled = false,
		onUserScrollInput = data.onScroll,
		onMessageRendered = TextChannelWindowPerfTracker.finishMessageIntervals,
		display =
			if FFlagExpChatMessageListInlineMetrics then { mode = "inline", showAvatars = data.showAvatars } else nil,
	}
end

return useMessageListViewModel