local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")
local parent = AvatarExperienceSave.Parent

local React = require(parent.React)
local AvatarSaveContext = require(script.Parent.AvatarSaveContext)

local function useAvatarSaveContext()
	local avatarSave = React.useContext(AvatarSaveContext)
	assert(
		avatarSave,
		"useAvatarSaveContext returned nil, usually this means the AvatarSaveContextProvider is not present in the tree"
	)

	return avatarSave
end

return useAvatarSaveContext