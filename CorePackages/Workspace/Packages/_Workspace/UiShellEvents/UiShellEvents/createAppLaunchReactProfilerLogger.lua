local TelemetryService = game:GetService("TelemetryService")

local parent = script.Parent
local parent2 = parent.Parent
local AppCommonLib = require(parent2.AppCommonLib)
local LoggingProtocol = require(parent2.LoggingProtocol)
local RoactUtils = require(parent2.RoactUtils)
local isReactProfilingEnabled = RoactUtils.Profiling.isReactProfilingEnabled

local defineFastFlag = game:DefineFastFlag("SupportTerminalMilestoneInReactProfilerLogger", false)

local duration = game:DefineFastInt("AppLaunchReactProfilerLoggerCollectionTimeoutSec", 30)
local defineFastString = game:DefineFastString(
	"SupportedAppLaunchMilestonesForReactProfilerLogger",
	"lua_app_starter_script_requires_end,fetch_homepage_data_begin,fetch_homepage_data_end,home_page_interactive"
)

local function getSupportedMilestones() -- 1 equivalent call inferred from this helper
	local partSet = {}
	local parts = defineFastString:split(",")
	for _, part in parts do
		partSet[part] = true
	end
	return partSet
end

local v = {
	eventName = "AppLaunchReactProfilerUpdateCount",
	backends = { "RobloxTelemetryStat" },
	lastUpdated = { 2025, 2, 25 },
	throttlingPercentage = 0,
}
local v2 = {
	eventName = "AppLaunchReactProfilerRenderDuration",
	backends = { "RobloxTelemetryStat" },
	lastUpdated = { 2025, 2, 25 },
	throttlingPercentage = 0,
}
local v3 = {
	eventName = "AppLaunchReactProfilerCommitDuration",
	backends = { "RobloxTelemetryStat" },
	lastUpdated = { 2025, 2, 25 },
	throttlingPercentage = 0,
}
local v4 = {
	eventName = "AppLaunchReactProfilerExclusiveRenderDuration",
	backends = { "RobloxTelemetryStat" },
	lastUpdated = { 2025, 2, 25 },
	throttlingPercentage = 0,
}
local v5 = {
	eventName = "AppLaunchReactProfilerExclusiveCommitDuration",
	backends = { "RobloxTelemetryStat" },
	lastUpdated = { 2025, 2, 25 },
	throttlingPercentage = 0,
}

local function logProfilerData(items)
	if next(items) == nil then
		return
	end

	for _, item in items do
		TelemetryService:LogStat(v, {
			customFields = {
				profilerId = item.profilerId,
				milestoneName = item.milestoneName,
			},
		}, item.updateCount)
		TelemetryService:LogStat(v2, {
			customFields = {
				profilerId = item.profilerId,
				milestoneName = item.milestoneName,
			},
		}, item.renderDuration)
		TelemetryService:LogStat(v3, {
			customFields = {
				profilerId = item.profilerId,
				milestoneName = item.milestoneName,
			},
		}, item.commitDuration)
		TelemetryService:LogStat(v4, {
			customFields = {
				profilerId = item.profilerId,
				milestoneName = item.milestoneName,
			},
		}, item.exclusiveRenderDuration)
		TelemetryService:LogStat(v5, {
			customFields = {
				profilerId = item.profilerId,
				milestoneName = item.milestoneName,
			},
		}, item.exclusiveCommitDuration)
	end
end

local function createProfilerData(profilerId: string, milestoneName: string) -- 2 equivalent calls inferred from this helper
	return {
		profilerId = profilerId,
		milestoneName = milestoneName,
		updateCount = 0,
		renderDuration = 0,
		commitDuration = 0,
		exclusiveRenderDuration = 0,
		exclusiveCommitDuration = 0,
	}
end

