-- 3 of 3 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local MapModule = script.Parent
local Collections = MapModule.Parent
local Packages = Collections.Parent

local Map = require(MapModule.Map)
local instanceOf = require(Packages.InstanceOf)
local arrayReduce = require(Collections.Array.reduce)
local ES7Types = require(Packages.ES7Types)

local function coerceToTable(mapLike)
	if not instanceOf(mapLike, Map) then
		return mapLike
	end

	return arrayReduce(mapLike:entries(), function(tbl, entry)
		tbl[entry[1]] = entry[2]
		return tbl
	end, {})
end

return coerceToTable