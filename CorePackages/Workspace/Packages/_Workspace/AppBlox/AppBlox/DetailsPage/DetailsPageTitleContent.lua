local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local UIBlox = require(parent.UIBlox)

local withStyle = UIBlox.Core.Style.withStyle

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel

local Roact = require(parent.Roact)
local t = require(parent.t)
local GetTextSize = require(parent.Style).GetTextSize

local DetailsPageTitleContent = Roact.PureComponent:extend("DetailsPageTitleContent")

DetailsPageTitleContent.validateProps = t.strictInterface({
	titleText = t.optional(t.string),
	subTitleText = t.optional(t.string),
	renderInfoContent = t.optional(t.callback),
	layoutOrder = t.optional(t.number),
	verticalAlignment = t.optional(t.enum(Enum.VerticalAlignment)),
})

function DetailsPageTitleContent:init()
	self.state = { containerWidth = nil }
	function self.onContainerSizeChange(guiObject)
		self:setState(function(_, _)
			return { containerWidth = guiObject.AbsoluteSize.X }
		end)
	end
	function self.getTextSize(titleText, title, p)
		local baseSize = p.Font.BaseSize
		local product = title.RelativeSize * baseSize
		local vector2 = Vector2.new(10000, 10000)
		return GetTextSize(titleText, product, title.Font, vector2)
	end
end

function DetailsPageTitleContent:render()
	return withStyle(function(p)
		local theme = p.Theme
		local font = p.Font
		local udim = UDim2.new(0, 0, 1, 0)
		if self.props.titleText then
			local textSize = self.getTextSize(self.props.titleText, font.Title, p)
			local yOffset = textSize.Y * 1
			if self.state.containerWidth ~= nil and textSize.X >= self.state.containerWidth then
				udim = UDim2.new(0, 0, 0, yOffset * 2)
			else
				udim = UDim2.new(0, 0, 0, yOffset)
			end
		end
		return Roact.createElement("Frame", {
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
			[Roact.Change.AbsoluteSize] = self.onContainerSizeChange,
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = self.props.layoutOrder,
		}, {
			ListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				VerticalAlignment = self.props.verticalAlignment,
			}),
			Title = self.props.titleText and Roact.createElement(StyledTextLabel, {
				text = self.props.titleText,
				size = udim,
				automaticSize = Enum.AutomaticSize.X,
				fontStyle = font.Title,
				colorStyle = theme.TextEmphasis,
				textTruncate = Enum.TextTruncate.AtEnd,
				lineHeight = 1,
				fluidSizing = false,
				layoutOrder = 1,
				richText = false,
			}) or nil,
			SubTitle = self.props.subTitleText and Roact.createElement(StyledTextLabel, {
				text = self.props.subTitleText,
				fontStyle = font.Header2,
				colorStyle = theme.TextMuted,
				automaticSize = Enum.AutomaticSize.XY,
				layoutOrder = 2,
				richText = false,
			}) or nil,
			CustomContentComponentFrame = self.props.renderInfoContent and Roact.createElement("Frame", {
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = 3,
			}, { CustomContent = self.props.renderInfoContent() }) or nil,
		})
	end)
end

return DetailsPageTitleContent