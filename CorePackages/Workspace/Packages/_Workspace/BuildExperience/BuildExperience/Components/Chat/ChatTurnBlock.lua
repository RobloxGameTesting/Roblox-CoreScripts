local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local Markdown = require(parent.Markdown)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = Localization.Hooks.useLocalization
local LocalizationRoactContext = Localization.LocalizationRoactContext
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local ChatPermissionsContext = require(BuildExperience.Chat.ChatPermissionsContext)
local ChatScrollAnchorContext = require(BuildExperience.Chat.ChatScrollAnchorContext)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local ChatCardEmphasisPositionProvider = require(script.Parent.ChatCardEmphasis.ChatCardEmphasisPositionProvider)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local AnswersCardContainer = require(script.Parent.AnswersCardContainer)
local FFlagBuildExperienceStepList = require(BuildExperience.Flags.FFlagBuildExperienceStepList)
local FFlagBuildExperienceTurnWorkTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceTurnWorkTelemetry)
local v = FFlagBuildExperienceStepList and FFlagBuildExperienceTurnWorkTelemetry

local TurnStepListContainer = if FFlagBuildExperienceStepList then require(script.Parent.TurnStepListContainer) else nil

local FFlagBuildExperienceTurnWorkAnimation = require(BuildExperience.Flags.FFlagBuildExperienceTurnWorkAnimation)
local v2 = FFlagBuildExperienceStepList and FFlagBuildExperienceTurnWorkAnimation
local HeightReveal = if v2 then require(script.Parent.HeightReveal) else nil

local TurnWorkHeaderContainer =
	if FFlagBuildExperienceStepList then require(script.Parent.TurnWorkHeaderContainer) else nil

local TurnNamedStep = if FFlagBuildExperienceStepList then require(script.Parent.TurnNamedStep) else nil
local useStepRows = if FFlagBuildExperienceStepList then require(script.Parent.useStepRows) else nil
local TurnStepCounter = if v then require(script.Parent.TurnStepCounter) else nil
local useTurnWorkTelemetry = if v then require(script.Parent.useTurnWorkTelemetry) else nil
local TurnWorkTelemetryContext = require(BuildExperience.Chat.TurnWorkTelemetryContext)
local stepSentences = require(BuildExperience.Chat.stepSentences)
local turnProjection = require(BuildExperience.Chat.turnProjection)

local FFlagBuildExperienceChatAccordionScrollAnchor = require(BuildExperience.Flags.FFlagBuildExperienceChatAccordionScrollAnchor)
local FFlagBuildExperienceManageDevProduct = require(BuildExperience.Flags.FFlagBuildExperienceManageDevProduct)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)

local FFlagBuildAgentAdCampaignRefreshEligibility = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignRefreshEligibility)

local FFlagBuildExperiencePlaytestCardPublishCta = require(BuildExperience.Flags.FFlagBuildExperiencePlaytestCardPublishCta)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local reportTurnActivityGap = require(BuildExperience.Telemetry.reportTurnActivityGap)
local getMarkdownRendererProps = require(BuildExperience.utils.getMarkdownRendererProps)

local FFlagBuildExperienceMarkdownCommonMarkProfile = require(BuildExperience.Flags.FFlagBuildExperienceMarkdownCommonMarkProfile)
local AgentPlanCard = require(BuildExperience.Components.AgentCard.AgentPlanCard)

local AgentDevProductCard = if FFlagBuildExperienceManageDevProduct
	then require(BuildExperience.Components.AgentCard.AgentDevProductCard)
	else nil

local AgentTurnFeedback = require(script.Parent.AgentTurnFeedback)
local ChatUserMessage = require(script.Parent.ChatUserMessage)
local PlaytestCompletedCard = require(script.Parent.PlaytestCompletedCard)

local useIsPlaceVersionLive =
	if FFlagBuildExperiencePlaytestCardPublishCta then require(script.Parent.useIsPlaceVersionLive) else nil

local AdUpsellCard = if FFlagBuildAgentAdCampaignCard then require(BuildExperience.Components.Ads.AdUpsellCard) else nil

local AdCampaignIsActiveCard =
	if FFlagBuildAgentAdCampaignCard then require(BuildExperience.Components.Ads.AdCampaignIsActiveCard) else nil

local useAgentAdCampaignTurnCards =
	if FFlagBuildAgentAdCampaignCard then require(script.Parent.useAgentAdCampaignTurnCards) else nil

local TurnActivitySummary = require(script.Parent.TurnActivitySummary)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local MarkdownViewer = Markdown.Components.MarkdownViewer

local v3 = {}
local v4 = {}
local v5 = {
	onAnswerSelectedByToolCallId = {},
	onAnswerConfirmedByToolCallId = {},
	onAnswerBackByToolCallId = {},
	onPlanAcceptedByToolCallId = {},
	onDevProductApprovedByToolCallId = {},
	onDevProductRejectedByToolCallId = {},
}

