local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)
local Cryo = require(parent4.Cryo)

local StyleTypes = require(parent2.Style.StyleTypes)
local Fonts = require(parent2.Style.Fonts)
local useStyle = require(parent3.Core.Style.useStyle)
local GenericTextLabel = require(parent3.Core.Text.GenericTextLabel.GenericTextLabel)
local GetTextSize = require(parent3.Core.Text.GetTextSize)
local ThreeSectionBar = require(parent3.Core.Bar.ThreeSectionBar)

local v = {
	barHeight = 48,
	title = "",
	isTitleCentered = true,
	isSecondary = false,
	isOnMedia = false,
	hasDivider = false,
}

local function useHeaderBarStyle(data, style)
	local tokens = style.Tokens
	local theme = style.Theme

	local backgroundStyle = data.backgroundStyle
	local backgroundTransparency = data.backgroundTransparency
	local isOnMedia = data.isOnMedia
	local backgroundStyle2 = React.useMemo(function()
		if isOnMedia then
			return {}
		end

		local backgroundStyle2 = backgroundStyle or {
			Color3 = theme.BackgroundDefault.Color,
			Transparency = theme.BackgroundDefault.Transparency,
		}

		if backgroundTransparency then
			backgroundStyle2.Transparency = backgroundTransparency
		end
		return backgroundStyle2
	end, { isOnMedia, backgroundStyle, backgroundTransparency, theme })

	local paddingTop = data.paddingTop
	local paddingRight = data.paddingRight
	local paddingBottom = data.paddingBottom
	local paddingLeft = data.paddingLeft
	local margin = data.margin
	local padding = React.useMemo(function()
		local state = {
			Top = paddingTop or UDim.new(0, tokens.Size.Size_200),
			Right = paddingRight or UDim.new(0, tokens.Size.Size_500),
			Bottom = paddingBottom or UDim.new(0, tokens.Size.Size_200),
			Left = paddingLeft or UDim.new(0, tokens.Size.Size_500),
		}
		if margin then
			state.Left = UDim.new(0, margin)
			state.Right = UDim.new(0, margin)
		end

		return state
	end, { paddingTop, paddingRight, paddingBottom, paddingLeft, margin, tokens })

	return {
		BackgroundStyle = backgroundStyle2,
		Padding = padding,
	}
end

