local CollectionService = game:GetService("CollectionService")
local Constants = require(script.Parent.Constants)

local function addTag(p, tag, p2)
	local current = p and p.current or nil
	if tag and current then
		if p2 then
			current:SetAttribute(Constants.ItemIndex, p2)
			if not CollectionService:HasTag(current, tag) then
				CollectionService:AddTag(current, tag)
			end
		else
			warn("addTag: impression instance not tagged, missing index")
		end
	end
end

local function removeTag(p, tag, flag)
	local current = p and p.current or nil
	if tag and current then
		if flag then
			current:SetAttribute(Constants.ItemIndex, nil)
		end
		CollectionService:RemoveTag(current, tag)
	end
end

return {
	AddTag = addTag,
	RemoveTag = removeTag,
}