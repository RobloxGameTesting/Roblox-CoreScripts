-- 18 of 19 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local SchedulingProfiler = {}
local Package = script.Parent.Parent
local LuauPolyfill = require(Package.LuauPolyfill)
local WeakMap = LuauPolyfill.WeakMap

local ReactFiberLane = require(script.Parent.ReactFiberLane)

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local Shared = require(Package.Shared)

local ReactFeatureFlags = require(Package.Shared).ReactFeatureFlags
local enableSchedulingProfiler = ReactFeatureFlags.enableSchedulingProfiler
local ReactVersion = require(Package.Shared).ReactVersion
local getComponentName = require(Package.Shared).getComponentName

local supportsUserTiming = _G.performance ~= nil
local performance = _G.performance or {
	mark = function(str)
		debug.profilebegin(str)
		debug.profileend()
	end,
}

function formatLanes(p): string
	return tostring(p)
end

local profilerEventCallback
local profilerEventTypes = {
	CommitStart = 0,
	CommitStop = 1,
	LayoutEffectsStart = 2,
	LayoutEffectsStop = 3,
	PassiveEffectsStart = 4,
	PassiveEffectsStop = 5,
	RenderStart = 6,
	RenderYield = 7,
	RenderStop = 8,
}

if enableSchedulingProfiler and supportsUserTiming then
	performance.mark("--react-init-" .. tostring(ReactVersion))
end

function SchedulingProfiler.markCommitStarted(lanes)
	if enableSchedulingProfiler then
		if supportsUserTiming then
			performance.mark("--commit-start-" .. formatLanes(lanes))
		end

		if profilerEventCallback then
			profilerEventCallback(profilerEventTypes.CommitStart)
		end
	end
end

function SchedulingProfiler.markCommitStopped(root)
	if enableSchedulingProfiler then
		if supportsUserTiming then
			performance.mark("--commit-stop")
		end

		if profilerEventCallback then
			profilerEventCallback(profilerEventTypes.CommitStop, root)
		end
	end
end

local wakeableIDs = WeakMap.new()
local wakeableID = 0
function getWakeableID(wakeable)
	if not wakeableIDs:has(wakeable) then
		wakeableIDs:set(wakeable, wakeableID)
		wakeableID += 1
	end
	return wakeableIDs:get(wakeable)
end

function SchedulingProfiler.markComponentSuspended(fiber, wakeable)
	if enableSchedulingProfiler and supportsUserTiming then
		local id = getWakeableID(wakeable)
		local componentName = getComponentName(fiber.type) or "Unknown"

		performance.mark("--suspense-suspend-" .. tostring(id) .. "-" .. componentName)
		wakeable:andThen(function()
			performance.mark("--suspense-resolved-" .. tostring(id) .. "-" .. componentName)
		end, function()
			performance.mark("--suspense-rejected-" .. tostring(id) .. "-" .. componentName)
		end)
	end
end

function SchedulingProfiler.markLayoutEffectsStarted(lanes)
	if enableSchedulingProfiler then
		if supportsUserTiming then
			performance.mark("--layout-effects-start-" .. formatLanes(lanes))
		end

		if profilerEventCallback then
			profilerEventCallback(profilerEventTypes.LayoutEffectsStart)
		end
	end
end

function SchedulingProfiler.markLayoutEffectsStopped()
	if enableSchedulingProfiler then
		if supportsUserTiming then
			performance.mark("--layout-effects-stop")
		end

		if profilerEventCallback then
			profilerEventCallback(profilerEventTypes.LayoutEffectsStop)
		end
	end
end

function SchedulingProfiler.markPassiveEffectsStarted(lanes)
	if enableSchedulingProfiler then
		if supportsUserTiming then
			performance.mark("--passive-effects-start-" .. formatLanes(lanes))
		end

		if profilerEventCallback then
			profilerEventCallback(profilerEventTypes.PassiveEffectsStart)
		end
	end
end

function SchedulingProfiler.markPassiveEffectsStopped(root)
	if enableSchedulingProfiler then
		if supportsUserTiming then
			performance.mark("--passive-effects-stop")
		end

		if profilerEventCallback then
			profilerEventCallback(profilerEventTypes.PassiveEffectsStop, root)
		end
	end
end

function SchedulingProfiler.markRenderStarted(lanes)
	if enableSchedulingProfiler then
		if supportsUserTiming then
			performance.mark("--render-start-" .. formatLanes(lanes))
		end

		if profilerEventCallback then
			profilerEventCallback(profilerEventTypes.RenderStart)
		end
	end
end

function SchedulingProfiler.markRenderYielded()
	if enableSchedulingProfiler then
		if supportsUserTiming then
			performance.mark("--render-yield")
		end

		if profilerEventCallback then
			profilerEventCallback(profilerEventTypes.RenderYield)
		end
	end
end

function SchedulingProfiler.markRenderStopped()
	if enableSchedulingProfiler then
		if supportsUserTiming then
			performance.mark("--render-stop")
		end

		if profilerEventCallback then
			profilerEventCallback(profilerEventTypes.RenderStop)
		end
	end
end

function SchedulingProfiler.markRenderScheduled(lane)
	if enableSchedulingProfiler and supportsUserTiming then
		performance.mark("--schedule-render-" .. formatLanes(lane))
	end
end

function SchedulingProfiler.markForceUpdateScheduled(fiber, lane)
	if enableSchedulingProfiler and supportsUserTiming then
		local componentName = getComponentName(fiber.type) or "Unknown"

		performance.mark("--schedule-forced-update-" .. formatLanes(lane) .. "-" .. componentName)
	end
end

function SchedulingProfiler.markStateUpdateScheduled(fiber, lane)
	if enableSchedulingProfiler and supportsUserTiming then
		local componentName = getComponentName(fiber.type) or "Unknown"

		performance.mark("--schedule-state-update-" .. formatLanes(lane) .. "-" .. componentName)
	end
end

SchedulingProfiler.profilerEventTypes = profilerEventTypes

function SchedulingProfiler.registerProfilerEventCallback(callback)
	if profilerEventCallback then
		warn("SchedulingProfiler: Another event callback was already registered.")
	end
	profilerEventCallback = callback
end

return SchedulingProfiler