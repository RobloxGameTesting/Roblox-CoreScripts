local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Cryo = require(parent.Cryo)

return function(kind: string, callback)
	return function(...)
		local v = { type = kind }
		local result = callback(...)
		local union = Cryo.Dictionary.union(result, v)
		return union
	end
end