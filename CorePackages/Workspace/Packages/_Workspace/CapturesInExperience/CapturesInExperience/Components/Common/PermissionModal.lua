local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local Localization = require(parent.Localization)
local default = require(parent.PermissionsProtocol).PermissionsProtocol.default
local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local UIBlox = require(parent.UIBlox)

local useCallback = React.useCallback
local useLocalization = Localization.Hooks.useLocalization
local useScreenSize = RobloxAppHooks.useScreenSize
local useStyle = UIBlox.Core.Style.useStyle

local EventNames = require(Package.Analytics.EventNames)
local useAnalytics = require(Package.Analytics.useAnalytics)

local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert

local function PermissionModal(props)
	local screenSize = useScreenSize()
	local style = useStyle()

	local analytics = useAnalytics()

	local localization = useLocalization({
		alertBody = "Feature.Captures.Description.AllowPhotoAccessInfo",
		alertTitle = "Feature.Captures.Title.AllowPhotoAccessInfo",
		accessDeniedCTA = "Feature.Captures.Action.AllowPhotoAccessDeclined",
		accessAllowedCTA = "Feature.Captures.Action.AllowPhotoAccessAccepted",
	})

	local theme = style.Theme

	local onActivated = useCallback(function()
		default:requestPermissions({ default.Permissions.WRITE_MEDIA_STORAGE })
		analytics.fireEvent(EventNames.CapturesSavePermissionModalAllowPressed)
		props.closeModal()
	end, { props.closeModal })

	local onActivated2 = useCallback(function()
		analytics.fireEvent(EventNames.CapturesSavePermissionModalCancelPressed)
		props.closeModal()
	end, { props.closeModal })

	return React.createElement("Frame", {
		Active = true,
		BackgroundColor3 = theme.Overlay.Color,
		BackgroundTransparency = theme.Overlay.Transparency,
		Size = UDim2.new(1, 0, 1, 0),
		Visible = props.visible,
		ZIndex = props.zIndex,
	}, {
		Alert = React.createElement(InteractiveAlert, {
			bodyText = localization.alertBody,
			buttonStackInfo = {
				buttons = {
					{
						buttonType = ButtonType.Secondary,
						props = {
							onActivated = onActivated2,
							text = localization.accessDeniedCTA,
						},
					},
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							onActivated = onActivated,
							text = localization.accessAllowedCTA,
						},
					},
				},
			},
			isMiddleContentFocusable = false,
			position = UDim2.fromScale(0.5, 0.5),
			screenSize = screenSize,
			title = localization.alertTitle,
		}),
	})
end

return PermissionModal