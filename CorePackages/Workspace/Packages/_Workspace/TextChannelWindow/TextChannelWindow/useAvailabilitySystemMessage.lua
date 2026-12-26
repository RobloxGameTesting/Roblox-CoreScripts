local parent = script.Parent.Parent

local React = require(parent.React)
local useRobloxSystemMessage = require(script.Parent.useRobloxSystemMessage)
local ChatAvailabilityContext = require(script.Parent.ChatAvailabilityContext)

local function useAvailabilitySystemMessage(p, p2)
	local robloxSystemMessage = useRobloxSystemMessage()

	React.useEffect(function()
		if p.messageKey then
			robloxSystemMessage.displayRobloxSystemMessage(p.messageKey, p.messageFallback or "")
		end
		return robloxSystemMessage.clearAvailabilityMessage
	end, { robloxSystemMessage, p.messageKey, p.messageFallback, p2 })
end

return useAvailabilitySystemMessage