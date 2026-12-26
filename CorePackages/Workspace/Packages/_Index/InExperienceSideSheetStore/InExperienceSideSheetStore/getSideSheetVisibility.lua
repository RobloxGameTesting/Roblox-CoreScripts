local InExperienceSideSheetStore = script:FindFirstAncestor("InExperienceSideSheetStore")
local parent = InExperienceSideSheetStore.Parent

local Signals = require(parent.Signals)
local GetDrawerVisibleStore = require(parent.Drawer.GetDrawerVisibleStore)

return function(p)
	local drawerVisibleStore = GetDrawerVisibleStore(p)
	return drawerVisibleStore.getDrawerVisible(p)
end