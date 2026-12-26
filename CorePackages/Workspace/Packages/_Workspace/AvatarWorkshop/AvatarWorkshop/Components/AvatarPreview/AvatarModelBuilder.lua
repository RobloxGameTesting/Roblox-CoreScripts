local AvatarEditorService = game:GetService("AvatarEditorService")
local Players = game:GetService("Players")

local AvatarModelBuilder = {}

function AvatarModelBuilder.applyDefaultClothing(p)
	local success, result = pcall(function()
		return AvatarEditorService:CheckApplyDefaultClothingAsync(p)
	end)
	if not success then
		warn("AvatarPreview could not check for default clothing:", result)
		return p
	end
	return result or p
end
function AvatarModelBuilder.createModel(a, b)
	return Players:CreateHumanoidModelFromDescriptionAsync(a, b)
end
function AvatarModelBuilder.applyDescription(object, p)
	object:ApplyDescriptionAsync(p)
end

return AvatarModelBuilder