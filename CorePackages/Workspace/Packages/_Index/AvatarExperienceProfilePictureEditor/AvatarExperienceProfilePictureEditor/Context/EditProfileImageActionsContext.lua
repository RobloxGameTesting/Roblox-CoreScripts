local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)

local context = React.createContext(nil)

local function useEditProfileImageActions()
	local context2 = React.useContext(context)
	if context2 == nil then
		error("useEditProfileImageActions must be used within an EditProfileImageActions Provider")
	end
	return context2
end

return {
	Context = context,
	Provider = context.Provider,
	useEditProfileImageActions = useEditProfileImageActions,
}