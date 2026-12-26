local InExperienceOffers = script:FindFirstAncestor("InExperienceOffers")
local parent = InExperienceOffers.Parent

local Promise = require(parent.Promise)
local FFlagEnableOffersDebugLogging = require(InExperienceOffers.Flags.FFlagEnableOffersDebugLogging)

local function log(p: string)
	if FFlagEnableOffersDebugLogging then
		print("[OffersDebug]", p)
	end
end

local function logLazy(callback)
	if FFlagEnableOffersDebugLogging then
		print("[OffersDebug]", callback())
	end
end

local function startTimer(): number?
	if FFlagEnableOffersDebugLogging then
		return os.clock()
	end
	return nil
end

local function logElapsed(p: string, p2: number?)
	if FFlagEnableOffersDebugLogging and p2 ~= nil then
		print("[OffersDebug]", p, string.format("(%.3fs)", os.clock() - p2))
	end
end

local function logElapsedLazy(callback, p: number?)
	if FFlagEnableOffersDebugLogging and p ~= nil then
		print("[OffersDebug]", callback(), string.format("(%.3fs)", os.clock() - p))
	end
end

local function tracePromise(p, p2)
	if not FFlagEnableOffersDebugLogging then
		return p
	end

	local v = p
	if p2.onSuccess then
		local onSuccess = p2.onSuccess
		v = v:andThen(function(p)
			onSuccess(p)
			return p
		end)
	end
	if p2.onError then
		local onError = p2.onError
		v = v:catch(function(err)
			onError(err)
			return Promise.reject(err)
		end)
	end
	return v
end

return {
	log = log,
	logLazy = logLazy,
	startTimer = startTimer,
	logElapsed = logElapsed,
	logElapsedLazy = logElapsedLazy,
	tracePromise = tracePromise,
}