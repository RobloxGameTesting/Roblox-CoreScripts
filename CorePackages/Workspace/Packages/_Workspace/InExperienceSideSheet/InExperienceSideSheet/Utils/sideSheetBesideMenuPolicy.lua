local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local Chrome = require(parent.Chrome)
local Display = require(parent.Display)
local inGameMenu = require(parent.CoreScriptsCommon).Constants.InGameMenu
local Types = require(parent.InExperienceSideSheetStore.Types)
local Signals = require(parent.Signals)

local Constants = require(InExperienceSideSheet.Common.Constants)
local Flags = require(InExperienceSideSheet.Flags)
local doesMenuPageCloseSideSheet = require(InExperienceSideSheet.Utils.doesMenuPageCloseSideSheet)
local getHasRoomForPeoplePage = require(InExperienceSideSheet.Utils.getHasRoomForPeoplePage)
local getSideSheetDrawerWidth = require(InExperienceSideSheet.Utils.getSideSheetDrawerWidth)
local getSideSheetVisibility = require(InExperienceSideSheet.Utils.getSideSheetVisibility)

local FFlagKeepSideSheetOpenBesideMenu = Flags.FFlagKeepSideSheetOpenBesideMenu
local SideSheetOpenBehavior = Chrome.Enums.SideSheetOpenBehavior

local function shouldCloseSideSheetOnItemActivated(p): boolean
	if not getHasRoomForPeoplePage() then
		return true
	end
	if p == nil then
		return true
	end
	return p == SideSheetOpenBehavior.CloseSheet
end

local function isWindowBesideSideSheet(p): boolean -- 1 equivalent call inferred from this helper
	return p == SideSheetOpenBehavior.WindowBesideSheet
end

local function doesMenuStayOpenAloneOnSideSheetRelease(flag: boolean, p: string?, p2: number?): boolean
	if not flag then
		return false
	end
	if doesMenuPageCloseSideSheet(p) then
		return true
	end
	return not getHasRoomForPeoplePage(false) or p2 ~= nil and p2 > 0 and not getHasRoomForPeoplePage(false, p2)
end

local vector2 = Vector2.new(
	inGameMenu.HubBarWidth + inGameMenu.HubPaddingX * 2,
	inGameMenu.PageMaxHeight + inGameMenu.HubBarHeight + inGameMenu.HubPaddingBottom
)

local function getInGameMenuMaxSize(): Vector2 -- 1 equivalent call inferred from this helper
	return vector2
end

local function centerMenuInArea(vectors, vector: Vector2)
	local x = math.min(vectors.size.X, vector.X)
	local y = math.min(vectors.size.Y, vector.Y)

	return {
		position = Vector2.new(
			vectors.position.X + (vectors.size.X - x) / 2,
			vectors.position.Y + (vectors.size.Y - y) / 2
		),
		size = Vector2.new(x, y),
	}
end

local function getAreaBesideSideSheet(x: number, y: number, p)
	local v = if FFlagKeepSideSheetOpenBesideMenu and p ~= nil then p else false

	local sideSheetVisibility
	if FFlagKeepSideSheetOpenBesideMenu then
		sideSheetVisibility = getSideSheetVisibility(v)
	else
		sideSheetVisibility = getSideSheetVisibility()
	end
	if not sideSheetVisibility or not getHasRoomForPeoplePage(v, x) then
		return nil
	end

	local width = getSideSheetDrawerWidth(v)
	if width <= 0 then
		width = Constants.NominalSideSheetWidth
	end

	local deviceSafePadding = Display.GetDisplayStore(v).getDeviceSafePadding(v)
	local x2 = width + math.max(0, Constants.MenuScreenMargin - deviceSafePadding.left)
	local clamped = math.max(0, Constants.MenuScreenMargin - deviceSafePadding.right)
	local y2 = math.max(0, Constants.MenuScreenMargin - deviceSafePadding.top)
	local clamped2 = math.max(0, Constants.MenuScreenMargin - deviceSafePadding.bottom)
	local vectors = {
		position = Vector2.new(x2, y2),
		size = Vector2.new(
			math.max(0, x - x2 - clamped),
			math.max(0, y - y2 - clamped2)
		),
	}

	return centerMenuInArea(vectors, getInGameMenuMaxSize()) -- inferred equivalent call
end

local function getBesideSideSheetWindowArea(p)
	local v = if FFlagKeepSideSheetOpenBesideMenu and p ~= nil then p else false
	local viewportSize = Display.GetDisplayStore(v).getViewportSize(v)
	return getAreaBesideSideSheet(viewportSize.X, viewportSize.Y, v)
end

local function getWindowPositionBesideSideSheet(p, udim: UDim2, _: Vector2, vector: Vector2): UDim2
	if not isWindowBesideSideSheet(p) then -- inferred equivalent call
		return udim
	end

	local areaBesideSideSheet = getAreaBesideSideSheet(vector.X, vector.Y)
	if areaBesideSideSheet == nil then
		return udim
	end

	return UDim2.fromOffset(areaBesideSideSheet.position.X, areaBesideSideSheet.position.Y)
end

return {
	doesMenuPageCloseSideSheet = doesMenuPageCloseSideSheet,
	doesMenuStayOpenAloneOnSideSheetRelease = doesMenuStayOpenAloneOnSideSheetRelease,
	getAreaBesideSideSheet = getAreaBesideSideSheet,
	getBesideSideSheetWindowArea = getBesideSideSheetWindowArea,
	getInGameMenuMaxSize = getInGameMenuMaxSize,
	getWindowPositionBesideSideSheet = getWindowPositionBesideSideSheet,
	isWindowBesideSideSheet = isWindowBesideSideSheet,
	shouldCloseSideSheetOnItemActivated = shouldCloseSideSheetOnItemActivated,
}