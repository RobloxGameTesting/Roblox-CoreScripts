local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)

local useDesignTokens = require(parent.Style).useDesignTokens

local function Divider(props)
	local designTokens = useDesignTokens()

	return React.createElement("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = designTokens.Color.Stroke.Emphasis.Color3,
		BackgroundTransparency = designTokens.Color.Stroke.Emphasis.Transparency,
		LayoutOrder = props.LayoutOrder,
		[React.Tag] = "data-testid=BulkPurchaseApp_Divider",
	})
end

return Divider