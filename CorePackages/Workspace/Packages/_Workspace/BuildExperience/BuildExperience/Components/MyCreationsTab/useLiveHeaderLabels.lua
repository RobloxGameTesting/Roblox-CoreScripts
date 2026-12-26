local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Localization = require(parent.Localization)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local turnProjection = require(BuildExperience.Chat.turnProjection)
local isWaitingOnUserInput = require(BuildExperience.Chat.isWaitingOnUserInput)
local parseSessionStream = require(BuildExperience.Chat.parseSessionStream)
local activityLabelHelpers = require(BuildExperience.Components.Chat.activityLabelHelpers)
local useActivitySummaryLabel = require(BuildExperience.Components.Chat.useActivitySummaryLabel)
local useStepRows = require(BuildExperience.Components.Chat.useStepRows)

local useLocalization = Localization.Hooks.useLocalization
local LocalizationRoactContext = Localization.LocalizationRoactContext
local useSignalState = SignalsReact.useSignalState

local function haveSameLabels(current, current2): boolean -- 1 equivalent call inferred from this helper
	for k, v in current do
		if current2[k] ~= v then
			return false
		end
	end
	for k in current2 do
		if current[k] == nil then
			return false
		end
	end
	return true
end

local function read(callback) -- 5 equivalent calls inferred from this helper
	if typeof(callback) == "function" then
		return callback(false)
	end
	return callback
end

local function getCallsWorkWentOn(activeTurnState)
	local toolCallIdSet = {}
	local activityItems = activeTurnState.activityItems
	for i = 1, #activityItems - 1 do
		local activityItem = activityItems[i]
		if activityItem.kind == "tool_call" then
			toolCallIdSet[activityItem.toolCallId] = true
		end
	end
	return toolCallIdSet
end

local function isPromptForUser(player, key: string, toolCall)
	local clone = table.clone(player)
	clone.toolCalls = { [key] = toolCall }
	return isWaitingOnUserInput(clone, {})
end

local function withAnsweredPromptsCompleted(activeTurnState, callsWorkWentOn)
	local toolCalls
	for k in callsWorkWentOn do
		local toolCall = activeTurnState.toolCalls[k]
		if
			toolCall ~= nil
			and (toolCall.status == nil or toolCall.status == "in_progress" or toolCall.status == "pending")
			and isPromptForUser(activeTurnState, k, toolCall)
		then
			local v = toolCalls or table.clone(activeTurnState.toolCalls)
			local clone = table.clone(toolCall)
			clone.status = "completed"
			v[k] = clone
			toolCalls = v
		end
	end
	if toolCalls == nil then
		return activeTurnState
	end
	local clone = table.clone(activeTurnState)
	clone.toolCalls = toolCalls
	return clone
end

local function getHeaderLabel(activeTurnState, sessionId: string, localization, localization2, localizationRoact)
	local callsWorkWentOn = getCallsWorkWentOn(activeTurnState)
	activeTurnState = withAnsweredPromptsCompleted(activeTurnState, callsWorkWentOn)
	if isWaitingOnUserInput(activeTurnState, callsWorkWentOn) then
		return nil
	end
	local v
	for _, v2 in turnProjection.projectActiveTurnSegments(activeTurnState, { sessionId = sessionId }) do
		if v2.kind == "turn_work" then
			v = v2
		end
	end
	if v == nil then
		return nil
	end
	local result = read(v.segments) -- inferred equivalent call
	local stepRows = {}
	local namedSteps = {}
	for _, v2 in result do
		if v2.kind == "activity_summary" then
			local stepRows2 = useStepRows.buildStepRows(
				read(v2.activityItems), -- inferred equivalent call
				read(v2.isLoading or false), -- inferred equivalent call
				v2.summaryKind == "completed",
				v2.localToolSteps,
				localization2,
				localizationRoact
			)
			stepRows[v2.key] = stepRows2
			local namedStep = useStepRows.getNamedStep(v2.key, stepRows2)
			if namedStep ~= nil then
				namedSteps[v2.key] = namedStep
			end
		end
	end
	local headerStretch = useStepRows.getHeaderStretch(result, namedSteps)
	local headerSegment = headerStretch.headerSegment
	if headerSegment == nil then
		return nil
	end
	local activitySummaryLabel = useActivitySummaryLabel.getActivitySummaryLabel(
		headerSegment,
		read(headerSegment.label or ""), -- inferred equivalent call
		read(headerSegment.isLoading or false), -- inferred equivalent call
		stepRows[headerSegment.key],
		headerStretch.otherStep,
		localization,
		localizationRoact
	)
	return activitySummaryLabel
end

