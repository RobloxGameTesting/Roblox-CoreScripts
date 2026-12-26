local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle

local TextButton = UIBlox.App.Button.TextButton

local CheckboxRow = require(script.Parent.CheckboxRow)

local ReportActionSelection = Roact.PureComponent:extend("ReportActionSelection")

local function fn() end

ReportActionSelection.defaultProps = {
	titleText = "Thanks for your report!",
	subtitleText = "We've received your report and will take action soon if needed. Your feedback helps keep our community safe.",
	instructionText = "Other steps you can take:",
	muteText = "Mute {DISPLAYNAME}(@username)",
	blockText = "Block {DISPLAYNAME}(@username)",
	doneText = "Done",
	showVoiceMuting = true,
	isVoiceMuted = false,
	isBlocked = false,
	onMuteCheckboxActivated = fn,
	onBlockCheckboxActivated = fn,
	onDoneActivated = fn,
	ZIndex = 1,
	uiScale = 1.3,
}

ReportActionSelection.validateProps = t.interface({
	titleText = t.string,
	subtitleText = t.string,
	instructionText = t.string,
	muteText = t.string,
	blockText = t.string,
	doneText = t.string,
	showVoiceMuting = t.boolean,
	isVoiceMuted = t.optional(t.boolean),
	isBlocked = t.optional(t.boolean),
	onMuteCheckboxActivated = t.optional(t.callback),
	onBlockCheckboxActivated = t.optional(t.callback),
	onDoneActivated = t.callback,
	ZIndex = t.number,
})

function ReportActionSelection:init()
	function self.onMuteCheckboxActivated(isVoiceMuted)
		self:setState({ isVoiceMuted = isVoiceMuted })

		self.props.onMuteCheckboxActivated(isVoiceMuted)
	end

	function self.onBlockCheckboxActivated(isBlocked)
		self:setState({ isBlocked = isBlocked })

		self.props.onBlockCheckboxActivated(isBlocked)
	end

	function self.onDoneActivated()
		self.props.onDoneActivated(self.state.isBlocked, self.state.isVoiceMuted)
	end

	self:setState({
		isVoiceMuted = self.props.isVoiceMuted,
		isBlocked = self.props.isBlocked,
	})
end

function ReportActionSelection:render()
	return withFoundationOrUIBloxStyle(function(tokens)
		return {
			Tokens = tokens,
			Theme = {
				Divider = {
					Color = tokens.Color.Stroke.Emphasis.Color3,
					Transparency = tokens.Color.Stroke.Emphasis.Transparency,
				},
				SystemPrimaryContent = {
					Color = tokens.Color.ActionSubEmphasis.Foreground.Color3,
					Transparency = tokens.Color.ActionSubEmphasis.Foreground.Transparency,
				},
				TextDefault = {
					Color = tokens.Color.Content.Default.Color3,
					Transparency = tokens.Color.Content.Default.Transparency,
				},
				TextEmphasis = {
					Color = tokens.Color.Content.Emphasis.Color3,
					Transparency = tokens.Color.Content.Emphasis.Transparency,
				},
			},
			Font = {
				BaseSize = 1,
				CaptionHeader = {
					Font = tokens.Typography.CaptionLarge.Font,
					RelativeSize = tokens.Typography.CaptionLarge.FontSize,
				},
				Header1 = {
					Font = tokens.Typography.HeadingSmall.Font,
					RelativeSize = tokens.Typography.HeadingSmall.FontSize,
				},
			},
		}
	end, function(props)
		local baseSize = props.Font.BaseSize

		return Roact.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			ZIndex = self.props.ZIndex,
		}, {
			uiScale = Roact.createElement("UIScale", { Scale = self.props.uiScale }),

			layout = Roact.createElement("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Top,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 22),
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			title = Roact.createElement("TextLabel", {
				Text = self.props.titleText,
				TextColor3 = props.Theme.TextEmphasis.Color,
				TextTransparency = props.Theme.TextEmphasis.Transparency,
				TextSize = props.Font.Header1.RelativeSize * baseSize,
				FontFace = normalizeFontFace(props.Tokens.Typography.HeadingSmall.Font),
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
				LayoutOrder = 1,
			}),

			subtitle = Roact.createElement("TextLabel", {
				Size = UDim2.fromOffset(612, 0),
				Text = self.props.subtitleText,
				TextColor3 = props.Theme.TextEmphasis.Color,
				TextTransparency = props.Theme.TextEmphasis.Transparency,
				TextSize = props.Font.CaptionHeader.RelativeSize * baseSize,
				FontFace = normalizeFontFace(props.Tokens.Typography.CaptionLarge.Font),
				TextWrapped = true,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 2,
			}),

			actions = Roact.createElement("Frame", {
				Size = UDim2.fromOffset(584, 0),
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 3,
			}, {
				layout = Roact.createElement("UIListLayout", {
					VerticalAlignment = Enum.VerticalAlignment.Top,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 18),
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),

				instruction = Roact.createElement("TextLabel", {
					Size = UDim2.fromScale(1, 0),
					Text = self.props.instructionText,
					TextColor3 = props.Theme.TextDefault.Color,
					TextTransparency = props.Theme.TextDefault.Transparency,
					TextSize = props.Font.CaptionHeader.RelativeSize * baseSize,
					FontFace = normalizeFontFace(props.Tokens.Typography.CaptionLarge.Font),
					TextXAlignment = Enum.TextXAlignment.Left,
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 1,
				}),

				muteCheckbox = self.props.showVoiceMuting and Roact.createElement(CheckboxRow, {
					height = 28,
					image = "icons/controls/microphone",
					descriptionText = self.props.muteText,
					actionDisabled = self.state.isBlocked,
					checkboxSelected = self.state.isBlocked or self.state.isVoiceMuted,
					onCheckboxActivated = self.onMuteCheckboxActivated,
					LayoutOrder = 2,
				}),

				div = self.props.showVoiceMuting and Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = props.Theme.Divider.Color,
					BackgroundTransparency = props.Theme.Divider.Transparency,
					BorderSizePixel = 0,
					LayoutOrder = 3,
				}),

				blockCheckbox = Roact.createElement(CheckboxRow, {
					height = 28,
					image = "icons/actions/block",
					descriptionText = self.props.blockText,
					checkboxSelected = self.state.isBlocked,
					onCheckboxActivated = self.onBlockCheckboxActivated,
					LayoutOrder = 4,
				}),

				doneContainer = Roact.createElement("Frame", {
					BackgroundColor3 = props.Theme.SystemPrimaryContent.Color,
					BackgroundTransparency = props.Theme.SystemPrimaryContent.Transparency,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 44),
					LayoutOrder = 5,
				}, {
					uiCorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),

					doneButton = Roact.createElement(TextButton, {
						size = UDim2.fromScale(1, 1),
						text = self.props.doneText,
						onActivated = self.onDoneActivated,
					}),
				}),
			}),
		})
	end)
end

return ReportActionSelection