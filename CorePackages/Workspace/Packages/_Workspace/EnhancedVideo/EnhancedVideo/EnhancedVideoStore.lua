local parent = script.Parent
local parent2 = parent.Parent
local Signals = require(parent2.Signals)
local t = require(parent2.t)
local Loggers = require(parent2.Loggers)

local EnhancedVideoTelemetry = require(parent.EnhancedVideoTelemetry)

local flaggedMutedError = Loggers.flaggedMutedError
local createSignal = Signals.createSignal

local serveEnhancedVideo = require(parent.serveEnhancedVideo)
local Types = require(parent.Types)

local interface = t.interface({
	adDisclosureText = t.string,
	showAdPreferencesUrl = t.boolean,
	videoAssetId = t.string,
	timelineJson = t.optional(t.string),
})

function createEnhancedVideoStore()
	local signal, fn = createSignal("")
	local signal2, fn2 = createSignal(false)
	local signal3, fn3 = createSignal("")
	local signal4, fn4 = createSignal("")

	local function fetchInitialData(p, p2: number)
		return serveEnhancedVideo(p, p2)
			:andThen(function(p)
				local responseBody = p.responseBody
				if not interface(responseBody) then
					flaggedMutedError(
						"EnhancedVideo_InvalidResponseSchema",
						`Response does not match expected schema for universe {p2}`
					)
					return nil
				end
				fn(responseBody.adDisclosureText)
				fn2(responseBody.showAdPreferencesUrl)
				fn3(responseBody.videoAssetId)
				local timelineJson = responseBody.timelineJson or ""
				fn4(timelineJson)
				return {
					videoAssetId = responseBody.videoAssetId,
					timelineJson = timelineJson,
				}
			end)
			:catch(function(err)
				EnhancedVideoTelemetry.logServeEnhancedVideoError(tostring(err))
				return nil
			end)
	end

	return {
		getAdDisclosureText = signal,
		getShowAdPreferencesUrl = signal2,
		getVideoAssetId = signal3,
		getTimelineJson = signal4,
		fetchInitialData = fetchInitialData,
	}
end

return Signals.createComputed(createEnhancedVideoStore)