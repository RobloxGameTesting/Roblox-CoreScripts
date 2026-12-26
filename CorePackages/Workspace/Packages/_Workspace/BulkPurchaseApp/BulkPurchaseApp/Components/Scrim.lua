local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)

local useDesignTokens = require(parent.Style).useDesignTokens

local forwardRef = React.forwardRef(function(p, ref)
	local designTokens = useDesignTokens()
	return React.createElement("Frame", {
		ref = ref,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = designTokens.Color.Common.Scrim.Transparency,
		BackgroundColor3 = designTokens.Color.Common.Scrim.Color3,
		ClipsDescendants = false,
		Active = true,
	}, p.children)
end)
return forwardRef