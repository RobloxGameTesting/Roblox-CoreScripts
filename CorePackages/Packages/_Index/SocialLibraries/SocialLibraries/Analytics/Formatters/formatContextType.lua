local parent = script.Parent.Parent.Parent
local Enums = require(parent.Analytics.Enums)
local ContextTypes = Enums.ContextTypes

return function(p)
	if p == nil then
		return nil
	end

	local contextType = ContextTypes[p.rawValue()]

	return contextType.rawValue()
end