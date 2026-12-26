local GetDrawerVisibleStore = require(script.Parent.Parent.Stores.GetDrawerVisibleStore)

local function useDrawerShouldMount()
	local drawerVisibleStore = GetDrawerVisibleStore(false)
	return drawerVisibleStore.useDrawerShouldMount()
end

return useDrawerShouldMount