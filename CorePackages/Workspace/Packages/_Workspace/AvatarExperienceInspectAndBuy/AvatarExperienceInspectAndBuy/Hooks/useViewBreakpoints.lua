local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local tutils = require(parent.tutils)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local ViewType = require(AvatarExperienceInspectAndBuy.Enums.ViewType)

local function selectView(p)
	return p.view
end

local function useViewBreakpoints(yOffset: number)
	local tokens = useTokens()
	local result = React.useMemo(function()
		return {
			[ViewType.Wide] = {
				ContainerSize = UDim2.new(0, 800, 0.9, -yOffset),
				ContainerAnchorPoint = Vector2.new(0.5, 0.5),
				ContainerPosition = UDim2.new(0.5, 0, 0.5, yOffset / 2),
				OverlaySize = UDim2.new(1, 0, 1, yOffset),
				OverlayPosition = UDim2.new(0, 0, 0, -yOffset),
			},
			[ViewType.WideLandscape] = {
				ContainerSize = UDim2.new(0.95, 0, 1, -yOffset),
				ContainerAnchorPoint = Vector2.new(0.5, 0),
				ContainerPosition = UDim2.new(0.5, 0, 0, yOffset + tokens.Padding.XSmall),
				OverlaySize = UDim2.new(1, 0, 1, yOffset),
				OverlayPosition = UDim2.new(0, 0, 0, -yOffset),
			},
			[ViewType.Compact] = {
				ContainerSize = UDim2.new(1, 0, 1, -yOffset),
				ContainerAnchorPoint = Vector2.new(0, 0),
				ContainerPosition = UDim2.new(0, 0, 0, yOffset + tokens.Padding.Small),
				OverlaySize = UDim2.new(1, 0, 1, yOffset),
				OverlayPosition = UDim2.new(0, 0, 0, -yOffset),
			},
		}
	end, { yOffset })

	local key = useSelector(selectView, tutils.deepEqual)
	return result[key] or {}
end

return useViewBreakpoints