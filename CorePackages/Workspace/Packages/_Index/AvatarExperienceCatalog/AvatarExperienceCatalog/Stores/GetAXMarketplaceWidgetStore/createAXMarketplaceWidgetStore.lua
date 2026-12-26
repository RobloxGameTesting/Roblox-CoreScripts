local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent

local AppCommonLib = require(parent.AppCommonLib)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local Constants = AvatarExperienceCommon.Constants
local Constants2 = require(AvatarExperienceCatalog.Constants)
local sendAXCounterV2 = require(parent.AvatarExperienceAnalytics).sendAXCounterV2

local Signals = require(parent.Signals)
local debounce = AvatarExperienceCommon.Utils.debounce

local getBreakpointFromRowWidth = require(AvatarExperienceCatalog.Utils.getBreakpointFromRowWidth)
local getCameraViewportSize = require(AvatarExperienceCatalog.Utils.getCameraViewportSize)
local WidgetListBreakPointEnum = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListBreakPointEnum)

local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMarketplaceBreakpointEstimateFix = AvatarExperienceFlags.FFlagAXMarketplaceBreakpointEstimateFix
local FFlagAXMarketplaceBreakpointMismatchCounter = AvatarExperienceFlags.FFlagAXMarketplaceBreakpointMismatchCounter

local LANDSCAPE_UI_WIDTH_PERCENTAGE = Constants.LANDSCAPE_UI_WIDTH_PERCENTAGE
local CATALOG_RESULTS_HORIZONTAL_MARGIN = Constants2.CATALOG_RESULTS_HORIZONTAL_MARGIN

local function getInitialScreenSizeEstimate()
	if AppCommonLib.isSpatial() then
		return WidgetListBreakPointEnum.XSmall
	end

	local currentCamera = workspace.CurrentCamera
	if currentCamera and currentCamera.ViewportSize then
		local viewportSize = currentCamera.ViewportSize
		local v
		if viewportSize.X > viewportSize.Y then
			v = viewportSize.X * LANDSCAPE_UI_WIDTH_PERCENTAGE - CATALOG_RESULTS_HORIZONTAL_MARGIN * 2 - 10
		else
			v = viewportSize.X
		end

		return getBreakpointFromRowWidth(v)
	end

	return WidgetListBreakPointEnum.Medium
end

local function getSplitPaneCatalogWidthFraction() -- 1 equivalent call inferred from this helper
	if not FFlagEnableSplitPane then
		return nil
	end
	local store = require(parent.SplitPane).SplitPaneStore.getStore()
	if not store.getIsBreakpointEnabled(false) then
		return nil
	end
	return 1 - store.getSupportWidthFraction(false)
end

local function getScreenSizeEstimate()
	if AppCommonLib.isSpatial() then
		return WidgetListBreakPointEnum.XSmall
	end

	local cameraViewportSize = getCameraViewportSize()
	if cameraViewportSize == nil then
		return WidgetListBreakPointEnum.Medium
	end

	local displayStore = require(parent.Display).GetDisplayStore(false)
	local guiInset = displayStore.getGuiInset(false)
	local x = cameraViewportSize.X - guiInset.left - guiInset.right

	local splitPaneCatalogWidthFraction = getSplitPaneCatalogWidthFraction() -- inferred equivalent call
	local v
	if splitPaneCatalogWidthFraction ~= nil then
		v = x * splitPaneCatalogWidthFraction
	elseif cameraViewportSize.X > cameraViewportSize.Y then
		v = x * LANDSCAPE_UI_WIDTH_PERCENTAGE
	else
		v = x
	end

	local clamped = math.max(v - CATALOG_RESULTS_HORIZONTAL_MARGIN * 2, 0)

	return getBreakpointFromRowWidth(clamped, displayStore.getPlatformScale(false))
end

local function getOrientationDimension(): string -- 1 equivalent call inferred from this helper
	local cameraViewportSize = getCameraViewportSize()
	if cameraViewportSize == nil then
		return "Unknown"
	end
	return cameraViewportSize.X > cameraViewportSize.Y and "Landscape" or "Portrait"
end

local function createAXMarketplaceWidgetStore()
	local hadCameraAtCreation =
		if FFlagAXMarketplaceBreakpointMismatchCounter then getCameraViewportSize() ~= nil else nil

	local screenSizeEstimate
	if FFlagAXMarketplaceBreakpointEstimateFix then
		screenSizeEstimate = getScreenSizeEstimate()
	else
		screenSizeEstimate = getInitialScreenSizeEstimate()
	end

	local signal, fn = Signals.createSignal(screenSizeEstimate)
	local signal2, fn2 = Signals.createSignal(screenSizeEstimate)
	local flag = false

	local count = 0
	local estimateWriteBreakpoint

	local debounce2 = debounce(function(p)
		fn2(p)
	end, 0.8)

	local function setScreenSize(p)
		if FFlagAXMarketplaceBreakpointEstimateFix then
			flag = true
		end
		fn(p)
		debounce2(p)
	end

	local function reportMeasuredBreakpoint(measured, source: string)
		local fetched = signal2(false)

		sendAXCounterV2(Constants2.COUNTERS.MarketplaceBreakpointMeasured, {
			match = tostring(measured == fetched),
			fetched = fetched,
			measured = measured,
			source = source,
			orientation = getOrientationDimension(), -- inferred equivalent call
			hadCameraAtCreation = tostring(hadCameraAtCreation),
			estimateFix = tostring(FFlagAXMarketplaceBreakpointEstimateFix),
		})
	end

	local function refreshEstimate()
		if flag then
			return
		end
		local screenSizeEstimate = getScreenSizeEstimate()
		if FFlagAXMarketplaceBreakpointEstimateFix and signal2(false) ~= screenSizeEstimate then
			count += 1
			estimateWriteBreakpoint = screenSizeEstimate
		end
		fn(screenSizeEstimate)
		fn2(screenSizeEstimate)
	end

	local function wasScreenSizePublishedByEstimateWrite(p: number, value): boolean
		return count ~= p and estimateWriteBreakpoint == value
	end

	return {
		getScreenSize = signal,
		setScreenSize = setScreenSize,
		getDebouncedScreenSize = signal2,
		reportMeasuredBreakpoint = reportMeasuredBreakpoint,
		refreshEstimate = refreshEstimate,
		getEstimateWriteId = function()
			return count
		end,
		getEstimateWriteBreakpoint = function()
			return estimateWriteBreakpoint
		end,
		wasScreenSizePublishedByEstimateWrite = wasScreenSizePublishedByEstimateWrite,
	}
end

return createAXMarketplaceWidgetStore