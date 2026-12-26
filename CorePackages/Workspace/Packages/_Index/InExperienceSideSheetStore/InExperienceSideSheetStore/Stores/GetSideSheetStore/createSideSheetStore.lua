local InExperienceSideSheetStore = script:FindFirstAncestor("InExperienceSideSheetStore")
local parent = InExperienceSideSheetStore.Parent

local Signals = require(parent.Signals)
local FFlagKeepSideSheetOpenBesideMenu = require(parent.SharedFlags.FFlagKeepSideSheetOpenBesideMenu)

local Types = require(InExperienceSideSheetStore.Types)

local function isSameClaimedWindowArea(a, b): boolean
	if a == nil or b == nil then
		return a == b
	end
	return a.integrationId == b.integrationId and a.area.position == b.area.position and a.area.size == b.area.size
end

local function createSideSheetStore()
	local signal, fn = Signals.createSignal(nil)

	local signal2, setClaimedWindowArea = Signals.createSignal(nil, isSameClaimedWindowArea)

	local function setWindowShownBesideSideSheet(p)
		if FFlagKeepSideSheetOpenBesideMenu then
			fn(p)
		end
	end

	return {
		getWindowShownBesideSideSheet = signal,
		setWindowShownBesideSideSheet = setWindowShownBesideSideSheet,
		getClaimedWindowArea = signal2,
		setClaimedWindowArea = setClaimedWindowArea,
	}
end

return createSideSheetStore