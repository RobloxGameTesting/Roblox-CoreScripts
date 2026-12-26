local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local fn
local fn2
local fn3
local fn4

local RegisterInGameMenuPeoplePageActions = {}

function RegisterInGameMenuPeoplePageActions.registerOpenPeoplePage(callback)
	fn = callback
end
function RegisterInGameMenuPeoplePageActions.registerClosePeoplePage(callback)
	fn2 = callback
end
function RegisterInGameMenuPeoplePageActions.openPeoplePage()
	if fn then
		fn()
	end
end
function RegisterInGameMenuPeoplePageActions.registerCloseMenuShownBesideSideSheet(callback)
	fn3 = callback
end

function RegisterInGameMenuPeoplePageActions.closeMenuShownBesideSideSheet()
	if fn3 then
		fn3()
	end
end

function RegisterInGameMenuPeoplePageActions.registerCloseWindowShownBesideSideSheet(callback)
	fn4 = callback
end
function RegisterInGameMenuPeoplePageActions.closeWindowShownBesideSideSheet()
	if fn4 then
		fn4()
	end
end

function RegisterInGameMenuPeoplePageActions.closePeoplePage(p: number?)
	if
		p ~= nil
		and require(InExperienceSideSheet.Flags.FFlagClosePeoplePageWhenNoRoomBesideSideSheet)
		and not require(InExperienceSideSheet.Utils.getHasRoomForPeoplePage)(false, p)
	then
		require(InExperienceSideSheet.Stores.GetSideSheetConfigStore)(false).setDidSideSheetOpenWithPeoplePage(false)
	end
	if fn2 then
		fn2()
	end
end

return RegisterInGameMenuPeoplePageActions