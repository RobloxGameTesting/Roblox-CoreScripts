local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local DataHydration = require(parent.DataHydration)
local UserList = require(parent.UserList)
local userModel = require(parent.UserLib).Models.UserModel

local escapeRichText = require(GameInvite.utils.escapeRichText)

local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType

local function getContextText(p, p2)
	local lastLocation = p.lastLocation
	if p.presence == userModel.PresenceType.IN_STUDIO then
		return p2.inStudio
	elseif p.presence == userModel.PresenceType.IN_GAME and lastLocation ~= nil and lastLocation ~= "" then
		return escapeRichText(lastLocation)
	end
	return nil
end

local function getContextTextForPresence(p, kind: string?, p2)
	if p == PresenceType.InStudio then
		return p2.inStudio
	elseif p == PresenceType.InGame and kind ~= nil and kind ~= "" then
		return escapeRichText(kind)
	elseif p == PresenceType.Online then
		return p2.online
	end
	return nil
end

local function getLivePresenceType(p)
	if p.userPresenceType == PresenceType.InGame and p.universeId == "" then
		return PresenceType.Online
	end
	return p.userPresenceType
end

return {
	getContextText = getContextText,
	getContextTextForPresence = getContextTextForPresence,
	getLivePresenceType = getLivePresenceType,
}