local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local types = require(AppChat.types)

local DataHydration = require(parent.DataHydration)
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId

local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType

local dict = {
	InGame = "Active",
	Online = "Active",
	InStudio = "Active",
	Offline = "None",
}

local dict2 = {
	InGame = "ingameStatusLabel",
	Online = "onlinePresenceText",
	InStudio = "studioStatusLabel",
	Offline = "offlinePresenceText",
}

local options = {
	offlinePresenceText = "Common.Presence.Label.Offline",
	onlinePresenceText = "Common.Presence.Label.Online",
	studioStatusLabel = "Common.Presence.Label.RobloxStudio",
	ingameStatusLabel = "Common.Presence.Label.InExperience",
}

local function useFoundationPresence(p: string)
	local localization = useLocalization(options)

	local presenceText, setPresenceText = React.useBinding(localization.offlinePresenceText)
	local presence, setPresence = React.useState("None")

	local getPresenceByUserId = useGetPresenceByUserId(p)

	React.useEffect(function()
		local offlinePresenceText = localization.offlinePresenceText
		local v = PresenceType.Offline

		if getPresenceByUserId then
			v = getPresenceByUserId.userPresenceType
			local lastLocation = getPresenceByUserId.lastLocation

			offlinePresenceText = localization[dict2[v]]
			if v == PresenceType.InGame and lastLocation and lastLocation ~= "" then
				offlinePresenceText = lastLocation
			end
		end

		setPresence(dict[v] or "None")
		setPresenceText(offlinePresenceText)
	end, { getPresenceByUserId, localization })

	return React.useMemo(function()
		return {
			presence = presence,
			presenceText = presenceText,
		}
	end, { presence, presenceText })
end

return useFoundationPresence