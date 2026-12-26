local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Dash = require(parent.Dash)
local LuauPolyfill = require(parent.LuauPolyfill)
local Promise = require(parent.Promise)
local React = require(parent.React)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local AbuseReportAnalyticsContext = require(GenericAbuseReporting.BeduiV2.Analytics.AbuseReportAnalyticsContext)
local AbuseSheetFlowTypes = require(script.Parent.AbuseSheetFlowTypes)
local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)
local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)
local ContentNode = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.ContentNode)
local getInitialState = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.reducer).getInitialState
local reducer = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.reducer)
local resolveArConfig = require(GenericAbuseReporting.BeduiV2.Utils.Resolver.configResolvers).resolveArConfig
local resolveStartNode = require(GenericAbuseReporting.BeduiV2.Utils.Resolver.resolveStartNode).resolveStartNode
local sendReport = require(GenericAbuseReporting.BeduiV2.Api.sendReport)
local useOpenLink = require(GenericAbuseReporting.BeduiV2.Hooks.useOpenLink)

local getNewRunId = reducer.getNewRunId
local reducer2 = reducer.reducer
local selectStore = reducer.selectStore
local sendAnalyticsEvent = analyticsService.sendAnalyticsEvent
local TelemetryEventType = analyticsService.TelemetryEventType
local LinkOpenedSource = analyticsService.LinkOpenedSource
local SubmitSource = analyticsService.SubmitSource
local formatErrorDetailForAnalytics = analyticsService.formatErrorDetailForAnalytics
local FFlagAbuseReportSubmissionTargetV4 = require(parent.SharedFlags).FFlagAbuseReportSubmissionTargetV4
local FFlagAbuseReportImproveErrorEvents = require(GenericAbuseReporting.Flags.FFlagAbuseReportImproveErrorEvents)

local function getSubmissionTargetTelemetry(target)
	if type(target) ~= "table" then
		return {}
	elseif target.type == "default" then
		return { target_type = "default" }
	end
	local v

	if target.type == "clientAction" then
		v = {
			target_type = "clientAction",
			client_action_name = if type(target.name) == "string" then target.name else nil,
		}
	else
		v = {}
	end

	return v
end

local function useAbuseSheetAnalytics(data, abuse_vector, target_id: string?, config_name: string?)
	local callback = React.useCallback(
		function(p)
			local unixTimestampMillis = DateTime.now().UnixTimestampMillis
			local total_duration = if data.openTime then unixTimestampMillis - data.openTime else 0
			local mapped = Dash.map(data.stack, function(p)
				return p.nodeId
			end)
			local v = {
				run_id = data.runId,
				user_id = data.userId,
				abuse_vector = abuse_vector,
				target_id = target_id,
				total_duration = total_duration,
				path = mapped,
				config_name = config_name,
			}

			sendAnalyticsEvent(v, p)
		end,
		{
			data.stack,
			data.openTime,
			data.runId,
			abuse_vector,
			target_id,
			config_name,
		}
	)
	return callback
end

