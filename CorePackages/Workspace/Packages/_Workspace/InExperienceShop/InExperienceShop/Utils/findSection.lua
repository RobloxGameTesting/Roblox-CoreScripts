local InExperienceShop = script:FindFirstAncestor("InExperienceShop")

local Types = require(InExperienceShop.Types)

local function findSection(items, id: string)
	for _, item in items do
		if item.id == id then
			return item
		end
	end
	return nil
end

return findSection