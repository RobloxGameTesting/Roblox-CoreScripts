local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)

local useTokens = Foundation.Hooks.useTokens

local function useSelectedOverlayButton(props: boolean)
	local tokens = useTokens()
	local lastInput = Responsive.useLastInput()
	local isSpatial = Responsive.useIsSpatial()

	local flag = lastInput == Responsive.Input.Directional and not isSpatial

	return {
		isVisible = props and not flag,
		height = tokens.Size.Size_700,
		bottomOffset = tokens.Gap.XXSmall,
		occupiedHeight = tokens.Size.Size_700 + tokens.Gap.XXSmall,
	}
end

return useSelectedOverlayButton