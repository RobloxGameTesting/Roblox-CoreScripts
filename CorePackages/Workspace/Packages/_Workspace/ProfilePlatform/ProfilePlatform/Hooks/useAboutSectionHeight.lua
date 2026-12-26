local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local GetTextSize = require(parent.Style).GetTextSize
local Responsive = require(parent.Responsive)
local useTokens = Foundation.Hooks.useTokens
local useIsSpatial = Responsive.useIsSpatial
local usePreferredInput = Responsive.usePreferredInput

return function(value: string?, x: number, p: number)
	local tokens = useTokens()
	local bodyMedium = tokens.Typography.BodyMedium
	local isSpatial = useIsSpatial()
	local isDirectional = usePreferredInput() == Responsive.Input.Directional
	local v = isSpatial or isDirectional

	local v2, v3 = React.useMemo(
		function()
			local text = string.gsub(value or "", "[\r\n]+", " ")
			local y = GetTextSize(
				text,
				bodyMedium.FontSize,
				bodyMedium.Font,
				Vector2.new(math.huge, math.huge),
				{ addTemporaryPadding = false }
			).Y
			local product = (v and 1.3 or 1) * bodyMedium.LineHeight
			local v2 = bodyMedium.FontSize * product * 2

			if value and value ~= "" then
				local textSize = GetTextSize(
					value,
					bodyMedium.FontSize,
					bodyMedium.Font,
					Vector2.new(x, math.huge),
					{ addTemporaryPadding = false }
				)
				local v3 = if v2 < textSize.Y then v2 + y + tokens.Gap.XSmall else textSize.Y
				return v3, v2
			end
			return 0, v2
		end,
		{
			value,
			bodyMedium.FontSize,
			bodyMedium.Font,
			bodyMedium.LineHeight,
			x,
			p,
			v,
			tokens.Gap.XSmall,
		}
	)

	return v2, v3
end