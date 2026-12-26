local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)
local EditProfileToast = require(script.Parent.EditProfileToast)

local function EditProfileToastScreen(props)
	local param = props.navigation.getParam("text", "")

	return React.createElement(EditProfileToast, { text = param })
end

return EditProfileToastScreen