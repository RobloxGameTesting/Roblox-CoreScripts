local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")

local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local DataHydration = require(parent.DataHydration)
local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local SduiCoreSystem = require(parent.SduiCoreSystem)
local useGetOnlineFriends = require(parent.FriendsHydrationReact).useGetOnlineFriends

local FFlagSduiSocialDataMigrateOffLegacyPresence = require(parent.SharedFlags).FFlagSduiSocialDataMigrateOffLegacyPresence

local function useOnlineFriendsInGameByUniverseId()
	local getOnlineFriends = useGetOnlineFriends()

	return React.useMemo(function()
		local result = {}
		local getOnlineFriends2 = getOnlineFriends or {}
		for _, getOnlineFriend in getOnlineFriends2 do
			local presence = getOnlineFriend.presence
			if
				presence
				and presence.userPresenceType == PresenceType.InGame
				and presence.universeId
				and presence.universeId ~= ""
			then
				local v = result[presence.universeId] or {}
				v[getOnlineFriend.id] = getOnlineFriend.id
				result[presence.universeId] = v
			end
		end
		return result
	end, { getOnlineFriends })
end

local function useFriendsInGame()
	local result = useSelector(function(p)
		return p.LocalUserId
	end)

	local result2 = useSelector(function(p)
		return p.InGameUsersByGame
	end)

	return React.useMemo(function()
		local result3 = {}
		for k, v in result2 do
			local dict = {}
			for k2, _ in v do
				if k2 ~= tostring(result) then
					dict[k2] = k2
				end
			end
			if next(dict) then
				result3[tostring(k)] = dict
			end
		end
		return result3
	end, { result, result2 })
end

local function useSduiSocialData()
	local getInGameFriendsByGame, fn = React.useMemo(function()
		return Signals.createSignal({})
	end, {})

	local v
	if FFlagSduiSocialDataMigrateOffLegacyPresence then
		v = useOnlineFriendsInGameByUniverseId()
	else
		v = useFriendsInGame()
	end

	fn(v)

	return React.useMemo(function()
		return { getInGameFriendsByGame = getInGameFriendsByGame }
	end, { getInGameFriendsByGame })
end

return useSduiSocialData