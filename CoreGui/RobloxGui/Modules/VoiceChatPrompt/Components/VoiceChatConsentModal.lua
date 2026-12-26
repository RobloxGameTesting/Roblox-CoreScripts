local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local React = require(CorePackages.Packages.React)
local t = require(CorePackages.Packages.t)
local ArgCheck = require(CorePackages.Workspace.Packages.ArgCheck)
local VoiceChat = require(CorePackages.Workspace.Packages.VoiceChat)

local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local Checkbox = Foundation.Checkbox
local GetTextSize = require(CorePackages.Workspace.Packages.Style).GetTextSize

local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local Images = UIBlox.App.ImageSet.Images

local Assets = require(script.Parent.Parent.Parent.InGameMenu.Resources.Assets)

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local Flags = VoiceChat.Flags
local GetFFlagSupportGamepadNavInVoiceModals = Flags.GetFFlagSupportGamepadNavInVoiceModals
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local GetFFlagDisablePVUpsellDataConsent = SharedFlags.GetFFlagDisablePVUpsellDataConsent

local text = RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.TurnOn")
local robloxTranslatorText = RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.NotNow")
local text2 = RobloxTranslator:FormatByKey("Feature.SettingsHub.Prompt.Subtitle.SelectingTurnOn")

local wrapped = ArgCheck.wrap(t.strictInterface({
	titleText = t.optional(t.string),
	bodyText = t.optional(t.string),
	handlePrimaryActivated = t.optional(t.callback),
	handleSecondaryActivated = t.optional(t.callback),
	Analytics = t.optional(t.table),
	showCheckbox = t.optional(t.boolean),
	promptStyle = t.optional(t.table),
	showPrompt = t.optional(t.boolean),
}))

