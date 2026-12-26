local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationRoactContext = require(parent.Localization).LocalizationRoactContext

local chatTypes = require(BuildExperience.Chat.chatTypes)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildExperiencePromptStallMessage = require(BuildExperience.Flags.FFlagBuildExperiencePromptStallMessage)
local activityLabelHelpers = require(script.Parent.activityLabelHelpers)
local useStepRows = require(script.Parent.useStepRows)

local useReactiveValue = activityLabelHelpers.useReactiveValue
local localizeStepLabel = useStepRows.localizeStepLabel
local useStepRows2 = useStepRows.useStepRows

local v = {}

local v2 = {
	assigningTasks = LocalizationStrings.CHAT_ASSIGNING_TASKS,
	assistantLoading = LocalizationStrings.CHAT_ASSISTANT_LOADING,
	questionComposerAnswer = LocalizationStrings.CHAT_QUESTION_COMPOSER_ANSWER,
	questionMultiple = LocalizationStrings.CHAT_QUESTION_MULTIPLE,
	questionSingle = LocalizationStrings.CHAT_QUESTION_SINGLE,
	tool = LocalizationStrings.CHAT_TOOL,
}

local function getActivitySummaryLabel(
	options,
	labelSource: string,
	reactiveValue: boolean,
	stepRows,
	p,
	localization,
	localizationRoact
)
	local headerStep = useStepRows.getHeaderStep(
		options,
		reactiveValue,
		useStepRows.getNamedStep(options.key, stepRows),
		p
	)
	if headerStep ~= nil then
		return headerStep.title, headerStep
	end
	local v = {
		[LocalizationStrings.CHAT_ASSIGNING_TASKS] = localization.assigningTasks,
		[LocalizationStrings.CHAT_ASSISTANT_LOADING] = localization.assistantLoading,
		[LocalizationStrings.CHAT_QUESTION_COMPOSER_ANSWER] = localization.questionComposerAnswer,
		[LocalizationStrings.CHAT_QUESTION_MULTIPLE] = localization.questionMultiple,
		[LocalizationStrings.CHAT_QUESTION_SINGLE] = localization.questionSingle,
	}

	local localizeStepLabel2 = localizeStepLabel(
		labelSource,
		options.summaryToolActivity,
		v,
		localization.tool,
		localizationRoact
	)
	return localizeStepLabel2, nil
end

local function useActivitySummaryLabel(options, p)
	local localization = useLocalization({
		assigningTasks = v2.assigningTasks,
		assistantLoading = v2.assistantLoading,
		assistantStillWorking = LocalizationStrings.CHAT_ASSISTANT_STILL_WORKING,
		assistantTakingLonger =
			if FFlagBuildExperiencePromptStallMessage then LocalizationStrings.CHAT_ASSISTANT_TAKING_LONGER else nil,

		questionComposerAnswer = v2.questionComposerAnswer,
		questionMultiple = v2.questionMultiple,
		questionSingle = v2.questionSingle,
		tool = v2.tool,
	})

	local localizationRoact = React.useContext(LocalizationRoactContext)
	local labelSource = useReactiveValue(options.label or "")

	local activityItems = useReactiveValue(options.activityItems or v)
	local reactiveValue = useReactiveValue(options.isLoading or false)
	local stepRows = useStepRows2(options)

	local activitySummaryLabel, headerStep = getActivitySummaryLabel(
		options,
		labelSource,
		reactiveValue,
		stepRows,
		p,
		localization,
		localizationRoact
	)

	return {
		label = activitySummaryLabel,
		stepId = if headerStep ~= nil then `{headerStep.segmentKey}:{headerStep.key}` else nil,
		isStepRunning = headerStep ~= nil and headerStep.isRunning,
		labelSource = labelSource,
		activityItems = activityItems,
		takingLongerText = localization.assistantTakingLonger,
		stillWorkingText = localization.assistantStillWorking,
		localizationContext = localizationRoact,
	}
end

return {
	LABEL_STRINGS = v2,
	getActivitySummaryLabel = getActivitySummaryLabel,
	useActivitySummaryLabel = useActivitySummaryLabel,
}