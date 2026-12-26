local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationRoactContext = require(parent.Localization).LocalizationRoactContext

local ChatScrollAnchorContext = require(BuildExperience.Chat.ChatScrollAnchorContext)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local chatConstants = require(BuildExperience.Chat.chatConstants)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local activityLabelHelpers = require(script.Parent.activityLabelHelpers)

local FFlagBuildExperienceChatAccordionScrollAnchor = require(BuildExperience.Flags.FFlagBuildExperienceChatAccordionScrollAnchor)
local FFlagBuildExperiencePromptStallMessage = require(BuildExperience.Flags.FFlagBuildExperiencePromptStallMessage)

local localizeActivityLabel = activityLabelHelpers.localizeActivityLabel
local useReactiveValue = activityLabelHelpers.useReactiveValue
local useStallState = activityLabelHelpers.useStallState

local Icon = Foundation.Icon
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local View = Foundation.View

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local v = {}

local function createThinkingGradient(clockBinding, enabled: boolean)
	return React.createElement("UIGradient", {
		Enabled = enabled,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 0.55),
		}),
		Offset = clockBinding:map(function(value: number)
			return Vector2.new(
				value * chatConstants.THINKING_GRADIENT_ANIMATION_SPEED % chatConstants.THINKING_GRADIENT_OFFSET
					- chatConstants.THINKING_GRADIENT_OFFSET / 2,
				0
			)
		end),
	})
end

local function createActivityText(text: string, layoutOrder: number)
	return React.createElement(Text, {
		LayoutOrder = layoutOrder,
		Text = text,
		tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-muted",
	})
end

local function createActivitySummaryActionText(text, layoutOrder: number, clockBinding, enabled: boolean)
	return React.createElement(Text, {
		LayoutOrder = layoutOrder,
		Text = text,
		Size = UDim2.new(1, 0, 0, 0),
		tag = "size-full-0 auto-y text-body-medium text-no-wrap text-align-x-left text-truncate-end content-muted",
	}, {
		ThinkingGradient = createThinkingGradient(clockBinding, enabled),
	})
end

local function getActivitySummaryActionText(
	text: string,
	isThinking: boolean,
	assistantLoading: string,
	assistantStillWorking: string,
	clockBinding,
	current,
	localizationRoact,
	stallState,
	assistantTakingLonger: string?
) -- 1 equivalent call inferred from this helper
	if not isThinking then
		return text
	end

	return clockBinding:map(function(startedAt: number)
		if not current.isThinking then
			return assistantLoading
		end
		if current.startedAt == nil then
			current.startedAt = startedAt
		end
		local clamped = math.max(0, startedAt - current.startedAt)
		if FFlagBuildExperiencePromptStallMessage and stallState ~= nil and assistantTakingLonger ~= nil then
			local lastProgressAt = stallState.lastProgressAt or startedAt
			stallState.lastProgressAt = lastProgressAt

			if startedAt - lastProgressAt >= chatConstants.PROMPT_STALL_SECONDS then
				return assistantTakingLonger
			end
		end

		local ASSISTANT_STATUS_SWAP_INTERVAL_SECONDS = chatConstants.ASSISTANT_STATUS_SWAP_INTERVAL_SECONDS
		local currentAssistantLoading = assistantLoading
		if clamped >= chatConstants.ASSISTANT_THINKING_DURATION_SUFFIX_DELAY_SECONDS then
			currentAssistantLoading = localizationRoact:Format(LocalizationStrings.CHAT_THINKING_SECONDS, {
				SECONDS = math.max(0, math.floor(clamped)),
			})
		end
		if math.floor(clamped / ASSISTANT_STATUS_SWAP_INTERVAL_SECONDS) % 2 == 0 then
			return currentAssistantLoading
		end
		return assistantStillWorking
	end)
end

