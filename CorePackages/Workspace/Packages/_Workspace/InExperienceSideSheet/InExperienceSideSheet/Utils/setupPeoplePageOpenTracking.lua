local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local GetSideSheetConfigStore = require(InExperienceSideSheet.Stores.GetSideSheetConfigStore)
local getDidSideSheetOpenWithPeoplePage = require(InExperienceSideSheet.Utils.getDidSideSheetOpenWithPeoplePage)
local getHasRoomForPeoplePage = require(InExperienceSideSheet.Utils.getHasRoomForPeoplePage)
local getSideSheetVisibility = require(InExperienceSideSheet.Utils.getSideSheetVisibility)
local doesMenuPageCloseSideSheet = require(InExperienceSideSheet.Utils.doesMenuPageCloseSideSheet)
local toggleSideSheet = require(InExperienceSideSheet.Utils.toggleSideSheet)

local Flags = require(InExperienceSideSheet.Flags)
local FFlagKeepSideSheetOpenBesideMenu = Flags.FFlagKeepSideSheetOpenBesideMenu

local set = {
	Players = true,
	peoplepage = true,
}

local done = false

return function(object)
	if done then
		return
	end
	done = true

	local sideSheetConfigStore = GetSideSheetConfigStore(false)

	local function isPeoplePage(value: string?): boolean -- 2 equivalent calls inferred from this helper
		return set[value or ""] == true
	end

	local function updateIsPeoplePageOpen(value: string?) -- 2 equivalent calls inferred from this helper
		sideSheetConfigStore.setIsPeoplePageOpen(object:GetVisibility() and isPeoplePage(value)) -- inferred equivalent call
	end

	object.CurrentPageSignal:connect(function(value: string?)
		if not isPeoplePage(value) and getDidSideSheetOpenWithPeoplePage() then -- inferred equivalent call
			local v = FFlagKeepSideSheetOpenBesideMenu
				and getHasRoomForPeoplePage()
				and not doesMenuPageCloseSideSheet(value)
			if v then
				sideSheetConfigStore.setDidSideSheetOpenWithPeoplePage(false)
			else
				toggleSideSheet(false)
			end
		elseif
			FFlagKeepSideSheetOpenBesideMenu
			and doesMenuPageCloseSideSheet(value)
			and object:GetVisibility()
			and getSideSheetVisibility()
		then
			toggleSideSheet(false)
		end
		updateIsPeoplePageOpen(value) -- inferred equivalent call
	end)
	object.SettingsShowSignal:connect(function(flag: boolean)
		if not flag then
			sideSheetConfigStore.setIsPeoplePageOpen(false)
			return
		end

		local currentPage = if object.Pages then object.Pages.CurrentPage else nil
		updateIsPeoplePageOpen(if currentPage then currentPage.Page.Name else nil) -- inferred equivalent call
	end)
end