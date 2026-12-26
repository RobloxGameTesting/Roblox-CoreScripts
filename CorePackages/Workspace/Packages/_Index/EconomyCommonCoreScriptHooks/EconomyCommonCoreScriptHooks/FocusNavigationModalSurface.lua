local EconomyCommonCoreScriptHooks = script:FindFirstAncestor("EconomyCommonCoreScriptHooks")
local parent = EconomyCommonCoreScriptHooks.Parent
local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local useFocusNavigationSurface = require(script.Parent.useFocusNavigationSurface)

local function FocusNavigationModalSurface(props)
	local ref = useFocusNavigationSurface({
		selectionGroupName = props.selectionGroupName,
		focusNavigableSurfaceIdentifier = if props.surfaceIdentifier
			then props.surfaceIdentifier
			else FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
	})

	return React.createElement("Frame", {
		ref = ref,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
		SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
	}, props.children)
end

return FocusNavigationModalSurface