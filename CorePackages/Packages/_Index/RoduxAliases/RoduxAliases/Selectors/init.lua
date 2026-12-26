local parent = script.Parent
local RoduxAliasesTypes = require(parent.RoduxAliasesTypes)

return function(p)
	return {
		getAliasByUserId = require(script.getAliasByUserId)(p),
	}
end