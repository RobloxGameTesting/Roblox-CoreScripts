local RoduxPresence = script:FindFirstAncestor("RoduxPresence")
local getDeepValue = require(RoduxPresence.getDeepValue)

return function(p)
	local keyPath = p.keyPath
	return function(p, key)
		local deepValue = getDeepValue(p, keyPath .. ".byUserId")
		return deepValue[key]
	end
end