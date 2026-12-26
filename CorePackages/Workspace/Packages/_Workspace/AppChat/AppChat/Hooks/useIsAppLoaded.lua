local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useSignalState = require(parent.SignalsReact).useSignalState
local GetAppLoadedStore = require(AppChat.Stores.GetAppLoadedStore)

return function()
	return useSignalState(GetAppLoadedStore(false).getAppLoaded)
end