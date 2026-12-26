local parent = script.Parent.Parent
local parent2 = parent.Parent

local roduxFriendsTypes = require(parent.roduxFriendsTypes)
local selectRecommendationsForUserId = require(script.Parent.selectRecommendationsForUserId)
local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object
local Array = LuauPolyfill.Array

local function fn(a, b)
	local rank = a.rank or 0
	local rank2 = b.rank or 0
	return rank - rank2
end

return function(p)
	return function(p2)
		return function(p3: string, p4)
			local items = selectRecommendationsForUserId(p)(p2)(p3, p4)

			return Array.map(
				Array.sort(Object.values(items), fn),
				function(p)
					return p.id
				end
			)
		end
	end
end