local function constantSource(): number
	return 0
end

local function useReactiveValue(callback)
	local callback2 = React.useCallback(function(callback2)
		if typeof(callback) == "function" then
			return (callback(callback2))
		end
		if typeof(callback2) == "function" then
			callback2(constantSource)
		end
		return callback
	end, { callback })

	return (SignalsReact.useSignalState(callback2))
end

local function useIsChatReadOnly(): boolean -- 2 equivalent calls inferred from this helper
	if FFlagBuildCheckGamePermissions then
		local chatPermissions = React.useContext(ChatPermissionsContext)
		return chatPermissions ~= nil and not chatPermissions.canEditOnBuild
	end
	return false
end

local function PlanProposalSection(props)
	local isChatReadOnly = useIsChatReadOnly() -- inferred equivalent call
	local planProposal = props.planProposal
	local flag = planProposal.isAccepted ~= true and planProposal.feedbackText == nil

	if FFlagBuildExperienceStepList and not flag then
		if planProposal.feedbackText == nil then
			return nil
		end
		return React.createElement(ChatUserMessage, {
			LayoutOrder = props.LayoutOrder,
			message = {
				kind = "user_message",
				text = planProposal.feedbackText,
			},
		})
	end

	local plan = React.createElement(AgentPlanCard, {
		layoutOrder = 1,
		title = planProposal.title,
		textContent = planProposal.textContent,
		summary = planProposal.summary,
		onBuild = props.onPlanAccepted or function() end,
		isBuildDisabled = not flag or isChatReadOnly,
		testId = "ChatTurnBlock.PlanProposal",
	})

	if planProposal.feedbackText == nil then
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			tag = "col gap-medium size-full-0 auto-y",
		}, { Plan = plan })
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-medium size-full-0 auto-y",
	}, {
		Plan = plan,
		Feedback = React.createElement(ChatUserMessage, {
			LayoutOrder = 2,
			message = {
				kind = "user_message",
				text = planProposal.feedbackText,
			},
		}),
	})
end

local function AgentMessageSegment(props)
	local reactiveValue = useReactiveValue(props.segment.text)

	local localization = useLocalization({
		assistantResponseFailed = LocalizationStrings.CHAT_ASSISTANT_RESPONSE_FAILED,
		assistantStopped = LocalizationStrings.CHAT_ASSISTANT_STOPPED,
	})
	local localizationRoact = React.useContext(LocalizationRoactContext)
	local v
	if reactiveValue == LocalizationStrings.CHAT_ASSISTANT_RESPONSE_FAILED then
		v = localization.assistantResponseFailed
	elseif reactiveValue == LocalizationStrings.CHAT_ASSISTANT_STOPPED then
		v = localization.assistantStopped
	else
		v = reactiveValue
	end

	if props.segment.errorCode ~= nil then
		v = localizationRoact:Format(LocalizationStrings.CHAT_ERROR_CODE_TEXT, {
			ERROR_CODE = props.segment.errorCode,
			ERROR_TEXT = v,
		})
	end
	local tokens = Foundation.Hooks.useTokens()
	local markdownRendererProps = React.useMemo(function()
		return getMarkdownRendererProps(tokens, props.markdownTextStyle)
	end, { tokens, props.markdownTextStyle })
	if v == "" then
		return nil
	end

	if props.segment.isError then
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			tag = "row align-y-center gap-xsmall size-full-0 auto-y",
			testId = "ChatTurnBlock.ErrorMessage",
		}, {
			Icon = React.createElement(Icon, {
				LayoutOrder = 1,
				name = IconName.CircleX,
				variant = IconVariant.Filled,
				size = IconSize.Small,
				style = tokens.Color.System.Alert,
				testId = "ChatTurnBlock.ErrorMessage.Icon",
			}),
			Text = React.createElement(Text, {
				LayoutOrder = 2,
				Text = v,
				tag = "fill text-body-medium text-wrap text-align-x-left content-emphasis",
			}),
		})
	end

	return React.createElement(MarkdownViewer, {
		Markdown = v,
		WrapperProps = {
			LayoutOrder = props.LayoutOrder,
			tag = "size-full-0 auto-y text-body-medium content-emphasis",
		},
		MarkdownRendererProps = markdownRendererProps,
		ParserProfile = FFlagBuildExperienceMarkdownCommonMarkProfile and "CommonMark" or nil,
	})
end

