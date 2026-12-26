local HttpService = game:GetService("HttpService")
local CorePackages = game:GetService("CorePackages")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local InGameMenu = RobloxGui.Modules.InGameMenu

local default = require(CorePackages.Workspace.Packages.LoggingProtocol).default

local isNewInGameMenuEnabled = require(RobloxGui.Modules.isNewInGameMenuEnabled)
local SendAnalytics = require(InGameMenu.Utility.SendAnalytics)
local Constants = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Constants
local ResourcesConstants = require(InGameMenu.Resources.Constants)

local fFlagEnableInGameMenuDurationLogger = require(script.Parent.Flags.GetFFlagEnableInGameMenuDurationLogger)()

local frameRateManager = if Stats then Stats:FindFirstChild("FrameRateManager") else nil

local renderAverage = if frameRateManager then frameRateManager:FindFirstChild("RenderAverage") else nil

local function getCurrentMenuVersion(): number -- 1 equivalent call inferred from this helper
	if isNewInGameMenuEnabled() then
		return 2
	end
	return 1
end

local function getMenuAnimationTime(flag) -- 2 equivalent calls inferred from this helper
	if flag then
		return ResourcesConstants.ShieldOpenAnimationTweenTime
	end
	return ResourcesConstants.ShieldCloseAnimationTweenTime
end

local function getMonoTimeSec(): number -- 7 equivalent calls inferred from this helper
	return os.clock()
end

local function getFps() -- 1 equivalent call inferred from this helper
	if renderAverage then
		return 1000 / renderAverage:GetValue()
	end
	return nil
end

local game_session = HttpService:GenerateGUID()
local monoTimeSec = getMonoTimeSec() -- inferred equivalent call
local monoTimeSec2 = getMonoTimeSec() -- inferred equivalent call
local menu_session
local menu_session2
local interrupted_closing = false
local interrupted_opening = false
local count = 0

local function sendEvent(p, state)
	state.fps = getFps() -- inferred equivalent call
	state.menu_version = getCurrentMenuVersion() -- inferred equivalent call

	if fFlagEnableInGameMenuDurationLogger then
		p ..= "_v" .. state.menu_version
	end

	if state.menu_session then
		if fFlagEnableInGameMenuDurationLogger then
			default:logEvent(p, state)
		else
			SendAnalytics(Constants.AnalyticsInGameMenuName, p, state)
		end
	end
end

local function sendMenuOpening()
	local v
	if fFlagEnableInGameMenuDurationLogger then
		v = Constants.AnalyticsGameMenuOpenStart
	else
		v = Constants.AnalyticsPerfMenuOpening
	end
	local state = {
		menu_session = menu_session,
		game_session = game_session,
		count = count,
		interrupted_closing = interrupted_closing,
	}

	if fFlagEnableInGameMenuDurationLogger then
		sendEvent(Constants.AnalyticsGameMenuFlowStart, state)
	end

	sendEvent(v, state)
end

local function sendMenuStarted(transition_time_total, transition_time_normalized) -- 1 equivalent call inferred from this helper
	local v
	if fFlagEnableInGameMenuDurationLogger then
		v = Constants.AnalyticsGameMenuOpenEnd
	else
		v = Constants.AnalyticsPerfMenuStarted
	end
	sendEvent(v, {
		menu_session = menu_session,
		transition_time_total = transition_time_total,
		transition_time_normalized = transition_time_normalized,
	})
end

local function sendMenuClosed(transition_time_total, transition_time_normalized)
	local v
	if fFlagEnableInGameMenuDurationLogger then
		v = Constants.AnalyticsGameMenuCloseEnd
	else
		v = Constants.AnalyticsPerfMenuClosed
	end
	local state = {
		menu_session = menu_session2,
		transition_time_total = transition_time_total,
		transition_time_normalized = transition_time_normalized,
	}
	sendEvent(v, state)

	if fFlagEnableInGameMenuDurationLogger then
		sendEvent(Constants.AnalyticsGameMenuFlowEnd, state)
	end
end

local function sendMenuEnding(session_time, flag: boolean?) -- 2 equivalent calls inferred from this helper
	local reason = flag and "leaving" or "resume"

	local v
	if fFlagEnableInGameMenuDurationLogger then
		v = Constants.AnalyticsGameMenuCloseStart
	else
		v = Constants.AnalyticsPerfMenuEnding
	end
	sendEvent(v, {
		menu_session = menu_session,
		session_time = session_time,
		reason = reason,
		interrupted_opening = interrupted_opening,
	})
end

local PerfUtils = {}

function PerfUtils.menuOpenBegin()
	if menu_session then
		return
	end
	count += 1
	monoTimeSec = getMonoTimeSec() -- inferred equivalent call
	menu_session = HttpService:GenerateGUID()
	sendMenuOpening()
	interrupted_opening = true
	interrupted_closing = false
end
function PerfUtils.menuOpenComplete()
	local monoTimeSec3 = getMonoTimeSec() -- inferred equivalent call
	local transition_time_total = monoTimeSec3 - monoTimeSec
	sendMenuStarted(transition_time_total, transition_time_total - getMenuAnimationTime(true)) -- inferred equivalent call

	interrupted_opening = false
end
function PerfUtils.menuClose()
	monoTimeSec2 = getMonoTimeSec() -- inferred equivalent call
	sendMenuEnding(monoTimeSec2 - monoTimeSec, false) -- inferred equivalent call

	menu_session2 = menu_session
	menu_session = nil
	interrupted_opening = false
	interrupted_closing = true
end
function PerfUtils.menuCloseComplete()
	local monoTimeSec = getMonoTimeSec() -- inferred equivalent call
	local transition_time_total = monoTimeSec - monoTimeSec2
	sendMenuClosed(transition_time_total, transition_time_total - getMenuAnimationTime(false)) -- inferred equivalent call
	menu_session2 = nil
	interrupted_closing = false
end
function PerfUtils.leavingGame()
	local monoTimeSec3 = getMonoTimeSec() -- inferred equivalent call
	sendMenuEnding(monoTimeSec3 - monoTimeSec, true) -- inferred equivalent call

	menu_session = nil
end
PerfUtils.getFps = getFps
return PerfUtils