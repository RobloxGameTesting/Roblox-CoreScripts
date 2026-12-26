local Package = script.Parent.Parent

local getDeepValue = require(Package.getDeepValue)
local roduxFriendsTypes = require(Package.roduxFriendsTypes)
local filterByKeys = require(script.Parent.filterByKeys)

return function(p)
	local keyPath = p.keyPath
	return function(p)
		return function(value: string, p2)
			local deepValue = getDeepValue(
				p,
				string.format("%s.recommendations.byUserId.%s", keyPath, value or "")
			) or {}

			return if p2 then filterByKeys(p2, deepValue) else deepValue
		end
	end
end