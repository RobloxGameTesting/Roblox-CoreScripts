local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local parent2 = parent.Parent

local React = dependencies.React
local UserList = require(parent2.UserList)

local EntityType = UserList.Enums.EntityType

local useGetPresenceByUserId = require(parent2.FriendsCommon).Hooks.useGetPresenceByUserId

local DataHydration = require(parent2.DataHydration)
local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType

local presenceStore = DataHydration.Presence.PresenceStore.get()

local v = { skipFetch = true }

local function useUserPresence(data)
	React.useEffect(function()
		if data.forceFetchUserPresence > 0 and data.entityType ~= EntityType.Contact then
			presenceStore.RefreshPresenceByUserId(tostring(data.userId))
		end
	end, { data.forceFetchUserPresence, data.userId, data.entityType })

	local getPresenceByUserId = useGetPresenceByUserId(tostring(data.userId), v)
	return getPresenceByUserId and getPresenceByUserId.userPresenceType or PresenceType.Offline
end

return useUserPresence