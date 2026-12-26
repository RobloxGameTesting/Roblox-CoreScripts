local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")
local parent = TimeToInteractiveTracker.Parent
local result = require(TimeToInteractiveTracker.Logger):new(script.Name)

local types = require(script.Parent.Parent.types)

local now = require(script.Parent.Parent.Parent.Utils.now)
local sendTTIStat = require(TimeToInteractiveTracker.Utils.sendTTIStat)
local sendTTIStatAtFirstFrame = require(TimeToInteractiveTracker.Utils.sendTTIStatAtFirstFrame)
local buildTTIStatArgs = require(TimeToInteractiveTracker.Utils.buildTTIStatArgs)
local Util = require(TimeToInteractiveTracker.Utils.Util)
local FFlagLuaAppNavTTIMeasurementV2 = require(parent.SharedFlags).FFlagLuaAppNavTTIMeasurementV2
local FFlagTTIEventStreamPlaySessionContext = require(parent.SharedFlags).FFlagTTIEventStreamPlaySessionContext

return function(callback, byStatName)
	local function endEvent(statName: string, data, flag: boolean) -- 2 equivalent calls inferred from this helper
		local currentEndTime
		local v
		local flag2 = false
		local v2 = not data or data.cleanupAfterSend == nil or data.cleanupAfterSend

		local samplingRateOverride = if data then data.samplingRateOverride else nil

		callback(function(byStatName2)
			local entry = byStatName2[statName]
			if entry == nil then
				if FFlagLuaAppNavTTIMeasurementV2 and byStatName and byStatName[statName] then
					return byStatName2
				end
				result:warning(`called before trackStart for eventName={statName}`)
				return byStatName2
			end

			if entry.startTime == nil then
				result:warning(`called before trackStart for eventName={statName}`)
				return byStatName2
			end

			local endTime = now()

			local deltaMs = (endTime - entry.startTime) * 1000
			flag2 = entry.sent ~= true

			if flag2 then
				currentEndTime = endTime
				v = {
					statName = statName,
					startTime = entry.startTime,
					metaData = entry.metadata,
					milestones = entry.milestones,
					samplingRateOverride = samplingRateOverride,
					playSessionId = if FFlagTTIEventStreamPlaySessionContext and data then data.playSessionId else nil,

					universeId = if FFlagTTIEventStreamPlaySessionContext and data then data.universeId else nil,
				}
			end

			local clone = table.clone(byStatName2)
			if flag2 and v2 then
				clone[statName] = nil
			else
				clone[statName] = {
					startTime = entry.startTime,
					endTime = endTime,
					deltaMs = deltaMs,
					sent = true,
					metadata = table.clone(entry.metadata),
					milestones = if entry.milestones then Util.deepCloneMilestones(entry.milestones) else nil,
				}
			end
			return clone
		end)

		if v == nil or currentEndTime == nil then
			return
		end
		if flag then
			sendTTIStatAtFirstFrame(v, if v2 then nil else callback)
			return
		end
		sendTTIStat(buildTTIStatArgs(v, currentEndTime))
	end

	local function trackEnd(statName: string, data)
		endEvent(statName, data, false) -- inferred equivalent call
	end

	local function trackEndAtNextFrame(statName: string, data)
		endEvent(statName, data, true) -- inferred equivalent call
	end

	return trackEnd, trackEndAtNextFrame
end