local function PlaytestCardSection(props)
	local isPublishDisabled = useIsPlaceVersionLive(
		if props.onPublish ~= nil then props.placeId else nil,
		props.publishedVersionNumber
	)
	return React.createElement(PlaytestCompletedCard, {
		LayoutOrder = props.LayoutOrder,
		onPlaytest = props.onPlaytest,
		onPublish = props.onPublish,
		isPublishDisabled = isPublishDisabled or props.isPublishDisabled == true,
		isPlaytestDisabled = props.isPlaytestDisabled,
		isLoading = props.isLoading,
	})
end

local function DevProductProposalSection(props)
	local isReadOnly = useIsChatReadOnly() -- inferred equivalent call
	local devProductProposal = props.devProductProposal
	local flag = devProductProposal.isApproved ~= true and devProductProposal.isRejected ~= true
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-medium size-full-0 auto-y",
	}, {
		DevProduct = React.createElement(AgentDevProductCard, {
			layoutOrder = 1,
			action = devProductProposal.action,
			name = devProductProposal.name,
			description = devProductProposal.description,
			priceInRobux = devProductProposal.priceInRobux,
			productId = devProductProposal.productId,
			imageAssetId = devProductProposal.imageAssetId,
			productType = devProductProposal.productType,
			itemKind = devProductProposal.itemKind,
			itemId = devProductProposal.itemId,
			cancelRenewals = devProductProposal.cancelRenewals,
			onApprove = props.onApprove or function() end,
			onReject = props.onReject or function() end,
			isActionDisabled = not flag,
			isReadOnly = isReadOnly,
			isPending = devProductProposal.isPending,
			hasError = devProductProposal.hasError,
			errorCause = devProductProposal.errorCause,
			canRetry = devProductProposal.canRetry,
			testId = "ChatTurnBlock.DevProductProposal",
		}),
	})
end

local function renderClientToolSegment(props, layoutOrder: number, localToolActions)
	if props.answeredPrompts ~= nil then
		return React.createElement(AnswersCardContainer, {
			LayoutOrder = layoutOrder,
			prompts = props.answeredPrompts,
		})
	end
	if props.answerStackPrompt ~= nil then
		return nil
	end
	if props.planProposal ~= nil then
		return React.createElement(PlanProposalSection, {
			LayoutOrder = layoutOrder,
			planProposal = props.planProposal,
			onPlanAccepted =
				if props.isActive then localToolActions.onPlanAcceptedByToolCallId[props.toolCallId] else nil,
		})
	end
	if FFlagBuildExperienceManageDevProduct and props.devProductProposal ~= nil then
		return React.createElement(DevProductProposalSection, {
			LayoutOrder = layoutOrder,
			devProductProposal = props.devProductProposal,
			onApprove =
				if props.isActive then localToolActions.onDevProductApprovedByToolCallId[props.toolCallId] else nil,

			onReject =
				if props.isActive then localToolActions.onDevProductRejectedByToolCallId[props.toolCallId] else nil,
		})
	end

	return nil
end

local function renderWorkSegment(segment, layoutOrder: number, markdownTextStyle, clockBinding, localToolActions, data)
	if segment.kind == "agent_message" then
		return React.createElement(AgentMessageSegment, {
			LayoutOrder = layoutOrder,
			segment = segment,
			markdownTextStyle = markdownTextStyle,
		})
	elseif segment.kind == "activity_summary" then
		if FFlagBuildExperienceStepList then
			return React.createElement(TurnStepListContainer, {
				LayoutOrder = layoutOrder,
				segment = segment,
				startIndex = if data ~= nil then data.startIndex else nil,
				isLastList = data == nil or data.isLastList,
				onRowCount = if data ~= nil then data.onRowCount else nil,
				openRows = if data ~= nil then data.openRows else nil,
				autoOpenRowId = if data ~= nil then data.autoOpenRowId else nil,
				loadingRowId = if data ~= nil then data.loadingRowId else nil,
				onToggleRow = if data ~= nil then data.onToggleRow else nil,
				onNewestSummary = if data ~= nil then data.onNewestSummary else nil,
			})
		end
		return React.createElement(TurnActivitySummary, {
			LayoutOrder = layoutOrder,
			segment = segment,
			clockBinding = clockBinding,
		})
	elseif segment.kind == "client_tool" then
		return renderClientToolSegment(segment, layoutOrder, localToolActions)
	end

	return nil
end

local function renderStepCounters(reactiveValue)
	local children = {}
	for _, segment in reactiveValue do
		if segment.kind == "activity_summary" then
			children[segment.key] = React.createElement(TurnStepCounter, { segment = segment })
		end
	end
	return React.createElement(React.Fragment, nil, children)
end

local function renderNamedSteps(reactiveValue, onNamedStep)
	local children = {}
	for _, segment in reactiveValue do
		if segment.kind == "activity_summary" then
			children[segment.key] = React.createElement(TurnNamedStep, { segment = segment, onNamedStep = onNamedStep })
		end
	end
	return React.createElement(React.Fragment, nil, children)
