local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local DataHydration = require(parent.DataHydration)
local FFlagFriendsChatFacePileGroupPresence = require(FriendsChat.Flags.FFlagFriendsChatFacePileGroupPresence)

local UserPresence = Foundation.Enums.UserPresence
local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType

local presenceStore = DataHydration.Presence.PresenceStore.get()

local function toUserPresence(userPresenceType) -- 1 equivalent call inferred from this helper
	if userPresenceType == PresenceType.InGame then
		return UserPresence.InExperience
	end

	if userPresenceType == PresenceType.InStudio or userPresenceType == PresenceType.Online then
		return UserPresence.Active
	end
	return UserPresence.None
end

local function aggregateGroupPresence(items, p)
	local flag = false
	local flag2 = false

	for _, item in items do
		local data = presenceStore.GetPresenceByUserId(tostring(item)).data(p)
		if data then
			local userPresenceType = data.userPresenceType
			if userPresenceType == PresenceType.InGame or userPresenceType == PresenceType.InStudio then
				flag = true
			elseif userPresenceType == PresenceType.Online then
				flag2 = true
			end
		end
	end

	if flag then
		return UserPresence.InExperience
	elseif flag2 then
		return UserPresence.Active
	end
	return UserPresence.None
end

local function useFacePilePresence(list)
	local item = list[1]

	local v = FFlagFriendsChatFacePileGroupPresence and #list >= 2

	local text = if v then table.concat(list, ",") elseif item ~= nil then tostring(item) else ""

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if v then
				return aggregateGroupPresence(list, p)
			end
			if item == nil then
				return UserPresence.None
			end
			local data = presenceStore.GetPresenceByUserId(tostring(item)).data(p)
			return toUserPresence(if data then data.userPresenceType else nil) -- inferred equivalent call
		end)
	end, { text })

	return (SignalsReact.useSignalState(computed))
end

return useFacePilePresence