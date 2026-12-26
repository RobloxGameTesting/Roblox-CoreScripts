local FormFactor = script:FindFirstAncestor("FormFactor")
local parent = FormFactor.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(formFactor)
	return { formFactor = formFactor }
end)