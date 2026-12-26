local BuildExperience = script:FindFirstAncestor("BuildExperience")

local createAppVisibilityTracker = require(BuildExperience.Telemetry.createAppVisibilityTracker)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local summarizeSteps = require(BuildExperience.Telemetry.summarizeSteps)

local function getAppLifecycleObserverService() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return game:GetService("AppLifecycleObserverService")
	end)
	return if success then result else nil
end

local appVisibilityTracker

local function getIsNeverHidden(): boolean
	return false
end

local function getWallClockSeconds()
	return DateTime.now().UnixTimestampMillis / 1000
end

local function createTurnWorkTelemetry(callback, options)
	local options2 = options or {}
	local now = options2.now or getWallClockSeconds
	local appLifecycleObserverService = if options2.appLifecycleObserverService ~= nil
		then options2.appLifecycleObserverService
		else getAppLifecycleObserverService() -- inferred equivalent call

	local fn

	if options2.isAppHidden ~= nil then
		fn = options2.isAppHidden
	elseif options2.appLifecycleObserverService == nil then
		if appVisibilityTracker == nil and appLifecycleObserverService ~= nil then
			appVisibilityTracker = createAppVisibilityTracker(appLifecycleObserverService)
		end
		fn = appVisibilityTracker or getIsNeverHidden
	else
		fn = getIsNeverHidden
	end

	local result
	local flag = false
	local flag2 = false
	local backgroundCount = 0
	local headerToggleCount = 0
	local stepToggleCount = 0
	local segmentSteps = {}
	local stats = summarizeSteps.combineStats({})

	local dict = {}
	local count = 0
	local headerExpanded = false

	local sum = 0
	local result2
	local hiddenSeconds = 0
	local count2 = 0
	local connections = {}

	local function getHiddenSeconds() -- 4 equivalent calls inferred from this helper
		local v = result2
		return sum + (if v ~= nil then math.max(0, now() - v) else 0)
	end

	local function watchVisibility()
		count2 += 1
		if count2 > 1 then
			return
		end
		if fn() then
			result2 = now()
		end
		if appLifecycleObserverService ~= nil then
			table.insert(
				connections,
				appLifecycleObserverService.OnHide:Connect(function()
					if result2 == nil then
						result2 = now()
						if result ~= nil and not flag then
							backgroundCount += 1
						end
					end
				end)
			)

			table.insert(
				connections,
				appLifecycleObserverService.OnUnhide:Connect(function()
					local v = result2
					if v ~= nil then
						sum += math.max(0, now() - v)
						result2 = nil
					end
				end)
			)
		end
	end

	local function stopWatchingVisibility() -- 2 equivalent calls inferred from this helper
		count2 -= 1
		if count2 > 0 then
			return
		end
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		sum = 0
		result2 = nil
	end

	local function getCurrentStats() -- 3 equivalent calls inferred from this helper
		local segmentSteps2 = {}
		for _, segmentStep in segmentSteps do
			table.insert(segmentSteps2, segmentStep)
		end
		return summarizeSteps.combineStats(segmentSteps2)
	end

	local function getStats() -- 1 equivalent call inferred from this helper
		if next(segmentSteps) == nil then
			return stats
		end
		return getCurrentStats()
	end

	local function isRunning(): boolean -- 3 equivalent calls inferred from this helper
		return result ~= nil and not flag2
	end

	local function markTurnDone()
		flag2 = true
	end

	local function start()
		if result ~= nil or flag then
			return
		end

		result = now()
		watchVisibility()
		hiddenSeconds = getHiddenSeconds() -- inferred equivalent call
		if result2 ~= nil then
			backgroundCount += 1
		end
	end

	local function finish(outcome: string)
		local v = result
		if v == nil or flag then
			return
		end

		local clamped = math.max(0, getHiddenSeconds() - hiddenSeconds) -- inferred equivalent call
		flag = true
		flag2 = outcome ~= "left"
		stopWatchingVisibility() -- inferred equivalent call

		local turnMs = math.max(0, math.round((now() - v) * 1000))
		local backgroundMs = math.min(turnMs, math.round(clamped * 1000))
		local stats = getStats() -- inferred equivalent call
		sendBuildExperienceEvent("TURN_WORK_FINISHED", callback(), {
			completed = tostring(outcome == "completed"),
			outcome = tostring(outcome),
			turnMs = tostring(turnMs),
			foregroundMs = tostring(turnMs - backgroundMs),
			backgroundMs = tostring(backgroundMs),
			backgroundCount = tostring(backgroundCount),
			stepCount = tostring(stats.count),
			titleHeading = tostring(stats.titleSources.heading or 0),
			titleSummary = tostring(stats.titleSources.summary or 0),
			titleFallback = tostring(stats.titleSources.fallback or 0),
			titleFailed = tostring(stats.titleSources.failed or 0),
			titleAskedUser = tostring(stats.titleSources.askedUser or 0),
			fallbackTools = summarizeSteps.joinFallbackTools(stats.fallbackTools),
			headerExpanded = tostring(headerExpanded),
			headerToggleCount = tostring(headerToggleCount),
			stepToggleCount = tostring(stepToggleCount),
		})
	end

	local function setSegmentSteps(key: string, segmentStep)
		if segmentStep == nil then
			segmentSteps[key] = nil
		else
			segmentSteps[key] = segmentStep
			stats = getCurrentStats() -- inferred equivalent call
		end
	end

	local function setHeaderExpanded(headerExpanded2: boolean)
		headerExpanded = headerExpanded2
	end

	local function recordHeaderToggle(expanded: boolean)
		headerToggleCount += 1
		sendBuildExperienceEvent("TURN_WORK_TOGGLE", callback(), {
			target = "header",
			expanded = tostring(expanded),
			whileRunning = tostring(isRunning()), -- inferred equivalent call
			stepCount = tostring(getCurrentStats().count), -- inferred equivalent call
		})
	end

	local function recordStepToggle(stepIndex: number, expanded: boolean)
		stepToggleCount += 1
		sendBuildExperienceEvent("TURN_WORK_TOGGLE", callback(), {
			target = "step",
			stepIndex = tostring(stepIndex),
			expanded = tostring(expanded),
			whileRunning = tostring(isRunning()), -- inferred equivalent call
			stepCount = tostring(getCurrentStats().count), -- inferred equivalent call
		})
	end

	local function openSpan(text: string, identity) -- 2 equivalent calls inferred from this helper
		if dict[text] ~= nil then
			return
		end
		watchVisibility()
		dict[text] = { openedAt = now(), hiddenSecondsAtOpen = getHiddenSeconds(), identity = identity } -- inferred equivalent call
	end

	local function closeSpan(key: string)
		local entry = dict[key]
		if entry == nil then
			return
		end
		local value = now() - entry.openedAt - (getHiddenSeconds() - entry.hiddenSecondsAtOpen) -- inferred equivalent call
		dict[key] = nil
		stopWatchingVisibility() -- inferred equivalent call

		local clone = table.clone(entry.identity)
		clone.openMs = tostring(math.round(math.clamp(value, 0, 1800) * 1000))
		clone.whileRunning = tostring(isRunning()) -- inferred equivalent call
		sendBuildExperienceEvent("TURN_WORK_OPEN_TIME", callback(), clone)
	end

	local function openHeaderSpan()
		openSpan("header", { target = "header" }) -- inferred equivalent call
	end

	local function closeHeaderSpan()
		closeSpan("header")
	end

	local function openStepSpan(stepIndex: number)
		count += 1
		openSpan(`step{count}`, { target = "step", stepIndex = tostring(stepIndex) }) -- inferred equivalent call
		return count
	end

	local function closeStepSpan(p: number)
		closeSpan(`step{p}`)
	end

	return {
		start = start,
		finish = finish,
		setSegmentSteps = setSegmentSteps,
		setHeaderExpanded = setHeaderExpanded,
		recordHeaderToggle = recordHeaderToggle,
		recordStepToggle = recordStepToggle,
		markTurnDone = markTurnDone,
		openHeaderSpan = openHeaderSpan,
		closeHeaderSpan = closeHeaderSpan,
		openStepSpan = openStepSpan,
		closeStepSpan = closeStepSpan,
	}
end

return createTurnWorkTelemetry