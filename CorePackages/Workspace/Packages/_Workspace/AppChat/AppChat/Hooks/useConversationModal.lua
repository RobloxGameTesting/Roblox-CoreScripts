local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local useSignalState = require(parent.SignalsReact).useSignalState

local function useConversationModal(callback, key: string?)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if not key then
				return nil
			end
			return callback(p)[key]
		end)
	end, { callback, key })

	useSignalState(computed)
	return computed(false)
end

return useConversationModal