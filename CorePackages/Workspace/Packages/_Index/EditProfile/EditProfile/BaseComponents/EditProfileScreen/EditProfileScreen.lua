local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local EditProfileHeaderBar = require(EditProfile.BaseComponents.EditProfileHeaderBar)
local ProfilePlatformCommon = require(parent.ProfilePlatformCommon)
local useProfileCardWidth = ProfilePlatformCommon.Hooks.useProfileCardWidth
local useLocalization = require(parent.Localization).Hooks.useLocalization
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagSplitPaneFullBleedEditProfile = require(parent.SharedFlags).FFlagSplitPaneFullBleedEditProfile

local function EditProfileScreen(props)
	local profileCardWidth = useProfileCardWidth()
	local localization = useLocalization({ title = props.titleKey })
	local fullBleed = (FFlagAXEnableProfileTab or FFlagSplitPaneFullBleedEditProfile) and props.fullBleed == true
	return React.createElement(View, {
		tag = if FFlagAXEnableProfileTab or FFlagSplitPaneFullBleedEditProfile
			then {
				["col items-start bg-surface-0"] = true,
				["position-top-right anchor-top-right"] = not fullBleed,
				["size-full-full"] = fullBleed,
			}
			else "col bg-surface-0 anchor-top-right position-top-right items-start",

		Size = if fullBleed then nil else UDim2.new(0, profileCardWidth, 1, 0),
	}, {
		TopBar = React.createElement(EditProfileHeaderBar, {
			onClose = props.onClose,
			headerText = localization.title,
			onSave = props.onSave,
			isLoading = props.isLoading,
			isDisabled = props.isDisabled,
		}),
		Content = React.createElement(
			View,
			{ tag = "col padding-xlarge gap-xxlarge size-full-0 auto-y" },
			props.component
		),
	})
end

return EditProfileScreen