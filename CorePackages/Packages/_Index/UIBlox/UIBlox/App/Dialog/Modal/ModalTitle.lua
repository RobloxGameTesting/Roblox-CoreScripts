local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent4.Core
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local Cryo = require(parent5.Cryo)

local Images = require(parent3.ImageSet.Images)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local Controllable = require(core.Control.Controllable)
local GenericTextLabel = require(core.Text.GenericTextLabel.GenericTextLabel)
local withStyle = require(parent4.Core.Style.withStyle)
local CloseButtonIcon = require(script.Parent.Enum.CloseButtonIcon)

local ModalTitle = Roact.PureComponent:extend("ModalTitle")

ModalTitle.validateProps = t.strictInterface({
	title = t.string,
	position = t.optional(t.UDim2),
	anchor = t.optional(t.Vector2),
	closeButtonIcon = t.optional(CloseButtonIcon.isEnumValue),
	onCloseClicked = t.optional(t.callback),
	titleBackgroundImageProps = t.optional(t.strictInterface({
		image = t.string,
		imageHeight = t.number,
		text = t.optional(t.string),
	})),
	onTitleSizeChanged = t.optional(t.callback),
})

ModalTitle.defaultProps = {
	title = "",
	position = UDim2.new(0.5, 0, 0, 0),
	anchor = Vector2.new(0.5, 0),
	closeButtonIcon = CloseButtonIcon.Close,
}

function ModalTitle:GetHeight(): number
	return 48
end

local function getCloseButtonIcon(closeButtonIcon): string? -- 1 equivalent call inferred from this helper
	if closeButtonIcon == CloseButtonIcon.Close then
		return "icons/navigation/close"
	elseif closeButtonIcon == CloseButtonIcon.Back then
		return "icons/actions/cycleLeft"
	end

	return nil
end

local function renderBackgroundImage(props, p, children)
	local text = props.text

	local v = text and #text > 0
	local v2 = text and #text > 0

	local imageHeight = math.clamp(props.imageHeight, 48, 261)

	if v then
		imageHeight += 8
		children = Cryo.Dictionary.join(children, {
			UICorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		})
	end

	if text and #text > 0 then
		children = Cryo.Dictionary.join(children, {
			BackgroundText = Roact.createElement(GenericTextLabel, {
				Size = UDim2.new(1, 0, 1, -56),
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 48),
				fontStyle = p.Font.Body,
				colorStyle = p.Theme.TextEmphasis,
				RichText = true,
				Text = text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 2,
			}),
		})
	end

	if v2 then
		children = Cryo.Dictionary.join(children, {
			BackgroundTextShadow = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, if v then -8 else 0),
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 0,
				ZIndex = 1,
			}, {
				UIGradient = Roact.createElement("UIGradient", {
					Color = ColorSequence.new(Color3.new(0, 0, 0)),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.6, 0.25),
						NumberSequenceKeypoint.new(1, 1),
					}),
					Rotation = 90,
				}),
			}),
		})
	end

	local titleBackground = Roact.createElement(ImageSetComponent.Label, {
		AnchorPoint = Vector2.new(0, 0),
		Size = UDim2.new(1, 0, 0, imageHeight),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		BorderSizePixel = 0,
		Image = props.image,
		ImageColor3 = Color3.fromRGB(255, 255, 255),
	}, children)

	if v then
		titleBackground = Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(1, 0, 0, imageHeight - 8),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
		}, { TitleBackground = titleBackground })
	end

	return titleBackground
end

function ModalTitle:render()
	local titleBackgroundImageProps = self.props.titleBackgroundImageProps

	return withStyle(function(p)
		local font = p.Font
		local theme = p.Theme

		local textSize = font.BaseSize * font.Header1.RelativeSize

		local titleText = Roact.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 48),
			BackgroundTransparency = 1,
			[Roact.Change.AbsoluteSize] = self.props.onTitleSizeChanged,
		}, {
			CloseButton = self.props.onCloseClicked and Roact.createElement(Controllable, {
				controlComponent = {
					component = ImageSetComponent.Button,
					props = {
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0, 32, 0.5, 0),
						Size = UDim2.new(0, 48, 0, 48),
						[Roact.Event.Activated] = self.props.onCloseClicked,
					},
					children = {
						InputFillImage = Roact.createElement(ImageSetComponent.Label, {
							BackgroundTransparency = 1,
							Size = UDim2.new(0, 36, 0, 36),
							Image = Images[getCloseButtonIcon(self.props.closeButtonIcon)], -- inferred equivalent call
							ImageColor3 = theme.IconEmphasis.Color,
							ImageTransparency = theme.IconEmphasis.Transparency,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0.5, 0),
						}),
					},
				},
				onStateChanged = function(...) end,
			}) or nil,
			Title = Roact.createElement(GenericTextLabel, {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, -104, 1, 0),
				colorStyle = theme.TextEmphasis,
				fontStyle = font.Header1,
				LayoutOrder = 1,
				Text = self.props.title,
				TextSize = textSize,
				TextWrapped = true,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, {
				Padding = Roact.createElement("UIPadding", {
					PaddingTop = UDim.new(0, 8),
					PaddingBottom = UDim.new(0, 8),
				}),
			}),
			Underline = not titleBackgroundImageProps and Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = theme.Divider.Color,
				BackgroundTransparency = theme.Divider.Transparency,
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 1),
			}),
		})

		if titleBackgroundImageProps then
			return renderBackgroundImage(titleBackgroundImageProps, p, { TitleText = titleText })
		end
		return titleText
	end)
end

return ModalTitle