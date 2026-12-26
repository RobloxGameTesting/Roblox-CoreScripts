local AppLaunchTracker = script:FindFirstAncestor("AppLaunchTracker")
local RoduxPerfTracker = require(AppLaunchTracker.RoduxPerfTracker)
local DiscoveryAppLaunchEvents = require(AppLaunchTracker.DiscoveryAppLaunchEvents)
local AppLaunchTrackerTypes = require(AppLaunchTracker.AppLaunchTrackerTypes)

local FIntAppLaunchTrackerEnableHundredthsPercent = require(AppLaunchTracker.Flags).FIntAppLaunchTrackerEnableHundredthsPercent
local isEnabled = math.random(10000) <= FIntAppLaunchTrackerEnableHundredthsPercent

local defineFastFlag = game:DefineFastFlag("LuaAppShouldTrackTopThunks", false)
local duration = game:DefineFastInt("LuaAppLaunchTrackerTimeoutSec", 60)
local defineFastString = game:DefineFastString(
	"LuaAppLaunchTrackerMilestones",
	"lua_app_starter_script_requires_begin,lua_app_starter_script_requires_end,startup_page_did_mount,fetch_homepage_data_begin,home_page_container_init,fetch_homepage_data_end,home_page_interactive_legacy,home_page_interactive"
)

local DiscoveryAppLaunchTracker = {}
DiscoveryAppLaunchTracker.__index = DiscoveryAppLaunchTracker

function DiscoveryAppLaunchTracker.isEnabled()
	return isEnabled
end

function DiscoveryAppLaunchTracker.disable()
	isEnabled = false
end

function DiscoveryAppLaunchTracker.new(loggingProtocol)
	local success, result = pcall(function()
		local result = {}
		local result2 = defineFastString:gmatch("([A-Za-z0-9_]+)")
		for k in result2 do
			result[k] = true
		end
		return result
	end)

	if not success then
		DiscoveryAppLaunchEvents.reportError(loggingProtocol, "Failed to parse FStringLuaAppLaunchTrackerMilestones")
	end

	local self = setmetatable({
		roduxTracker = RoduxPerfTracker.new(true, defineFastFlag, true),
		numTileRenders = 0,
		numTilesInit = 0,
		numFeedRenders = 0,
		numFeedItems = 0,
		totalSduiDuration = 0,
		previousMilestone = "",
		previousMilestoneTime = 0,
		loggingProtocol = loggingProtocol,
		supportedMilestones = if success then result else {},
	}, DiscoveryAppLaunchTracker)

	if duration > 0 then
		task.delay(duration, function()
			if isEnabled then
				DiscoveryAppLaunchEvents.reportError(
					loggingProtocol,
					`Timeout after previousMilestone: {self.previousMilestone}`
				)
				self.roduxTracker:stopTracking()
				DiscoveryAppLaunchTracker.disable()
			end
		end)
	end

	return self
end

function DiscoveryAppLaunchTracker:trackTileRender()
	self.numTileRenders += 1
end
function DiscoveryAppLaunchTracker:trackTileInit()
	self.numTilesInit += 1
end
function DiscoveryAppLaunchTracker:trackFeedRender()
	self.numFeedRenders += 1
end
function DiscoveryAppLaunchTracker:trackNumFeedItems(numFeedItems: number)
	self.numFeedItems = numFeedItems
end

function DiscoveryAppLaunchTracker:trackSduiDuration(amount: number)
	self.totalSduiDuration += amount
end

function DiscoveryAppLaunchTracker:onMilestoneChanged(previousMilestone: string)
	if not isEnabled then
		return
	end

	if not self.supportedMilestones[previousMilestone] then
		return
	end

	local now = os.clock()
	if self.previousMilestoneTime > 0 then
		local v = (now - self.previousMilestoneTime) * 1000
		local stats = self.roduxTracker:getStats()
		DiscoveryAppLaunchEvents.reportStatsforMilestone(
			self.loggingProtocol,
			previousMilestone,
			self.previousMilestone,
			v,
			stats,
			self.numTilesInit,
			self.numTileRenders,
			self.numFeedItems,
			self.numFeedRenders,
			self.totalSduiDuration
		)
	end

	self.roduxTracker:clear()
	self.numFeedRenders = 0
	self.numTilesInit = 0
	self.numTileRenders = 0
	self.totalSduiDuration = 0

	self.previousMilestone = previousMilestone
	self.previousMilestoneTime = now
end

function DiscoveryAppLaunchTracker:stopTracking()
	self.roduxTracker:stopTracking()
	DiscoveryAppLaunchTracker.disable()
end

function DiscoveryAppLaunchTracker.createDefault(...)
	DiscoveryAppLaunchTracker.default = DiscoveryAppLaunchTracker.new(...)
end

return DiscoveryAppLaunchTracker