local function TurnActivitySummary(props)
	local segment = props.segment
	local actionCount = segment.actionCount
	local localization = useLocalization({
		assigningTasks = LocalizationStrings.CHAT_ASSIGNING_TASKS,
		assistantLoading = LocalizationStrings.CHAT_ASSISTANT_LOADING,
		assistantStillWorking = LocalizationStrings.CHAT_ASSISTANT_STILL_WORKING,
		assistantTakingLonger =
			if FFlagBuildExperiencePromptStallMessage then LocalizationStrings.CHAT_ASSISTANT_TAKING_LONGER else nil,

		questionComposerAnswer = LocalizationStrings.CHAT_QUESTION_COMPOSER_ANSWER,
		questionMultiple = LocalizationStrings.CHAT_QUESTION_MULTIPLE,
		questionSingle = LocalizationStrings.CHAT_QUESTION_SINGLE,
		taskCount = if actionCount ~= nil and actionCount > 1
			then {
				LocalizationStrings.CHAT_TASKS_COMPLETED,
				NUM_COMPLETED_TASKS = actionCount,
			}
			else nil,

		tool = LocalizationStrings.CHAT_TOOL,
	})
	local localizationRoact = React.useContext(LocalizationRoactContext)
	local reactiveValue = useReactiveValue(segment.label or "")

	local reactiveValue2 = useReactiveValue(segment.activityItems or v)

	local assistantLoading = localization.assistantLoading
	local assistantStillWorking = localization.assistantStillWorking
	local v2 = {
		[LocalizationStrings.CHAT_ASSIGNING_TASKS] = localization.assigningTasks,
		[LocalizationStrings.CHAT_ASSISTANT_LOADING] = assistantLoading,
		[LocalizationStrings.CHAT_QUESTION_COMPOSER_ANSWER] = localization.questionComposerAnswer,
		[LocalizationStrings.CHAT_QUESTION_MULTIPLE] = localization.questionMultiple,
		[LocalizationStrings.CHAT_QUESTION_SINGLE] = localization.questionSingle,
	}
	local text
	if actionCount ~= nil and actionCount > 1 and segment.summaryToolActivity == nil then
		text = localization.taskCount
	else
		text = localizeActivityLabel(
			reactiveValue,
			segment.summaryToolActivity,
			v2,
			localization.tool,
			localizationRoact
		)
	end

	local function fn(p, layoutOrder: number)
		if p.kind ~= "tool_call" then
			return nil
		end
		local text = localizeActivityLabel(
			LocalizationStrings.CHAT_TOOL,
			p,
			v2,
			localization.tool,
			localizationRoact
		)
		return createActivityText(text, layoutOrder)
	end
	local reactiveValue3 = useReactiveValue(segment.isLoading or false)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useBinding(0)
	local ref = React.useRef(nil)
	local ref2
	local chatScrollAnchor
	if FFlagBuildExperienceChatAccordionScrollAnchor then
		ref2 = React.useRef(nil)
		chatScrollAnchor = React.useContext(ChatScrollAnchorContext)
	end
	local ref3 = React.useRef({
		isThinking = false,
		startedAt = nil,
	})
	local tokens = Foundation.Hooks.useTokens()

	local isThinking = reactiveValue == chatConstants.ASSISTANT_LOADING_TEXT
	local current = ref3.current
	if current.isThinking ~= isThinking then
		current.isThinking = isThinking
		current.startedAt = nil
	end

	local stallState
	if FFlagBuildExperiencePromptStallMessage then
		stallState = useStallState(segment, reactiveValue, #reactiveValue2)
	end

	local callback = React.useCallback(function()
		if FFlagBuildExperienceChatAccordionScrollAnchor and chatScrollAnchor ~= nil and ref2 ~= nil then
			chatScrollAnchor(ref2.current)
		end
		setState(function(flag: boolean)
			return not flag
		end)
	end, { chatScrollAnchor })

	local callback2 = React.useCallback(function(scrollingFrame)
		if scrollingFrame == nil then
			return
		end

		task.defer(function()
			if ref.current ~= scrollingFrame then
				return
			end

			local dy = math.max(0, scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteWindowSize.Y)
			scrollingFrame.CanvasPosition = Vector2.new(0, dy)
		end)
	end, {})

	local scrollingFrameRef = React.useCallback(function(current)
		ref.current = current
		if current then
			callback2(current)
		end
	end, { callback2 })

	local onAbsoluteCanvasSizeChanged = React.useCallback(function(scrollingFrame)
		setState2(scrollingFrame.AbsoluteCanvasSize.Y)
		callback2(scrollingFrame)
	end, { setState2, callback2 })

	local onAbsoluteWindowSizeChanged = React.useCallback(function(p)
		callback2(p)
	end, { callback2 })

	React.useEffect(function()
		callback2(ref.current)
		return function() end
	end, { callback2, reactiveValue2 })

	local children = {}
	local count = 0
	for k, v3 in reactiveValue2 do
		local child = fn(v3, k)
		if child ~= nil then
			children[`Tool{k}`] = child
			count += 1
		end
	end

	local hasKey = next(children) ~= nil
	local flag = count > 1

	local label
	if reactiveValue3 then
		label = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col fill gap-xxsmall auto-y" },
			{
				CurrentAction = createActivitySummaryActionText(
					getActivitySummaryActionText( -- inferred equivalent call
						text,
						isThinking,
						assistantLoading,
						assistantStillWorking,
						props.clockBinding,
						current,
						localizationRoact,
						stallState,
						if FFlagBuildExperiencePromptStallMessage and segment.isWaitingForLocalTool ~= true then localization.assistantTakingLonger else nil
					),
					1,
					props.clockBinding,
					segment.isWaitingForLocalTool ~= true
				),
			}
		)
	else
		label = React.createElement(Text, {
			LayoutOrder = 2,
			Text = text,
			tag = "fill text-body-medium text-wrap text-align-x-left content-muted",
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-xsmall size-full-0 auto-y",
		testId = "TurnActivitySummary",
	}, {
		ActivitySummary = React.createElement(View, {
			LayoutOrder = 1,
			ref = ref2,
			onActivated = if flag then callback else nil,
			stateLayer = { affordance = StateLayerAffordance.None },
			tag = "row align-y-center gap-xsmall size-full-0 auto-y padding-y-xxsmall",
			testId = "TurnActivitySummary.Summary",
		}, {
			Chevron = if flag
				then React.createElement(Icon, {
					LayoutOrder = 1,
					name = if state then IconName.ChevronLargeDown else IconName.ChevronLargeRight,
					size = IconSize.XSmall,
					style = tokens.Color.Content.Muted,
					testId = "TurnActivitySummary.Chevron",
				})
				else nil,

			Label = label,
		}),
		ActivityHistory = if state and hasKey and flag
			then React.createElement(ScrollView, {
				LayoutOrder = 2,
				Size = state2:map(function(value: number)
					return UDim2.new(1, 0, 0, math.clamp(value, 24, 220))
				end),
				scrollingFrameRef = scrollingFrameRef,
				onAbsoluteCanvasSizeChanged = onAbsoluteCanvasSizeChanged,
				onAbsoluteWindowSizeChanged = onAbsoluteWindowSizeChanged,
				tag = "size-full-0 clip",
				testId = "TurnActivitySummary.ActivityHistory",
				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.new(1, 0, 0, 0),
					ScrollingDirection = Enum.ScrollingDirection.Y,
				},
			}, {
				ActivityColumn = React.createElement(
					View,
					{ tag = "col gap-xsmall size-full-0 auto-y padding-left-large" },
					children
				),
			})
			else nil,
	})
end

return TurnActivitySummary