local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local RobloxAppEnums = require(parent.RobloxAppEnums)
local SduiFeedStoreTypes = require(ServerDrivenUi.DataStore.SduiFeedStoreTypes)
local createSduiFeedStore = require(ServerDrivenUi.DataStore.createSduiFeedStore)

local sduiFeedStores = {}

local function getSduiFeedStore(key: string)
	local sduiFeedStore = sduiFeedStores[key]
	if sduiFeedStore == nil then
		sduiFeedStores[key] = createSduiFeedStore()
		sduiFeedStore = sduiFeedStores[key]
	end
	return sduiFeedStore
end

return getSduiFeedStore