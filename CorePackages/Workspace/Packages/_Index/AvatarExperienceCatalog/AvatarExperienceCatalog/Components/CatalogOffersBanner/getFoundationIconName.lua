local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Foundation = require(parent.Foundation)

local IconName = Foundation.Enums.IconName

local function getFoundationIconName(key: string?)
	if key then
		local entry = IconName[key]
		if entry then
			return entry
		end
	end
	return nil
end

return getFoundationIconName