local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useUserProfileInfo = require(BuildExperience.Components.UserPicker.useUserProfileInfo)

local Text = Foundation.Text

local function PrivateInviteUserRow(props)
	local userProfileInfo = useUserProfileInfo(props.userId)
	return React.createElement(Text, {
		LayoutOrder = props.layoutOrder,
		Text = if userProfileInfo.displayName ~= "" then userProfileInfo.displayName else props.unknownText,
		tag = "size-full-0 auto-y text-body-medium text-align-x-left content-default",
	})
end

return PrivateInviteUserRow