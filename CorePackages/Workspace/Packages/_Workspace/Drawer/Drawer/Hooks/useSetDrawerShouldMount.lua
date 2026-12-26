local GetDrawerVisibleStore = require(script.Parent.Parent.Stores.GetDrawerVisibleStore)

local function useSetDrawerShouldMount()
	local drawerVisibleStore = GetDrawerVisibleStore(false)
	return drawerVisibleStore.setDrawerShouldMount
end

return useSetDrawerShouldMount