local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent
local Display = require(parent.Display)
local Signals = require(parent.Signals)

local Constants = require(InExperienceSideSheet.Common.Constants)
local Flags = require(InExperienceSideSheet.Flags)
local getSideSheetDrawerWidth = require(script.Parent.getSideSheetDrawerWidth)
local hasRoomForPeoplePage = require(script.Parent.hasRoomForPeoplePage)

local FFlagClosePeoplePageWhenNoRoomBesideSideSheet = Flags.FFlagClosePeoplePageWhenNoRoomBesideSideSheet
local FFlagKeepSideSheetOpenBesideMenu = Flags.FFlagKeepSideSheetOpenBesideMenu

return function(p, p2: number?)
	local v = p ~= nil and p

	local width = getSideSheetDrawerWidth(v)
	if width <= 0 then
		width = Constants.NominalSideSheetWidth
	end

	if FFlagKeepSideSheetOpenBesideMenu then
		local displayStore = Display.GetDisplayStore(v)
		local deviceSafePadding = displayStore.getDeviceSafePadding(v)

		local v2 = if p2 ~= nil then p2 else displayStore.getViewportSize(v).X
		local sum = width + math.max(0, Constants.MenuScreenMargin - deviceSafePadding.left)
		local clamped = math.max(0, Constants.MenuScreenMargin - deviceSafePadding.right)
		local product = Constants.MinMenuWidthBesideSideSheet * (width / Constants.NominalSideSheetWidth)
		return product <= v2 - sum - clamped
	end

	local v2

	if FFlagClosePeoplePageWhenNoRoomBesideSideSheet and p2 ~= nil then
		v2 = p2
	else
		local displayStore = Display.GetDisplayStore(v)
		local deviceSafePadding = displayStore.getDeviceSafePadding(v)
		v2 = displayStore.getViewportSize(v).X - deviceSafePadding.left - deviceSafePadding.right
	end

	return hasRoomForPeoplePage(v2, width)
end