local function updateProfilerData(profilerData, p) -- 2 equivalent calls inferred from this helper
	profilerData.updateCount += 1
	profilerData.renderDuration += p.render.duration
	profilerData.commitDuration += p.commit.duration
	profilerData.exclusiveRenderDuration += p.render.exclusiveDuration
	profilerData.exclusiveCommitDuration += p.commit.exclusiveDuration
end

local function createAppLaunchReactProfilerLogger(p, p2: string?)
	if not isReactProfilingEnabled then
		return
	end

	local eventsByProfilerId = {}

	local list = {}

	local function correlateProfilerData()
		local profilerData = {}

		for k, event in eventsByProfilerId do
			local len = #event
			local len2 = #list

			local i = 1
			local i2 = 1

			local profilerData2
			local profilerData3 = createProfilerData(k, "aggregate") -- inferred equivalent call
			while i <= len and i2 <= len2 do
				local entry = event[i]
				local item = list[i2]
				if profilerData2 == nil then
					profilerData2 = createProfilerData(k, item.eventName) -- inferred equivalent call
				end
				if entry.render.startTime < item.eventTime then
					updateProfilerData(profilerData2, entry) -- inferred equivalent call
					updateProfilerData(profilerData3, entry) -- inferred equivalent call

					i += 1
				else
					if profilerData2.updateCount > 0 then
						table.insert(profilerData, profilerData2)
					end
					i2 += 1
					profilerData2 = nil
				end
			end

			if profilerData2 and profilerData2.updateCount > 0 then
				table.insert(profilerData, profilerData2)
			end

			if profilerData3.updateCount > 0 then
				table.insert(profilerData, profilerData3)
			end
		end

		eventsByProfilerId = {}
		list = {}

		return profilerData
	end

	local function getOrCreateEventsForProfiler(profilerId: string) -- 2 equivalent calls inferred from this helper
		local events = eventsByProfilerId[profilerId]
		if events == nil then
			events = {}
			eventsByProfilerId[profilerId] = events
		end
		return events
	end

	local onRenderConnection = p.onRender:connect(
		function(render)
			local events = getOrCreateEventsForProfiler(render.profilerId) -- inferred equivalent call
			table.insert(events, {
				render = render,
				commit = {
					profilerId = render.profilerId,
					commitTime = render.commitTime,
					duration = 0,
					exclusiveDuration = 0,
				},
			})
		end
	)

	local onCommitConnection = p.onCommit:connect(
		function(commit)
			local events = getOrCreateEventsForProfiler(commit.profilerId) -- inferred equivalent call
			local event = events[#events]
			if event ~= nil and event.render.commitTime == commit.commitTime then
				event.commit = commit
			else
				warn("Profiler invariants are broken")
			end
		end
	)

	local result

	if defineFastFlag then
		local supportedMilestones = getSupportedMilestones() -- inferred equivalent call
		result = LoggingProtocol.default:setDurationLoggerListener(function(eventName: string)
			if supportedMilestones[eventName] then
				local eventTime = os.clock() * 1000
				table.insert(list, {
					eventName = eventName,
					eventTime = eventTime,
				})
			end

			if p2 ~= nil and eventName == p2 and result ~= nil then
				result:disconnect()
				result = nil
			end
		end)
	else
		result = LoggingProtocol.default:setDurationLoggerListener(function(eventName: string)
			local eventTime = os.clock() * 1000
			table.insert(list, {
				eventName = eventName,
				eventTime = eventTime,
			})
		end)
	end

	local function disconnectListeners() -- 1 equivalent call inferred from this helper
		if onRenderConnection ~= nil then
			onRenderConnection:disconnect()
			onRenderConnection = nil
		end
		if onCommitConnection ~= nil then
			onCommitConnection:disconnect()
			onCommitConnection = nil
		end
		if result ~= nil then
			result:disconnect()
			result = nil
		end
	end

	task.delay(duration, function()
		disconnectListeners() -- inferred equivalent call
		local profilerData = correlateProfilerData()
		logProfilerData(profilerData)
	end)
end

return createAppLaunchReactProfilerLogger