local function useRenderLeft(data, style)
	return React.useMemo(function()
		local title = data.title
		local renderLeft = data.renderLeft
		local isTitleCentered = data.isTitleCentered
		local isSecondary = data.isSecondary
		local shouldHideSecondaryLeftItem = data.shouldHideSecondaryLeftItem
		local flag = renderLeft == nil or renderLeft == React.None
		local tokens = style.Tokens

		local renderLeft2 = data.renderLeft
		if flag and string.len(title) > 0 then
			renderLeft2 = function(p)
				local joined = Cryo.Dictionary.join(p.children, {
					TextPadding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, tokens.Size.Size_50),
						PaddingBottom = UDim.new(0, tokens.Size.Size_50),
					}),
				})
				return React.createElement(React.Fragment, nil, {
					Text = React.createElement(GenericTextLabel, {
						fluidSizing = true,
						Text = title,
						TextXAlignment = Enum.TextXAlignment.Left,
						fontStyle = tokens.Typography.HeadingLarge,
						colorStyle = tokens.Color.Content.Emphasis,
					}, joined),
				})
			end
		elseif isSecondary and not shouldHideSecondaryLeftItem and string.len(title) > 0 then
			local theme = style.Theme
			local font = style.Font
			local header2 = font.Header2
			local yOffset = header2.RelativeSize * font.BaseSize

			renderLeft2 = function()
				return React.createElement(React.Fragment, nil, {
					Text = React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, yOffset),
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
					}, {
						Layout = React.createElement("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
							FillDirection = Enum.FillDirection.Horizontal,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							Padding = UDim.new(0, 12),
						}),
						Left = React.createElement("Frame", {
							LayoutOrder = 1,
							Selectable = false,
							Size = UDim2.fromOffset(0, 0),
							BorderSizePixel = 0,
							BackgroundTransparency = 1,
							AutomaticSize = Enum.AutomaticSize.XY,
						}, {
							LeftContent = if renderLeft then renderLeft() else nil,
						}),
						Divider = React.createElement("Frame", {
							LayoutOrder = 2,
							Selectable = false,
							BackgroundColor3 = theme.Divider.Color,
							BackgroundTransparency = theme.Divider.Transparency,
							BorderSizePixel = 0,
							Size = UDim2.new(0, 1, 1, 0),
						}),
						TextLabel = React.createElement(GenericTextLabel, {
							LayoutOrder = 3,
							Selectable = false,
							ClipsDescendants = true,
							Text = title,
							TextTruncate = Enum.TextTruncate.AtEnd,
							TextWrapped = false,
							TextXAlignment = Enum.TextXAlignment.Left,
							fontStyle = header2,
							colorStyle = theme.TextEmphasis,
						}),
					}),
				})
			end
		elseif not isSecondary and not isTitleCentered then
			local headingSmall = tokens.Typography.HeadingSmall
			local fontSize = headingSmall.FontSize

			renderLeft2 = function()
				return React.createElement(React.Fragment, nil, {
					LeftFrame = React.createElement("Frame", {
						Selectable = false,
						Size = UDim2.new(1, 0, 0, fontSize),
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
					}, {
						Layout = React.createElement("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
							FillDirection = Enum.FillDirection.Horizontal,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							Padding = UDim.new(0, tokens.Size.Size_300),
						}),
						Left = React.createElement("Frame", {
							LayoutOrder = 1,
							Selectable = false,
							Size = UDim2.fromOffset(0, 0),
							BorderSizePixel = 0,
							BackgroundTransparency = 1,
							AutomaticSize = Enum.AutomaticSize.XY,
						}, {
							LeftContent = if renderLeft then renderLeft() else nil,
						}),
						TextLabel = React.createElement(GenericTextLabel, {
							LayoutOrder = 2,
							Selectable = false,
							ClipsDescendants = true,
							Text = title,
							TextTruncate = Enum.TextTruncate.AtEnd,
							TextWrapped = false,
							TextXAlignment = Enum.TextXAlignment.Left,
							fontStyle = headingSmall,
							colorStyle = tokens.Color.Content.Emphasis,
						}, {
							TextPadding = React.createElement("UIPadding", {
								PaddingTop = UDim.new(0, tokens.Size.Size_50),
								PaddingBottom = UDim.new(0, tokens.Size.Size_50),
							}),
						}),
					}),
				})
			end
		end

		return renderLeft2
	end, {
		data.title,
		data.isTitleCentered,
		data.renderLeft,
		data.isSecondary,
		data.shouldHideSecondaryLeftItem,
		style,
	})
end

