local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(headerDisplayName: string?, headerDisplayNameShort: string?)
	return {
		headerDisplayName = headerDisplayName,
		headerDisplayNameShort = headerDisplayNameShort,
	}
end)