local function VoiceChatConsentModal(props, p)
	assert(wrapped(props))

	local isChecked, setIsChecked = React.useState(false)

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

	local captionHeaderFont = props.promptStyle.Font.CaptionHeader.Font
	local product3 = props.promptStyle.Font.CaptionHeader.RelativeSize * props.promptStyle.Font.BaseSize
	local y3 = GetTextSize(text2, product3, captionHeaderFont, Vector2.new(325, math.huge), {
		addTemporaryPadding = false,
	}).Y
	local yOffset3 = 20 + y3

	local stop = if GetFFlagSupportGamepadNavInVoiceModals() then Enum.SelectionBehavior.Stop else nil
	local v = if GetFFlagSupportGamepadNavInVoiceModals() then true else nil

	return Roact.createElement("ScreenGui", {
		DisplayOrder = 8,
		IgnoreGuiInset = true,
		OnTopOfCoreBlur = true,
		Enabled = props.showPrompt,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		Overlay = Roact.createElement("TextButton", {
			AutoButtonColor = false,
			BackgroundColor3 = props.promptStyle.Theme.Overlay.Color,
			BackgroundTransparency = props.promptStyle.Theme.Overlay.Transparency,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			Text = "",
		}),
		DialogMainFrame = Roact.createElement(UIBlox.Core.ImageSet.ImageSetLabel, {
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
				yOffset
					+ 1
					+ yOffset2
					+ 14
					+ 36
					+ (if not GetFFlagDisablePVUpsellDataConsent() then 60 + yOffset3 else 0)
			),
			AutomaticSize = Enum.AutomaticSize.Y,
			SliceCenter = Assets.Images.RoundedRect.SliceCenter,

			SelectionBehaviorDown = stop,
			SelectionBehaviorLeft = stop,
			SelectionBehaviorRight = stop,
			SelectionBehaviorUp = stop,
			SelectionGroup = v,
			ref = if GetFFlagSupportGamepadNavInVoiceModals() then p else nil,
		}, {
			Padding = Roact.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 20),
				PaddingLeft = UDim.new(0, 20),
				PaddingRight = UDim.new(0, 20),
			}),
			Layout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			TitleTextContainer = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, yOffset),
				AutomaticSize = Enum.AutomaticSize.Y,
			}, {
				TitleText = Roact.createElement(UIBlox.App.Text.StyledTextLabel, {
					fontStyle = props.promptStyle.Font.Header1,
					colorStyle = props.promptStyle.Theme.SystemPrimaryDefault,
					textXAlignment = Enum.TextXAlignment.Center,
					size = UDim2.new(1, 0, 1, 0),
					text = props.titleText,
				}),
			}),
			Divider = Roact.createElement("Frame", {
				BackgroundColor3 = props.promptStyle.Theme.Divider.Color,
				BackgroundTransparency = props.promptStyle.Theme.Divider.Transparency,
				BorderSizePixel = 0,
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 1),
			}),
			DividerSpaceContainer = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 3,
				Size = UDim2.new(1, 0, 0, 7),
			}),
			BodyTextContainer = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 4,
				Size = UDim2.new(1, 0, 0, yOffset2),
			}, {
				BodyText = Roact.createElement(UIBlox.App.Text.StyledTextLabel, {
					fontStyle = props.promptStyle.Font.Body,
					colorStyle = props.promptStyle.Theme.TextDefault,
					textXAlignment = Enum.TextXAlignment.Left,
					size = UDim2.new(1, 0, 1, 0),
					text = props.bodyText,
					lineHeight = 1.2,
				}),
			}),
			InfoTextContainer = if not GetFFlagDisablePVUpsellDataConsent()
				then Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 5,
					Size = UDim2.new(1, 0, 0, yOffset3 + 20),
				}, {
					Padding = Roact.createElement("UIPadding", { PaddingTop = UDim.new(0, 15) }),
					Layout = Roact.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Top,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
					}),
					Checkbox = props.showCheckbox and Roact.createElement(Checkbox, {
						label = "",
						isChecked = isChecked,
						isDisabled = false,
						onActivated = function(p)
							setIsChecked(p)
						end,
						LayoutOrder = 1,
					}),
					TextContainer = Roact.createElement("Frame", {
						BackgroundTransparency = 1,
						LayoutOrder = 2,
						Size = UDim2.new(if props.showCheckbox then 0.95 else 1, 0, 0, yOffset3),
					}, {
						Padding = props.showCheckbox
							and Roact.createElement("UIPadding", { PaddingLeft = UDim.new(0, 10) }),
						InfoText = Roact.createElement(UIBlox.App.Text.StyledTextLabel, {
							fontStyle = props.promptStyle.Font.CaptionHeader,
							colorStyle = props.promptStyle.Theme.TextDefault,
							textXAlignment = Enum.TextXAlignment.Left,
							textYAlignment = Enum.TextYAlignment.Top,
							size = UDim2.new(1, 0, 1, 0),
							text = text2,
							lineHeight = 1.15,
						}),
					}),
				})
				else nil,

			SpaceContainer = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 6,
				Size = UDim2.new(1, 0, 0, 10),
			}),
			ButtonContainer = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 7,
				Size = UDim2.new(1, 0, 0, 36),
				AutomaticSize = Enum.AutomaticSize.Y,
			}, {
				Layout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 12),
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				SecondaryButton = Roact.createElement(Button, {
					buttonType = ButtonType.Secondary,
					layoutOrder = 1,
					size = UDim2.new(0.5, -5, 0, 36),
					text = robloxTranslatorText,
					onActivated = props.handleSecondaryActivated,
					Selectable = v,
				}),
				ConfirmButton = Roact.createElement(Button, {
					buttonType = ButtonType.PrimarySystem,
					layoutOrder = 2,
					size = UDim2.new(0.5, -5, 0, 36),
					text = text,
					isDisabled = props.showCheckbox and not isChecked,
					onActivated = props.handlePrimaryActivated,
					Selectable = v,
				}),
			}),
		}),
	})
end

if GetFFlagSupportGamepadNavInVoiceModals() then
	return (React.forwardRef(VoiceChatConsentModal))
end
return VoiceChatConsentModal