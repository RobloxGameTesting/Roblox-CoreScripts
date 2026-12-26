local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local Cryo = require(parent.Cryo)
local HttpClient = require(parent.HttpClient)

local maxRetryCount = game:DefineFastInt("SduiMaxRetryCount", 2)
local retryJitterMinMs = game:DefineFastInt("SduiRetryJitterMinMs", 100)
local retryJitterMaxMs = game:DefineFastInt("SduiRetryJitterMaxMs", 1000)
local retryBudgetSec = game:DefineFastInt("SduiRetryBudgetSec", 20)

local defineFastInt = game:DefineFastInt("SduiFetchTimeoutHeadroomSec", 10)

local function getRequestDeadlineSec() -- 1 equivalent call inferred from this helper
	return retryBudgetSec + defineFastInt
end

local function getFetchTimeoutSec()
	return getRequestDeadlineSec() + 5 -- inferred equivalent call
end

local function getDefaultRetryOptions()
	return {
		maxRetryCount = maxRetryCount,
		retryJitterMinMs = retryJitterMinMs,
		retryJitterMaxMs = retryJitterMaxMs,
		retryBudgetSec = retryBudgetSec,
		retryOnHttpErrors = {
			[Enum.HttpError.ConnectFail] = true,
			[Enum.HttpError.DnsResolve] = true,
			[Enum.HttpError.NetFail] = true,
		},
	}
end

local function resolve(p)
	if p == nil then
		return getDefaultRetryOptions()
	end
	if p.mode == "none" then
		return nil
	end
	local joined = Cryo.Dictionary.join(getDefaultRetryOptions(), p.overrides)

	local joinedRetryBudgetSec = joined.retryBudgetSec
	if joinedRetryBudgetSec ~= nil then
		joined.retryBudgetSec = math.min(joinedRetryBudgetSec, retryBudgetSec)
	else
		joined.retryBudgetSec = retryBudgetSec
	end

	return joined
end

return {
	resolve = resolve,
	getRequestDeadlineSec = getRequestDeadlineSec,
	getFetchTimeoutSec = getFetchTimeoutSec,
}