end

local function useStepListState(reactiveValue, wasDone: boolean)
	local state, setState = React.useState(nil)

	local isOpen = if state ~= nil and state.wasDone == wasDone then state.isOpen else nil
	local setUserChoice = React.useCallback(function(isOpen: boolean)
		setState({ isOpen = isOpen, wasDone = wasDone })
	end, { wasDone })
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState({})
	local state4, setState4 = React.useState({})
	local openRows, setOpenRows = React.useState({})
	local state5, setState5 = React.useState({})
	local onToggleRow = React.useCallback(function(key: string, flag: boolean)
		setOpenRows(function(p)
			local clone = table.clone(p)
			clone[key] = flag
			return clone
		end)
	end, {})
	local onNewestSummary = React.useCallback(function(key: string, p: string?)
		setState5(function(dict)
			if dict[key] == p then
				return dict
			end
			local clone = table.clone(dict)
			if p ~= nil then
				clone[key] = p
			else
				clone[key] = nil
			end
			return clone
		end)
	end, {})
	local onRowCount = React.useCallback(function(key: string, p: number)
		setState3(function(dict)
			if dict[key] == p then
				return dict
			end
			local clone = table.clone(dict)
			clone[key] = p
			return clone
		end)
	end, {})

	local onNamedStep = React.useCallback(function(key: string, data)
		setState4(function(dict)
			local entry = dict[key]

			if
				entry == data
				or entry ~= nil
					and data ~= nil
					and entry.key == data.key
					and entry.title == data.title
					and entry.isRunning == data.isRunning
					and entry.isFailed == data.isFailed
			then
				return dict
			end

			local clone = table.clone(dict)
			if data ~= nil then
				clone[key] = data
			else
				clone[key] = nil
			end
			return clone
		end)
	end, {})

	local headerStretch = useStepRows.getHeaderStretch(reactiveValue, state4)
	local headerSegment = headerStretch.headerSegment
	local agentMessagesBeforeHeader = headerStretch.agentMessagesBeforeHeader
	local otherStep = headerStretch.otherStep
	local v = false
	local startIndexByKey = {}
	local lastListKey
	local autoOpenRowId
	local sum = 0
	for _, item in reactiveValue do
		if item.kind == "activity_summary" then
			v = v or item.summaryKind == "completed"
			startIndexByKey[item.key] = sum
			local entry = state5[item.key]
			if entry ~= nil then
				autoOpenRowId = `{item.key}:{entry}`
			end
			local v6 = state3[item.key] or 0
			if v6 > 0 then
				sum += v6
				lastListKey = item.key
			end
		end
	end

	local reactiveValue2 = useReactiveValue(if headerSegment ~= nil then headerSegment.activityItems else v4)
	local v6 = v or stepSentences.hasSteps(reactiveValue2)
	React.useLayoutEffect(function()
		if v6 then
			setState2(true)
		end
		return nil
	end, { v6 })

	local reactiveValue3 = useReactiveValue(headerSegment ~= nil and (headerSegment.isLoading or false))
	local loadingRowId
	if headerSegment ~= nil and not wasDone then
		local headerStep = useStepRows.getHeaderStep(
			headerSegment,
			reactiveValue3,
			state4[headerSegment.key],
			otherStep
		)
		if headerStep ~= nil then
			loadingRowId = `{headerStep.segmentKey}:{headerStep.key}`
		end
	end

	if wasDone then
		autoOpenRowId = nil
	end

	local isExpanded = not wasDone and state2
	if isOpen ~= nil then
		isExpanded = isOpen
	end
	return {
		headerSegment = headerSegment,
		agentMessagesBeforeHeader = agentMessagesBeforeHeader,
		otherStep = otherStep,
		onNamedStep = onNamedStep,
		userChoice = isOpen,
		setUserChoice = setUserChoice,
		isExpanded = isExpanded,
		onRowCount = onRowCount,
		startIndexByKey = startIndexByKey,
		lastListKey = lastListKey,
		openRows = openRows,
		autoOpenRowId = autoOpenRowId,
		loadingRowId = loadingRowId,
		onToggleRow = onToggleRow,
		onNewestSummary = onNewestSummary,
	}
end

