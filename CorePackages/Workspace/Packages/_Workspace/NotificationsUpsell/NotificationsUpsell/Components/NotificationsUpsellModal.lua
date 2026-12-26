local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Package = script.Parent.Parent.Parent
local Players = game:GetService("Players")

local FFlagLuaAppDefaultHttpRetry = require(Package.SharedFlags).FFlagLuaAppDefaultHttpRetry
local React = require(Package.React)
local ReactRoblox = require(Package.ReactRoblox)
local UIBlox = require(Package.UIBlox)
local Images = UIBlox.App.ImageSet.Images

local NotificationModalsManager = require(Package.NotificationModalsManager)

local useState = React.useState
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useLocalization = require(Package.Localization).Hooks.useLocalization

local defineFastFlag = game:DefineFastFlag("EnableConsoleAutoFocusForUEN1", false)

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local HttpRequest = require(Package.HttpRequest)
local config = HttpRequest.config({
	requestFunction = HttpRequest.requestFunctions.HttpRbxApi,
	maxRetryCount =
		if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("NotificationsUpsellModalHttpRetryCount", 4) else nil,
})

local FollowingsPostFollow = require(script.Parent.Parent.Requests.FollowingsPostFollow)

local sendEventDeferred = require(Package.NotificationsCommon).sendEventDeferred
local ModalEventConstants = require(script.Parent.Parent.Analytics.ModalEventConstants)

local RichTextEscape = require(script.Parent.Parent.Util.RichTextEscape)

return function(props)
	local localization = useLocalization({
		Cancel = "CommonUI.Controls.Action.Cancel",
		Yes = "CommonUI.Controls.Action.Yes",
		Heading = "Feature.Notifications.Heading.TurnOnNotifications",
		ReceiveUpdates = "Feature.Notifications.Label.ReceiveActivityUpdates",
		ReceiveUpdatesForExperience = "Feature.Notifications.Label.GetUpdatesFromExperience",
		NotificationsEnabledForExperience = "Feature.Notifications.Response.NotificationsEnabledForExperience",
		NotificationsEnabled = "Feature.Notifications.Response.NotificationsEnabled",
		SomethingWentWrong = "Feature.Call.Error.Description.Generic",
	})

	local onActivated = useCallback(function()
		sendEventDeferred(ModalEventConstants.ModalContext, ModalEventConstants.OptInEventName, {
			[ModalEventConstants.ActionType] = ModalEventConstants.Clicked,
			[ModalEventConstants.Button] = ModalEventConstants.Cancel,
			[ModalEventConstants.UniverseId] = props.ExperienceId,
		})
		props.CloseModal()
	end, { props.CloseModal, props.ExperienceId })
	local onActivated2 = useCallback(
		function()
			sendEventDeferred(ModalEventConstants.ModalContext, ModalEventConstants.OptInEventName, {
				[ModalEventConstants.ActionType] = ModalEventConstants.Clicked,
				[ModalEventConstants.Button] = ModalEventConstants.Confirm,
				[ModalEventConstants.UniverseId] = props.ExperienceId,
			})
			local localPlayer = Players and Players.LocalPlayer
			if props.ExperienceId ~= "0" and localPlayer then
				sendEventDeferred(ModalEventConstants.ModalContext, ModalEventConstants.OptInEventName, {
					[ModalEventConstants.ActionType] = ModalEventConstants.BackendRequested,
					[ModalEventConstants.UniverseId] = props.ExperienceId,
				})
				FollowingsPostFollow(config, tostring(localPlayer.UserId), tostring(props.ExperienceId)):andThen(
					function()
						sendEventDeferred(ModalEventConstants.ModalContext, ModalEventConstants.OptInEventName, {
							[ModalEventConstants.ActionType] = ModalEventConstants.BackendSuccess,
							[ModalEventConstants.UniverseId] = props.ExperienceId,
						})
						NotificationModalsManager.SetUIBloxToast({
							iconImage = Images["icons/common/notificationOn"],
							toastTitle = if props.ExperienceName
								then localization.NotificationsEnabledForExperience:gsub(
									"{experienceName}",
									props.ExperienceName
								)
								else localization.NotificationsEnabled,
						})
					end,
					function()
						sendEventDeferred(ModalEventConstants.ModalContext, ModalEventConstants.OptInEventName, {
							[ModalEventConstants.ActionType] = ModalEventConstants.BackendFailed,
							[ModalEventConstants.UniverseId] = props.ExperienceId,
						})
						NotificationModalsManager.SetUIBloxToast({
							iconImage = Images["icons/status/alert"],
							toastTitle = localization.SomethingWentWrong,
						})
					end
				)
			end
			props.CloseModal()
		end,
		{
			props.CloseModal,
			props.ExperienceId,
			localization,
		}
	)

	local screenSize, setScreenSize = useState(Vector2.new(800, 600))
	local callback = useCallback(function(guiObject)
		setScreenSize(guiObject.AbsoluteSize)
	end, { setScreenSize })

	local ref = useRef(nil)
	if defineFastFlag then
		useEffect(function()
			if not UserInputService.GamepadEnabled then
				return
			end

			task.delay(0.3, function()
				local buttons = ref.current and ref.current:FindFirstChild("Buttons", true)
				local _2 = buttons and buttons:FindFirstChild("2")
				if _2 then
					GuiService.SelectedCoreObject = _2
				end
			end)

			return function()
				GuiService.SelectedCoreObject = nil
			end
		end, {})
	else
		useEffect(function()
			if UserInputService.GamepadEnabled then
				task.delay(0.3, function()
					local buttons = ref.current and ref.current:FindFirstChild("Buttons", true)
					local _2 = buttons and buttons:FindFirstChild("2")
					if _2 then
						GuiService.SelectedCoreObject = _2
					end
				end)
			end
		end, {})
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ref = ref,
		[ReactRoblox.Change.AbsoluteSize] = callback,
	}, {
		ConfirmationPrompt = React.createElement(InteractiveAlert, {
			screenSize = screenSize,
			title = localization.Heading,
			bodyText = if props.ExperienceName
				then string.gsub(
					localization.ReceiveUpdatesForExperience,
					"{experienceName}",
					"\n<b>" .. RichTextEscape(props.ExperienceName) .. "</b>"
				)
				else localization.ReceiveUpdates,
			richText = true,
			buttonStackInfo = {
				buttons = {
					{
						props = {
							onActivated = onActivated,
							text = localization.Cancel,
						},
						isDefaultChild = true,
					},
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							onActivated = onActivated2,
							text = localization.Yes,
						},
						isDefaultChild = false,
					},
				},
			},
		}),
	})
end