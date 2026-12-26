local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")

local Types = require(AmpV2Wizard.Types)
local FFlagAmpV2WizardRateLimitedOutcome = require(AmpV2Wizard.FFlagAmpV2WizardRateLimitedOutcome)
local FFlagAmpV2WizardTerminalOutcome = require(AmpV2Wizard.FFlagAmpV2WizardTerminalOutcome)

local WalkerReducer = {}

local function appendStep(history, p) -- 2 equivalent calls inferred from this helper
	local clone = table.clone(history)
	table.insert(clone, p)
	return clone
end

local function errorExit(data, history, outcome: string?)
	return {
		flowId = data.flowId,
		analyticsSessionId = data.analyticsSessionId,
		chosenFlow = data.chosenFlow,
		nodes = data.nodes,
		currentNodeId = data.currentNodeId,
		history = history,
		flowInputs = data.flowInputs,
		flowState = data.flowState,
		analyticsStrings = data.analyticsStrings,
		isLoading = false,
		presentingError = false,
		exited = true,
		exitResult = {
			reason = "Error",
			flowId = data.flowId,
			outcome = outcome,
		},
	}
end

local function mergeAnalytics(p, analytics) -- 1 equivalent call inferred from this helper
	if analytics == nil then
		return p
	end
	if p == nil then
		return analytics
	end
	local clone = table.clone(p)
	for k, analytic in analytics do
		clone[k] = analytic
	end
	return clone
end

