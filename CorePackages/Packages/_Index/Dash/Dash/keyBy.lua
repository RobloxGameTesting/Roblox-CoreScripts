local parent = script.Parent
local collect = require(parent.collect)

local function keyBy(p, callback)
	return collect(p, function(p, dict)
		local v = if typeof(callback) == "function" then callback(dict, p) else dict[callback]

		return v, dict
	end)
end
return keyBy