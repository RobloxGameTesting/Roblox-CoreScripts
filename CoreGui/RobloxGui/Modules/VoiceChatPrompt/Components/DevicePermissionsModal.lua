local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local t = require(CorePackages.Packages.t)
local ArgCheck = require(CorePackages.Workspace.Packages.ArgCheck)
local VoiceChat = require(CorePackages.Workspace.Packages.VoiceChat)

local UIBlox = require(CorePackages.Packages.UIBlox)
local GetTextSize = require(CorePackages.Workspace.Packages.Style).GetTextSize
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Images = UIBlox.App.ImageSet.Images
local Assets = require(script.Parent.Parent.Parent.InGameMenu.Resources.Assets)

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local getMicDeeplinkDirections = require(script.Parent.Parent.Helpers.getMicDeeplinkDirections)
local getPrimingText = require(script.Parent.Parent.Helpers.getPrimingText)

local Flags = VoiceChat.Flags
local GetFFlagSupportGamepadNavInVoiceModals = Flags.GetFFlagSupportGamepadNavInVoiceModals

local formatted = RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.OpenSettings")
local formatted2 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.Ok")
local text = RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.NotNow")

local iconscontrolsmicrophone = Images["icons/controls/microphone"]

local wrapped = ArgCheck.wrap(t.strictInterface({
	titleText = t.string,
	bodyText = t.string,
	handlePrimaryActivated = t.callback,
	handleSecondaryActivated = t.callback,
	Analytics = t.table,
	promptStyle = t.table,
	showPrompt = t.boolean,
	settingsAppAvailable = t.boolean,
	UserInputService = t.table,
}))

