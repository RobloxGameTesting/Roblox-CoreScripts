local parent = script.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)

return Rodux.makeActionCreator(script.Name, function(count)
	assert(type(count) == "number", "Request count must be a number")

	return {
		payload = { count = count },
	}
end)