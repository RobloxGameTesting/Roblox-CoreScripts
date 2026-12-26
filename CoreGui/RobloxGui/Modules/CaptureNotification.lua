local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")

local ExternalEventConnection = require(CorePackages.Workspace.Packages.RoactUtils).ExternalEventConnection

local Roact = require(CorePackages.Packages.Roact)
local UIBlox = require(CorePackages.Packages.UIBlox)
local t = require(CorePackages.Packages.t)

local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local Toast = UIBlox.App.Dialog.Toast
local Images = UIBlox.App.ImageSet.Images

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local shouldSaveScreenshotToAlbum = require(RobloxGui.Modules.shouldSaveScreenshotToAlbum)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local renderWithCoreScriptsStyleProvider = require(RobloxGui.Modules.Common.renderWithCoreScriptsStyleProvider)

local _ = {
	None = "None",
	Success = "Success",
	Fail = "Fail",
	Permission = "Permission",
}

local CaptureNotification = Roact.PureComponent:extend("CaptureNotification")

CaptureNotification.validateProps = t.strictInterface({
	forceDismissToast = t.optional(t.table),
	permissionEvent = t.optional(t.instanceOf("BindableEvent")),
})

function CaptureNotification:init()
	self.state = {
		screenSize = Vector2.new(0, 0),
		dismissedPermission = false,
		notificationType = "None",
		toastContent = nil,
	}

	function self.onScreenSizeChanged(guiObject)
		if self.state.screenSize ~= guiObject.AbsoluteSize then
			self:setState({ screenSize = guiObject.AbsoluteSize })
		end
	end

	function self.getToastContent(kind: string)
		if kind == "Success" or kind == "Fail" then
			local isSuccess = kind == "Success"
			return {
				iconImage = isSuccess and Images["icons/status/success"] or Images["icons/status/alert"],
				iconColorStyle = not isSuccess and {
					Color = Color3.fromRGB(247, 75, 82),
					Transparency = 0,
				} or nil,
				toastTitle = isSuccess and RobloxTranslator:FormatByKey(
					"InGame.NotificationScript2.Capture.Success.ToastText"
				) or RobloxTranslator:FormatByKey("InGame.NotificationScript2.Capture.Fail.ToastText"),
				onDismissed = function()
					self:setState({
						notificationType = "None",
						toastContent = Roact.None,
					})
					if self.props.forceDismissToast and self.props.forceDismissToast.onDismissed then
						self.props.forceDismissToast.onDismissed()
					end
				end,
			}
		end

		return Roact.None
	end

	function self.dismissPermissionAlert()
		self:setState({
			dismissedPermission = true,
			notificationType = "Fail",
			toastContent = self.getToastContent("Fail"),
		})
	end

	function self.screenshotSavedToAlbumCallback(_, flag, text)
		local notificationType = flag and "Success"
			or not self.state.dismissedPermission
				and text:find("Domain=ALAssetsLibraryErrorDomain")
				and text:find("Data unavailable")
				and "Permission"
			or "Fail"

		self:setState({
			notificationType = notificationType,
			toastContent = self.getToastContent(notificationType),
		})
	end

	function self.permissionEventCallback()
		self:setState({
			notificationType = "Permission",
			toastContent = self.getToastContent("Permission"),
		})
	end

	function self.getPermissionAlertBodyText()
		if UserInputService:GetPlatform() == Enum.Platform.IOS then
			return RobloxTranslator:FormatByKey("InGame.NotificationScript2.Capture.Permission.AlertTextIOS")
		elseif UserInputService:GetPlatform() == Enum.Platform.Android then
			return RobloxTranslator:FormatByKey("InGame.NotificationScript2.Capture.Permission.AlertTextAndroid")
		end
		return RobloxTranslator:FormatByKey("InGame.NotificationScript2.Capture.Permission.AlertText")
	end
end

function CaptureNotification:renderWithStyle(p)
	return renderWithCoreScriptsStyleProvider(p)
end

function CaptureNotification:render()
	local notificationType = self.state.notificationType
	local toastContent = notificationType == "Success" and self.state.toastContent
	local stateToastContent = notificationType == "Fail" and self.state.toastContent
	local isPermission = notificationType == "Permission"

	return self:renderWithStyle({
		RobloxCaptureNotificationGui = Roact.createElement("ScreenGui", {
			AutoLocalize = false,
			DisplayOrder = 9,
			IgnoreGuiInset = true,
			OnTopOfCoreBlur = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, {
			Content = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				[Roact.Change.AbsoluteSize] = self.onScreenSizeChanged,
			}, {
				SuccessToast = toastContent and Roact.createElement(Toast, {
					duration = 3,
					show = not self.props.forceDismissToast,
					toastContent = self.state.toastContent,
				}),
				FailToast = stateToastContent and Roact.createElement(Toast, {
					duration = 3,
					show = not self.props.forceDismissToast,
					toastContent = self.state.toastContent,
				}),
				PermissionAlertOverlay = isPermission and Roact.createElement("Frame", {
					Active = true,
					BackgroundColor3 = Color3.new(0, 0, 0),
					BackgroundTransparency = 0.5,
					Size = UDim2.new(1, 0, 1, 0),
				}, {
					PermissionAlert = Roact.createElement(InteractiveAlert, {
						title = RobloxTranslator:FormatByKey("InGame.NotificationScript2.Capture.Permission.AlertTitle"),
						bodyText = self.getPermissionAlertBodyText(),
						buttonStackInfo = {
							buttons = {
								{
									buttonType = ButtonType.PrimarySystem,
									props = {
										onActivated = self.dismissPermissionAlert,
										text = RobloxTranslator:FormatByKey(
											"InGame.NotificationScript2.Capture.Permission.AlertButtonText"
										),
									},
								},
							},
						},
						position = UDim2.fromScale(0.5, 0.5),
						screenSize = self.state.screenSize,
					}),
				}),
				ScreenshotSavedToAlbumConnection = shouldSaveScreenshotToAlbum()
					and Roact.createElement(ExternalEventConnection, {
						event = game.ScreenshotSavedToAlbum,
						callback = self.screenshotSavedToAlbumCallback,
					}),
				PermissionEventConnection = self.props.permissionEvent
					and Roact.createElement(ExternalEventConnection, {
						event = self.props.permissionEvent.Event,
						callback = self.permissionEventCallback,
					}),
			}),
		}),
	})
end

function CaptureNotification:didUpdate(p)
	local forceDismissToast = self.props.forceDismissToast
	if
		p.forceDismissToast ~= forceDismissToast
		and (
			self.state.notificationType ~= "Success" and self.state.notificationType ~= "Fail"
			or not self.state.toastContent
		)
		and forceDismissToast
		and forceDismissToast.onDismissed
	then
		forceDismissToast.onDismissed()
	end
end

return CaptureNotification