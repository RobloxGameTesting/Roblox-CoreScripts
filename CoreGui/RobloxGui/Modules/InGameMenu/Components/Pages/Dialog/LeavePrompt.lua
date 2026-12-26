local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local RobloxGui = game:GetService("CoreGui"):WaitForChild("RobloxGui")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local t = InGameMenuDependencies.t
local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local GameIcon = require(Package.GameIcon)

local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local ThemedTextLabel = require(Package.ThemedTextLabel)
local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local FocusHandler = require(Package.Connection.FocusHandler)
local ZonePortal = require(Package.ZonePortal)

local Direction = require(parent.Enums.Direction)

local GetFFlagEnableVRFTUXExperience = require(RobloxGui.Modules.FTUX.Flags.GetFFlagEnableVRFTUXExperience)
local IsFTUXExperience = require(RobloxGui.Modules.FTUX.Utility.IsFTUXExperience)
local PlatformEnum = require(RobloxGui.Modules.FTUX.Enums.PlatformEnum)

local LeavePrompt = Roact.PureComponent:extend("LeavePrompt")

LeavePrompt.validateProps = t.strictInterface({
	titleText = t.string,
	bodyText = t.string,
	confirmText = t.string,
	cancelText = t.string,
	onConfirm = t.callback,
	onCancel = t.callback,
	canGamepadCaptureFocus = t.boolean,
	canKeyboardCaptureFocus = t.boolean,
})

LeavePrompt.defaultProps = {
	canGamepadCaptureFocus = false,
	canKeyboardCaptureFocus = false,
}

function LeavePrompt:init()
	self.leaveButtonRef = Roact.createRef()
end

function LeavePrompt:render()
	return withFoundationOrUIBloxStyle(function(p)
		return {
			Theme = {
				BackgroundDefault = {
					Color = p.Color.Surface.Surface_0.Color3,
					Transparency = p.Color.Surface.Surface_0.Transparency,
				},
			},
			Font = {
				BaseSize = 1,
				Header1 = { Font = p.Typography.HeadingSmall.Font, RelativeSize = p.Typography.HeadingSmall.FontSize },
				Body = { Font = p.Typography.BodyLarge.Font, RelativeSize = p.Typography.BodyLarge.FontSize },
			},
		}
	end, function(p)
		local font = p.Font

		local children = {
			Layout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 24),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			GameThumbnail = Roact.createElement(GameIcon, {
				gameId = game.GameId,
				iconSize = 100,
				layoutOrder = 1,
			}),
			TitleText = Roact.createElement(ThemedTextLabel, {
				fontKey = "Header1",
				themeKey = "TextEmphasis",
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, font.Header1.RelativeSize * font.BaseSize + 4),
				Text = self.props.titleText,
			}),
			BodyText = Roact.createElement(ThemedTextLabel, {
				fontKey = "Body",
				themeKey = "TextDefault",
				LayoutOrder = 3,
				Size = if GetFFlagEnableVRFTUXExperience() and IsFTUXExperience(PlatformEnum.QuestVR)
					then UDim2.fromOffset(353, 4 * (font.Body.RelativeSize * font.BaseSize + 4))
					else UDim2.fromOffset(353, 2 * (font.Body.RelativeSize * font.BaseSize + 4)),
				Text = self.props.bodyText,
				TextWrapped = true,
			}),
			ButtonGroup = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(353, 84),
				LayoutOrder = 4,
			}, {
				ConfirmButton = Roact.createElement(Button, {
					buttonType = ButtonType.PrimarySystem,
					layoutOrder = 4,
					position = UDim2.fromOffset(0, 0),
					size = UDim2.fromOffset(353, 36),
					onActivated = self.props.onConfirm,
					text = self.props.confirmText,
					buttonRef = self.leaveButtonRef,
				}),
				CancelButton = Roact.createElement(Button, {
					buttonType = ButtonType.Secondary,
					layoutOrder = 5,
					position = UDim2.fromOffset(0, 48),
					size = UDim2.fromOffset(353, 36),
					onActivated = self.props.onCancel,
					text = self.props.cancelText,
				}),
			}),
		}

		local children2 = {
			Content = Roact.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Selectable = false,
			}, children),
			FocusHandler = Roact.createElement(FocusHandler, {
				isFocused = self.props.canGamepadCaptureFocus,

				didFocus = function()
					GuiService.SelectedCoreObject = self.leaveButtonRef.current
				end,
			}),
			ZonePortal = Roact.createElement(ZonePortal, {
				targetZone = 0,
				direction = Direction.Left,
			}),

			KeyboardFocusHandler = Roact.createElement(FocusHandler, {
				isFocused = self.props.canKeyboardCaptureFocus,
				didFocus = function()
					ContextActionService:BindCoreAction(
						"LeavePromptConfirm",
						function(_, userInputState)
							if userInputState == Enum.UserInputState.End then
								self.props.onConfirm()
								return Enum.ContextActionResult.Sink
							end
							return Enum.ContextActionResult.Pass
						end,
						false,
						Enum.KeyCode.Return
					)
				end,

				didBlur = function()
					ContextActionService:UnbindCoreAction("LeavePromptConfirm")
				end,
			}) or nil,
		}

		return Roact.createElement("ImageButton", {
			Size = UDim2.fromScale(1, 1),
			AutoButtonColor = false,
			BackgroundColor3 = p.Theme.BackgroundDefault.Color,
			BackgroundTransparency = p.Theme.BackgroundDefault.Transparency,
			Selectable = false,
		}, children2)
	end)
end

return LeavePrompt