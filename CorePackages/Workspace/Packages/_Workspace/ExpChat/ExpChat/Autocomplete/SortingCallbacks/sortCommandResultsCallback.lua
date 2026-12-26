local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local List = require(parent.llama).List

return function(p)
	return List.sort(p)
end