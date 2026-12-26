local Package = script.Parent.Parent
local byUserId = require(Package.Reducers.Aliases.byUserId)

local RoduxAliasesTypes = require(Package.RoduxAliasesTypes)

local v = {}

return function(p)
	return function(p2, p3)
		local fn = byUserId(p)

		return {
			byUserId = fn((p2 or v).byUserId, p3),
		}
	end
end