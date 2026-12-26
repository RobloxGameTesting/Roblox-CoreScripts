local Types = require(script.Parent.Types)
local builders = require(script.Parent.builders)

local function createMomentScene(p, p2)
	local fn = (p2 or builders)[p.type]
	if fn == nil then
		error(`createMomentScene: unknown scene type '{p.type}'`)
	end
	return fn(p.args)
end

return createMomentScene