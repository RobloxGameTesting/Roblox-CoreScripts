local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local FFlagBuildExperienceManageMonetizationTool = require(parent.SharedFlags).FFlagBuildExperienceManageMonetizationTool
local FFlagBuildExperienceStepList = require(BuildExperience.Flags.FFlagBuildExperienceStepList)
local FFlagBuildExperienceToolDisplaySummary = require(BuildExperience.Flags.FFlagBuildExperienceToolDisplaySummary)

local function constantSource(): number
	return 0
end

local function useReactiveValue(callback)
	local callback2 = React.useCallback(function(callback2)
		if typeof(callback) == "function" then
			return callback(callback2)
		end
		if typeof(callback2) == "function" then
			callback2(constantSource)
		end
		return callback
	end, { callback })

	return (SignalsReact.useSignalState(callback2))
end

local function localizeActivityLabel(key: string, data, dict, p: string, object, callback)
	local entry = dict[key]
	if entry ~= nil then
		return entry
	end
	local v = FFlagBuildExperienceStepList and callback ~= nil
	if data == nil or data.kind ~= "tool_call" then
		return key
	end

	if
		FFlagBuildExperienceToolDisplaySummary
		and data.status ~= "failed"
		and typeof(data.displaySummary) == "string"
		and data.displaySummary ~= ""
	then
		return data.displaySummary
	end
	local v2
	if typeof(data.title) == "string" and data.title ~= "" then
		v2 = data.title
	else
		v2 = LocalizationStrings.CHAT_TOOL
	end

	local getChatToolActivityLocalizationKey = LocalizationStrings.getChatToolActivityLocalizationKey
	local v3
	if v and callback ~= nil and data.status ~= "failed" then
		v3 = callback(data.title)
	else
		v3 = getChatToolActivityLocalizationKey(data.title, data.status)
	end
	if v3 ~= nil then
		if not FFlagBuildExperienceManageMonetizationTool then
			return object:Format(v3)
		end
		local success, result = pcall(object.Format, object, v3)
		if success then
			return result
		end
	end
	local title = if v2 == LocalizationStrings.CHAT_TOOL then p else v2
	if data.status == "completed" and not v then
		return object:Format(LocalizationStrings.CHAT_TOOL_FINISHED, { TITLE = title })
	end
	if data.status == "failed" then
		return object:Format(LocalizationStrings.CHAT_TOOL_FAILED, { TITLE = title })
	end
	return object:Format(LocalizationStrings.CHAT_TOOL_RUNNING, { title = title })
end

local function useStallState(segment, label: string, activityCount: number)
	local ref = React.useRef({
		segment = nil,
		label = "",
		activityCount = 0,
		lastProgressAt = nil,
	})

	local current = ref.current
	if current.segment ~= segment or current.label ~= label or current.activityCount ~= activityCount then
		current.segment = segment
		current.label = label
		current.activityCount = activityCount
		current.lastProgressAt = nil
	end
	return current
end

return {
	constantSource = constantSource,
	useReactiveValue = useReactiveValue,
	localizeActivityLabel = localizeActivityLabel,
	useStallState = useStallState,
}