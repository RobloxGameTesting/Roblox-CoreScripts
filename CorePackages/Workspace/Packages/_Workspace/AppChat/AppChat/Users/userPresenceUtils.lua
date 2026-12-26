local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DataHydration = require(parent.DataHydration)
local RoduxPresence = require(AppChat.Http.RoduxPresence)
local PresenceType = RoduxPresence.Enums.PresenceType
local component_assetscircle_25 = require(parent.UIBlox).App.ImageSet.Images["component_assets/circle_25"]

local presenceType = DataHydration.Presence.PresenceEnums.PresenceType

local userPresenceText = {
	[PresenceType.Offline] = "Common.Presence.Label.Offline",
	[PresenceType.Online] = "Common.Presence.Label.Online",
	[PresenceType.InGame] = "",
	[PresenceType.InStudio] = "",
}

local userPresenceImage = {
	[PresenceType.Offline] = "",
	[PresenceType.Online] = component_assetscircle_25,
	[PresenceType.InGame] = component_assetscircle_25,
	[PresenceType.InStudio] = component_assetscircle_25,
}

local storePresenceText = {
	Offline = "Common.Presence.Label.Offline",
	Online = "Common.Presence.Label.Online",
	InGame = "",
	InStudio = "",
}

local storePresenceImage = {
	Offline = "",
	Online = component_assetscircle_25,
	InGame = component_assetscircle_25,
	InStudio = component_assetscircle_25,
}

local function getUserPresenceTextFromStore(p) -- 1 equivalent call inferred from this helper
	local userPresenceType = p.userPresenceType
	local lastLocation = p.lastLocation

	if userPresenceType == presenceType.Offline then
		return storePresenceText[presenceType.Offline]
	elseif userPresenceType == presenceType.Online then
		return storePresenceText[presenceType.Online]
	elseif userPresenceType == presenceType.InGame or userPresenceType == presenceType.InStudio then
		if lastLocation and lastLocation ~= "" then
			return tostring(lastLocation)
		end
		return storePresenceText[presenceType.Online]
	end

	return ""
end

local function getUserDisplayPresenceFromStoreData(p, flag: boolean?)
	if not p then
		return { text = "" }
	end

	if flag then
		return {
			text = storePresenceText[presenceType.Online],
			image = storePresenceImage[presenceType.Online],
		}
	end
	return {
		text = getUserPresenceTextFromStore(p), -- inferred equivalent call
		image = storePresenceImage[p.userPresenceType],
	}
end

return {
	getUserDisplayPresence = getUserDisplayPresenceFromStoreData,
	getUserPresenceText = getUserPresenceTextFromStore,
	userPresenceImage = userPresenceImage,
	userPresenceText = userPresenceText,
	storePresenceImage = storePresenceImage,
	storePresenceText = storePresenceText,
}