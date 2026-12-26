local HttpService = game:GetService("HttpService")

local app_session = HttpService:GenerateGUID()
local landing_page_session
local lastTime = os.clock()
local function getLandingPageTiming() -- 1 equivalent call inferred from this helper
	local now = os.clock()
	if not landing_page_session then
		return nil
	end

	local elapsed = now - lastTime
	return {
		app_session = app_session,
		landing_page_session = landing_page_session,
		duration = elapsed,
	}
end

local AuthTimingUtil = {}

function AuthTimingUtil.landingPageLoadStart()
	landing_page_session = HttpService:GenerateGUID()
	lastTime = os.clock()
end

function AuthTimingUtil.landingPageLoadFinish()
	local landingPageTiming = getLandingPageTiming() -- inferred equivalent call
	landing_page_session = nil
	return landingPageTiming
end

return AuthTimingUtil