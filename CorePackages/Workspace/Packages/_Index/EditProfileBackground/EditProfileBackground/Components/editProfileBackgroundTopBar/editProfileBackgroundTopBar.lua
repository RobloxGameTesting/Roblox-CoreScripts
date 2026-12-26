local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local HeaderBar = UIBlox.App.Bar.HeaderBar
local makeBackButton = require(parent.AppHeaderBar).makeBackButton
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local useLastInputMode = FocusNavigationUtils.useLastInputMode

local View = Foundation.View

local function EditProfileBackgroundTopBar(props)
	local isFocus = useLastInputMode() == "Focus"
	local localization = useLocalization({ EditBackground = "Feature.Profile.Label.EditBackground" })
	local backButton = makeBackButton(props.onClose)

	return React.createElement(View, {
		tag = "size-full-1200",
		LayoutOrder = props.layoutOrder,
		ZIndex = 2,
	}, {
		headerBar = React.createElement(HeaderBar, {
			isSecondary = true,
			title = localization.EditBackground,
			backgroundTransparency = 1,
			barHeight = 48,
			renderLeft = if not isFocus then backButton else nil,
		}),
	})
end

return EditProfileBackgroundTopBar