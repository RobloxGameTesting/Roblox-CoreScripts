local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local React = require(parent.React)
local AvatarEditorStores = require(script.Parent.AvatarEditorStores)
local createAvatarEditorStores = require(script.Parent.Parent.Stores.createAvatarEditorStores)

local function useAvatarEditorStores()
	local avatarEditorStores = React.useContext(AvatarEditorStores)
	if not avatarEditorStores then
		warn(
			"useAvatarEditorStores was used without an AvatarEditorStores context provider. Providing a temporary default value instead."
		)
		return createAvatarEditorStores()
	end
	return avatarEditorStores
end

return useAvatarEditorStores