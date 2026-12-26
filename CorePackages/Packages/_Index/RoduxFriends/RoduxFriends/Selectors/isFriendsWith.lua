local parent = script.Parent.Parent
local roduxFriendsParent = script:FindFirstAncestor("RoduxFriends").Parent
local llama = require(roduxFriendsParent.llama)

local getDeepValue = require(parent.getDeepValue)

return function(p)
	local keyPath = p.keyPath
	return function(p, key, p2): boolean
		local deepValue = getDeepValue(p, keyPath .. ".byUserId")
		if deepValue[key] ~= nil and llama.List.find(deepValue[key], p2) then
			return true
		end

		return false
	end
end