local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationRoactContext = require(parent.Localization).LocalizationRoactContext

local chatTypes = require(BuildExperience.Chat.chatTypes)
local localToolSteps = require(BuildExperience.Chat.localToolSteps)
local stepSentences = require(BuildExperience.Chat.stepSentences)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local activityLabelHelpers = require(script.Parent.activityLabelHelpers)
local devProductSummary = require(BuildExperience.Components.AgentCard.devProductSummary)
local stepListToolLabels = require(script.Parent.stepListToolLabels)

local localizeActivityLabel = activityLabelHelpers.localizeActivityLabel
local useReactiveValue = activityLabelHelpers.useReactiveValue

local v = {}
local v2 = {}

local function localizeFailedActivityLabel(title: string?, displaySummary: string?, p: string, object)
	local title2 = if displaySummary ~= nil and displaySummary ~= "" then displaySummary else nil
	if title2 == nil then
		local runningKey = stepListToolLabels.getRunningKey(title)
		if runningKey ~= nil then
			local success, result = pcall(object.Format, object, runningKey)
			if success then
				title2 = result
			end
		end
	end
	return object:Format(LocalizationStrings.CHAT_TOOL_FAILED_WITH_TITLE, {
		TITLE = title2 or (if typeof(title) == "string" and title ~= "" then title else p),
	})
end

local function localizeStepLabel(chatTool: string, data, byChatTool, tool: string, localizationRoact)
	if byChatTool[chatTool] == nil and data ~= nil and data.kind == "tool_call" and data.status == "failed" then
		return localizeFailedActivityLabel(
			data.title,
			data.displaySummary,
			tool,
			localizationRoact
		)
	end
	return localizeActivityLabel(
		chatTool,
		data,
		byChatTool,
		tool,
		localizationRoact,
		stepListToolLabels.getRunningKey
	)
end

local v3 = {
	tool = LocalizationStrings.CHAT_TOOL,
	defaultName = LocalizationStrings.AGENT_DEV_PRODUCT_DEFAULT_NAME,
	unavailablePrice = LocalizationStrings.AGENT_DEV_PRODUCT_PRICE_UNAVAILABLE,
}

local function buildStepRows(
	reactiveValue,
	reactiveValue2: boolean,
	isCompleted: boolean,
	current,
	data,
	localizationRoact
)
	return stepSentences.buildStepRows(
		reactiveValue,
		function(data2)
			return localizeStepLabel(
				LocalizationStrings.CHAT_TOOL,
				data2,
				v2,
				data.tool,
				localizationRoact
			)
		end,
		reactiveValue2,
		isCompleted,
		current,
		function(p)
			if p.plan ~= nil then
				return localToolSteps.getPlanBody(p.plan)
			end

			if p.devProduct ~= nil then
				return {
					text = devProductSummary.cardText(
						p.devProduct,
						localizationRoact,
						data.defaultName,
						data.unavailablePrice
					),
				}
			end
			return nil
		end
	)
end

local function useStepRows(data)
	local localization = useLocalization(v3)

	local localizationRoact = React.useContext(LocalizationRoactContext)

	local reactiveValue = useReactiveValue(data.activityItems or v)
	local reactiveValue2 = useReactiveValue(data.isLoading or false)

	local ref = React.useRef(data.localToolSteps)
	if not localToolSteps.areStepsEqual(ref.current, data.localToolSteps) then
		ref.current = data.localToolSteps
	end
	local current = ref.current
	local isCompleted = data.summaryKind == "completed"
	local tool = localization.tool
	local defaultName = localization.defaultName
	local unavailablePrice = localization.unavailablePrice

	return React.useMemo(
		function()
			return buildStepRows(reactiveValue, reactiveValue2, isCompleted, current, {
				tool = tool,
				defaultName = defaultName,
				unavailablePrice = unavailablePrice,
			}, localizationRoact)
		end,
		{
			reactiveValue,
			reactiveValue2,
			isCompleted,
			current,
			tool,
			defaultName,
			unavailablePrice,
			localizationRoact,
		}
	)
end

local function getNamedStep(segmentKey: string, list)
	local item = list[#list]
	for i = #list, 1, -1 do
		if list[i].isRunning == true then
			item = list[i]
			break
		end
	end
	if item == nil then
		return nil
	end
	return {
		segmentKey = segmentKey,
		key = item.key,
		title = item.title,
		isRunning = item.isRunning == true,
		isFailed = item.isFailed == true,
	}
end

local function getHeaderStep(data, flag: boolean, p, p2)
	if not flag or data.isWaitingForLocalTool == true or data.hasLabelOverride == true then
		return nil
	end
	local v = if data.ignoresEarlierSteps ~= true then p2 else nil

	local v4 = if p ~= nil and p.isRunning then p elseif v ~= nil and v.isRunning then v else p or v

	if v4 ~= nil and v4.isFailed == true then
		return nil
	end
	return v4
end

local function getHeaderStretch(items, dict)
	local headerSegment
	local count = 0
	local agentMessagesBeforeHeader = 0
	local otherStep
	local v
	for _, item in items do
		if item.kind == "agent_message" then
			count += 1
		elseif item.kind == "activity_summary" then
			headerSegment = item
			agentMessagesBeforeHeader = count
			otherStep = v

			local entry = dict[item.key]
			if entry ~= nil and (entry.isRunning or v == nil or not v.isRunning) then
				v = entry
			end
		end
	end
	return {
		headerSegment = headerSegment,
		agentMessagesBeforeHeader = agentMessagesBeforeHeader,
		otherStep = otherStep,
	}
end

return {
	getHeaderStep = getHeaderStep,
	getHeaderStretch = getHeaderStretch,
	buildStepRows = buildStepRows,
	STEP_ROW_STRINGS = v3,
	getNamedStep = getNamedStep,
	localizeStepLabel = localizeStepLabel,
	useStepRows = useStepRows,
}