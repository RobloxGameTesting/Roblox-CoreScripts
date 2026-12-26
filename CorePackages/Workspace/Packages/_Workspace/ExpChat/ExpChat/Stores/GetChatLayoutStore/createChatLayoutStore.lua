local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

return function()
	local signal, setChatWindowWidth = createSignal(nil)

	return {
		getChatWindowWidth = signal,
		setChatWindowWidth = setChatWindowWidth,
	}
end