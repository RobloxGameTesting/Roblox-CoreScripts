local ProfileInsights = script:FindFirstAncestor("ProfileInsights")

local FriendRequestOriginSource = require(ProfileInsights.Enums).FriendRequestOriginSource

local function getFriendRequestOriginText(p: number?, data)
	if p == FriendRequestOriginSource.QrCode then
		return data.fromQrCode
	elseif p == FriendRequestOriginSource.PhoneContactImporter then
		return data.fromContacts
	elseif p == FriendRequestOriginSource.PlayerSearch then
		return data.fromSearch
	end
	return nil
end

return getFriendRequestOriginText