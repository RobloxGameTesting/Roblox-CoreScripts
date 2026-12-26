local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)

local function createReplyingToStore()
	local signal, fn = Signals.createSignal(nil)

	local function setReplyingTo(replyingTo: string)
		fn(replyingTo)
	end

	local function clear()
		fn(nil)
	end

	return {
		getMessageId = signal,
		setReplyingTo = setReplyingTo,
		clear = clear,
	}
end

return createReplyingToStore