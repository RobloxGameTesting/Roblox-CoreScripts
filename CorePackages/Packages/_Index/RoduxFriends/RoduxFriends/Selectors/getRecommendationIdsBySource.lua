local Package = script.Parent.Parent
local parent = Package.Parent

local getDeepValue = require(Package.getDeepValue)
local roduxFriendsTypes = require(Package.roduxFriendsTypes)
local LuauPolyfill = require(parent.LuauPolyfill)
local Object = LuauPolyfill.Object

return function(p)
	local keyPath = p.keyPath
	return function(p)
		return function(value: string)
			local deepValue = getDeepValue(
				p,
				string.format(
					"%s.recommendations.bySource.%s",
					keyPath,
					value or ""
				)
			) or {}

			return Object.keys(deepValue)
		end
	end
end