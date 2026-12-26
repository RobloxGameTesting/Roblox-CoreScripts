local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local Signals = require(parent.Signals)
local SignalsUtils = require(parent.SignalsUtils)
local AppComposition = require(parent.AppComposition)
local AppSplitView = require(parent.AppSplitView)
local Display = require(parent.Display)
local SharedFlags = require(parent.SharedFlags)
local SplitPaneTelemetry = require(script.Parent.Parent.Telemetry.SplitPaneTelemetry)
local getTelemetrySnapshot = require(script.Parent.Parent.Telemetry.getTelemetrySnapshot)
local createSplitPanePreference = require(script.Parent.createSplitPanePreference)

local EnablePersistSplitPanePreferenceFeature = require(script.Parent.Parent.Flags.EnablePersistSplitPanePreferenceFeature)

local createCurrentScreenOrientationSignal = require(script.Parent.Parent.Utils.createCurrentScreenOrientationSignal)
local supportPaneWidthRules = require(script.Parent.Parent.Utils.supportPaneWidthRules)

local SplitPaneVariant = require(script.Parent.Parent.Utils.SplitPaneVariant)
local getRegionOverrides = AppComposition.getRegionOverrides
local RegionName = AppComposition.RegionName

local SupportPaneMode = AppSplitView.Enums.SupportPaneMode

local FFlagSplitPaneFixClassicThemeHeader = SharedFlags.FFlagSplitPaneFixClassicThemeHeader
local FFlagEnableSplitPaneTelemetry = SharedFlags.FFlagEnableSplitPaneTelemetry
local FFlagEnableSplitPaneStackFallbackFix = SharedFlags.FFlagEnableSplitPaneStackFallbackFix
local FFlagAXPauseSceneWhenSplitPaneCollapsed = SharedFlags.FFlagAXPauseSceneWhenSplitPaneCollapsed
local FFlagSplitPaneKeepRootStackMounted = SharedFlags.FFlagSplitPaneKeepRootStackMounted

local function getSupportRegionSizing() -- 1 equivalent call inferred from this helper
	local regionOverrides
	if getRegionOverrides and RegionName then
		regionOverrides = getRegionOverrides(RegionName.SupportRegion)
	end
	local widthScale = if regionOverrides and regionOverrides.widthScale then regionOverrides.widthScale else 0.33
	local minWidth = if regionOverrides and regionOverrides.minWidth then regionOverrides.minWidth else 0
	local maxWidth = if regionOverrides and regionOverrides.maxWidth then regionOverrides.maxWidth else math.huge
	return widthScale, minWidth, maxWidth
end

local function evaluateShouldDefaultToCollapsed(p)
	if SplitPaneVariant.isPaneCollapsedByDefault() then
		return true
	end
	local designSpaceViewportWidth = Display.GetDisplayStore(p).getDesignSpaceViewportWidth(p)
	return supportPaneWidthRules.shouldDefaultToCollapsed(designSpaceViewportWidth)
end

local effect
local v
local effect2