local function enterFragment(data, history, flowId: string, analyticsSessionId: string, chosenFlow: string, p, p2, p3)
	local flag = data.entry ~= nil and data.entry ~= ""
	local hasNode = flag and data.nodes[data.entry] ~= nil

	local isError = not flag and data.outcome == "Error"
	if FFlagAmpV2WizardRateLimitedOutcome and not flag and data.outcome == "RateLimited" then
		isError = true
	end
	local exitResult
	if not flag then
		local entry = history[#history]

		local outcome
		if FFlagAmpV2WizardTerminalOutcome then
			outcome = if entry ~= nil then entry.outcome else data.outcome
		end

		if isError then
			exitResult = { reason = "Error", flowId = flowId, outcome = data.outcome }
		else
			exitResult = { reason = "Completed", flowId = flowId, outcome = outcome }
		end
	elseif not hasNode then
		exitResult = { reason = "Error", flowId = flowId }
	end

	return {
		flowId = flowId,
		analyticsSessionId = analyticsSessionId,
		chosenFlow = chosenFlow,
		nodes = data.nodes,
		currentNodeId = if hasNode then data.entry else nil,
		history = history,
		flowInputs = data.flowInputs or p,
		flowState = data.state or p2,
		analyticsStrings = mergeAnalytics(p3, data.analytics), -- inferred equivalent call
		isLoading = false,
		presentingError = isError,
		exited = not hasNode and not isError,
		exitResult = exitResult,
	}
end

function WalkerReducer.init(data)
	return enterFragment(
		data,
		{},
		data.flowId,
		data.analyticsSessionId or "",
		data.chosenFlow,
		nil,
		nil,
		nil
	)
end

local function reduceReport(data, object)
	assert(object.type == "ReportOutcome", "reduceReport called with wrong action")

	local currentNodeId = data.currentNodeId
	if currentNodeId == nil then
		return data
	end

	local node = data.nodes[currentNodeId]
	local transition = if node then node.transitions[object.outcome] else nil

	local v = {
		flow = data.chosenFlow,
		node = currentNodeId,
		outcome = object.outcome,
		data = object.data,
	}
	local history = appendStep(data.history, v) -- inferred equivalent call

	local v2

	if transition == nil then
		v2 = errorExit(data, history, object.outcome)
	else
		if transition.kind == "Goto" then
			local transitionNode = transition.node
			if transitionNode == nil or data.nodes[transitionNode] == nil then
				return errorExit(data, history, object.outcome)
			end
			return {
				flowId = data.flowId,
				analyticsSessionId = data.analyticsSessionId,
				chosenFlow = data.chosenFlow,
				nodes = data.nodes,
				currentNodeId = transitionNode,
				history = history,
				flowInputs = data.flowInputs,
				flowState = data.flowState,
				analyticsStrings = data.analyticsStrings,
				isLoading = false,
				presentingError = false,
				exited = false,
				exitResult = nil,
			}
		elseif transition.kind == "Continue" then
			return {
				flowId = data.flowId,
				analyticsSessionId = data.analyticsSessionId,
				chosenFlow = data.chosenFlow,
				nodes = data.nodes,
				currentNodeId = data.currentNodeId,
				history = history,
				flowInputs = data.flowInputs,
				flowState = data.flowState,
				analyticsStrings = data.analyticsStrings,
				isLoading = true,
				presentingError = false,
				exited = false,
				exitResult = nil,
			}
		end

		v2 = {
			flowId = data.flowId,
			analyticsSessionId = data.analyticsSessionId,
			chosenFlow = data.chosenFlow,
			nodes = data.nodes,
			currentNodeId = data.currentNodeId,
			history = history,
			flowInputs = data.flowInputs,
			flowState = data.flowState,
			analyticsStrings = data.analyticsStrings,
			isLoading = false,
			presentingError = false,
			exited = true,
			exitResult = {
				reason = "Completed",
				flowId = data.flowId,
				outcome = object.outcome,
			},
		}
	end

	return v2
end

local function reduceFragmentLoaded(data, response)
	local flowId = if response.flowId ~= "" then response.flowId else data.flowId

	local analyticsSessionId = response.analyticsSessionId
	local analyticsSessionId2
	if analyticsSessionId ~= nil and analyticsSessionId ~= "" then
		analyticsSessionId2 = analyticsSessionId
	else
		analyticsSessionId2 = data.analyticsSessionId
	end
	local chosenFlow = if response.chosenFlow ~= "" then response.chosenFlow else data.chosenFlow
	return enterFragment(
		response,
		data.history,
		flowId,
		analyticsSessionId2,
		chosenFlow,
		data.flowInputs,
		data.flowState,
		data.analyticsStrings
	)
end

function WalkerReducer.reduce(data, data2)
	if data2.type == "DismissPresentation" then
		local clone = table.clone(data)
		clone.isLoading = false
		clone.presentingError = false
		clone.exited = false
		clone.exitResult = nil
		if data.currentNodeId ~= nil then
			clone.history = appendStep(data.history, { -- inferred equivalent call
				flow = data.chosenFlow,
				node = data.currentNodeId,
				outcome = "Cancel",
			})
		end

		if data2.nodeId ~= nil and data2.node ~= nil then
			clone.nodes = table.clone(data.nodes)
			clone.nodes[data2.nodeId] = data2.node
			clone.currentNodeId = data2.nodeId
		else
			clone.exited = true
			clone.exitResult = { reason = "Cancelled", flowId = data.flowId, outcome = "Cancel" }
		end
		return clone
	elseif data2.type == "ReportOutcome" then
		return reduceReport(data, data2)
	elseif data2.type == "FragmentLoaded" then
		return reduceFragmentLoaded(data, data2.response)
	elseif data2.type == "ContinueFailed" then
		return {
			flowId = data.flowId,
			analyticsSessionId = data.analyticsSessionId,
			chosenFlow = data.chosenFlow,
			nodes = data.nodes,
			currentNodeId = data.currentNodeId,
			history = data.history,
			flowInputs = data.flowInputs,
			flowState = data.flowState,
			analyticsStrings = data.analyticsStrings,
			isLoading = false,
			presentingError = false,
			exited = true,
			exitResult = { reason = "Error", flowId = data.flowId },
		}
	elseif data2.type == "AcknowledgeError" then
		if not data.presentingError then
			return data
		end
		local clone = table.clone(data)
		clone.presentingError = false
		clone.exited = true
		return clone
	end
	return data
end

return WalkerReducer