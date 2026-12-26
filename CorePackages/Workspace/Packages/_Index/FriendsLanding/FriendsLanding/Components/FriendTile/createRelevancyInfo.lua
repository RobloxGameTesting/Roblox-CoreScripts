local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)
local UIBlox = dependencies.UIBlox
local isUserInGame = require(FriendsLanding.Friends.isUserInGame)
local getCorrectUserPresence = require(FriendsLanding.Friends.getCorrectUserPresence)
local NotLocalizedStrings = require(FriendsLanding.Enums.NotLocalizedStrings)
local Images = UIBlox.App.ImageSet.Images

local RoduxPresence = dependencies.RoduxPresence
local PresenceType = RoduxPresence.Enums.PresenceType

local udim = UDim2.fromOffset(12, 12)

return function(data, text: string, key: string?, _, p, _: number, flag: boolean?, p2, text2: string?, flag2: boolean?)
	local v = {}
	local correctUserPresence = getCorrectUserPresence(data)

	v.icon = key and Images[key] or nil

	if correctUserPresence == PresenceType.Online then
		if not flag2 then
			v.iconSize = udim
		end
		v.iconColor = p.OnlineStatus.Color
		v.iconTransparency = p.OnlineStatus.Transparency
	end

	if data.isDeleted then
		v.text = text2
	elseif isUserInGame(data) then
		v.text = data.lastLocation
	elseif data.userPresenceType == PresenceType.InStudio then
		if data.lastLocation and data.lastLocation ~= "" then
			v.text = data.lastLocation
		else
			v.text = flag and NotLocalizedStrings.StudioPresenceTextLuobu.rawValue()
				or NotLocalizedStrings.StudioPresenceTextGlobal.rawValue()
		end
	else
		v.text = text
	end

	if not flag2 and p2 then
		v.fontStyle = isUserInGame(data) and p2.CaptionHeader or p2.CaptionBody
	end

	return v
end