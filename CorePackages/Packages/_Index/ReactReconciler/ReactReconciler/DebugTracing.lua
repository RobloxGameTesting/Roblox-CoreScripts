-- 16 of 16 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)

local Shared = require(Packages.Shared)
local console = Shared.console
local exports = {}

local log

local ReactFiberLaneModule = require(script.Parent.ReactFiberLane)

local enableDebugTracing = require(Packages.Shared).ReactFeatureFlags.enableDebugTracing

local nativeConsoleLog

local pendingGroupArgs = {}

local printedGroupIndex = 0

function decimalToBinaryString(decimal: number)
	local result = ""
	repeat
		local int, frac = math.modf(decimal / 2)
		decimal = int
		result = math.ceil(frac) .. result
	until decimal == 0

	local nbZero = 31 - string.len(result)
	return string.rep("0", nbZero) .. result
end

local function formatLanes(decimal) -- 6 equivalent calls inferred from this helper
	return "0b" .. decimalToBinaryString(decimal)
end

local function group(...)
	for _, groupArg in { ... } do
		table.insert(pendingGroupArgs, groupArg)
	end
	if nativeConsoleLog == nil then
		nativeConsoleLog = console.log
		console.log = log
	end
end

local function groupEnd()
	table.remove(pendingGroupArgs, 1)
	while printedGroupIndex > #pendingGroupArgs do
		console.groupEnd()
		printedGroupIndex -= 1
	end
	if #pendingGroupArgs == 0 then
		console.log = nativeConsoleLog
		nativeConsoleLog = nil
	end
end

function log(...)
	if printedGroupIndex < #pendingGroupArgs then
		for i = printedGroupIndex + 1, #pendingGroupArgs do
			local groupArgs = pendingGroupArgs[i]
			console.group(groupArgs)
		end
		printedGroupIndex = #pendingGroupArgs
	end
	if typeof(nativeConsoleLog) == "function" then
		nativeConsoleLog(...)
	else
		console.log(...)
	end
end

function exports.logCommitStarted(lanes)
	if ReactGlobals.__DEV__ and enableDebugTracing then
		group(
			string.format("* commit (%s)", formatLanes(lanes)), -- inferred equivalent call
			"",
			"",
			""
		)
	end
end

function exports.logCommitStopped()
	if ReactGlobals.__DEV__ and enableDebugTracing then
		groupEnd()
	end
end

function exports.logComponentSuspended(componentName: string, wakeable)
	if ReactGlobals.__DEV__ and enableDebugTracing then
		log(string.format("* %s suspended", componentName))

		wakeable:andThen(function()
			log(string.format("* %s resolved", componentName))
		end, function()
			log(string.format("* %s rejected", componentName))
		end)
	end
end

function exports.logLayoutEffectsStarted(lanes)
	if ReactGlobals.__DEV__ and enableDebugTracing then
		group(string.format("* layout effects (%s)", formatLanes(lanes))) -- inferred equivalent call
	end
end

function exports.logLayoutEffectsStopped()
	if ReactGlobals.__DEV__ and enableDebugTracing then
		groupEnd()
	end
end

function exports.logPassiveEffectsStarted(lanes)
	if ReactGlobals.__DEV__ and enableDebugTracing then
		group(string.format("* passive effects (%s)", formatLanes(lanes))) -- inferred equivalent call
	end
end

function exports.logPassiveEffectsStopped()
	if ReactGlobals.__DEV__ and enableDebugTracing then
		groupEnd()
	end
end

function exports.logRenderStarted(lanes)
	if ReactGlobals.__DEV__ and enableDebugTracing then
		group(string.format("* render (%s)", formatLanes(lanes))) -- inferred equivalent call
	end
end

function exports.logRenderStopped()
	if ReactGlobals.__DEV__ and enableDebugTracing then
		groupEnd()
	end
end

function exports.logForceUpdateScheduled(componentName: string, lane)
	if ReactGlobals.__DEV__ and enableDebugTracing then
		log(string.format("* %s forced update (%s)", componentName, formatLanes(lane))) -- inferred equivalent call
	end
end

function exports.logStateUpdateScheduled(componentName: string, lane, payloadOrAction)
	if ReactGlobals.__DEV__ and enableDebugTracing then
		log(string.format("* %s updated state (%s)", componentName, formatLanes(lane))) -- inferred equivalent call
	end
end

return exports