local function HeaderBar(p)
	local joined = Cryo.Dictionary.join(v, p)
	local style = useStyle()
	local tokens = style.Tokens

	local title = joined.title
	local renderCenter = joined.renderCenter
	local renderRight = joined.renderRight
	local isTitleCentered = joined.isTitleCentered
	local isSecondary = joined.isSecondary
	local onHeaderActivated = joined.onHeaderActivated
	local contentPaddingRight = joined.contentPaddingRight
	local automaticHeight = joined.automaticHeight
	local isOnMedia = joined.isOnMedia
	local zIndex = joined.zIndex
	local hasDivider = joined.hasDivider
	local flag = joined.renderLeft == nil or joined.renderLeft == React.None

	local renderLeft = useRenderLeft(joined, style)

	local renderCenter2 = React.useMemo(function()
		local currentRenderCenter = renderCenter

		if not currentRenderCenter and not flag and not isSecondary and isTitleCentered then
			local headingSmall = tokens.Typography.HeadingSmall
			local fontSize = headingSmall.FontSize
			currentRenderCenter = function()
				return React.createElement(GenericTextLabel, {
					Selectable = false,
					ClipsDescendants = true,
					Size = UDim2.new(1, 0, 0, fontSize),
					Text = title,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextWrapped = false,
					fontStyle = headingSmall,
					colorStyle = tokens.Color.Content.Emphasis,
				}, {
					TextPadding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, tokens.Size.Size_50),
						PaddingBottom = UDim.new(0, tokens.Size.Size_50),
					}),
				})
			end
		end
		return currentRenderCenter
	end, { renderCenter, flag, isSecondary, isTitleCentered, tokens, title })

	local estimatedCenterWidth = React.useMemo(function()
		if renderLeft and renderCenter and renderRight then
			return 0
		end

		if not renderCenter and not flag and not isSecondary and isTitleCentered then
			local headingSmall = tokens.Typography.HeadingSmall
			local fontSize = headingSmall.FontSize
			return GetTextSize(title, fontSize, headingSmall.Font, Vector2.new(math.huge, math.huge)).X
		end

		return math.huge
	end, { title, isTitleCentered, flag, renderLeft, renderCenter, renderRight, isSecondary, tokens })

	local contentPaddingRight2 = React.useMemo(function()
		if contentPaddingRight then
			return contentPaddingRight
		end

		if flag then
			return UDim.new(0, 0)
		end

		return UDim.new(0, tokens.Size.Size_600)
	end, { contentPaddingRight, flag, tokens })

	local headerBarStyle = useHeaderBarStyle(joined, style)
	local backgroundStyle = headerBarStyle.BackgroundStyle
	local padding = headerBarStyle.Padding
	local yOffset = if isOnMedia then joined.barHeight + tokens.Size.Size_1000 else joined.barHeight

	local barHeight
	if automaticHeight then
		barHeight = 0
	else
		barHeight = math.max(0, joined.barHeight - padding.Top.Offset - padding.Bottom.Offset)
	end

	return React.createElement("Frame", {
		Selectable = false,
		Size = UDim2.new(1, 0, 0, yOffset),
		BorderSizePixel = 0,
		BackgroundColor3 = backgroundStyle.Color3,
		BackgroundTransparency = backgroundStyle.Transparency,
		AutomaticSize = if automaticHeight then Enum.AutomaticSize.Y else nil,
		ZIndex = zIndex,
	}, {
		Gradient = if isOnMedia
			then React.createElement("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
					ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0)),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.7),
					NumberSequenceKeypoint.new(1, 1),
				}),
			})
			else nil,

		OnMediaExtendedHeight = if isOnMedia
			then React.createElement("UIPadding", {
				PaddingBottom = UDim.new(0, tokens.Size.Size_1000),
			})
			else nil,

		Bar = React.createElement("Frame", {
			Selectable = false,
			Size = UDim2.fromScale(1, 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingTop = padding.Top,
				PaddingRight = padding.Right,
				PaddingBottom = padding.Bottom,
				PaddingLeft = padding.Left,
			}),
			ThreeSectionBar = React.createElement(ThreeSectionBar, {
				BackgroundTransparency = 1,
				barHeight = barHeight,
				automaticHeight = automaticHeight,
				renderLeft = renderLeft,
				renderCenter = renderCenter2,
				renderRight = renderRight,
				estimatedCenterWidth = estimatedCenterWidth,
				sectionSpacing = tokens.Size.Size_300,
				contentPaddingRight = contentPaddingRight2,
			}),
		}),
		HeaderClickArea = if onHeaderActivated
			then React.createElement("TextButton", {
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				Size = UDim2.fromScale(1, 1),
				Selectable = false,
				[React.Event.Activated] = onHeaderActivated,
				ZIndex = 0,
			})
			else nil,

		BottomDivider = if hasDivider
			then React.createElement("Frame", {
				Selectable = false,
				Size = UDim2.new(1, 0, 0, tokens.Stroke.Standard),
				Position = UDim2.new(0, 0, 1, -tokens.Stroke.Standard),
				BackgroundColor3 = tokens.Color.Stroke.Emphasis.Color3,
				BackgroundTransparency = tokens.Color.Stroke.Emphasis.Transparency,
				BorderSizePixel = 0,
				ZIndex = 1,
			})
			else nil,
	})
end

return HeaderBar