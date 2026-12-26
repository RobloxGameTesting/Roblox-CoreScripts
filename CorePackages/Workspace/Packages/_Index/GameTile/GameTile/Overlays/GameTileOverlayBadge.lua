local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local Foundation = require(parent.Foundation)
local GetTextSize = require(parent.Style).GetTextSize
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local React = require(parent.React)

local useTokens = Foundation.Hooks.useTokens

local v = {}

local function GameTileOverlayBadge(props)
	local icons = props.icons or v
	local text = props.text or ""

	local flag = #icons > 0
	local flag2 = #text > 0

	local tokens = useTokens()

	local v2
	if props.styleOptions then
		v2 = props.styleOptions.backgroundColorStyle or tokens.Color.Extended.White.White_90
	else
		v2 = tokens.Color.Extended.White.White_90
	end
	local style
	if props.styleOptions then
		style = props.styleOptions.contentColorStyle or tokens.LightMode.Content.Emphasis
	else
		style = tokens.LightMode.Content.Emphasis
	end
	local cornerRadius = props.styleOptions and props.styleOptions.cornerRadius or UDim.new(1, 0)

	local size_ = if flag2 or #icons > 1 then tokens.Size.Size_200 else tokens.Size.Size_150
	local offset
	if props.styleOptions then
		offset = props.styleOptions.verticalPadding or tokens.Size.Size_150
	else
		offset = tokens.Size.Size_150
	end
	local xSmall = tokens.Padding.XSmall
	local titleSmall = tokens.Typography.TitleSmall
	local size_400 = tokens.Size.Size_400

	local vector = React.useMemo(function()
		if flag2 then
			return (GetTextSize(text, titleSmall.FontSize, titleSmall.Font, Vector2.new(math.huge, math.huge)))
		end
		return Vector2.new(0, 0)
	end, { text, flag2, titleSmall.FontSize, titleSmall.Font })

	if not flag2 and not flag then
		return nil
	end

	local children = {
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, offset),
			PaddingLeft = UDim.new(0, size_),
			PaddingBottom = UDim.new(0, offset),
			PaddingRight = UDim.new(0, size_),
		}),
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, xSmall),
		}),
	}

	local sum = 0

	for layoutOrder, name in icons do
		children[`Icon{layoutOrder}`] = React.createElement(Icon, {
			LayoutOrder = layoutOrder,
			name = name,
			size = IconSize.Small,
			style = style,
		})

		sum += size_400 + xSmall
	end

	if flag2 then
		children.BadgeText = React.createElement("TextLabel", {
			LayoutOrder = #icons + 1,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(vector.X, vector.Y),
			Text = text,
			TextColor3 = style.Color3,
			FontFace = normalizeFontFace(titleSmall.Font),
			TextSize = titleSmall.FontSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, {
			UISizeConstraint = React.createElement("UISizeConstraint", {
				MaxSize = props.maxWidthBinding:map(function(value: number): Vector2?
					local x = value - 2 * size_ - sum
					return if x > 0 then Vector2.new(x, math.huge) else nil
				end),
			}),
		})
	end

	return React.createElement("Frame", {
		BackgroundColor3 = v2.Color3,
		BackgroundTransparency = v2.Transparency,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		AutomaticSize = Enum.AutomaticSize.XY,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = cornerRadius }),
		BadgeContent = React.createElement("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
		}, children),
	})
end

return React.memo(GameTileOverlayBadge)