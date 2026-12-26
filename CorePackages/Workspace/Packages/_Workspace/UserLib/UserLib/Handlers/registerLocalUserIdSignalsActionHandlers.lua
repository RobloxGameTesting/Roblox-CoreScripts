local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local ActionHandlers = require(parent.SignalsMiddleware).ActionHandlers
local SetLocalUserId = require(UserLib.Actions.SetLocalUserId)
local ClearUserSpecificData = require(UserLib.Actions.ClearUserSpecificData)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local function handleSetLocalUserId(p): boolean
	LocalUserIdStore.setCurrentUserId(p.userId)
	return false
end

local function handleClearUserSpecificData(_): boolean
	LocalUserIdStore.reset()
	return false
end

return function(name)
	ActionHandlers.register(name, SetLocalUserId.name, handleSetLocalUserId)
	ActionHandlers.register(name, ClearUserSpecificData.name, handleClearUserSpecificData)
end