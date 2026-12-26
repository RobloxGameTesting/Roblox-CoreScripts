local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")

local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local FFlagLuaAppAlignHeroUnitBottomRowCtaButton = require(parent.SharedFlags).FFlagLuaAppAlignHeroUnitBottomRowCtaButton
local FFlagLuaAppHeroUnitSecondaryLabelText = require(ServerDrivenUi.FFlagLuaAppHeroUnitSecondaryLabelText)

local function SduiHeroUnitBottomRow(props)
	local layoutOrder = props.layoutOrder
	local zIndex = props.zIndex
	local position = props.position

	local tokens = useTokens()

	local small =
		if FFlagLuaAppHeroUnitSecondaryLabelText then tokens.Typography.CaptionSmall else tokens.Typography.BodySmall

	local color3 = if FFlagLuaAppHeroUnitSecondaryLabelText
		then tokens.DarkMode.Content.Muted.Color3
		else tokens.Color.Extended.Gray.Gray_400.Color3

	local fontSize
	local size_400
	local x
	local fontFace
	local font
	if FFlagLuaAppHeroUnitSecondaryLabelText then
		fontSize = small.FontSize
		size_400 = tokens.Size.Size_400
		x = tokens.Size.Size_2500 * 3
		fontFace = React.useMemo(function()
			return (normalizeFontFace(small.Font))
		end, { small.Font })
		font = React.useMemo(function()
			local currentFontFace = fontFace
			return Font.new(currentFontFace.Family, Enum.FontWeight.SemiBold, currentFontFace.Style)
		end, { fontFace })
	end

	local label = React.useMemo(
		function()
			if props.rightLabelContent then
				return React.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, 0, 1, 0),
				}, { Content = props.rightLabelContent })
			end
			if
				props.labelText and props.labelText ~= ""
				or FFlagLuaAppHeroUnitSecondaryLabelText and props.secondaryLabelText and props.secondaryLabelText ~= ""
			then
				if FFlagLuaAppHeroUnitSecondaryLabelText then
					local labelText = props.labelText
					local secondaryLabelText = props.secondaryLabelText
					local textSize = fontSize
					local yOffset = size_400
					return React.createElement("Frame", {
						AutomaticSize = Enum.AutomaticSize.Y,
						Size = UDim2.new(1, 0, 0, 0),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						AnchorPoint = Vector2.new(1, 1),
						Position = UDim2.new(1, 0, 1, 0),
					}, {
						UIListLayout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Vertical,
							HorizontalAlignment = Enum.HorizontalAlignment.Right,
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),
						MaturityLabel = if labelText and labelText ~= ""
							then React.createElement("TextLabel", {
								AutomaticSize = Enum.AutomaticSize.X,
								Size = UDim2.new(0, 0, 0, small.FontSize * small.LineHeight),
								BackgroundTransparency = 1,
								LayoutOrder = 1,
								Text = labelText,
								TextSize = small.FontSize,
								FontFace = font,
								TextColor3 = color3,
								TextXAlignment = Enum.TextXAlignment.Right,
								TextTruncate = Enum.TextTruncate.SplitWord,
							})
							else nil,

						SecondaryLabel = if secondaryLabelText and secondaryLabelText ~= ""
							then React.createElement("TextLabel", {
								AutomaticSize = Enum.AutomaticSize.Y,
								Size = UDim2.new(1, 0, 0, yOffset),
								BackgroundTransparency = 1,
								LayoutOrder = 2,
								Text = secondaryLabelText,
								TextSize = textSize,
								LineHeight = small.LineHeight,
								FontFace = fontFace,
								TextColor3 = color3,
								TextXAlignment = Enum.TextXAlignment.Right,
								TextWrapped = true,
								TextTruncate = Enum.TextTruncate.SplitWord,
							}, {
								UISizeConstraint = React.createElement("UISizeConstraint", {
									MaxSize = Vector2.new(
										x,
										math.max(yOffset, textSize * small.LineHeight * 2)
									),
								}),
							})
							else nil,
					})
				end

				return React.createElement("TextLabel", {
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.new(0, 0, 0, small.FontSize * small.LineHeight),
					BackgroundTransparency = 1,
					Text = props.labelText,
					TextSize = small.FontSize,
					FontFace = normalizeFontFace(small.Font),
					TextColor3 = color3,
					TextXAlignment = Enum.TextXAlignment.Right,
					TextTruncate = Enum.TextTruncate.SplitWord,
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, 0, 1, 0),
				})
			end
			return nil
		end,
		{
			props.rightLabelContent,
			props.labelText,
			small,
			color3,
			if FFlagLuaAppHeroUnitSecondaryLabelText then props.secondaryLabelText else nil,
			if FFlagLuaAppHeroUnitSecondaryLabelText then fontSize else nil,
			if FFlagLuaAppHeroUnitSecondaryLabelText then size_400 else nil,
			if FFlagLuaAppHeroUnitSecondaryLabelText then x else nil,
			if FFlagLuaAppHeroUnitSecondaryLabelText then fontFace else nil,
			if FFlagLuaAppHeroUnitSecondaryLabelText then font else nil,
		}
	)

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, tokens.Size.Size_1000),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
		ZIndex = zIndex,
		Position = position,
		[React.Tag] = if props.testId then `data-testid={props.testId}` else nil,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
			ItemLineAlignment = if FFlagLuaAppAlignHeroUnitBottomRowCtaButton
				then Enum.ItemLineAlignment.Automatic
				else Enum.ItemLineAlignment.Center,
		}),
		CTAButtonContainer = if FFlagLuaAppAlignHeroUnitBottomRowCtaButton
			then props.ctaButton
			else React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 1,
			}, { ButtonContent = props.ctaButton }),
		LabelContainer = React.createElement("Frame", {
			LayoutOrder = 2,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
		}, {
			UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
			Label = label,
		}),
	})
end

return React.memo(SduiHeroUnitBottomRow)