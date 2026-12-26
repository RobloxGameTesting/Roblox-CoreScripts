local GuiService = game:GetService("GuiService")

local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local Signals = require(parent.Signals)

local FFlagKeepSideSheetOpenBesideMenu = require(InExperienceSideSheet.Flags).FFlagKeepSideSheetOpenBesideMenu
local defineFastInt = game:DefineFastInt("MaxIGMBackgroundTransparencyPercent", 30)

local function createSideSheetConfigStore()
	local signal, fn = Signals.createSignal(0)
	local signal2, setSideSheetDrawerWidth = Signals.createSignal(0)
	local signal3, setIsPeoplePageOpen = Signals.createSignal(false)
	local signal4, setDidSideSheetOpenWithPeoplePage = Signals.createSignal(false)
	local signal5, setIsMenuShownBesideSideSheet, getWindowShownBesideSideSheet
	local setWindowShownBesideSideSheet

	if FFlagKeepSideSheetOpenBesideMenu then
		signal5, setIsMenuShownBesideSideSheet = Signals.createSignal(false)
		local GetSideSheetStore = require(parent.InExperienceSideSheetStore.GetSideSheetStore)
		local sideSheetStore = GetSideSheetStore(false)
		getWindowShownBesideSideSheet = sideSheetStore.getWindowShownBesideSideSheet
		setWindowShownBesideSideSheet = sideSheetStore.setWindowShownBesideSideSheet
	else
		signal5 = nil
		setIsMenuShownBesideSideSheet = nil
		getWindowShownBesideSideSheet = nil
		setWindowShownBesideSideSheet = nil
	end

	local function updateBackgroundTransparency() -- 2 equivalent calls inferred from this helper
		return fn(GuiService.PreferredTransparency * defineFastInt / 100)
	end

	updateBackgroundTransparency() -- inferred equivalent call

	local preferredTransparencyChangedConnection = GuiService:GetPropertyChangedSignal("PreferredTransparency")
		:Connect(function()
			updateBackgroundTransparency() -- inferred equivalent call
		end)

	local function cleanUp()
		preferredTransparencyChangedConnection:Disconnect()
	end

	return {
		getBackgroundTransparency = signal,
		getSideSheetDrawerWidth = signal2,
		setSideSheetDrawerWidth = setSideSheetDrawerWidth,
		getIsPeoplePageOpen = signal3,
		setIsPeoplePageOpen = setIsPeoplePageOpen,
		getDidSideSheetOpenWithPeoplePage = signal4,
		setDidSideSheetOpenWithPeoplePage = setDidSideSheetOpenWithPeoplePage,
		getIsMenuShownBesideSideSheet = signal5,
		setIsMenuShownBesideSideSheet = setIsMenuShownBesideSideSheet,
		getWindowShownBesideSideSheet = getWindowShownBesideSideSheet,
		setWindowShownBesideSideSheet = setWindowShownBesideSideSheet,
		cleanUp = cleanUp,
	}
end

return createSideSheetConfigStore