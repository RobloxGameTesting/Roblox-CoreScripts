local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)

local useDesignTokens = require(parent.Style).useDesignTokens

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local useStyle = UIBlox.Core.Style.useStyle
local useSelectionCursor = UIBlox.App.SelectionImage.useSelectionCursor
local CursorKind = UIBlox.App.SelectionImage.CursorKind

local Images = UIBlox.App.ImageSet.Images

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local function fn(fillDirection, yOffset, size_300)
	if fillDirection == Enum.FillDirection.Horizontal then
		return {
			CellSize = UDim2.new(0.5, -size_300, 0, yOffset),
		}
	end
	return { CellSize = UDim2.new(1, 0, 0, yOffset) }
end

local function fn2(props)
	local style = useStyle()
	local designTokens = useDesignTokens()
	local selectionImageObject = useSelectionCursor(CursorKind.RoundedRect)

	local size_1400 = designTokens.Size.Size_1400 or 80
	local size_700 = designTokens.Size.Size_700 or 42

	return React.createElement("ImageButton", {
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, size_1400),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		[React.Event.Activated] = props.activated,
		SelectionImageObject = selectionImageObject,
	}, {
		padding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 36),
			PaddingRight = UDim.new(0, 36),
		}),
		ButtonText = React.createElement(StyledTextLabel, {
			text = props.text,
			automaticSize = Enum.AutomaticSize.X,
			size = UDim2.new(1, 0, 0, size_1400),
			textXAlignment = Enum.TextXAlignment.Left,
			fontStyle = style.Font.Header1,
			colorStyle = style.Theme.TextDefault,
			layoutOrder = 1,
		}),
		LinkIconImage = React.createElement(ImageSetLabel, {
			Size = UDim2.new(0, size_700, 0, size_700),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			ScaleType = Enum.ScaleType.Fit,
			Image = Images["icons/navigation/externallink_medium"],
			ImageColor3 = style.Theme.UIEmphasis.Color,
			ImageTransparency = 0,
		}),
	})
end

local function DisclaimerLinkButtons(props)
	local designTokens = useDesignTokens()
	local size_1400 = designTokens.Size.Size_1400 or 80
	local size_300 = designTokens.Size.Size_300 or 18
	local fillDirection = props.fillDirection or Enum.FillDirection.Vertical
	local result = fn(fillDirection, size_1400, size_300)
	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 0),
		Selectable = false,
		LayoutOrder = props.layoutOrder,
	}, {
		gridlayout = React.createElement("UIGridLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = fillDirection,
			CellPadding = UDim2.new(0, size_300, 0, size_300),
			CellSize = result.CellSize,
		}),
		ButtonTos = React.createElement(fn2, {
			text = props.textTos,
			activated = props.activatedTos,
			layoutOrder = 1,
		}),
		ButtonPrivacy = React.createElement(fn2, {
			text = props.textPrivacy,
			activated = props.activatedPrivacy,
			layoutOrder = 2,
		}),
	})
end

return DisclaimerLinkButtons