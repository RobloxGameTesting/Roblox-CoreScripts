local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)

local FFlagEnableArgus = SharedFlags.FFlagEnableArgus
local GetFFlagMomentsFeedStartExpanded = require(Moments.Flags.GetFFlagMomentsFeedStartExpanded)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local function createMomentsPreferencesStore()
	local signal, fn = createSignal(not GetFFlagMomentsFeedStartExpanded())
	local signal2, fn2 = createSignal(false)
	local signal3, fn3 = createSignal(false)
	local signal4, fn4 = createSignal(false)

	local computed = createComputed(function(p)
		return if signal(p) then Enum.ScaleType.Fit else Enum.ScaleType.Crop
	end)

	local function setTeleporting(teleporting: boolean)
		fn4(teleporting)
	end

	local function toggleFeedScaleType()
		if FFlagEnableArgus then
			fn(not signal(false))
		end
	end

	local function toggleFeedGlobalMute()
		if FFlagEnableArgus then
			fn2(not signal2(false))
		end
	end

	local function toggleFeedDebugMode()
		if FFlagEnableArgus then
			fn3(not signal3(false))
		end
	end

	return {
		getMinimized = signal,
		getMediaScaleType = computed,
		toggleFeedScaleType = toggleFeedScaleType,
		getFeedGlobalMute = signal2,
		toggleFeedGlobalMute = toggleFeedGlobalMute,
		getDebugModeEnabled = signal3,
		toggleFeedDebugMode = toggleFeedDebugMode,
		getIsTeleporting = signal4,
		setTeleporting = setTeleporting,
	}
end

return createMomentsPreferencesStore