local GetDrawerVisibleStore = require(script.Parent.Parent.Stores.GetDrawerVisibleStore)

local function useSetDrawerAnimating()
	local drawerVisibleStore = GetDrawerVisibleStore(false)
	return drawerVisibleStore.setDrawerAnimating
end

return useSetDrawerAnimating