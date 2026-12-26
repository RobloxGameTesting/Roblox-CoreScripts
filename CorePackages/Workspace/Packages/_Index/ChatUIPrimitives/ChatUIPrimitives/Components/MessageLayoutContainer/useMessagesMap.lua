local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local function useMessagesMap(callback, callback2)
	return React.useMemo(function()
		return Signals.createComputed(function(p)
			local result = callback(p)
			local result2 = {}
			for _, v in result do
				local key = if callback2 then callback2(v) else v.messageId
				result2[key] = v
			end
			return result2
		end)
	end, { callback, callback2 })
end

return useMessagesMap