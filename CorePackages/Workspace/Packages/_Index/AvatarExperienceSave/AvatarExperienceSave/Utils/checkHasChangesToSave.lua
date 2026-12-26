local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")

local AvatarSaveContext = require(AvatarExperienceSave.Context.AvatarSaveContext)
local getSaveDict = require(script.Parent.getSaveDict)

local function checkHasChangesToSave(a, b): boolean
	local saveDict = getSaveDict(a, b)
	for _, save in saveDict do
		if save then
			return true
		end
	end
	return false
end

return checkHasChangesToSave