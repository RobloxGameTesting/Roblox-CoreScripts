local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Types = require(AmpV2Wizard.Types)
local walkerReducer = require(AmpV2Wizard.walkerReducer)
local WizardEventNames = require(AmpV2Wizard.WizardEventNames)
local FFlagAmpV2WizardAnalytics = require(AmpV2Wizard.FFlagAmpV2WizardAnalytics)
local FFlagAmpV2WizardAuthorizationModal = require(AmpV2Wizard.FFlagAmpV2WizardAuthorizationModal)
local VpcEntryAnalytics = require(AmpV2Wizard.VpcEntryAnalytics)

local EventNames = WizardEventNames.EventNames

local function buildEventContext(current, surface: string, rootFlow: string?)
	local currentNodeId = current.currentNodeId
	local node = if currentNodeId ~= nil then current.nodes[currentNodeId] else nil
	return {
		flowId = current.flowId,
		chosenFlow = current.chosenFlow,
		rootFlow = rootFlow,
		surface = surface,
		node = currentNodeId,
		nodeType = if node ~= nil then node.type else nil,
		analyticsSessionId = if current.analyticsSessionId ~= "" then current.analyticsSessionId else nil,
	}
end

local function mergeParams(eventContext, items) -- 3 equivalent calls inferred from this helper
	local clone = table.clone(eventContext)
	if items ~= nil then
		for k, item in items do
			clone[k] = item
		end
	end
	return clone
end

local function noopSend(_: string, _) end

local function useWizardWalker(data)
	local api = data.api
	local target = data.target
	local rootFlow = data.rootFlow
	local surface = data.surface
	local onExit = data.onExit
	local onEvent = data.onEvent

	local fn = noopSend
	if FFlagAmpV2WizardAnalytics then
		fn = data.sendEvent or require(AmpV2Wizard.WizardAnalytics).default
	end

	local current, fn2 = React.useReducer(walkerReducer.reduce, data.initialFragment, walkerReducer.init)

	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef(false)

	local node = if current.currentNodeId then current.nodes[current.currentNodeId] else nil

	local ref3
	local dismissPresentation
	if FFlagAmpV2WizardAuthorizationModal then
		local ref4 = React.useRef(nil)
		ref3 = React.useRef(0)
		if node ~= nil then
			if node.type == "VerificationMethodSelection" and current.currentNodeId ~= nil then
				ref4.current = { nodeId = current.currentNodeId, node = node, flow = current.chosenFlow }
			elseif node.behavior == nil or node.behavior.presentsOverPrevious ~= true then
				ref4.current = nil
			end
		end
		dismissPresentation = React.useCallback(function()
			local current = ref.current
			local node = if current.currentNodeId then current.nodes[current.currentNodeId] else nil
			if current.exited or node == nil or node.type ~= "SessionPolling" then
				return
			end
			local refCurrent = ref4.current
			if refCurrent ~= nil and refCurrent.flow ~= current.chosenFlow then
				refCurrent = nil
			end

			ref3.current += 1
			ref2.current = false
			local v = {
				type = "DismissPresentation",
				nodeId = if refCurrent then refCurrent.nodeId else nil,
				node = if refCurrent then refCurrent.node else nil,
			}
			ref.current = walkerReducer.reduce(current, v)
			fn2(v)
		end, {})
	end

	local eventContext = buildEventContext(current, surface, rootFlow)

	local logEvent = React.useCallback(function(p: string, items)
		fn(p, mergeParams(buildEventContext(ref.current, surface, rootFlow), items)) -- inferred equivalent call
	end, { fn, surface, rootFlow })

	local ref4 = React.useRef(data.initialFragment.resumeSourcePage ~= nil)

	React.useEffect(function()
		if ref4.current or ref.current.currentNodeId == nil then
			return
		end
		ref4.current = true
		logEvent(EventNames.FlowStart)
		local current = ref.current
		VpcEntryAnalytics.sendWizardLaunch(
			current.analyticsStrings,
			current.analyticsSessionId,
			surface,
			rootFlow,
			current.chosenFlow,
			data.initialFragment.entry
		)
	end, {})

	React.useEffect(function()
		if current.currentNodeId == nil then
			return
		end
		logEvent(EventNames.NodeShown)
	end, { current.currentNodeId, current.chosenFlow })

	local exited = current.exited
	local exitResult = current.exitResult
	local ref5 = React.useRef(false)
	React.useEffect(function()
		if not exited or ref5.current then
			return
		end
		ref5.current = true

		if exitResult == nil then
			return
		end

		if ref4.current then
			logEvent(EventNames.FlowExit, {
				reason = exitResult.reason,
				outcome = exitResult.outcome,
			})
		end
		if onExit then
			onExit(exitResult)
		end
	end, { exited, exitResult, onExit, logEvent })

	local report = React.useCallback(function(outcome: string, payload)
		local current = ref.current
		local currentNodeId = current.currentNodeId
		if currentNodeId == nil or current.exited or current.isLoading or ref2.current then
			return
		end

		local node = current.nodes[currentNodeId]

		if
			FFlagAmpV2WizardAuthorizationModal
			and outcome == "Poll"
			and (node == nil or node.type ~= "SessionPolling")
		then
			return
		end
		local transition = if node then node.transitions[outcome] else nil
		local eventContext = buildEventContext(current, surface, rootFlow)

		fn(
			EventNames.NodeOutcome,
			mergeParams(eventContext, { -- inferred equivalent call
				outcome = outcome,
				transitionKind = if transition then transition.kind else nil,
			})
		)

		if onEvent then
			onEvent({
				flowId = current.flowId,
				node = currentNodeId,
				outcome = outcome,
				transitionKind = if transition then transition.kind else nil,
			})
		end

		fn2({ type = "ReportOutcome", outcome = outcome, data = payload })

		if transition ~= nil and transition.kind == "Continue" then
			ref2.current = true

			local clone = table.clone(current.history)
			table.insert(clone, {
				flow = current.chosenFlow,
				node = currentNodeId,
				outcome = outcome,
				data = payload,
			})

			local current2 = if ref3 then ref3.current else nil
			api.continue({
				flowId = current.flowId,
				state = current.flowState,
				target = target,
				rootFlow = rootFlow,
				flowInputs = current.flowInputs,
				history = clone,
				payload = payload,
			}):andThen(function(response)
				if ref3 and ref3.current ~= current2 then
					return
				end
				ref2.current = false
				fn2({ type = "FragmentLoaded", response = response })
			end)
				:catch(function(err)
					if ref3 and ref3.current ~= current2 then
						return
					end
					ref2.current = false
					fn(EventNames.ContinueFailed, mergeParams(eventContext, { errorMessage = tostring(err) })) -- inferred equivalent call
					fn2({ type = "ContinueFailed", message = tostring(err) })
				end)
		end
	end, { api, target, rootFlow, surface, onEvent, fn, ref3 })

	local acknowledgeError = React.useCallback(function()
		fn2({ type = "AcknowledgeError" })
	end, {})

	return {
		dismissPresentation = dismissPresentation,
		currentNode = node,
		currentNodeId = current.currentNodeId,
		isLoading = current.isLoading,
		exited = exited,
		presentingError = current.presentingError,
		acknowledgeError = acknowledgeError,
		analyticsStrings = current.analyticsStrings,
		analyticsSessionId = current.analyticsSessionId,
		report = report,
		eventContext = eventContext,
		logEvent = logEvent,
	}
end

return useWizardWalker