local function buildWorkChildren(reactiveValue, flag: boolean, stepListState, props)
	local children = {}
	local childOrder = 1

	for _, item in reactiveValue do
		if flag and (item.kind ~= "client_tool" or not item.isActive) then
			continue
		end
		local children2 = renderWorkSegment(
			item,
			childOrder,
			props.markdownTextStyle,
			props.clockBinding,
			props.localToolActions,
			if stepListState ~= nil then {
				startIndex = stepListState.startIndexByKey[item.key] or 0,
				isLastList = item.key == stepListState.lastListKey,
				onRowCount = stepListState.onRowCount,
				openRows = stepListState.openRows,
				autoOpenRowId = stepListState.autoOpenRowId,
				loadingRowId = stepListState.loadingRowId,
				onToggleRow = stepListState.onToggleRow,
				onNewestSummary = stepListState.onNewestSummary,
			} else nil
		)

		if children2 ~= nil then
			children2 = React.createElement(ChatCardEmphasisPositionProvider, {
				childOrder = childOrder,
			}, children2)
			children[item.key] = children2
			childOrder += 1
		end
	end
	return children
end

local function renderWorkColumn(children, paddingtopsmall: boolean)
	return {
		Work = React.createElement(View, {
			tag = {
				["col gap-xlarge size-full-0 auto-y"] = true,
				["padding-top-small"] = paddingtopsmall,
			},
			testId = "ChatTurnBlock.TurnWork.Content",
		}, children),
	}
end

