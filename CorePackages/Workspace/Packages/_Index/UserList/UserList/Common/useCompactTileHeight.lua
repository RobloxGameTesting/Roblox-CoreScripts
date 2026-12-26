local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local function useCompactTileHeight()
	local tokens = useTokens()

	local result = React.useMemo(function()
		local size_1400 = tokens.Size.Size_1400
		local medium = tokens.Padding.Medium
		local small = tokens.Gap.Small

		local fontSize = tokens.Typography.TitleSmall.FontSize
		local labelSmallFontSize = tokens.Typography.LabelSmall.FontSize
		local bodySmallFontSize = tokens.Typography.BodySmall.FontSize

		local size_800 = tokens.Size.Size_800

		local sum = fontSize + labelSmallFontSize + bodySmallFontSize

		return medium + size_1400 + small + sum + small + size_800 + medium
	end, { tokens })

	return result
end

return useCompactTileHeight