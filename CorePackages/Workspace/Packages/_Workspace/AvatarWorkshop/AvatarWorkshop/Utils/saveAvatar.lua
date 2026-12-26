local AvatarEditorService = game:GetService("AvatarEditorService")

local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local FFlagAvatarWorkshopTelemetry = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopTelemetry)

local options = table.freeze({
	BodyColors = true,
	AvatarType = true,
	Scales = true,
	Assets = true,
	Emotes = true,
})

local function saveAvatar(data)
	local success, result, v = pcall(function()
		local function startSave() -- 1 equivalent call inferred from this helper
			return AvatarEditorService:NoPromptSaveAvatar(
				data.humanoidDescription,
				data.rigType,
				options,
				data.gearId
			)
		end

		while not startSave() do -- inferred equivalent call
			AvatarEditorService.PromptSaveAvatarCompleted:Wait()
		end
		return AvatarEditorService.PromptSaveAvatarCompleted:Wait()
	end)

	if not success then
		warn("AvatarWorkshop: couldn't save the avatar:", result)
		if FFlagAvatarWorkshopTelemetry then
			return false, nil, "Error"
		end
		return false, nil
	end

	local v2, v3

	if result ~= Enum.AvatarPromptResult.Success then
		warn("AvatarWorkshop: the avatar wasn't saved:", result)
		if FFlagAvatarWorkshopTelemetry then
			return false, v, if result then result.Name else "Error"
		end
		v2 = false
	else
		v2 = true
	end

	v3 = v
	return v2, v3
end

return saveAvatar