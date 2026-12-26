local FriendsCommon = script:FindFirstAncestor("FriendsCommon")
local parent = FriendsCommon.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)

local presenceStore = DataHydration.Presence.PresenceStore.get()

local v = { skipFetch = true }

local function useGetPresenceByUserId(p: string?, userId)
	local text = if p then tostring(p) else ""

	local presence = React.useMemo(function()
		local v2 = if text == "" then v else userId
		return presenceStore.GetPresenceByUserId(text, v2)
	end, { text, userId })
	local forceFetch = userId ~= nil and userId.forceFetch == true
	React.useEffect(function()
		if text ~= "" and forceFetch then
			presenceStore.RefreshPresenceByUserId(text)
		end
	end, { text, forceFetch })

	local signalState = SignalsReact.useSignalState(presence.data)
	local signalState2 = SignalsReact.useSignalState(presence.status)

	return signalState, signalState2
end

return useGetPresenceByUserId