local function useAbuseSheetFlow(props, data)
	local startNode = React.useMemo(function()
		return if props then resolveStartNode(props) else "root"
	end, { props })
	local data2, fn = React.useReducer(reducer2, nil, function()
		return getInitialState(getNewRunId(), DateTime.now().UnixTimestampMillis, startNode)
	end)
	local openLink = useOpenLink()

	local roactService = useRoactService(RoactNetworking)

	local abuseSheetAnalytics = useAbuseSheetAnalytics(
		data2,
		data.abuseVector,
		data.analyticsTargetId,
		if props then props.name else nil
	)

	local store = React.useMemo(function()
		return selectStore(data2)
	end, { data2 })

	local arConfig = React.useMemo(
		function()
			if not props then
				return nil
			end
			return resolveArConfig(props, {
				attribute = props.attributes,
				resources = props.resources or {},
				store = store,
			})
		end,
		{
			props,
			store,
		}
	)

	local ref = React.useRef(true)
	local ref2 = React.useRef(false)

	local isOnFirstAction = data.attemptTrigger == "onFirstAction"

	local ref3 = React.useRef("none")
	local ref4 = React.useRef(abuseSheetAnalytics)
	ref4.current = abuseSheetAnalytics

	local ref5 = React.useRef(data2.submissionState)
	ref5.current = data2.submissionState

	local function setPendingInlineAlert(inlineAlert) -- 7 equivalent calls inferred from this helper
		if data.inlineAlertController then
			data.inlineAlertController.setInlineAlert(inlineAlert)
		end
	end

	React.useEffect(function()
		return function()
			if ref3.current ~= "started" then
				return
			end

			ref3.current = "completed"
			ref4.current(
				if ref5.current == "completed" then { sub_event_type = TelemetryEventType.ReportCompleted } else {
					sub_event_type = TelemetryEventType.ReportAbandoned,
				}
			)
		end
	end, {})

	React.useEffect(function()
		if data.open and not ref.current then
			local newRunId = getNewRunId()
			local unixTimestampMillis = DateTime.now().UnixTimestampMillis
			fn({
				type = "reset",
				payload = { runId = newRunId, initialEnterTime = unixTimestampMillis, startNodeId = startNode },
			})
			setPendingInlineAlert(nil) -- inferred equivalent call

			ref2.current = false
		end

		ref.current = false

		if data.open and not isOnFirstAction then
			abuseSheetAnalytics({ sub_event_type = TelemetryEventType.ReportStarted })
			ref3.current = "started"
		end
	end, { data.open })

	React.useLayoutEffect(function()
		if not props then
			return
		end
		if #data2.stack > 1 then
			return
		end
		local entry = data2.stack[1]
		if entry and entry.nodeId == startNode then
			return
		end
		local unixTimestampMillis = DateTime.now().UnixTimestampMillis
		fn({
			type = "reset",
			payload = {
				runId = data2.runId,
				initialEnterTime = data2.openTime or unixTimestampMillis,
				startNodeId = startNode,
			},
		})
	end, { props, startNode })

	local last = Dash.last(data2.stack)
	local node = arConfig and arConfig.nodes and last and arConfig.nodes[last.nodeId]

	React.useEffect(function()
		if not data.open or ref2.current then
			return
		end
		if not props then
			return
		end

		if not last then
			abuseSheetAnalytics({
				sub_event_type = TelemetryEventType.Error,
				error_detail = { error_message = "No current page found in abuse sheet flow." },
			})
			ref2.current = true
		elseif not last.nodeId then
			abuseSheetAnalytics({
				sub_event_type = TelemetryEventType.Error,
				error_detail = { error_message = "Current page has no nodeId in abuse sheet flow." },
			})
			ref2.current = true
		elseif not arConfig or not arConfig.nodes then
			abuseSheetAnalytics({
				sub_event_type = TelemetryEventType.Error,
				error_detail = { error_message = "Abuse sheet flow config or nodes is nil." },
			})
			ref2.current = true
		elseif not node then
			abuseSheetAnalytics({
				sub_event_type = TelemetryEventType.Error,
				error_detail = if FFlagAbuseReportImproveErrorEvents
					then {
						error_message = "No config found for current nodeId",
						error_metadata = { node_id = last.nodeId },
					}
					else {
						error_message = `No config found for current nodeId: {last.nodeId}`,
					},
			})
			ref2.current = true
		end
	end, { data.open, props, arConfig, last, node, abuseSheetAnalytics })

	local function onExternalSubmit(submit_source)
		ref4.current({
			sub_event_type = TelemetryEventType.Submit,
			submit_detail = { submit_source = submit_source },
		})
		fn({ type = "completedSubmission" })
		ref5.current = "completed"
		ref4.current({
			sub_event_type = TelemetryEventType.SubmitSuccess,
			submit_detail = { submit_source = submit_source },
		})
	end

	local function notifyFinish()
		if data.onFinish then
			data.onFinish({ didSubmit = ref5.current == "completed" })
		end

		if ref3.current == "started" then
			ref3.current = "completed"
			ref4.current(
				if ref5.current == "completed" then { sub_event_type = TelemetryEventType.ReportCompleted } else {
					sub_event_type = TelemetryEventType.ReportAbandoned,
				}
			)
		end
	end

	local function handleClose() -- 3 equivalent calls inferred from this helper
		notifyFinish()
		data.onClose()
	end

	local function reset(inlineAlert)
		local newRunId = getNewRunId()
		local unixTimestampMillis = DateTime.now().UnixTimestampMillis
		fn({
			type = "reset",
			payload = {
				runId = newRunId,
				initialEnterTime = unixTimestampMillis,
				startNodeId = startNode,
			},
		})

		setPendingInlineAlert(inlineAlert) -- inferred equivalent call

		ref3.current = "none"
	end

	React.useEffect(function()
		if not arConfig or not node then
			return
		end

		if data2.navigationState ~= "gotoNext" and data2.navigationState ~= "gotoFailure" then
			return
		end

		local last = Dash.last(data2.stack)
		if not last or not last.nodeId then
			warn("Navigation triggered but current page or nodeId is invalid")
			return
		end

		local node2 = arConfig.nodes[last.nodeId]
		if not node2 then
			warn(`Navigation triggered but no config found for nodeId: {last.nodeId}`)
			return
		end

		local function handleNextSimple(nodeId)
			if not nodeId then
				warn("handleNextSimple called with nil next value")
				data.onClose()
				return
			end

			local unixTimestampMillis = DateTime.now().UnixTimestampMillis
			local inlineAlert = if type(nodeId) == "table" then nodeId.inlineAlert else nil

			if type(nodeId) == "string" then
				fn({
					type = "gotoNode",
					payload = {
						nodeId = nodeId,
						enterTime = unixTimestampMillis,
					},
				})

				setPendingInlineAlert(nil) -- inferred equivalent call
			elseif type(nodeId) == "table" and nodeId.type == "goto" then
				if nodeId.replace then
					fn({
						type = "replaceAndGotoNode",
						payload = {
							nodeId = nodeId.nodeId,
							enterTime = unixTimestampMillis,
						},
					})

					setPendingInlineAlert(inlineAlert) -- inferred equivalent call
				else
					fn({
						type = "gotoNode",
						payload = {
							nodeId = nodeId.nodeId,
							enterTime = unixTimestampMillis,
						},
					})

					setPendingInlineAlert(nil) -- inferred equivalent call
				end
			elseif type(nodeId) == "table" and nodeId.type == "link" then
				ref4.current({
					sub_event_type = TelemetryEventType.LinkOpened,
					link_detail = {
						href = nodeId.href,
						source = LinkOpenedSource.NextAction,
					},
				})
				openLink("", nodeId.href)
				handleClose() -- inferred equivalent call
			elseif type(nodeId) == "table" and nodeId.type == "close" then
				handleClose() -- inferred equivalent call
			elseif type(nodeId) == "table" and nodeId.type == "reset" then
				notifyFinish()
				reset(inlineAlert)
			else
				warn(`Unknown next type: {typeof(nodeId)}, value: {nodeId}`)
				handleClose() -- inferred equivalent call
			end
		end

		local submission = arConfig.submission
		local target = submission and submission.target

		local submissionTargetTelemetry =
			if FFlagAbuseReportSubmissionTargetV4 then getSubmissionTargetTelemetry(target) else {}
		local target_failure_reason

		local function onSubmitForm()
			if FFlagAbuseReportSubmissionTargetV4 then
				if type(target) == "table" and target.type == "default" then
					return sendReport(roactService, "abuse-reporting/v1/abuse-report", submission.data)
				end

				if type(target) == "table" and target.type == "clientAction" then
					local name = target.name
					local clientActionHandler = data.clientActionHandlers and data.clientActionHandlers[name]
					if clientActionHandler then
						return (clientActionHandler(submission))
					end
					target_failure_reason = "missing-client-action-handler"
					return Promise.reject(`Missing client action handler: {name}`)
				end

				target_failure_reason = "unsupported-submission-target"
				return Promise.reject("Unsupported submission target")
			end
			if data.onCustomSubmit then
				if data.abuseVector ~= AbuseVector.MomentsFeed then
					return (data.onCustomSubmit(submission))
				end

				local result = data.onCustomSubmit(submission)
				if result ~= nil then
					return result
				end
			end

			return sendReport(roactService, submission.endpoint, submission.data)
		end

		local nodeId = if data2.navigationState == "gotoFailure" then node2.nextOnFailure else node.next
		if not nodeId then
			warn("Navigation target is nil, closing")
			data.onClose()
		elseif type(nodeId) == "table" and nodeId.type == "submitForm" then
			local unixTimestampMillis = DateTime.now().UnixTimestampMillis
			abuseSheetAnalytics({
				sub_event_type = TelemetryEventType.Submit,
				submit_detail = {
					submit_source = SubmitSource.Flow,
					target_type = submissionTargetTelemetry.target_type,
					client_action_name = submissionTargetTelemetry.client_action_name,
				},
			})

			fn({ type = "startedSubmission" })

			local v = if FFlagAbuseReportSubmissionTargetV4
				then Promise.try(function()
					local result = onSubmitForm()
					return result
				end)
				else onSubmitForm()

			v:andThen(function(p)
				fn({ type = "completedSubmission" })
				abuseSheetAnalytics({
					sub_event_type = TelemetryEventType.SubmitSuccess,
					submit_detail = {
						report_id = p.responseBody and p.responseBody.reportId,
						submit_api_duration = DateTime.now().UnixTimestampMillis - unixTimestampMillis,
						submit_source = SubmitSource.Flow,
						target_type = submissionTargetTelemetry.target_type,
						client_action_name = submissionTargetTelemetry.client_action_name,
					},
				})

				ref5.current = "completed"
				handleNextSimple(nodeId.onSuccess)
			end)
				:catch(function(err)
					fn({ type = "submissionFailed" })
					abuseSheetAnalytics({
						sub_event_type = TelemetryEventType.SubmitFail,
						submit_detail = {
							submit_api_duration = DateTime.now().UnixTimestampMillis - unixTimestampMillis,
							submit_source = SubmitSource.Flow,
							target_type = submissionTargetTelemetry.target_type,
							client_action_name = submissionTargetTelemetry.client_action_name,
							target_failure_reason = target_failure_reason,
						},
					})
					abuseSheetAnalytics({
						sub_event_type = TelemetryEventType.Error,
						error_detail = if FFlagAbuseReportImproveErrorEvents
							then formatErrorDetailForAnalytics("submitReport failed", err)
							else {
								error_message = "submitReport: " .. Dash.pretty(err, { depth = 10 }),
							},
					})
					ref5.current = "failed"
					if nodeId.onFailure then
						handleNextSimple(nodeId.onFailure)
					end
				end)
		else
			handleNextSimple(nodeId)
		end
	end, { data2.navigationState })

	local canGoBack = #data2.stack > 1 and data2.submissionState ~= "completed"
	local function goBack()
		if not arConfig or not node or not last then
			return
		end
		local unixTimestampMillis = DateTime.now().UnixTimestampMillis
		if canGoBack then
			fn({ type = "goBack" })
			setPendingInlineAlert(nil) -- inferred equivalent call
			abuseSheetAnalytics({
				sub_event_type = TelemetryEventType.NodeDone,
				node_done_detail = {
					node_id = last.nodeId,
					node_type = node.type,
					node_duration = unixTimestampMillis - last.enterTime,
					node_exit_reason = "back",
				},
			})
		end
	end

	local hasNext = node and node.next ~= nil
	local hasNextOnFailure = node and node.nextOnFailure ~= nil
	local function onNext(state)
		if not arConfig or not node or not last then
			return
		end

		if ref3.current == "none" then
			ref3.current = "started"
			ref4.current({ sub_event_type = TelemetryEventType.ReportStarted })
		end

		local unixTimestampMillis = DateTime.now().UnixTimestampMillis
		fn({
			type = "updateDataAndNavigateNext",
			payload = {
				store = if state and state.store then state.store else {},
				expectedFromNodeId = last.nodeId,
			},
		})
		abuseSheetAnalytics({
			sub_event_type = TelemetryEventType.NodeDone,
			node_done_detail = {
				node_id = last.nodeId,
				node_type = node.type,
				node_duration = unixTimestampMillis - last.enterTime,
				node_exit_reason = "next",
			},
		})
	end

	local function onFailure()
		if not arConfig or not node or not last then
			return
		end

		local unixTimestampMillis = DateTime.now().UnixTimestampMillis
		fn({
			type = "navigateFailure",
			payload = { expectedFromNodeId = last.nodeId },
		})
		abuseSheetAnalytics({
			sub_event_type = TelemetryEventType.NodeDone,
			node_done_detail = {
				node_id = last.nodeId,
				node_type = node.type,
				node_duration = unixTimestampMillis - last.enterTime,
				node_exit_reason = "failure",
			},
		})
	end

	local dismissInlineAlert = React.useCallback(function()
		setPendingInlineAlert(nil) -- inferred equivalent call
	end, {})

	local analytics = React.useMemo(function()
		return { sendEvent = abuseSheetAnalytics }
	end, { abuseSheetAnalytics })

	if not arConfig or not node or not last then
		return nil
	end
	return {
		config = arConfig,
		canGoBack = canGoBack,
		goBack = goBack,
		reset = reset,
		isSubmitting = data2.submissionState == "submitting",
		display = arConfig.display,
		onClose = handleClose,
		currentPageElement = React.createElement(ContentNode, {
			key = last.nodeId,
			node = node,
			onNext = if hasNext then onNext else nil,
			onFailure = if hasNextOnFailure then onFailure else nil,
			goBack = goBack,
			onExternalSubmit = onExternalSubmit,
			store = store,
			isSubmitting = data2.submissionState == "submitting",
		}),
		currentNodeId = last.nodeId,
		currentNodeType = node.type,
		navigationDirection = data2.lastNavigationDirection,
		analytics = analytics,
		pendingInlineAlert = if data.inlineAlertController then data.inlineAlertController.pendingInlineAlert else nil,

		dismissInlineAlert = dismissInlineAlert,
	}
end

return useAbuseSheetFlow