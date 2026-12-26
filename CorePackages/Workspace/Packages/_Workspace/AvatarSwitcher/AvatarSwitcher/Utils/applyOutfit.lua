local AvatarEditorService = game:GetService("AvatarEditorService")
local Players = game:GetService("Players")

local function applyOutfit(p: number, p2)
	local humanoidDescription = Players:GetHumanoidDescriptionFromOutfitIdAsync(p)

	local options = {
		BodyColors = true,
		AvatarType = true,
		Scales = true,
		Assets = true,
	}
	AvatarEditorService:NoPromptSaveAvatar(humanoidDescription, p2, options)
	AvatarEditorService.PromptSaveAvatarCompleted:Wait()
end

return applyOutfit