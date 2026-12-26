local parent = script.Parent.Parent.Parent.Parent
local parent2 = script.Parent.Parent

local AnalyticsTypes = require(parent2.AnalyticsTypes)
local getDeepValue = require(parent.Utils.getDeepValue)

return function(p)
	local keyPath = p.keyPath
	return function(p)
		return function(p2)
			return getDeepValue(p, string.format("%s.bySessionKey.%s", keyPath, p2))
		end
	end
end