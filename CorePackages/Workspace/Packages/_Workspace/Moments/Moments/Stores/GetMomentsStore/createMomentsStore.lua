local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local HttpService = game:GetService("HttpService")

local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)

local FFlagEnableArgus = SharedFlags.FFlagEnableArgus
local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)

local createSignal = Signals.createSignal

local function createMomentsStore()
	local signal, fn = createSignal(HttpService:GenerateGUID(false))
	local signal2, setSessionSource = createSignal("watch_tab")
	local signal3, fn2 = createSignal(os.clock())

	local function resetSession()
		fn(HttpService:GenerateGUID(false))
		fn2(os.clock())
		GetMomentsPreferencesStore(false).setTeleporting(false)
	end

	local signal4, fn3 = createSignal(false)

	local signal5, fn4 = createSignal(nil)

	local function toggleFeedDetailVisibility()
		if FFlagEnableArgus then
			fn3(not signal4(false))
		end
	end

	local function requestDeletion(momentId: string, feedItemId: string?, feedSessionId: string?)
		if FFlagEnableArgus then
			fn4({ momentId = momentId, feedItemId = feedItemId, feedSessionId = feedSessionId })
		end
	end

	local function clearPendingDeletion()
		fn4(nil)
	end

	return {
		getMomentsSessionId = signal,
		getSessionSource = signal2,
		setSessionSource = setSessionSource,
		getSessionStartTime = signal3,
		resetSession = resetSession,
		getHideDetails = signal4,
		toggleFeedDetailVisibility = toggleFeedDetailVisibility,
		getPendingDeletion = signal5,
		requestDeletion = requestDeletion,
		clearPendingDeletion = clearPendingDeletion,
	}
end

return createMomentsStore