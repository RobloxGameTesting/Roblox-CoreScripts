local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent4.Core
local parent5 = parent4.Parent
local Foundation = require(parent5.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local React = require(parent5.React)
local useStyle = require(core.Style.useStyle)
local useTextSizeOffset = require(parent4.Core.Style.useTextSizeOffset)

local Fonts = require(parent4.App.Style.Fonts)
local StyleTypes = require(parent4.App.Style.StyleTypes)
local setDefault = require(parent4.Utility.setDefault)

local function TileContentPanel(props)
	local style = useStyle()
	local settings = style.Settings
	local textSizeOffset = useTextSizeOffset()

	local v = if settings.ReducedMotion then 6 else 8
	local contentTitle = props.contentTitle
	local contentFooter = props.contentFooter
	local result = setDefault(props.textLineCount, 2)
	local result2 = setDefault(props.hasSidePadding, true)
	local offset, offset2, offset3, offset4

	if props.outerPadding == nil or type(props.outerPadding) == "number" then
		local result3 = setDefault(props.outerPadding, v)
		offset = result3
		offset2 = result3
		offset3 = result3
		offset4 = result3
	else
		offset = setDefault(props.outerPadding.Left, v)
		offset2 = setDefault(props.outerPadding.Right, v)
		offset3 = setDefault(props.outerPadding.Top, v)
		offset4 = setDefault(props.outerPadding.Bottom, v)
	end
	local offset5 = setDefault(props.titlePadding, v)
	local panelHeight = props.panelHeight
	local footerHeight = props.footerHeight

	local font = style.Font
	local result3 = setDefault(props.titleFont, font.Header2)
	local theme = style.Theme

	local y = (font.BaseSize + textSizeOffset) * result3.RelativeSize * result

	local textEmphasis = theme.TextEmphasis

	return React.createElement("Frame", {
		Size = UDim2.new(UDim.new(1, 0), panelHeight),
		BackgroundTransparency = 1,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, offset5),
		}),
		Padding = React.createElement("UIPadding", {
			PaddingLeft = if result2 then UDim.new(0, offset) else nil,
			PaddingRight = if result2 then UDim.new(0, offset2) else nil,
			PaddingTop = UDim.new(0, offset3),
			PaddingBottom = UDim.new(0, offset4),
		}),
		TitleText = if result > 0 and contentTitle and string.len(contentTitle) > 0
			then React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Text = contentTitle,
				FontFace = normalizeFontFace(result3.Font),
				TextSize = font.BaseSize * result3.RelativeSize,
				TextTransparency = textEmphasis.Transparency,
				TextColor3 = textEmphasis.Color,
				TextWrapped = true,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				LayoutOrder = 1,
			}, {
				UISizeConstraint = React.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(math.huge, y),
				}),
			})
			else nil,

		ContentFooter = if contentFooter
			then React.createElement("Frame", {
				Size = UDim2.new(UDim.new(1, 0), footerHeight),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 2,
			}, { contentFooter })
			else nil,
	})
end

return TileContentPanel