local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local Signals = require(parent.Signals)
local chatTypes = require(script.Parent.chatTypes)
local chatConstants = require(script.Parent.chatConstants)
local localToolOverlay = require(script.Parent.localToolOverlay)
local toolControllerUtils = require(script.Parent.toolControllerUtils)

local StudioAskUserTool = CreatorAgentChat.StudioAskUserTool
local Debug = CreatorAgentChat.debug
local awaitRequestState = toolControllerUtils.awaitRequestState
local getToolCallOrder = toolControllerUtils.getToolCallOrder

local function getSelectedOptionId(p)
	if p == nil then
		return nil
	end
	if p.options ~= nil then
		local result = {}
		for _, option in p.options do
			table.insert(result, option.id)
		end
		return result
	end
	if p.option ~= nil then
		return p.option.id
	end
	return nil
end

local function makeAnswerStackPrompt(data, p) -- 1 equivalent call inferred from this helper
	return {
		question = data.questions[data.currentIndex],
		selectedOptionId = getSelectedOptionId(p),
		customResponseText = if p ~= nil then p.customResponseText else nil,
		toolCallId = data.toolCallId,
		callOrder = data.callOrder,
		isLastQuestion = data.currentIndex >= #data.questions,
	}
end

local function buildOptimisticAskUserTool(data, isSubmitting: boolean?)
	local selections = {}
	for k, selection in data.selections do
		selections[k] = {
			selectedOptionId = getSelectedOptionId(selection),
			customResponseText = selection.customResponseText,
		}
	end
	return {
		toolCallId = data.toolCallId,
		callOrder = data.callOrder,
		currentIndex = data.currentIndex,
		isSubmitting = if isSubmitting ~= nil then isSubmitting else data.submitted,
		selections = selections,
		drafts = data.drafts,
	}
end

local function toggleOptionInSelection(selection, option)
	local options = if selection ~= nil and selection.options ~= nil then selection.options else {}
	local options2 = {}
	local flag = false
	for _, option2 in options do
		if option2.id == option.id then
			flag = true
		else
			table.insert(options2, option2)
		end
	end
	if not flag then
		table.insert(options2, option)
	end
	return {
		options = options2,
		option = nil,
		customResponseText = nil,
	}
end

local function createAnswerStackSync(callback, callback2, callback3) -- 1 equivalent call inferred from this helper
	local sessionId
	local lastToolCallId
	local flag = false

	return function(p): boolean
		local questionsInTurnState, toolCallId, _, turnId, referenceId = StudioAskUserTool.findQuestionsInTurnState(p, callback3())
		if questionsInTurnState == nil or toolCallId == nil then
			if flag then
				Debug.log("info", "ask_user answer stack cleared", {
					turn = Debug.formatTurnState(p),
				})
				flag = false
				sessionId = nil
				lastToolCallId = nil
				callback(nil)
				callback2(nil)
			end
			return false
		end

		flag = true
		if p.sessionId ~= sessionId or toolCallId ~= lastToolCallId then
			sessionId = p.sessionId
			lastToolCallId = toolCallId
			local state = {
				sessionId = p.sessionId,
				toolCallId = toolCallId,
				callOrder = getToolCallOrder(p, toolCallId),
				turnId = turnId,
				referenceId = referenceId,
				questions = questionsInTurnState,
				selections = {},
				currentIndex = 1,
				submitted = false,
			}
			local drafts = {}
			for _, question in state.questions do
				local signal, setText = Signals.createSignal(nil)
				drafts[question.id] = { getText = signal, setText = setText }
			end
			state.drafts = drafts
			callback2(state)
			callback(makeAnswerStackPrompt(state)) -- inferred equivalent call
			Debug.log("info", "ask_user answer stack displayed", {
				toolCallId = toolCallId,
				turnId = turnId,
				referenceId = referenceId,
				questions = Debug.formatStudioAskUserQuestions(questionsInTurnState),
				turn = Debug.formatTurnState(p),
			})
		end
		return true
	end
end

