local GetDrawerVisibleStore = require(script.Parent.Parent.Stores.GetDrawerVisibleStore)

local function useDrawerVisible()
	local drawerVisibleStore = GetDrawerVisibleStore(false)
	return drawerVisibleStore.useDrawerVisible()
end

return useDrawerVisible