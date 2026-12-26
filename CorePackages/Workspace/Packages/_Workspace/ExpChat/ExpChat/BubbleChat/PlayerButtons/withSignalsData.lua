local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local React = require(parent.React)

local GetVoiceStore = require(ExpChat.Stores.GetVoiceStore)
local createVoiceStore = require(ExpChat.Stores.GetVoiceStore.createVoiceStore)

local voiceStore = GetVoiceStore(false)

local signal = Signals.createSignal(nil)

local function withSignalsData(p)
	return function(p2)
		local userId = p2.userId
		local voiceState = if userId then voiceStore.getOrCreateVoiceState(userId) else nil

		local voiceState2 = useSignalState(voiceState or signal)

		local clone = table.clone(p2)
		clone.voiceState = voiceState2

		return React.createElement(p, clone)
	end
end

return withSignalsData