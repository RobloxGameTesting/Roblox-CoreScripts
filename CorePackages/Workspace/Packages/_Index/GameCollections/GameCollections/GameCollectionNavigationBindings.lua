local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local v = {
	[Enum.KeyCode.ButtonX] = FocusNavigationEventNameEnum.SeeAll,
	[Enum.KeyCode.ButtonA] = FocusNavigationEventNameEnum.HoldToPlay,
}

local GameCollectionNavigationBindings = {}

local function useControllerBarFocusNavigationBindings(onSeeAll, handler)
	local result = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.SeeAll] =
				if onSeeAll then {
					handler = InputHandlers.onRelease(onSeeAll),
				} else nil,

			[FocusNavigationEventNameEnum.HoldToPlay] = if handler then { handler = handler } else nil,
		}
	end, { onSeeAll, handler })

	local eventMap = ReactFocusNavigation.useEventMap(v)
	return ReactFocusNavigation.useEventHandlerMap(result, eventMap)
end

GameCollectionNavigationBindings.useControllerBarFocusNavigationBindings = useControllerBarFocusNavigationBindings

function GameCollectionNavigationBindings.OnSeeAllControllerBarNavigateWrapper(props)
	local ref = useControllerBarFocusNavigationBindings(props.onSeeAll)

	return React.createElement("Frame", {
		ref = ref,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, props.children)
end

return GameCollectionNavigationBindings