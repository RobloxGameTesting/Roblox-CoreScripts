local Package = script.Parent.Parent
local getDeepValue = require(Package.getDeepValue)

local RoduxAliasesTypes = require(Package.RoduxAliasesTypes)

return function(p)
	local keyPath = p.keyPath
	return function(p, key)
		local deepValue = getDeepValue(p, keyPath .. ".byUserId")
		return deepValue[key]
	end
end