local function createSplitPaneStore()
	local supportRegionSizing, min, max = getSupportRegionSizing() -- inferred equivalent call

	local currentScreenOrientationSignal, v2 = createCurrentScreenOrientationSignal()
	v = v2
	local currentScreenOrientationSignal2 = currentScreenOrientationSignal
	local function evaluateBreakpointEnabled(p)
		local designSpaceViewportWidth = Display.GetDisplayStore(p).getDesignSpaceViewportWidth(p)
		local screenOrientation = currentScreenOrientationSignal2(p)
		return (
			screenOrientation == Enum.ScreenOrientation.LandscapeLeft
			or screenOrientation == Enum.ScreenOrientation.LandscapeRight
		)
			and supportPaneWidthRules.isSplitEnabledForWidth(designSpaceViewportWidth)
	end

	local signal, fn = Signals.createSignal(nil)

	local signal2, fn2 = Signals.createSignal(nil)

	local signal3, fn3 = Signals.createSignal(nil)
	local computed = Signals.createComputed(evaluateShouldDefaultToCollapsed)
	local splitPanePreference
	local fn4
	if EnablePersistSplitPanePreferenceFeature then
		splitPanePreference, fn4 = createSplitPanePreference()
	end
	local function computeSupportPaneMode(p, flag: boolean?)
		local result = signal3(p)
		if result ~= nil then
			return result
		end
		local result2 = signal2(p)
		if result2 ~= nil then
			return result2
		end
		if EnablePersistSplitPanePreferenceFeature then
			local result3 = splitPanePreference(p)
			if result3 ~= nil then
				return if result3 then SupportPaneMode.Collapsed else SupportPaneMode.Normal
			end
		end
		if flag == nil then
			flag = computed(p)
		end
		return if flag then SupportPaneMode.Collapsed else SupportPaneMode.Normal
	end
	local computed2 = Signals.createComputed(function(p)
		if FFlagEnableSplitPaneTelemetry then
			return computeSupportPaneMode(p)
		end
		local result = signal3(p)
		if result ~= nil then
			return result
		end
		local result2 = signal2(p)
		if result2 ~= nil then
			return result2
		end
		if EnablePersistSplitPanePreferenceFeature then
			local result3 = splitPanePreference(p)
			if result3 ~= nil then
				return if result3 then SupportPaneMode.Collapsed else SupportPaneMode.Normal
			end
		end
		return if computed(p) then SupportPaneMode.Collapsed else SupportPaneMode.Normal
	end)
	local function getSupportPaneMode(p) -- 2 equivalent calls inferred from this helper
		return (computed2(p))
	end

	local signal4, setSupportPaneEntryTarget = Signals.createSignal(nil)

	local signal5, fn5 = Signals.createSignal(nil)

	local function setSupportPaneTopRouteMatcher(supportPaneTopRouteMatcher)
		fn5(function()
			return supportPaneTopRouteMatcher
		end)
	end
	local signal6, setSupportPaneTopRouteKey = Signals.createSignal(nil)
	if not FFlagEnableSplitPaneTelemetry then
		local lastValue = computed(false)

		effect = Signals.createEffect(function(p)
			local result = computed(p)
			if result ~= lastValue then
				fn2(nil)
			end
			lastValue = result
		end)
	end

	local computed3 = Signals.createComputed(function(p)
		local designSpaceViewportWidth = Display.GetDisplayStore(p).getDesignSpaceViewportWidth(p)
		if designSpaceViewportWidth <= 0 then
			return supportRegionSizing
		end
		local v = signal(p) or math.clamp(designSpaceViewportWidth * supportRegionSizing, min, max)
		return v / designSpaceViewportWidth
	end)

	local signal7, v3
	if FFlagSplitPaneFixClassicThemeHeader then
		signal7, v3 = Signals.createSignal(nil)
	end

	local signal8, v4
	if FFlagSplitPaneKeepRootStackMounted then
		signal8, v4 = Signals.createSignal(nil)
	end

	local signal9, v5
	if FFlagAXPauseSceneWhenSplitPaneCollapsed then
		signal9, v5 = Signals.createSignal(false)
	end

	local signal10, setIsSplitEligible = Signals.createSignal(false)
	local sessionScopedSignal, setIsTelemetrySessionInitialized
	if FFlagEnableSplitPaneTelemetry then
		sessionScopedSignal, setIsTelemetrySessionInitialized = SignalsUtils.createSessionScopedSignal(false)
	end

	local function setSupportWidth(supportWidth: number)
		local platformScale = Display.GetDisplayStore(false).getPlatformScale(false)
		local value = supportWidth / (if platformScale and platformScale > 0 then platformScale else 1)
		fn(math.clamp(value, min, max))
	end

	local function evaluateSplitActive(p)
		return evaluateBreakpointEnabled(p) and signal10(p)
	end

	local computed4 = Signals.createComputed(evaluateSplitActive)
	local computed5 = Signals.createComputed(function(p)
		if not computed4(p) then
			return nil
		end
		return getSupportPaneMode(p) -- inferred equivalent call
	end)

	local computed6 = Signals.createComputed(function(p): boolean
		local result = computed5(p)
		return result == nil or result == SupportPaneMode.Collapsed
	end)

	local function getWasSplitPaneAvailable(): boolean
		return false
	end
	if FFlagEnableSplitPaneStackFallbackFix then
		local signal11, fn6 = Signals.createSignal(false)
		if evaluateBreakpointEnabled(false) then
			fn6(true)
		end
		effect2 = Signals.createEffect(function(p)
			if evaluateBreakpointEnabled(p) then
				fn6(true)
			end
		end)
		getWasSplitPaneAvailable = signal11
	end

	local function resetSupportPaneMode()
		fn2(nil)
		fn3(nil)
	end

	local splitPaneStore
	splitPaneStore = {
		getCurrentScreenOrientation = currentScreenOrientationSignal2,
		getIsTelemetrySessionInitialized = sessionScopedSignal,
		setIsTelemetrySessionInitialized = setIsTelemetrySessionInitialized,
		getSupportWidth = signal,
		getSupportWidthFraction = computed3,
		setSupportWidth = setSupportWidth,
		resetSupportWidth = function()
			fn(nil)
		end,
		getMinSupportWidth = function()
			return min
		end,
		getMaxSupportWidth = function()
			return max
		end,

		getContentRegionRect = if FFlagSplitPaneFixClassicThemeHeader then signal7 else nil,
		setContentRegionRect = if FFlagSplitPaneFixClassicThemeHeader then v3 else nil,
		getRootStackSize = if FFlagSplitPaneKeepRootStackMounted then signal8 else nil,
		setRootStackSize = if FFlagSplitPaneKeepRootStackMounted then v4 else nil,

		getIsBreakpointEnabled = Signals.createComputed(evaluateBreakpointEnabled),
		getWasSplitPaneAvailable = getWasSplitPaneAvailable,
		getIsSplitPaneActive = computed4,
		getIsSplitEnabled = computed4,
		getSupportPaneModeIfActive = computed5,
		getIsSplitPaneCollapsedOrNotActive = computed6,
		getHasSupportRoute = if FFlagAXPauseSceneWhenSplitPaneCollapsed then signal9 else nil,
		setHasSupportRoute = if FFlagAXPauseSceneWhenSplitPaneCollapsed then v5 else nil,
		getIsSplitEligible = signal10,
		setIsSplitEligible = setIsSplitEligible,
		getSupportPaneMode = getSupportPaneMode,
		getTemporarySupportPaneMode = signal3,
		getShouldDefaultToCollapsed = computed,
		setSupportPaneMode = function(supportPaneMode)
			fn2(supportPaneMode)
		end,
		setTemporarySupportPaneMode = function(temporarySupportPaneMode)
			fn3(temporarySupportPaneMode)
		end,
		resetSupportPaneMode = resetSupportPaneMode,
		toggleSupportPaneMode = function(mode)
			local v = if FFlagEnableSplitPaneTelemetry then computed6(false) else nil

			local telemetryState
			if FFlagEnableSplitPaneTelemetry then
				telemetryState = SplitPaneTelemetry.getTelemetryStateFromMode(computed5(false))
			end

			local v6 = if getSupportPaneMode(false) == mode then SupportPaneMode.Normal else mode -- inferred equivalent call

			if signal3(false) ~= nil then
				fn3(v6)
			else
				fn2(v6)
			end

			if
				EnablePersistSplitPanePreferenceFeature
				and (mode == SupportPaneMode.Collapsed or mode == SupportPaneMode.Normal)
			then
				fn2(v6)
				fn4(v6 == SupportPaneMode.Collapsed)
			end
			if FFlagEnableSplitPaneTelemetry and sessionScopedSignal(false) then
				local telemetryState2 = SplitPaneTelemetry.getTelemetryStateFromMode(computed5(false))
				if telemetryState ~= telemetryState2 then
					SplitPaneTelemetry.logStateChanged(telemetryState2, SplitPaneTelemetry.Action.Toggle)
				end
				if v ~= computed6(false) then
					SplitPaneTelemetry.logSplitPaneViewChange(
						getTelemetrySnapshot(splitPaneStore, false),
						SplitPaneTelemetry.Action.Toggle
					)
				end
			end
		end,
		getSupportPaneEntryTarget = signal4,
		setSupportPaneEntryTarget = setSupportPaneEntryTarget,
		getSupportPaneTopRouteMatcher = signal5,
		setSupportPaneTopRouteMatcher = setSupportPaneTopRouteMatcher,
		getSupportPaneTopRouteKey = signal6,
		setSupportPaneTopRouteKey = setSupportPaneTopRouteKey,
	}
	if FFlagEnableSplitPaneTelemetry then
		local lastValue = computed(false)
		local lastValue2 = evaluateBreakpointEnabled(false)

		effect = Signals.createEffect(function(p)
			local result = computed(p)
			local flag = result ~= lastValue
			local breakpointEnabled = evaluateBreakpointEnabled(p)
			if flag or breakpointEnabled ~= lastValue2 then
				local supportPaneMode = computeSupportPaneMode(false, lastValue)
				local telemetryState = SplitPaneTelemetry.getTelemetryStateFromMode(
					if lastValue2 and splitPaneStore.getIsSplitEligible(false) then supportPaneMode else nil
				)
				local flag2 = not lastValue2
					or not splitPaneStore.getIsSplitEligible(false)
					or supportPaneMode == SupportPaneMode.Collapsed
				if flag then
					fn2(nil)
				end
				if splitPaneStore.getIsTelemetrySessionInitialized(false) then
					local telemetryState2 = SplitPaneTelemetry.getTelemetryStateFromMode(computed5(false))
					if telemetryState ~= telemetryState2 then
						SplitPaneTelemetry.logStateChanged(telemetryState2, SplitPaneTelemetry.Action.ViewportChanged)
					end
					if flag2 ~= splitPaneStore.getIsSplitPaneCollapsedOrNotActive(false) then
						SplitPaneTelemetry.logSplitPaneViewChange(
							getTelemetrySnapshot(splitPaneStore, false),
							SplitPaneTelemetry.Action.ViewportChanged
						)
					end
				end
			end
			lastValue = result
			lastValue2 = breakpointEnabled
		end)
	end
	return splitPaneStore
end

local splitPaneStore
local function getStore() -- 1 equivalent call inferred from this helper
	if splitPaneStore == nil then
		splitPaneStore = createSplitPaneStore()
	end
	return splitPaneStore
end

return {
	getStore = getStore,
	isSplitEnabledNow = function()
		local store = getStore() -- inferred equivalent call
		return store.getIsBreakpointEnabled(false) and store.getIsSplitEligible(false)
	end,
}