local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local UIBlox = require(parent.UIBlox)

local function getDefaultStyleProps(p)
	return {
		borderRadius = UDim.new(0, p.Tokens.Radius.Medium),
		contentGap = p.Tokens.Size.Size_300,
		gutter = p.Tokens.Size.Size_600,
		titleFont = p.Font.Header1,
		titleTextColor = {
			Color = p.Tokens.Color.Content.Emphasis.Color3,
			Transparency = p.Tokens.Color.Content.Emphasis.Transparency,
		},
	}
end

return { getDefaultStyleProps = getDefaultStyleProps }