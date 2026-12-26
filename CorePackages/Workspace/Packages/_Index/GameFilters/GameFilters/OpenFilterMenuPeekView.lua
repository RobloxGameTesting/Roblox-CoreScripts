local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function OpenFilterMenuPeekView(filter, onFilterApplied, onFilterMenuClosed, sendFilterClick)
	return function(object)
		local v = {
			name = AppPage.GameFilterMenuPeekView,
			extraProps = {
				filter = filter,
				onFilterApplied = onFilterApplied,
				onFilterMenuClosed = onFilterMenuClosed,
				sendFilterClick = sendFilterClick,
			},
		}

		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			object:dispatch(navigateDown(v))
		end
	end
end

return OpenFilterMenuPeekView