local AvatarEditorService = game:GetService("AvatarEditorService")
local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")

local parent = AvatarExperienceSave.Parent

local Promise = require(parent.Promise)
local LuauPolyfill = require(parent.LuauPolyfill)

local function saveAvatar(p, p2, p3, p4: number?)
	return Promise.new(function(resolve, reject)
		local noPromptSaveAvatar = AvatarEditorService:NoPromptSaveAvatar(p, p2, p3, p4)

		while not noPromptSaveAvatar do
			AvatarEditorService.PromptSaveAvatarCompleted:Wait()
			noPromptSaveAvatar = AvatarEditorService:NoPromptSaveAvatar(p, p2, p3, p4)
		end

		local avatarPromptResult, humanoidDescriptionWithValidAssets = AvatarEditorService.PromptSaveAvatarCompleted:Wait()
		if avatarPromptResult == Enum.AvatarPromptResult.Success then
			resolve({
				avatarPromptResult = avatarPromptResult,
				humanoidDescriptionWithValidAssets = humanoidDescriptionWithValidAssets,
			})
		else
			reject({ avatarPromptResult = avatarPromptResult })
		end
	end)
end

return saveAvatar