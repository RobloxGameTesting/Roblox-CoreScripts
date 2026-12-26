local GetDrawerVisibleStore = require(script.Parent.Parent.Stores.GetDrawerVisibleStore)

local function useDrawerAnimating()
	local drawerVisibleStore = GetDrawerVisibleStore(false)
	return drawerVisibleStore.useDrawerAnimating()
end

return useDrawerAnimating