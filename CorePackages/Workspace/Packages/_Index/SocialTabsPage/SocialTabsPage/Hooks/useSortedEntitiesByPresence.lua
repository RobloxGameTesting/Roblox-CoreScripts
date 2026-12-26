local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)
local presenceStore = DataHydration.Presence.PresenceStore.get()
local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType

local dict = {
	[PresenceType.InGame] = 3,
	[PresenceType.Online] = 2,
	[PresenceType.InStudio] = 1,
	[PresenceType.Offline] = 0,
}

local function getStorePresenceWeight(key: string) -- 1 equivalent call inferred from this helper
	return dict[key] or 0
end

local function usersOrderEqual(list, list2): boolean
	if list == list2 then
		return true
	end
	if not list or not list2 or #list ~= #list2 then
		return false
	end
	for k, item in list do
		if item.id ~= list2[k].id then
			return false
		end
	end
	return true
end

local function useSortedUsersByPresence(users)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if #users == 0 then
				return users
			end

			local list = {}
			for originalIndex, user in users do
				local presence = presenceStore.GetPresenceByUserId(tostring(user.id))
				local data = presence.data(p)
				local v = if data then data.userPresenceType else PresenceType.Offline
				table.insert(list, {
					user = user,
					weight = getStorePresenceWeight(v), -- inferred equivalent call
					originalIndex = originalIndex,
				})
			end

			table.sort(list, function(a, b): boolean
				if a.weight ~= b.weight then
					return a.weight > b.weight
				end
				return a.originalIndex < b.originalIndex
			end)

			local users2 = {}
			for _, item in list do
				table.insert(users2, item.user)
			end
			return users2
		end, usersOrderEqual)
	end, { users })

	return SignalsReact.useSignalState(computed)
end

return useSortedUsersByPresence