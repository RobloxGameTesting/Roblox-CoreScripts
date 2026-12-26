local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local useFinishChatWindowMessageRenderIntervals = require(ChatUIPrimitives.Hooks.useFinishChatWindowMessageRenderIntervals)
local MessageRenderedContext = require(script.Parent.MessageRenderedContext)
local groupMessages = require(script.Parent.groupMessages)

local function FinishMessageRenderIntervals(p)
	local itemSignal = p.itemSignal
	local messageRendered = React.useContext(MessageRenderedContext)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return itemSignal(p).id
		end)
	end, { itemSignal })
	local signalState = SignalsReact.useSignalState(computed)
	local callback = React.useCallback(function()
		return signalState
	end, { signalState })
	local finishChatWindowMessageRenderIntervals = useFinishChatWindowMessageRenderIntervals(callback)
	React.useEffect(function()
		if messageRendered ~= nil then
			messageRendered(signalState)
		else
			finishChatWindowMessageRenderIntervals()
		end
	end, { finishChatWindowMessageRenderIntervals, messageRendered, signalState })
	return nil
end

return FinishMessageRenderIntervals