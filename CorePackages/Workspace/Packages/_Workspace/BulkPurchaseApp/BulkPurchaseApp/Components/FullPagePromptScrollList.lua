local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local useDesignTokens = require(parent.Style).useDesignTokens
local UIBlox = require(parent.UIBlox)

local useCursor = UIBlox.App.SelectionCursor.useCursor

local function FullPagePromptScrollList(props)
	local designTokens = useDesignTokens()
	local selectionImageObject = useCursor(UDim.new(0, designTokens.Radius.Small), designTokens.Size.Size_200)
	local size_350 = designTokens.Size.Size_350
	local selectable, setSelectable = React.useBinding(false)

	return React.createElement(
		"ScrollingFrame",
		{
			LayoutOrder = props.LayoutOrder,
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Size = props.size,
			ScrollBarThickness = designTokens.Size.Size_100,
			ScrollBarImageColor3 = designTokens.Color.Shift.Shift_400.Color3,
			ScrollBarImageTransparency = designTokens.Color.Shift.Shift_400.Transparency,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(1, -size_350, 0, 0),
			SelectionImageObject = selectionImageObject,
			Selectable = selectable,
			[React.Change.AbsoluteCanvasSize] = function(scrollingFrame)
				setSelectable(scrollingFrame.AbsoluteCanvasSize.Y > scrollingFrame.AbsoluteWindowSize.Y)
			end,
		},
		React.createElement("UIPadding", { PaddingRight = UDim.new(0, size_350) }),
		React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Padding = UDim.new(0, designTokens.Size.Size_600),
		}),
		props.children
	)
end
return FullPagePromptScrollList