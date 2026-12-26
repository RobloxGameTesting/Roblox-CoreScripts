local GuiService = game:GetService("GuiService")

local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local UIBlox = require(parent2.UIBlox)
local ReactRoblox = require(parent2.ReactRoblox)

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local defineFastFlag = game:DefineFastFlag("EnableToastNotificationsDeeplinkConfirmationModalHeightFix", false)

local RobloxTranslator = require(parent2.RobloxTranslator)
local SharedFlags = require(parent2.SharedFlags)
local FFlagGameInviteInExpJoinCta3 = SharedFlags.FFlagGameInviteInExpJoinCta3
local isGameInviteJoinForPioneerEnabled = require(parent.utils.isGameInviteJoinForPioneerEnabled)

return function(props)
	local screenSize, setScreenSize = React.useState(Vector2.new(800, 600))
	local v = FFlagGameInviteInExpJoinCta3 or isGameInviteJoinForPioneerEnabled
	local title = RobloxTranslator:FormatByKey(
		v and props.titleKey or "Notifications.ToastNotifications.Title.LeavingExperience"
	)
	local bodyText = RobloxTranslator:FormatByKey(
		v and props.bodyKey or "Notifications.ToastNotifications.Label.LeaveExperienceConfirmation"
	)
	local text = RobloxTranslator:FormatByKey("InGame.InspectMenu.Action.Cancel")
	local robloxTranslatorText = RobloxTranslator:FormatByKey("InGame.InspectMenu.Action.Confirm")
	return React.createElement(
		"Frame",
		{
			Active = true,
			BackgroundTransparency = if props.backgroundTransparency then props.backgroundTransparency else 0.5,
			BackgroundColor3 = Color3.new(0, 0, 0),
			Size = UDim2.new(
				1,
				0,
				1,
				if defineFastFlag then GuiService.TopbarInset.Height else 0
			),
			[ReactRoblox.Change.AbsoluteSize] = function(guiObject)
				setScreenSize(guiObject.AbsoluteSize)
			end,
			Position = if defineFastFlag then UDim2.fromOffset(0, -GuiService.TopbarInset.Height) else nil,
		},
		{
			Alert = React.createElement(InteractiveAlert, {
				screenSize = screenSize,
				title = title,
				bodyText = bodyText,
				buttonStackInfo = {
					buttons = {
						{
							props = {
								onActivated = function()
									props.closeCallback(false)
								end,
								text = text,
							},
						},
						{
							buttonType = ButtonType.PrimarySystem,
							props = {
								onActivated = function()
									props.closeCallback(true)
								end,
								text = robloxTranslatorText,
							},
						},
					},
				},
			}),
		}
	)
end