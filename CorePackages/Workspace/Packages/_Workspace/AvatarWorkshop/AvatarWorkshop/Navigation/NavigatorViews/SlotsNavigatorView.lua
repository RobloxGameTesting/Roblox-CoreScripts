local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Localization = require(parent.Localization)
local RoactNavigation = require(parent.RoactNavigation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local NavigationTypes = require(AvatarWorkshop.Navigation.NavigationTypes)
local ItemSlotsLayout = require(AvatarWorkshop.Components.Layouts.ItemSlotsLayout)
local getActiveRoute = require(AvatarWorkshop.Navigation.getActiveRoute)
local getAvatarStateStore = require(AvatarWorkshop.Stores.Getters.getAvatarStateStore)
local getInventorySlots = require(AvatarWorkshop.Utils.getInventorySlots)
local ScreenTitles = require(AvatarWorkshop.Constants.ScreenTitles)

local useLocalization = Localization.Hooks.useLocalization
local useSignalState = SignalsReact.useSignalState

local function SlotsNavigatorView(props)
	local activeRoute = getActiveRoute(props.navigation)
	local signalState = useSignalState(getAvatarStateStore)
	local signalState2 = useSignalState(signalState.getAvatarState)

	local routes = props.navigation.state.routes
	local localization = useLocalization(ScreenTitles)
	local slots = {}

	local routeNames = {}
	local activeSlotIds = {}
	for _, route in routes do
		for k, inventorySlot in getInventorySlots(route.routeName, signalState2) do
			local id = if k == 1 then route.key else `{route.key}_{k}`
			table.insert(slots, {
				id = id,
				text = localization[route.routeName],
				slotType = inventorySlot.slotType,
				content = inventorySlot.content,
			})
			routeNames[id] = route.routeName
			if route.key == activeRoute.key then
				activeSlotIds[id] = true
			end
		end
	end

	local onSlotActivated = React.useCallback(function(value)
		if typeof(value) ~= "string" then
			return
		end
		local routeName = routeNames[value]
		if routeName then
			props.navigation.navigate(routeName)
		end
	end, { props.navigation, routeNames })

	local key = props.navigation.state.key
	local testId = if key then `--avatar-workshop-slots-{key}` else "--avatar-workshop-slots"

	return React.createElement(ItemSlotsLayout, {
		slots = slots,
		activeSlotIds = activeSlotIds,
		onSlotActivated = onSlotActivated,
		contentKey = activeRoute.key,
		testId = testId,
	}, {
		Content = React.createElement(RoactNavigation.RobloxSwitchView, props),
	})
end

return SlotsNavigatorView