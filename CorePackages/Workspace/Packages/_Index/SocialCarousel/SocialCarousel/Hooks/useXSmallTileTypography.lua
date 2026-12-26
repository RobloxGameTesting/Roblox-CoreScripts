local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppEnums = require(parent.RobloxAppEnums)

local useTokens = Foundation.Hooks.useTokens

local function useXSmallTileTypography()
	local tokens = useTokens()
	local isPhone = RobloxAppHooks.useDeviceType() == RobloxAppEnums.DeviceType.Phone

	return React.useMemo(function()
		if not isPhone then
			return nil
		end

		local fontSize_200 = tokens.FontSize.FontSize_200

		local clone = table.clone(tokens.Typography.TitleSmall)
		clone.FontSize = fontSize_200

		local clone2 = table.clone(tokens.Typography.LabelSmall)
		clone2.FontSize = fontSize_200

		return {
			title = clone,
			label = clone2,
		}
	end, { tokens, isPhone })
end

return useXSmallTileTypography