local function createAskUserController(p, userId, data, callback)
	local currentAnswerFlow
	local onAnswerSelectedImpl
	local onAnswerConfirmedImpl
	local onAnswerBackImpl

	local function setAnswerFlow(answerFlow) -- 2 equivalent calls inferred from this helper
		if answerFlow == nil and currentAnswerFlow ~= nil then
			local drafts = currentAnswerFlow.drafts
			if drafts ~= nil then
				for _, draft in drafts do
					draft.setText(nil)
				end
			end
		end
		currentAnswerFlow = answerFlow
	end

	local function setCurrentAnswerStackPrompt(currentAnswerStackPrompt) -- 1 equivalent call inferred from this helper
		local currentAnswerFlow2 = currentAnswerFlow
		if currentAnswerStackPrompt == nil then
			if currentAnswerFlow2 ~= nil then
				data.removeAskUserTool(currentAnswerFlow2.toolCallId)
				data.removeAnswerAction(currentAnswerFlow2.toolCallId)
			end
			return
		end
		if currentAnswerFlow2 ~= nil then
			data.setAskUserTool(buildOptimisticAskUserTool(currentAnswerFlow2))
			data.setAnswerAction(
				currentAnswerFlow2.toolCallId,
				onAnswerSelectedImpl,
				onAnswerConfirmedImpl,
				onAnswerBackImpl
			)
		end
	end

	local function getSubmittedToolCallIds()
		return userId
	end

	local function resetFailedSubmission(state) -- 1 equivalent call inferred from this helper
		state.submitted = false
		data.setAskUserTool(buildOptimisticAskUserTool(state))
		data.clearSubmitted(state.toolCallId)
	end

	local function recoverFailedSubmission(data2, p: number?)
		resetFailedSubmission(data2) -- inferred equivalent call
		if callback == nil then
			return
		end

		local selection = data2.selections[data2.currentIndex]
		local customResponseText = if selection ~= nil then selection.customResponseText else nil
		data2.selections[data2.currentIndex] = nil
		data.setAskUserTool(buildOptimisticAskUserTool(data2))
		callback(customResponseText, p)
	end

	local answerStackSync = createAnswerStackSync(setCurrentAnswerStackPrompt, setAnswerFlow, getSubmittedToolCallIds) -- inferred equivalent call

	local hasDisplayedAnswerStack = false

	local function submitAskUserResponses(data2)
		local list = {}
		for k, question in data2.questions do
			local selection = data2.selections[k]
			if selection == nil then
				return
			end
			table.insert(list, {
				question = question,
				option = selection.option,
				options = selection.options,
				customResponseText = selection.customResponseText,
			})
		end

		local formatted = StudioAskUserTool.formatToolResultContent(list)
		Debug.log("info", "ask_user tool_result submitting", {
			sessionId = data2.sessionId,
			toolCallId = data2.toolCallId,
			turnId = data2.turnId,
			referenceId = data2.referenceId,
			questionCount = #data2.questions,
		})
		local startTime = os.clock()
		local submitActiveToolResult = p.submitActiveToolResult(formatted, false, data2.turnId, data2.referenceId)
		if submitActiveToolResult == nil then
			Debug.log("warn", "ask_user tool_result submit aborted (no active session)", {
				toolCallId = data2.toolCallId,
			})
			recoverFailedSubmission(data2, nil)
			return
		end
		local result = awaitRequestState(
			submitActiveToolResult.state,
			os.clock() + chatConstants.CAS_RPC_TIMEOUT_SECONDS
		)
		local durationMs = math.floor((os.clock() - startTime) * 1000 + 0.5)
		if result.status ~= "succeeded" then
			recoverFailedSubmission(data2, result.errorCode)
			Debug.log("warn", "ask_user tool_result submit failed", {
				sessionId = data2.sessionId,
				toolCallId = data2.toolCallId,
				turnId = data2.turnId,
				referenceId = data2.referenceId,
				durationMs = durationMs,
				state = Debug.formatRequestState(result),
			})
			return
		end

		Debug.log("info", "ask_user tool_result submitted", {
			sessionId = data2.sessionId,
			toolCallId = data2.toolCallId,
			turnId = data2.turnId,
			referenceId = data2.referenceId,
			questionCount = #data2.questions,
			durationMs = durationMs,
		})
		userId[data2.toolCallId] = true
		data.markSubmitted(data2.toolCallId)
		data.removeAnswerAction(data2.toolCallId)
		data.setAskUserTool(buildOptimisticAskUserTool(data2, false))
		setAnswerFlow(nil) -- inferred equivalent call
	end

	local function submitAskUserCancellation(currentAnswerFlow)
		local formattedCancellationContent = StudioAskUserTool.formatCancellationContent()

		userId[currentAnswerFlow.toolCallId] = true
		data.markSubmitted(currentAnswerFlow.toolCallId)
		data.removeAnswerAction(currentAnswerFlow.toolCallId)
		setCurrentAnswerStackPrompt(nil) -- inferred equivalent call
		setAnswerFlow(nil) -- inferred equivalent call

		local submitActiveToolResult = p.submitActiveToolResult(
			formattedCancellationContent,
			false,
			currentAnswerFlow.turnId,
			currentAnswerFlow.referenceId
		)
		if submitActiveToolResult == nil then
			Debug.log("warn", "ask_user cancel aborted (no active session)", {
				toolCallId = currentAnswerFlow.toolCallId,
			})
			return
		end
		awaitRequestState(submitActiveToolResult.state, os.clock() + chatConstants.CAS_RPC_TIMEOUT_SECONDS)
	end

	local function advanceToNextQuestion(state): boolean -- 2 equivalent calls inferred from this helper
		if state.currentIndex >= #state.questions then
			return false
		end

		state.currentIndex += 1
		data.setAskUserTool(buildOptimisticAskUserTool(state))
		return true
	end

	function onAnswerBackImpl()
		local currentAnswerFlow2 = currentAnswerFlow
		if currentAnswerFlow2 == nil or currentAnswerFlow2.submitted or currentAnswerFlow2.currentIndex <= 1 then
			return
		end

		currentAnswerFlow2.currentIndex -= 1
		data.setAskUserTool(buildOptimisticAskUserTool(currentAnswerFlow2))
		Debug.log("info", "ask_user went back to previous question", {
			toolCallId = currentAnswerFlow2.toolCallId,
			questionIndex = currentAnswerFlow2.currentIndex,
		})
	end

	local function commitCurrentSelectionAndAdvance(currentAnswerFlow)
		if advanceToNextQuestion(currentAnswerFlow) then -- inferred equivalent call
			return
		end

		currentAnswerFlow.submitted = true
		data.setAskUserTool(buildOptimisticAskUserTool(currentAnswerFlow))
		data.markSubmitted(currentAnswerFlow.toolCallId)
		task.spawn(function()
			submitAskUserResponses(currentAnswerFlow)
		end)
	end

	function onAnswerSelectedImpl(p, option, flag: boolean?)
		local currentAnswerFlow2 = currentAnswerFlow
		if currentAnswerFlow2 == nil or currentAnswerFlow2.submitted then
			return
		end

		local question = currentAnswerFlow2.questions[currentAnswerFlow2.currentIndex]
		if question == nil or question.id ~= p.id then
			return
		end

		if question.responseType == "multi_select" then
			if flag then
				currentAnswerFlow2.selections[currentAnswerFlow2.currentIndex] = nil
			end
			currentAnswerFlow2.selections[currentAnswerFlow2.currentIndex] = toggleOptionInSelection(
				currentAnswerFlow2.selections[currentAnswerFlow2.currentIndex],
				option
			)
			data.setAskUserTool(buildOptimisticAskUserTool(currentAnswerFlow2))
			Debug.log("info", "ask_user multi-select toggled", {
				toolCallId = currentAnswerFlow2.toolCallId,
				questionId = p.id,
				questionIndex = currentAnswerFlow2.currentIndex,
				optionId = option.id,
				optionTitle = option.title,
			})
			return
		end

		Debug.log("info", "ask_user answer selected", {
			toolCallId = currentAnswerFlow2.toolCallId,
			questionId = p.id,
			questionIndex = currentAnswerFlow2.currentIndex,
			optionId = option.id,
			optionTitle = option.title,
		})
		currentAnswerFlow2.selections[currentAnswerFlow2.currentIndex] = {
			option = option,
			options = nil,
			customResponseText = nil,
		}
		data.setAskUserTool(buildOptimisticAskUserTool(currentAnswerFlow2))

		commitCurrentSelectionAndAdvance(currentAnswerFlow2)
	end

	function onAnswerConfirmedImpl()
		local currentAnswerFlow2 = currentAnswerFlow
		if currentAnswerFlow2 == nil or currentAnswerFlow2.submitted then
			return
		end

		local question = currentAnswerFlow2.questions[currentAnswerFlow2.currentIndex]

		local selection = currentAnswerFlow2.selections[currentAnswerFlow2.currentIndex]
		local selectedCount = 0
		if selection ~= nil then
			if selection.options ~= nil then
				selectedCount = #selection.options
			elseif selection.option ~= nil then
				selectedCount = 1
			end
		end
		if question == nil or selectedCount == 0 then
			return
		end

		Debug.log("info", "ask_user selection confirmed", {
			toolCallId = currentAnswerFlow2.toolCallId,
			questionId = question.id,
			questionIndex = currentAnswerFlow2.currentIndex,
			selectedCount = selectedCount,
		})
		commitCurrentSelectionAndAdvance(currentAnswerFlow2)
	end

	local function submitCustomAnswer(currentAnswerFlow, question, customResponseText: string): boolean
		customResponseText = string.match(customResponseText, "^%s*(.-)%s*$") or ""
		if customResponseText == "" then
			return false
		end

		Debug.log("info", "ask_user custom answer submitted", {
			toolCallId = currentAnswerFlow.toolCallId,
			questionId = question.id,
			questionIndex = currentAnswerFlow.currentIndex,
		})
		currentAnswerFlow.selections[currentAnswerFlow.currentIndex] = {
			option = nil,
			options = nil,
			customResponseText = customResponseText,
		}
		data.setAskUserTool(buildOptimisticAskUserTool(currentAnswerFlow))
		if advanceToNextQuestion(currentAnswerFlow) then -- inferred equivalent call
			return true
		end

		currentAnswerFlow.submitted = true
		data.setAskUserTool(buildOptimisticAskUserTool(currentAnswerFlow))
		data.markSubmitted(currentAnswerFlow.toolCallId)
		task.spawn(function()
			submitAskUserResponses(currentAnswerFlow)
		end)
		return true
	end

	local function trySubmitComposerText(customResponseText: string)
		local currentAnswerFlow2 = currentAnswerFlow
		if currentAnswerFlow2 == nil or currentAnswerFlow2.submitted then
			return false
		end
		local question = currentAnswerFlow2.questions[currentAnswerFlow2.currentIndex]
		if question == nil then
			return false
		end
		return submitCustomAnswer(currentAnswerFlow2, question, customResponseText)
	end

	local function trySubmitAnswerText(toolCallId: string, id: string, customResponseText: string)
		local currentAnswerFlow2 = currentAnswerFlow
		if currentAnswerFlow2 == nil or currentAnswerFlow2.submitted or currentAnswerFlow2.toolCallId ~= toolCallId then
			return false
		end
		local question = currentAnswerFlow2.questions[currentAnswerFlow2.currentIndex]
		if question == nil or question.id ~= id then
			return false
		end
		return submitCustomAnswer(currentAnswerFlow2, question, customResponseText)
	end

	local function syncAnswerStack(p): boolean
		if answerStackSync(p) then
			hasDisplayedAnswerStack = true
			return true
		end
		return false
	end

	local function stopPendingAnswer(): boolean
		local currentAnswerFlow2 = currentAnswerFlow
		if currentAnswerFlow2 == nil or currentAnswerFlow2.submitted then
			return false
		end
		currentAnswerFlow2.submitted = true
		task.spawn(function()
			submitAskUserCancellation(currentAnswerFlow2)
		end)
		return true
	end

	return {
		syncAnswerStack = syncAnswerStack,
		getSubmittedToolCallIds = getSubmittedToolCallIds,
		hasDisplayedAnswerStack = function()
			return hasDisplayedAnswerStack
		end,
		stopPendingAnswer = stopPendingAnswer,
		trySubmitComposerText = trySubmitComposerText,
		trySubmitAnswerText = trySubmitAnswerText,
	}
end

return createAskUserController