local parent = script.Parent
local class = require(parent.class)

local Symbol = class("Symbol", function(name: string)
	return { name = name }
end)

function Symbol.toString(p): string
	return ("Symbol(%s)"):format(p.name)
end

return Symbol