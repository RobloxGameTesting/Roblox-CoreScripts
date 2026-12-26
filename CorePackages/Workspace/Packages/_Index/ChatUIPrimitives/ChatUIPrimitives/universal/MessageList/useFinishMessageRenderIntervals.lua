local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local useFinishChatWindowMessageRenderIntervals = require(ChatUIPrimitives.Hooks.useFinishChatWindowMessageRenderIntervals)
local groupMessages = require(script.Parent.groupMessages)

local function useFinishMessageRenderIntervals(callback)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return callback(p).id
		end)
	end, { callback })
	local signalState = SignalsReact.useSignalState(computed)
	local callback2 = React.useCallback(function()
		return signalState
	end, { signalState })
	local finishChatWindowMessageRenderIntervals = useFinishChatWindowMessageRenderIntervals(callback2)
	React.useEffect(function()
		finishChatWindowMessageRenderIntervals()
	end, { finishChatWindowMessageRenderIntervals })
end

return useFinishMessageRenderIntervals