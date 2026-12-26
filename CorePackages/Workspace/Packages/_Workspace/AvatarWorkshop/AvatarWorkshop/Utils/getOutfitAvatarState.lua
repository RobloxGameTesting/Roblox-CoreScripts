local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarInventory = require(parent.DataHydration.AvatarInventory)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local createAvatarStateFromOutfitDetail = require(AvatarWorkshop.Utils.createAvatarStateFromOutfitDetail)

local dict = {}

local function getOutfitAvatarState(key: string, outfitDetail)
	local entry = dict[key]
	if entry and entry.outfitDetail == outfitDetail then
		return entry.avatarState
	end
	local avatarStateFromOutfitDetail = table.freeze(createAvatarStateFromOutfitDetail(outfitDetail))
	dict[key] = { outfitDetail = outfitDetail, avatarState = avatarStateFromOutfitDetail }
	return avatarStateFromOutfitDetail
end

return getOutfitAvatarState