local function TurnWorkSegment(props)
	local reactiveValue = useReactiveValue(props.segment.label or "")
	local workedDurationSeconds = props.segment.workedDurationSeconds
	local seconds
	if workedDurationSeconds ~= nil then
		seconds = math.max(0, math.floor(workedDurationSeconds + 0.5))
	end

	local actionCount = props.segment.actionCount or 0
	local localization = useLocalization({
		summary = if seconds ~= nil and seconds < 60
			then {
				LocalizationStrings.CHAT_WORKED_SECONDS,
				SECONDS = seconds,
			}
			elseif seconds ~= nil then {
				LocalizationStrings.CHAT_WORKED_MINUTES_SECONDS,
				MINUTES = math.floor(seconds / 60),
				REM_SECONDS = seconds % 60,
			}
			elseif actionCount == 1 then LocalizationStrings.CHAT_ONE_TASK_COMPLETED
			elseif actionCount > 1 then {
				LocalizationStrings.CHAT_TASKS_COMPLETED,
				NUM_COMPLETED_TASKS = actionCount,
			}
			else nil,

		turnActivity = LocalizationStrings.CHAT_TURN_ACTIVITY,
	})
	local v6
	if seconds ~= nil or actionCount > 0 then
		v6 = localization.summary
	elseif reactiveValue == LocalizationStrings.CHAT_TURN_ACTIVITY then
		v6 = localization.turnActivity
	else
		v6 = reactiveValue
	end

	local reactiveValue2 = useReactiveValue(props.segment.segments)
	local state, setState = React.useState(false)
	local ref
	local chatScrollAnchor
	if FFlagBuildExperienceChatAccordionScrollAnchor then
		ref = React.useRef(nil)
		chatScrollAnchor = React.useContext(ChatScrollAnchorContext)
	end
	local tokens = Foundation.Hooks.useTokens()

	local stepListState = if FFlagBuildExperienceStepList then useStepListState(reactiveValue2, props.isDone) else nil
	local headerSegment = if stepListState ~= nil then stepListState.headerSegment else nil

	local isDone = stepListState ~= nil
		and headerSegment ~= nil
		and not stepListState.isExpanded
		and (props.isDone or stepListState.userChoice ~= nil)

	local isExpanded = not isDone
	local colgapxlargesizefull0autoypaddingleftlarge = props.isDone and not FFlagBuildExperienceStepList
	local v7 = not props.isDone or state or FFlagBuildExperienceStepList

	local turnWorkTelemetry = if v then React.useContext(TurnWorkTelemetryContext) else nil
	local setUserChoice = if stepListState ~= nil then stepListState.setUserChoice else nil
	local onActivated = React.useCallback(
		function()
			if FFlagBuildExperienceChatAccordionScrollAnchor and chatScrollAnchor ~= nil and ref ~= nil then
				chatScrollAnchor(ref.current)
			end
			if setUserChoice ~= nil then
				if turnWorkTelemetry ~= nil then
					turnWorkTelemetry.recordHeaderToggle(not isExpanded)
				end
				setUserChoice(not isExpanded)
			else
				setState(function(flag: boolean)
					return not flag
				end)
			end
		end,
		{
			chatScrollAnchor,
			setUserChoice,
			if FFlagBuildExperienceStepList then isExpanded else nil,
			if v then turnWorkTelemetry else nil,
		}
	)

	if v then
		React.useEffect(function()
			if turnWorkTelemetry ~= nil and not props.isDone then
				turnWorkTelemetry.setHeaderExpanded(headerSegment ~= nil and isExpanded)
			end
			return nil
		end, { turnWorkTelemetry, headerSegment ~= nil, isExpanded, props.isDone })

		local v8 = headerSegment ~= nil and isExpanded

		React.useEffect(function()
			if turnWorkTelemetry == nil or not v8 then
				return nil
			end
			turnWorkTelemetry.openHeaderSpan()
			return function()
				turnWorkTelemetry.closeHeaderSpan()
			end
		end, { turnWorkTelemetry, v8 })
	end

	local workChildren = {}
	if not v2 and v7 then
		workChildren = buildWorkChildren(reactiveValue2, isDone, stepListState, props)
	end

	local workChildren2 = if v2 then buildWorkChildren(reactiveValue2, false, stepListState, props) else nil
	local workChildren3 = if v2 then buildWorkChildren(reactiveValue2, true, stepListState, props) else nil
	local isHeldOpen = if v2 then next(workChildren3) ~= nil else false

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,

		tag = {
			["col size-full-0 auto-y"] = true,
			["gap-small"] = FFlagBuildExperienceStepList and not v2,
			["gap-medium"] = not FFlagBuildExperienceStepList,
		},
		testId = "ChatTurnBlock.TurnWork",
	}, {
		Summary = if colgapxlargesizefull0autoypaddingleftlarge
			then React.createElement(View, {
				LayoutOrder = 1,
				ref = ref,
				onActivated = onActivated,
				stateLayer = { affordance = StateLayerAffordance.None },
				tag = "row align-y-center gap-xsmall size-full-0 auto-y padding-y-xxsmall",
				testId = "ChatTurnBlock.TurnWork.Summary",
			}, {
				Chevron = React.createElement(Icon, {
					LayoutOrder = 1,
					name = if state then IconName.ChevronLargeDown else IconName.ChevronLargeRight,
					size = IconSize.XSmall,
					style = tokens.Color.Content.Muted,
				}),
				Label = React.createElement(Text, {
					LayoutOrder = 2,
					Text = v6,
					tag = "fill text-body-medium text-wrap text-align-x-left content-muted",
				}),
			})
			else nil,

		Header = if headerSegment ~= nil
			then React.createElement(TurnWorkHeaderContainer, {
				LayoutOrder = 1,
				segment = headerSegment,
				isDone = props.isDone,
				doneText = v6,
				agentMessageCount = if stepListState ~= nil then stepListState.agentMessagesBeforeHeader else 0,
				otherStep = if stepListState ~= nil then stepListState.otherStep else nil,
				isExpanded = isExpanded,
				onActivated = onActivated,
				summaryRef = ref,
				clockBinding = props.clockBinding,
			})
			else nil,

		AnimatedWork = if v2
			then React.createElement(
				HeightReveal,
				{
					LayoutOrder = if headerSegment ~= nil then 2 else 1,
					isOpen = not isDone,
					isHeldOpen = isHeldOpen,
					testId = "ChatTurnBlock.TurnWork.Reveal",
				},
				renderWorkColumn(
					if isDone and isHeldOpen then workChildren3 else workChildren2,
					headerSegment ~= nil
				)
			)
			else nil,

		Work = if not v2 and v7 and (not isDone or next(workChildren) ~= nil)
			then React.createElement(View, {
				LayoutOrder = if colgapxlargesizefull0autoypaddingleftlarge or headerSegment ~= nil then 2 else 1,
				tag = {
					["col gap-xlarge size-full-0 auto-y padding-left-large"] = colgapxlargesizefull0autoypaddingleftlarge,
					["col gap-xlarge size-full-0 auto-y"] = not colgapxlargesizefull0autoypaddingleftlarge,
				},
				testId = "ChatTurnBlock.TurnWork.Content",
			}, workChildren)
			else nil,

		NamedSteps = if FFlagBuildExperienceStepList and stepListState ~= nil and not props.isDone
			then renderNamedSteps(reactiveValue2, stepListState.onNamedStep)
			else nil,

		StepCounters = if turnWorkTelemetry ~= nil then renderStepCounters(reactiveValue2) else nil,
	})
end

