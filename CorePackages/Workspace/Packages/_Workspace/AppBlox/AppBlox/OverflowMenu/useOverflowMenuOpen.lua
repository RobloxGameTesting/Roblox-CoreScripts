local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local SignalsReact = require(parent.SignalsReact)

local useSignalState = SignalsReact.useSignalState
local getOverflowMenuSignalStore = require(AppBlox.OverflowMenu.getOverflowMenuSignalStore)

local function useOverflowMenuOpen(p: string): boolean
	local overflowMenuSignalStore = getOverflowMenuSignalStore()
	local getActiveMenuKey = overflowMenuSignalStore.getActiveMenuKey
	local signalState = useSignalState(getActiveMenuKey)
	return signalState == p
end

return useOverflowMenuOpen