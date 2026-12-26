local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local Otter = require(parent5.Otter)

local withStyle = require(parent4.Core.Style.withStyle)
local Images = require(parent3.ImageSet.Images)
local Label = require(parent4.Core.ImageSet.ImageSetComponent).Label
local GenericTextLabel = require(parent4.Core.Text.GenericTextLabel.GenericTextLabel)
local GetTextSize = require(parent4.Core.Text.GetTextSize)
local GetTextHeight = require(parent4.Core.Text.GetTextHeight)

local divideTransparency = require(parent4.Utility.divideTransparency)
local lerp = require(parent4.Utility.lerp)

local TooltipOrientation = require(parent.Enum.TooltipOrientation)
local getPositionInfo = require(parent.getPositionInfo)

local images = {
	[TooltipOrientation.Bottom] = Images["component_assets/triangleUp_16"],
	[TooltipOrientation.Top] = Images["component_assets/triangleDown_16"],
	[TooltipOrientation.Right] = Images["component_assets/triangleLeft_16"],
	[TooltipOrientation.Left] = Images["component_assets/triangleRight_16"],
}

local options = {
	frequency = 50,
	dampingRatio = 1,
}

local TooltipContainer = Roact.PureComponent:extend("TooltipContainer")

TooltipContainer.validateProps = t.strictInterface({
	triggerPosition = t.Vector2,
	triggerSize = t.Vector2,
	bodyText = t.string,
	headerText = t.optional(t.string),
	screenSize = t.optional(t.Vector2),
	position = t.optional(t.UDim2),
	orientation = t.optional(TooltipOrientation.isEnumValue),
	isDirectChild = t.optional(t.boolean),
})

TooltipContainer.defaultProps = {
	screenSize = Vector2.new(10000, 10000),
	orientation = TooltipOrientation.Bottom,
	isDirectChild = false,
}

function TooltipContainer:init()
	self.visible = true

	local v
	self.progress, v = Roact.createBinding(0)

	self.progressMotor = Otter.createSingleMotor(0)
	self.progressMotor:onStep(v)
	self.progressMotor:setGoal(Otter.spring(1, options))
end

function TooltipContainer:render()
	return withStyle(function(p)
		local font = p.Font
		local theme = p.Theme

		local captionHeader = font.CaptionHeader
		local captionBody = font.CaptionBody

		local product = font.BaseSize * font.CaptionBody.RelativeSize

		local x = GetTextSize(self.props.bodyText, product, captionBody.Font, Vector2.new()).X
		if self.props.headerText then
			local x2 = GetTextSize(
				self.props.headerText,
				font.BaseSize * captionHeader.RelativeSize,
				captionHeader.Font,
				Vector2.new()
			).X
			x = math.max(x, x2)
		end
		local clamped = math.min(x, 216)
		local xOffset = clamped + 24

		local textHeight = GetTextHeight(self.props.bodyText, captionBody.Font, product, clamped)
		local textHeight2 = self.props.headerText
			and GetTextHeight(self.props.headerText, captionHeader.Font, product, clamped)
			or 0

		local yOffset = self.props.headerText and textHeight2 + textHeight + 24 + 4 or textHeight + 24

		local positionInfo = getPositionInfo(
			xOffset,
			yOffset,
			self.props.orientation,
			self.props.triggerPosition,
			self.props.triggerSize,
			self.props.screenSize,
			self.props.position
		)

		local position = self.progress:map(function(alpha)
			local position
			if self.props.position then
				position = self.props.position
			else
				position = self.props.isDirectChild and positionInfo.position or positionInfo.absolutePosition
			end

			local position2 = position + positionInfo.animatedDistance
			return position:lerp(position2, alpha)
		end)

		local mapped = self.progress:map(function(value)
			local transparency = theme.BackgroundMuted.Transparency

			return lerp(1, divideTransparency(transparency, 1), value)
		end)

		local textTransparency = self.progress:map(function(value)
			local transparency = theme.TextEmphasis.Transparency

			return lerp(1, divideTransparency(transparency, 2), value)
		end)

		return Roact.createElement("Frame", {
			Visible = self.visible,
			Position = position,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = positionInfo.fillDirection == Enum.FillDirection.Vertical and UDim2.fromOffset(xOffset, yOffset + 8)
				or UDim2.fromOffset(xOffset + 8, yOffset),
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = positionInfo.fillDirection,
			}),
			CaretFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = positionInfo.caretFrameSize,
				LayoutOrder = positionInfo.caretLayoutOrder,
			}, {
				Caret = Roact.createElement(Label, {
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Position = positionInfo.caretPosition,
					AnchorPoint = positionInfo.caretAnchorPoint,
					Size = positionInfo.caretImageSize,
					Image = images[positionInfo.updatedOrientation],
					ImageColor3 = theme.BackgroundMuted.Color,
					ImageTransparency = mapped,
					[Roact.Ref] = self.caretRef,
				}),
			}),
			Content = Roact.createElement("TextButton", {
				AutoButtonColor = false,
				Text = "",
				Selectable = false,
				Size = UDim2.fromOffset(xOffset, yOffset),
				BackgroundColor3 = theme.BackgroundMuted.Color,
				BackgroundTransparency = mapped,
				BorderSizePixel = 0,
				LayoutOrder = positionInfo.contentLayoutOrder,
			}, {
				VerticalLayout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
					Padding = UDim.new(0, 4),
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				Padding = Roact.createElement("UIPadding", {
					PaddingTop = UDim.new(0, 12),
					PaddingBottom = UDim.new(0, 12),
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 12),
				}),
				Header = self.props.headerText and Roact.createElement(GenericTextLabel, {
					colorStyle = theme.TextEmphasis,
					fontStyle = captionHeader,
					LayoutOrder = 1,
					Text = self.props.headerText,
					TextTransparency = textTransparency,
					TextXAlignment = Enum.TextXAlignment.Left,
					Size = UDim2.new(1, 0, 0, textHeight2),
				}),
				Body = Roact.createElement(GenericTextLabel, {
					colorStyle = theme.TextDefault,
					fontStyle = captionBody,
					LayoutOrder = 2,
					Text = self.props.bodyText,
					TextTransparency = textTransparency,
					TextXAlignment = Enum.TextXAlignment.Left,
					Size = UDim2.new(1, 0, 0, textHeight),
				}),
			}),
		})
	end)
end

function TooltipContainer:didMount()
	self.progressMotor:start()
end

function TooltipContainer:didUpdate(p, _)
	if p.triggerPosition ~= self.props.triggerPosition then
		if
			self.props.triggerPosition.Y < 0
			or self.props.triggerPosition.Y + self.props.triggerSize.Y > self.props.screenSize.Y
		then
			self.visible = false
		else
			self.visible = true
		end
	end
end

function TooltipContainer:willUnmount()
	self.progressMotor:destroy()
	self.progressMotor = nil
end

return TooltipContainer