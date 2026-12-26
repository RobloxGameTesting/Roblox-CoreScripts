local Package = script.Parent.Parent
local parent = Package.Parent

local llama = require(parent.llama)
local roduxFriendsTypes = require(Package.roduxFriendsTypes)
local getDeepValue = require(Package.getDeepValue)

local function fn(a, b): boolean
	return a.rank < b.rank
end

return function(p)
	local keyPath = p.keyPath
	return function(a, b)
		local deepValue = getDeepValue(
			a,
			string.format("%s.recommendations.byUserId.%s", keyPath, b)
		) or {}

		return llama.List.sort(llama.Dictionary.values(deepValue), fn)
	end
end