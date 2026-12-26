local parent = script.Parent.Parent
local parent2 = parent.Parent

local Rodux = require(parent2.Rodux)

return Rodux.makeActionCreator(script.Name, function(promptId: number)
	return { promptId = promptId }
end)