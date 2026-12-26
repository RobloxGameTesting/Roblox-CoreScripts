local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FStringAXBackendDrivenCatalogLayersNames = AvatarExperienceFlags.FStringAXBackendDrivenCatalogLayersNames

return function()
	local text = FStringAXBackendDrivenCatalogLayersNames()

	if not text or text == "" then
		return nil
	end

	local texts = {}
	local parts = string.split(text, ",")

	for _, text2 in parts do
		local text3 = string.gsub(text2, "^%s*(.-)%s*$", "%1")
		if text3 ~= "" and string.len(text3) <= 200 then
			table.insert(texts, text3)
		end
	end

	return #texts > 0 and texts or nil
end