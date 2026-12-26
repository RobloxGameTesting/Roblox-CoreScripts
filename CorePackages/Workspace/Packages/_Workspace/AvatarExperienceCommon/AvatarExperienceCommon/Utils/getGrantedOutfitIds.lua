local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local OutfitTypes = require(AvatarExperienceCommon.Enums.OutfitTypes)
local CategoryTypes = require(AvatarExperienceCommon.Types.CategoryTypes.CategoryTypes)
local Constants = require(AvatarExperienceCommon.Constants)

local NON_EDITABLE_MAKEUP_GRANT_KEY = Constants.NON_EDITABLE_MAKEUP_GRANT_KEY

local function getGrantedOutfitIds(p, p2, flag: boolean?)
	if not p then
		return {}
	end

	local keys
	if p2 == OutfitTypes.Avatar then
		keys = if flag == nil
			then { OutfitTypes.EditableAvatar, OutfitTypes.Avatar }
			elseif flag then { OutfitTypes.EditableAvatar }
			else { OutfitTypes.Avatar }
	elseif p2 == OutfitTypes.Makeup then
		keys = if flag == nil
			then { OutfitTypes.Makeup, NON_EDITABLE_MAKEUP_GRANT_KEY }
			elseif flag then { OutfitTypes.Makeup }
			else { NON_EDITABLE_MAKEUP_GRANT_KEY }
	else
		keys = { p2 }
	end

	local texts = {}
	local set = {}
	for _, key in keys do
		local grantedOutfit = p.grantedOutfitsByType[key]
		if grantedOutfit then
			for _, v in grantedOutfit do
				local text = tostring(v)
				if not set[text] then
					set[text] = true
					table.insert(texts, text)
				end
			end
		end
	end
	return texts
end

return getGrantedOutfitIds