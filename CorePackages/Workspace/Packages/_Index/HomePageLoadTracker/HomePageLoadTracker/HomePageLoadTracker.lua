local homePageLoadTracker = script:FindFirstAncestor("HomePageLoadTracker")
local parent = homePageLoadTracker.Parent

local LoggingProtocol = require(parent.LoggingProtocol)
local default = LoggingProtocol.default
local SharedFlags = require(parent.SharedFlags)
local TimeToInteractiveTracker = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker
local Milestone = TimeToInteractiveTracker.Milestone

local FFlagLuaAppHomePagePLTDualLog = SharedFlags.FFlagLuaAppHomePagePLTDualLog
local FIntHomePagePLTSampleRate = SharedFlags.FIntHomePagePLTSampleRate

local flag = false

local flag2 = false
local flag3 = false
local flag4 = false

local launch_type

local HomePageLoadTracker = {}

function HomePageLoadTracker.beginVisit()
	local launch_type2 = flag and "warm" or "cold"
	flag = true
	launch_type = launch_type2

	flag2 = false
	flag3 = false
	flag4 = false

	default:logEvent("home_page_load_begin", { launch_type = launch_type2 })

	if FFlagLuaAppHomePagePLTDualLog then
		TimeToInteractiveTracker.trackStart("HomePage_PLT")
		TimeToInteractiveTracker.updateMetadata("HomePage_PLT", { coldStart = launch_type2 == "cold", page = "Home" })
	end
end

function HomePageLoadTracker.logRenderStarted()
	if flag2 then
		return
	end
	flag2 = true
	default:logEvent("home_page_render_started", { launch_type = launch_type })
	if FFlagLuaAppHomePagePLTDualLog then
		TimeToInteractiveTracker.trackMilestone("HomePage_PLT", Milestone.RenderStarted)
	end
end

function HomePageLoadTracker.logSurfaceMounted()
	if flag3 then
		return
	end
	flag3 = true
	default:logEvent("home_page_surface_mounted", { launch_type = launch_type })
	if FFlagLuaAppHomePagePLTDualLog then
		TimeToInteractiveTracker.trackMilestone("HomePage_PLT", Milestone.SurfaceMounted)
	end
end

function HomePageLoadTracker.logFunctionallyReadyAndEnd()
	if flag4 then
		return
	end
	flag4 = true
	default:logEvent("home_page_functionally_ready", { launch_type = launch_type })
	default:logEvent("home_page_load_end", { launch_type = launch_type })
	if FFlagLuaAppHomePagePLTDualLog then
		TimeToInteractiveTracker.trackMilestone("HomePage_PLT", Milestone.FunctionallyReady)
		TimeToInteractiveTracker.trackEnd("HomePage_PLT", { samplingRateOverride = FIntHomePagePLTSampleRate })
	end
end

function HomePageLoadTracker.isWarmVisit(): boolean
	return launch_type == "warm"
end

return HomePageLoadTracker