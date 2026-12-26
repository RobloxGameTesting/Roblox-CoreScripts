local Package = script.Parent.Parent

local getDeepValue = require(Package.getDeepValue)
local roduxFriendsTypes = require(Package.roduxFriendsTypes)
local filterByKeys = require(script.Parent.filterByKeys)

return function(p)
	local keyPath = p.keyPath
	return function(p)
		return function(p2)
			local deepValue = getDeepValue(
				p,
				string.format("%s.friendshipStatus", keyPath)
			) or {}

			if not p2 then
				return deepValue
			end

			return filterByKeys(p2, deepValue)
		end
	end
end