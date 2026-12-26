local FormFactor = require(script.Parent.FormFactor)
local SetFormFactor = require(script.Parent.SetFormFactor)

return function(p, p2)
	p = p or FormFactor.UNKNOWN

	if p2.type == SetFormFactor.name then
		return p2.formFactor
	end

	return p
end