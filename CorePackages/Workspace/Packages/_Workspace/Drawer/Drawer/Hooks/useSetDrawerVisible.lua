local GetDrawerVisibleStore = require(script.Parent.Parent.Stores.GetDrawerVisibleStore)

local function useSetDrawerVisible()
	local drawerVisibleStore = GetDrawerVisibleStore(false)
	return drawerVisibleStore.setDrawerVisible
end

return useSetDrawerVisible