local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent
local React = require(parent.React)

local useDesignTokens = require(parent.Style).useDesignTokens

local function Divider(props)
	local designTokens = useDesignTokens()

	return React.createElement("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = designTokens.Color.Stroke.Emphasis.Color3,
		BackgroundTransparency = designTokens.Color.Stroke.Emphasis.Transparency,
		LayoutOrder = props.layoutOrder,
		[React.Tag] = "data-testid=AvatarExperienceSearch_Divider",
	})
end

return Divider