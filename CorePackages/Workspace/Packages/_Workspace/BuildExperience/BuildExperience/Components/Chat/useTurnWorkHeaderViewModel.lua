local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local chatConstants = require(BuildExperience.Chat.chatConstants)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildExperiencePromptStallMessage = require(BuildExperience.Flags.FFlagBuildExperiencePromptStallMessage)
local activityLabelHelpers = require(script.Parent.activityLabelHelpers)
local useActivitySummaryLabel = require(script.Parent.useActivitySummaryLabel).useActivitySummaryLabel

local useStallState = activityLabelHelpers.useStallState

local function formatTitleForDuration(localizationContext, title: string, seconds: number)
	if seconds < 60 then
		return localizationContext:Format(LocalizationStrings.CHAT_STEP_FOR_SECONDS, {
			TITLE = title,
			SECONDS = tostring(seconds),
		})
	end
	return localizationContext:Format(LocalizationStrings.CHAT_STEP_FOR_MINUTES_SECONDS, {
		TITLE = title,
		MINUTES = tostring(math.floor(seconds / 60)),
		REM_SECONDS = tostring(seconds % 60),
	})
end

local function useTurnWorkHeaderViewModel(data)
	local segment = data.segment
	local activitySummaryLabel = useActivitySummaryLabel(segment, data.otherStep)
	local localizationContext = activitySummaryLabel.localizationContext
	local label = activitySummaryLabel.label
	local doneText = data.doneText
	local isWaitingForLocalTool = segment.isWaitingForLocalTool == true

	local stallState = if FFlagBuildExperiencePromptStallMessage
		then useStallState(segment, activitySummaryLabel.labelSource, #activitySummaryLabel.activityItems)
		else nil

	local clockBinding = data.clockBinding

	local ref = React.useRef(nil)

	local ref2 = React.useRef({})

	local id
	if activitySummaryLabel.stepId ~= nil then
		id = activitySummaryLabel.stepId
	else
		id = `{data.agentMessageCount}:{activitySummaryLabel.labelSource}`
	end

	if activitySummaryLabel.stepId == nil then
		table.clear(ref2.current)
	end
	if ref.current == nil or ref.current.id ~= id then
		local v = if activitySummaryLabel.stepId ~= nil then ref2.current[id] else nil
		local startedAt = v or clockBinding:getValue()
		if activitySummaryLabel.stepId ~= nil then
			ref2.current[id] = startedAt
		end
		ref.current = { id = id, startedAt = startedAt }
	end

	local flag = activitySummaryLabel.labelSource == chatConstants.ASSISTANT_LOADING_TEXT
		and not activitySummaryLabel.isStepRunning
	local takingLongerText = activitySummaryLabel.takingLongerText
	local stillWorkingText = activitySummaryLabel.stillWorkingText

	local v = flag and activitySummaryLabel.stepId == nil
	local text = React.useMemo(
		function()
			if data.isDone then
				return doneText
			end
			return clockBinding:map(function(value: number)
				if
					FFlagBuildExperiencePromptStallMessage
					and flag
					and not isWaitingForLocalTool
					and stallState ~= nil
					and takingLongerText ~= nil
				then
					local lastProgressAt = stallState.lastProgressAt or value
					stallState.lastProgressAt = lastProgressAt
					if value - lastProgressAt >= chatConstants.PROMPT_STALL_SECONDS then
						return takingLongerText
					end
				end
				local current = ref.current
				if isWaitingForLocalTool then
					return label
				end
				local seconds = math.max(0, math.floor(value - current.startedAt))

				if v and math.floor(seconds / chatConstants.ASSISTANT_STATUS_SWAP_INTERVAL_SECONDS) % 2 == 1 then
					return stillWorkingText
				end
				return formatTitleForDuration(localizationContext, label, seconds)
			end)
		end,
		{
			data.isDone,
			doneText,
			label,
			flag,
			v,
			isWaitingForLocalTool,
			takingLongerText,
			stillWorkingText,
			stallState,
			localizationContext,
			clockBinding,
		}
	)

	return { text = text }
end

return useTurnWorkHeaderViewModel