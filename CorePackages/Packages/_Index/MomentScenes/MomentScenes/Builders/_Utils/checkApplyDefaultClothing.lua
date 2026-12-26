local function checkApplyDefaultClothing(p)
	return game:GetService("AvatarEditorService"):CheckApplyDefaultClothingAsync(p)
end

return checkApplyDefaultClothing