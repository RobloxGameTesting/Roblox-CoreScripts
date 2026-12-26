local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")

local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)

local FitFrame = require(CorePackages.Packages.FitFrame)
local FitFrameVertical = FitFrame.FitFrameVertical
local FitTextLabel = FitFrame.FitTextLabel

local UIBlox = require(CorePackages.Packages.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local withStyle = UIBlox.Core.Style.withStyle
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Modules = CoreGui.RobloxGui.Modules
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local InGameMenuConstants = require(Modules.InGameMenuConstants)

local iconsstatusalert = Images["icons/status/alert"]

local DisconnectedDialog = Roact.PureComponent:extend("DisconnectedDialog")

DisconnectedDialog.validateProps = t.strictInterface({
	visible = t.boolean,
	onConfirm = t.callback,
	screenSize = t.Vector2,
	guiService = t.optional(t.union(t.instanceOf("GuiService"), t.table)),
})

DisconnectedDialog.defaultProps = { guiService = GuiService }

function DisconnectedDialog:init()
	self.guiService = self.props.guiService

	function self.onConfirmBindingAction(_, userInputState, _)
		if userInputState ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Pass
		end

		self.props.onConfirm()

		return Enum.ContextActionResult.Sink
	end
end

function DisconnectedDialog:render()
	return withStyle(function(p)
		local theme = p.Theme
		local font = p.Font

		local title = RobloxTranslator:FormatByKey("InGame.ConnectionError.Heading.VRDisconnected")
		local text = RobloxTranslator:FormatByKey("InGame.ConnectionError.Message.RestartApp")
		local robloxTranslatorText = RobloxTranslator:FormatByKey("InGame.ConnectionError.Action.Restart")

		local alert = Roact.createElement(InteractiveAlert, {
			title = title,
			middleContent = function()
				return Roact.createElement(FitFrameVertical, {
					BackgroundTransparency = 1,
					width = UDim.new(1, 0),
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					contentPadding = UDim.new(0, 24),
				}, {
					Icon = Roact.createElement(ImageSetLabel, {
						LayoutOrder = 1,
						BackgroundTransparency = 1,

						Position = UDim2.new(0, 5, 0, 5),
						Size = UDim2.fromOffset(40, 40),
						Image = iconsstatusalert,
						ImageTransparency = 0,
					}),
					BodyText = Roact.createElement(FitTextLabel, {
						LayoutOrder = 2,
						BackgroundTransparency = 1,

						width = FitTextLabel.Width.FitToText,

						Font = font.Body.Font,
						Text = text,
						TextSize = font.BaseSize * font.Body.RelativeSize,
						TextColor3 = theme.TextDefault.Color,
					}),
				})
			end,
			buttonStackInfo = {
				buttons = {
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							onActivated = self.props.onConfirm,
							text = robloxTranslatorText,
						},
					},
				},
			},
			screenSize = self.props.screenSize,
		})

		return Roact.createElement(Roact.Portal, { target = CoreGui }, {
			HeadsetDisconnectedDialog = Roact.createElement("ScreenGui", {
				DisplayOrder = InGameMenuConstants.DisplayOrder.HeadsetDisconnectedDialog,
				IgnoreGuiInset = true,
				OnTopOfCoreBlur = true,
				Enabled = self.props.visible,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			}, {
				Overlay = Roact.createElement("Frame", {
					Active = true,
					BackgroundColor3 = theme.Overlay.Color,
					BackgroundTransparency = theme.Overlay.Transparency,
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 1),
				}, { Alert = alert }),
			}),
		})
	end)
end

function DisconnectedDialog:bindActions()
	ContextActionService:BindCoreAction(
		"TopBarGamepadDisableMenuShortcut",
		function() end,
		false,
		Enum.KeyCode.ButtonStart,
		Enum.KeyCode.Escape
	)

	ContextActionService:BindCoreAction(
		"TopBarDialogConfirm",
		self.onConfirmBindingAction,
		false,
		Enum.KeyCode.Return,
		Enum.KeyCode.ButtonA
	)
end

function DisconnectedDialog:unbindActions()
	ContextActionService:UnbindCoreAction("TopBarGamepadDisableMenuShortcut")
	ContextActionService:UnbindCoreAction("TopBarDialogConfirm")
end

function DisconnectedDialog:didMount()
	if self.props.visible then
		self:bindActions()
		self.guiService:SetMenuIsOpen(true, "HeadsetDisconnectedDialog")
	end
end

function DisconnectedDialog:didUpdate(p, _)
	if self.props.visible ~= p.visible then
		if self.props.visible then
			self:bindActions()
			self.guiService:SetMenuIsOpen(true, "HeadsetDisconnectedDialog")
		else
			self:unbindActions()
			self.guiService:SetMenuIsOpen(false, "HeadsetDisconnectedDialog")
		end
	end
end

function DisconnectedDialog:willUnmount()
	self:unbindActions()
	self.guiService:SetMenuIsOpen(false, "HeadsetDisconnectedDialog")
end

return DisconnectedDialog