local function getLastUpdateAt(activeTurnState, activeTurnSequenceIds)
	local eventMetaBySequenceId = activeTurnState.eventMetaBySequenceId
	if eventMetaBySequenceId == nil or activeTurnSequenceIds == nil then
		return nil
	end
	local maxItem
	for _, activeTurnSequenceId in activeTurnSequenceIds do
		local entry = eventMetaBySequenceId[activeTurnSequenceId]
		if entry ~= nil and entry.emittedTime ~= nil and (maxItem == nil or activeTurnSequenceId > maxItem) then
			maxItem = activeTurnSequenceId
		end
	end
	return if maxItem ~= nil then eventMetaBySequenceId[maxItem].emittedTime else nil
end

local function getStringsKey(localization): string
	local keys = {}

	for key, item in localization do
		if typeof(key) == "string" and typeof(item) == "string" then
			table.insert(keys, key)
		end
	end
	table.sort(keys)
	local texts = {}
	for _, key in keys do
		table.insert(texts, `{key}={localization[key]}`)
	end

	table.insert(texts, `locale={localization[Localization.RobloxLocaleIdKey]}`)
	return table.concat(texts, "\n")
end

local function isNewerThanList(lastUpdateAt: string?, sessionStatus, sessionStatusUpdatedAt: string?): boolean -- 1 equivalent call inferred from this helper
	if sessionStatusUpdatedAt == nil then
		return sessionStatus == nil
	end
	if lastUpdateAt == nil then
		return false
	end
	local dateTime = DateTime.fromIsoDate(lastUpdateAt)
	local dateTime2 = DateTime.fromIsoDate(sessionStatusUpdatedAt)
	if dateTime == nil or dateTime2 == nil then
		return false
	end
	return dateTime.UnixTimestampMillis > dateTime2.UnixTimestampMillis
end

local function useLiveHeaderLabels(p, items, flag: boolean)
	local localization = useLocalization(useActivitySummaryLabel.LABEL_STRINGS)
	local localization2 = useLocalization(useStepRows.STEP_ROW_STRINGS)

	local localizationRoact = React.useContext(LocalizationRoactContext)

	local stringsKey = getStringsKey(localization)
	local stringsKey2 = getStringsKey(localization2)
	local ref = React.useRef({})

	local result = React.useMemo(function()
		local signal, set = Signals.createSignal(0)
		return { get = signal, set = set }
	end, {})
	local ref2 = React.useRef(nil)
	React.useEffect(function()
		return function()
			if ref2.current ~= nil then
				task.cancel(ref2.current)
				ref2.current = nil
			end
		end
	end, {})

	local result2 = React.useMemo(function()
		return { current = {} }
	end, { stringsKey, stringsKey2, localizationRoact })

	local callback = React.useCallback(
		function(callback)
			if typeof(callback) == "function" then
				callback(activityLabelHelpers.constantSource)
			end
			result.get(callback or false)

			if not flag then
				return ref.current
			end
			local current = {}
			local current2 = {}
			local flag2 = false
			for _, item in items do
				local chatSession = p.findChatSession(item.sessionId, callback)
				if chatSession == nil then
					continue
				end
				local mergedHistory = chatSession.getMergedHistory(callback)
				local v = result2.current[item.sessionId]

				local startedMidTurn = not chatSession.hasLoadedHistory()
					or chatSession.getNextHistoryPageToken() ~= nil
				local flag3 = v == nil or v.history ~= mergedHistory or v.startedMidTurn ~= startedMidTurn
				if flag3 and v ~= nil and v.startedMidTurn == startedMidTurn and os.clock() - v.parsedAt < 1 then
					flag2 = true
				elseif flag3 then
					local sessionStream = parseSessionStream(mergedHistory, {
						sessionId = item.sessionId,
						startsMidTurn = startedMidTurn,
					})
					local activeTurnState = sessionStream.activeTurnState
					v = {
						history = mergedHistory,
						startedMidTurn = startedMidTurn,
						parsedAt = os.clock(),
						label = if activeTurnState ~= nil
							then getHeaderLabel(
								activeTurnState,
								item.sessionId,
								localization,
								localization2,
								localizationRoact
							)
							else nil,

						lastUpdateAt = if activeTurnState ~= nil
							then getLastUpdateAt(activeTurnState, sessionStream.activeTurnSequenceIds)
							else nil,
					}
				end

				current2[item.sessionId] = v

				if
					v.label ~= nil
					and (
						item.sessionStatus == "working"
						or isNewerThanList(v.lastUpdateAt, item.sessionStatus, item.sessionStatusUpdatedAt) -- inferred equivalent call
					)
				then
					current[item.sessionId] = v.label
				end
			end

			result2.current = current2
			if flag2 and ref2.current == nil then
				ref2.current = task.delay(1, function()
					ref2.current = nil
					result.set(result.get(false) + 1)
				end)
			end

			if haveSameLabels(current, ref.current) then -- inferred equivalent call
				return ref.current
			end
			ref.current = current
			return current
		end,
		{
			p,
			items,
			flag,
			result,
			result2,
			stringsKey,
			stringsKey2,
			localizationRoact,
		}
	)

	return useSignalState(callback)
end

return useLiveHeaderLabels