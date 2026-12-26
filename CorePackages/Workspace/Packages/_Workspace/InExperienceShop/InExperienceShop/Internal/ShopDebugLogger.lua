local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local FFlagEnableShopDebugLogging = require(InExperienceShop.Flags.FFlagEnableShopDebugLogging)

local function log(p: string)
	if FFlagEnableShopDebugLogging then
		print("[ShopDebug]", p)
	end
end

local function logLazy(callback)
	if FFlagEnableShopDebugLogging then
		print("[ShopDebug]", callback())
	end
end

local function startTimer(): number?
	if FFlagEnableShopDebugLogging then
		return os.clock()
	end
	return nil
end

local function logElapsed(p: string, p2: number?)
	if FFlagEnableShopDebugLogging and p2 ~= nil then
		print("[ShopDebug]", p, string.format("(%.3fs)", os.clock() - p2))
	end
end

local function logElapsedLazy(callback, p: number?)
	if FFlagEnableShopDebugLogging and p ~= nil then
		print("[ShopDebug]", callback(), string.format("(%.3fs)", os.clock() - p))
	end
end

local function tracePromise(p, p2)
	if not FFlagEnableShopDebugLogging then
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