local function ChatTurnBlock(props)
	local turn = props.turn
	local turnState = turn.turnState
	local turnKey = turn.turnKey
	local startSequenceId = turn.startSequenceId
	local endSequenceId = turn.endSequenceId
	local optimisticLocalTools = turn.optimisticLocalTools
	local setupErrorText = turn.setupErrorText
	local universeId = turn.universeId
	local sessionId = turn.sessionId
	local isDone = turn.isDone
	local isLatestPublishTurn = turn.isLatestPublishTurn

	local segments = React.useMemo(
		function()
			if turnState ~= nil then
				return turnProjection.projectActiveTurnSegments(turnState, {
					turnKey = turnKey,
					universeId = universeId,
					sessionId = sessionId,
					startSequenceId = startSequenceId,
					endSequenceId = endSequenceId,
					optimisticLocalTools = optimisticLocalTools,
					showPlaytestCta = isLatestPublishTurn,
				})
			end
			if setupErrorText ~= nil then
				return turnProjection.projectSetupErrorSegments(setupErrorText, { turnKey = turnKey })
			end
			return turnProjection.projectLoadingTurnSegments({ turnKey = turnKey })
		end,
		{
			turnState,
			turnKey,
			startSequenceId,
			endSequenceId,
			optimisticLocalTools,
			setupErrorText,
			universeId,
			sessionId,
			isLatestPublishTurn,
		}
	)

	local ref = React.useRef(nil)

	React.useEffect(function()
		if isDone then
			ref.current = nil
			return
		end

		local now = os.clock()
		local flag = ref.current == nil
		local v = if ref.current ~= nil then (now - ref.current) * 1000 else 0
		reportTurnActivityGap.log(v, flag, universeId)
		ref.current = now
	end, { isDone, segments, universeId })

	local turnFeedbackIds = useReactiveValue(turn.turnFeedbackIds or v3)

	local agentAdCampaignTurnCards
	if FFlagBuildAgentAdCampaignCard then
		agentAdCampaignTurnCards = useAgentAdCampaignTurnCards({
			segments = segments,
			sessionId = sessionId,
			universeId = universeId,
			isPageVisible = props.isPageVisible,
			scrollingFrameRef = props.scrollingFrameRef,
			getCardState = props.getAgentAdCampaignCardState,
			isCreateDisabled = props.isAgentAdCampaignCreateDisabled,
			onOfferSelected = props.onAgentAdCampaignOfferSelected,
		})
	else
		agentAdCampaignTurnCards = {}
	end
	local localToolActions = props.localToolActions or v5
	local tokens = Foundation.Hooks.useTokens()
	local emphasis = tokens.Color.Content.Emphasis
	local finalAssistantMessageText
	if turnState ~= nil then
		finalAssistantMessageText = turnProjection.getFinalAssistantMessageText(turnState)
	end

	local chatPermissions = if FFlagBuildCheckGamePermissions then React.useContext(ChatPermissionsContext) else nil
	local isPlaytestDisabled = chatPermissions ~= nil and not chatPermissions.canEdit
	local isPublishDisabled = chatPermissions ~= nil and not chatPermissions.canPublish

	local onPlaytest = props.onPlaytest
	local onPlaytest2 = React.useCallback(function()
		sendBuildExperienceEvent("PLAYTEST_CLICK", {
			universeId = turnFeedbackIds.universeId,
			placeId = turnFeedbackIds.placeId,
			conversationId = turnFeedbackIds.sessionId,
			messageId = turnFeedbackIds.sequenceId,
		}, { context = "chat_widget" })
		if onPlaytest ~= nil then
			onPlaytest()
		end
	end, { onPlaytest, turnFeedbackIds })

	local ref2 = React.useRef(false)
	React.useEffect(function()
		if ref2.current or onPlaytest == nil then
			return
		end
		local found = false
		for _, segment in segments do
			if segment.kind == "playtest_cta" then
				found = true
				break
			end
		end
		if not found then
			return
		end
		ref2.current = true
		sendBuildExperienceEvent("PLAYTEST_IMPRESSION", {
			universeId = turnFeedbackIds.universeId,
			placeId = turnFeedbackIds.placeId,
			conversationId = turnFeedbackIds.sessionId,
			messageId = turnFeedbackIds.sequenceId,
		})
	end, { segments, onPlaytest, turnFeedbackIds })

	local text
	if v and turnState ~= nil then
		if turnState.status == "failed" or turnState.stopReason == "error" then
			text = "failed"
		elseif turnState.status == "cancelled" or turnState.stopReason == "cancelled" then
			text = "stopped"
		end
	end

	local turnWorkTelemetry = if v
		then useTurnWorkTelemetry(isDone, turnState ~= nil and not isDone, {
			universeId = turnFeedbackIds.universeId,
			placeId = turnFeedbackIds.placeId,
			conversationId = turnFeedbackIds.sessionId,

			messageId = turnFeedbackIds.sequenceId,
			turnId = turnFeedbackIds.turnId,
		}, text)
		else nil

	if v then
		local flag = false
		for _, segment in segments do
			if segment.kind == "turn_work" then
				flag = true
			end
		end

		React.useLayoutEffect(function()
			if turnWorkTelemetry ~= nil and not flag then
				turnWorkTelemetry.setHeaderExpanded(false)
			end
			return nil
		end, { turnWorkTelemetry, flag })
	end

	local children = {}
	local count = 1
	for _, segment in segments do
		local children2
		if segment.kind == "agent_message" or segment.kind == "activity_summary" or segment.kind == "client_tool" then
			children2 = renderWorkSegment(segment, count, emphasis, props.clockBinding, localToolActions)
		elseif segment.kind == "turn_work" then
			children2 = React.createElement(TurnWorkSegment, {
				LayoutOrder = count,
				segment = segment,
				isDone = isDone,
				markdownTextStyle = emphasis,
				clockBinding = props.clockBinding,
				localToolActions = localToolActions,
			})
		elseif segment.kind == "playtest_cta" and onPlaytest ~= nil then
			if FFlagBuildExperiencePlaytestCardPublishCta then
				children2 = React.createElement(PlaytestCardSection, {
					LayoutOrder = count,
					onPlaytest = onPlaytest2,
					onPublish = props.onPublish,
					isLoading = props.isPlaytestLoading,
					isPlaytestDisabled = isPlaytestDisabled,
					isPublishDisabled = isPublishDisabled,
					placeId = turnFeedbackIds.placeId,
					publishedVersionNumber = turnFeedbackIds.publishedVersionNumber,
				})
			else
				children2 = React.createElement(PlaytestCompletedCard, {
					LayoutOrder = count,
					onPlaytest = onPlaytest2,
					isLoading = props.isPlaytestLoading,
					isPlaytestDisabled = isPlaytestDisabled,
				})
			end
		elseif segment.kind == "agent_ad_campaign_card" and FFlagBuildAgentAdCampaignCard then
			local agentAdCampaignTurnCard = agentAdCampaignTurnCards[segment.toolCallId]
			local state = agentAdCampaignTurnCard.state
			local state2 = state

			if FFlagBuildAgentAdCampaignRefreshEligibility and state2 ~= nil and state2.campaignId == nil then
				state2 = nil
			end
			if state2 ~= nil then
				local v6

				if FFlagBuildExperienceAdsAndRobuxTelemetry then
					v6 = {
						context = "agent_card",
						isInExperience = game.GameId == 0 and "false" or "true",
						toolCallId = segment.toolCallId,
						state = state2.variant or "active",
					}
				else
					v6 = nil
				end
				children2 = React.createElement(AdCampaignIsActiveCard, {
					LayoutOrder = count,
					variant = state2.variant,
					campaignStartDate = state2.campaignStartDate,
					campaignEndDate = state2.campaignEndDate,
					isDisabled = props.onAgentAdCampaignActive == nil,
					onActivated = function()
						if FFlagBuildExperienceAdsAndRobuxTelemetry and v6 ~= nil then
							sendBuildExperienceEvent("AD_CAMPAIGN_VIEW_CLICK", {
								universeId = universeId,
								conversationId = sessionId,
							}, v6)
						end
						if props.onAgentAdCampaignActive ~= nil then
							props.onAgentAdCampaignActive()
						end
					end,
				})
			elseif segment.offers ~= nil and not agentAdCampaignTurnCard.isPending then
				children2 = React.createElement(AdUpsellCard, {
					LayoutOrder = count,
					freePromotionsRemaining = segment.availableCreditsSnapshot,
					isCreatePending = if FFlagBuildAgentAdCampaignRefreshEligibility and state ~= nil
						then state.eligibilityStatus == "loading"
						else nil,

					eligibilityError = if FFlagBuildAgentAdCampaignRefreshEligibility and state ~= nil and state.eligibilityStatus ~= "loading"
						then state.eligibilityStatus
						else nil,

					fundingType = agentAdCampaignTurnCard.fundingType,
					containerRef = agentAdCampaignTurnCard.cardRef,
					isCreateDisabled = agentAdCampaignTurnCard.isCreateDisabled,
					onCreate = agentAdCampaignTurnCard.onCreate,
				})
			end
		end

		if children2 ~= nil then
			children2 = React.createElement(ChatCardEmphasisPositionProvider, {
				messageOrder = props.LayoutOrder or 0,
				segmentOrder = count,
			}, children2)
			children[segment.key] = children2
			count += 1
		end
	end

	local children2 = React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row gap-small size-full-0 auto-y",
	}, {
		Message = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "col gap-xsmall size-full-0 auto-y", testId = "ChatTurnBlock.Message" },
			{
				Content = React.createElement(
					View,
					{
						LayoutOrder = 1,
						tag = "col gap-xlarge size-full-0 auto-y",
						testId = "ChatTurnBlock.Message.Content",
					},
					children
				),
				Feedback = if isDone
					then React.createElement(AgentTurnFeedback, {
						LayoutOrder = 2,
						messageText = finalAssistantMessageText,
						turnFeedbackIds = turnFeedbackIds,
						testId = "ChatTurnBlock.UserFeedback",
					})
					else nil,
			}
		),
	})

	if turnWorkTelemetry == nil or turnState == nil then
		return children2
	end

	return React.createElement(TurnWorkTelemetryContext.Provider, { value = turnWorkTelemetry }, children2)
end

return React.memo(ChatTurnBlock)