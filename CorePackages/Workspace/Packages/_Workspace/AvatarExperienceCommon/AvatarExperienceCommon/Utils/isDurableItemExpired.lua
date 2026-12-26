local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXRemoveExpiredItemsFromInventory = AvatarExperienceFlags.FFlagAXRemoveExpiredItemsFromInventory

local function isDurableItemExpired(p: string): boolean
	if not FFlagAXRemoveExpiredItemsFromInventory then
		return false
	end

	local dateTime = DateTime.fromIsoDate(p)
	if not dateTime then
		return false
	end

	local now = DateTime.now()
	return now.UnixTimestamp >= dateTime.UnixTimestamp
end

return isDurableItemExpired