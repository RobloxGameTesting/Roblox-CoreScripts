local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local parent = InExperienceSideSheet.Parent
local getDrawerVisibleStore = require(parent.Drawer).Stores.GetDrawerVisibleStore

local Flags = require(InExperienceSideSheet.Flags)
local GetSideSheetConfigStore = require(InExperienceSideSheet.Stores.GetSideSheetConfigStore)
local getHasRoomForPeoplePage = require(InExperienceSideSheet.Utils.getHasRoomForPeoplePage)
local registerInGameMenuPeoplePageActions = require(InExperienceSideSheet.Utils.registerInGameMenuPeoplePageActions)

local FFlagSideSheetOpenPeoplePage = Flags.FFlagSideSheetOpenPeoplePage

return function(drawerVisible: boolean)
	local drawerVisibleStore = getDrawerVisibleStore(false)
	local hasRoom = FFlagSideSheetOpenPeoplePage and drawerVisible and getHasRoomForPeoplePage()

	if FFlagSideSheetOpenPeoplePage and drawerVisible then
		GetSideSheetConfigStore(false).setDidSideSheetOpenWithPeoplePage(hasRoom)
	end

	drawerVisibleStore.setDrawerVisible(drawerVisible)

	if hasRoom then
		task.delay(0, function()
			local drawerVisible = drawerVisibleStore.getDrawerVisible(false)
			if drawerVisible then
				registerInGameMenuPeoplePageActions.openPeoplePage()
			end
		end)
	end
end