local function DevicePermissionsModal(props, p)
	assert(wrapped(props))

	local micDeeplinkDirections = getMicDeeplinkDirections(props.settingsAppAvailable, props.UserInputService)
	local primingText = getPrimingText(props.UserInputService)

	local font = props.promptStyle.Font.Header1.Font
	local product = props.promptStyle.Font.Header1.RelativeSize * props.promptStyle.Font.BaseSize
	local y = GetTextSize(props.titleText, product, font, Vector2.new(325, math.huge), { addTemporaryPadding = false }).Y
	local yOffset = 20 + y

	local bodyFont = props.promptStyle.Font.Body.Font
	local product2 = props.promptStyle.Font.Body.RelativeSize * props.promptStyle.Font.BaseSize
	local y2 = GetTextSize(props.bodyText, product2, bodyFont, Vector2.new(325, math.huge), {
		addTemporaryPadding = false,
	}).Y
	local yOffset2 = 20 + y2

	local yOffset3 = 0
	if primingText then
		local captionHeaderFont = props.promptStyle.Font.CaptionHeader.Font
		local product3 = props.promptStyle.Font.CaptionHeader.RelativeSize * props.promptStyle.Font.BaseSize
		local y3 = GetTextSize(primingText, product3, captionHeaderFont, Vector2.new(325, math.huge), {
			addTemporaryPadding = false,
		}).Y
		yOffset3 = 10 + y3
	end

	local yOffset4 = 0
	if micDeeplinkDirections then
		local font2 = props.promptStyle.Font.Body.Font
		local product3 = props.promptStyle.Font.Body.RelativeSize * props.promptStyle.Font.BaseSize
		local y3 = GetTextSize(micDeeplinkDirections, product3, font2, Vector2.new(325, math.huge), {
			addTemporaryPadding = false,
		}).Y
		local v = if primingText then 10 else 20
		yOffset4 = v + y3
	end

	local v = 4
	if micDeeplinkDirections then
		v = 4.5
	end
	if primingText then
		v = 5.5
	end

	local stop = if GetFFlagSupportGamepadNavInVoiceModals() then Enum.SelectionBehavior.Stop else nil
	local v2 = if GetFFlagSupportGamepadNavInVoiceModals() then true else nil

	return React.createElement("ScreenGui", {
		DisplayOrder = 8,
		IgnoreGuiInset = true,
		OnTopOfCoreBlur = true,
		Enabled = props.showPrompt,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		Overlay = React.createElement("TextButton", {
			AutoButtonColor = false,
			BackgroundColor3 = props.promptStyle.Theme.Overlay.Color,
			BackgroundTransparency = props.promptStyle.Theme.Overlay.Transparency,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			Text = "",
		}),
		DialogMainFrame = React.createElement(UIBlox.Core.ImageSet.ImageSetLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = Assets.Images.RoundedRect.Image,
			ImageColor3 = props.promptStyle.Theme.BackgroundUIDefault.Color,
			ImageTransparency = props.promptStyle.Theme.BackgroundUIDefault.Transparency,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			ScaleType = Assets.Images.RoundedRect.ScaleType,
			Size = UDim2.new(
				0,
				365,
				0,
				yOffset + 5 + yOffset2 + 36 + v * 20 + yOffset4 + 55 + yOffset3
			),

			AutomaticSize = Enum.AutomaticSize.Y,
			SliceCenter = Assets.Images.RoundedRect.SliceCenter,

			SelectionBehaviorDown = stop,
			SelectionBehaviorLeft = stop,
			SelectionBehaviorRight = stop,
			SelectionBehaviorUp = stop,
			SelectionGroup = v2,
			ref = if GetFFlagSupportGamepadNavInVoiceModals() then p else nil,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 15),
				PaddingBottom = UDim.new(0, 20),
				PaddingLeft = UDim.new(0, 20),
				PaddingRight = UDim.new(0, 20),
			}),
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Icon = React.createElement(UIBlox.Core.ImageSet.ImageSetLabel, {
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Image = iconscontrolsmicrophone,
				Size = UDim2.new(0, 55, 0, 55),
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}),
			TitleTextContainer = React.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, yOffset),
				AutomaticSize = Enum.AutomaticSize.Y,
			}, {
				Padding = React.createElement("UIPadding", { PaddingBottom = UDim.new(0, 7) }),
				TitleText = React.createElement(UIBlox.App.Text.StyledTextLabel, {
					fontStyle = props.promptStyle.Font.Header1,
					colorStyle = props.promptStyle.Theme.SystemPrimaryDefault,
					textXAlignment = Enum.TextXAlignment.Center,
					size = UDim2.new(1, 0, 1, 0),
					text = props.titleText,
				}),
			}),
			Divider = React.createElement("Frame", {
				BackgroundColor3 = props.promptStyle.Theme.Divider.Color,
				BackgroundTransparency = props.promptStyle.Theme.Divider.Transparency,
				BorderSizePixel = 0,
				LayoutOrder = 3,
				Size = UDim2.new(1, 0, 0, 1),
			}),
			DividerSpaceContainer = React.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 4,
				Size = UDim2.new(1, 0, 0, 15),
			}),
			BodyTextContainer = React.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 5,
				Size = UDim2.new(1, 0, 0, yOffset2),
			}, {
				BodyText = React.createElement(UIBlox.App.Text.StyledTextLabel, {
					fontStyle = props.promptStyle.Font.Body,
					colorStyle = props.promptStyle.Theme.TextDefault,
					textXAlignment = Enum.TextXAlignment.Left,
					size = UDim2.new(1, 0, 1, 0),
					text = props.bodyText,
					lineHeight = 1.2,
				}),
			}),
			InfoTextContainer = if micDeeplinkDirections
				then React.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 6,
					Size = UDim2.new(1, 0, 0, yOffset4 + 20),
				}, {
					Padding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, if primingText then 8 else 15),
						PaddingLeft = UDim.new(0, 8),
					}),
					TextContainer = React.createElement("Frame", {
						BackgroundTransparency = 1,
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, yOffset4),
					}, {
						InfoText = React.createElement(UIBlox.App.Text.StyledTextLabel, {
							fontStyle = props.promptStyle.Font.Body,
							colorStyle = props.promptStyle.Theme.TextEmphasis,
							textXAlignment = Enum.TextXAlignment.Left,
							textYAlignment = Enum.TextYAlignment.Top,
							size = UDim2.new(1, 0, 1, 0),
							text = micDeeplinkDirections,
							lineHeight = 1.25,
						}),
					}),
				})
				else nil,

			SpaceContainer = if not primingText
				then React.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 7,
					Size = UDim2.new(1, 0, 0, if micDeeplinkDirections then 40 else 20),
				})
				else nil,

			PrimingTextContainer = if primingText
				then React.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 8,
					Size = UDim2.new(1, 0, 0, yOffset3),
				}, {
					PrimingText = React.createElement(UIBlox.App.Text.StyledTextLabel, {
						fontStyle = props.promptStyle.Font.Body,
						colorStyle = props.promptStyle.Theme.TextDefault,
						textXAlignment = Enum.TextXAlignment.Left,
						textYAlignment = Enum.TextYAlignment.Top,
						size = UDim2.new(1, 0, 1, 0),
						text = primingText,
						lineHeight = 1.25,
					}),
				})
				else nil,

			SpaceContainerTemp = if primingText
				then React.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 9,
					Size = UDim2.new(1, 0, 0, 30),
				})
				else nil,

			ButtonContainer = React.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 10,
				Size = UDim2.new(1, 0, 0, 36),
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 12),
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				SecondaryButton = if props.settingsAppAvailable
					then React.createElement(Button, {
						buttonType = ButtonType.Secondary,
						layoutOrder = 1,
						size = UDim2.new(0.5, -5, 0, 36),
						text = text,
						onActivated = props.handleSecondaryActivated,
						Selectable = v2,
					})
					else nil,

				ConfirmButton = React.createElement(Button, {
					buttonType = ButtonType.PrimarySystem,
					layoutOrder = 2,
					size = UDim2.new(if props.settingsAppAvailable then 0.5 else 1, -5, 0, 36),
					text = if props.settingsAppAvailable then formatted else formatted2,
					onActivated = props.handlePrimaryActivated,
					Selectable = v2,
				}),
			}),
		}),
	})
end

if GetFFlagSupportGamepadNavInVoiceModals() then
	return (React.forwardRef(DevicePermissionsModal))
end
return DevicePermissionsModal