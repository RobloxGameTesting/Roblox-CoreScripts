local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local AbuseReportAnalyticsContext = require(GenericAbuseReporting.BeduiV2.Analytics.AbuseReportAnalyticsContext)
local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)
local AbuseSheetFlowTypes = require(script.Parent.AbuseSheetFlowTypes)
local CommentNode = require(GenericAbuseReporting.BeduiV2.Components.Nodes.CommentNode)
local ConfirmationNode = require(GenericAbuseReporting.BeduiV2.Components.Nodes.ConfirmationNode)
local ListNodeV2 = require(GenericAbuseReporting.BeduiV2.Components.Nodes.ListNodeV2)
local ParagraphNode = require(GenericAbuseReporting.BeduiV2.Components.Nodes.ParagraphNode)
local ReviewNode = require(GenericAbuseReporting.BeduiV2.Components.Nodes.ReviewNode)
local TabListNode = require(GenericAbuseReporting.BeduiV2.Components.Nodes.TabListNode)

local TelemetryEventType = analyticsService.TelemetryEventType
local useAbuseReportAnalytics = AbuseReportAnalyticsContext.useAbuseReportAnalytics

local FFlagSupportSubmissionOnAllReportNodes = require(parent.SharedFlags).FFlagSupportSubmissionOnAllReportNodes
local FFlagAbuseReportInExpPlayerListV3 = require(parent.SharedFlags).FFlagAbuseReportInExpPlayerListV3
local FFlagAbuseReportImproveErrorEvents = require(GenericAbuseReporting.Flags.FFlagAbuseReportImproveErrorEvents)
local FFlagAbuseReportListTabsV6 = require(GenericAbuseReporting.Flags.FFlagAbuseReportListTabsV6)

local function ContentNode(props)
	local sendEvent = useAbuseReportAnalytics().sendEvent

	if props.node.type == "list" then
		local v = if props.store then props.store[props.node.storeAs] else nil
		local id = if type(v) == "table" then v.id else nil
		return React.createElement(
			ListNodeV2,
			Dash.join(props.node, {
				initialValue = id,
				isSubmitting = props.isSubmitting,
				onNext = function(_: string, arg)
					if props.onNext then
						props.onNext({
							store = if props.node.storeAs then { [props.node.storeAs] = arg } else {},
						})
					end
				end,
			})
		)
	end
	if FFlagAbuseReportListTabsV6 and props.node.type == "tabList" then
		local v = if props.store then props.store[props.node.storeAs] else nil
		local id = if type(v) == "table" then v.id else nil
		return React.createElement(
			TabListNode,
			Dash.join(props.node, {
				initialValue = id,
				isSubmitting = props.isSubmitting,
				onNext = function(_: string, arg)
					if props.onNext then
						props.onNext({
							store = if props.node.storeAs then { [props.node.storeAs] = arg } else {},
						})
					end
				end,
			})
		)
	end
	if props.node.type == "comment" then
		local initialValue = if props.store then props.store[props.node.storeAs] else nil
		return React.createElement(
			CommentNode,
			Dash.join(props.node, {
				initialValue = initialValue,
				isSubmitting = props.isSubmitting,
				onNext = function(state: string)
					if props.onNext then
						props.onNext({
							store = if props.node.storeAs then { [props.node.storeAs] = state } else {},
						})
					end
				end,
			})
		)
	elseif props.node.type == "confirmation" then
		return React.createElement(
			ConfirmationNode,
			Dash.join(props.node, {
				isSubmitting = if FFlagSupportSubmissionOnAllReportNodes then props.isSubmitting else nil,
				onNext = props.onNext and function()
					props.onNext({})
				end or nil,
			})
		)
	elseif props.node.type == "paragraph" then
		return React.createElement(
			ParagraphNode,
			Dash.join(props.node, {
				isSubmitting = if FFlagSupportSubmissionOnAllReportNodes then props.isSubmitting else nil,
				onNext = props.onNext and function()
					props.onNext({})
				end or nil,
			})
		)
	elseif props.node.type == "review" then
		return React.createElement(
			ReviewNode,
			Dash.join(props.node, {
				isSubmitting = if FFlagSupportSubmissionOnAllReportNodes then props.isSubmitting else nil,
				onNext = props.onNext and function()
					props.onNext({})
				end or nil,
			})
		)
	elseif props.node.type == "inExpChatSelection" then
		local InExpChatSelectionNode = require(GenericAbuseReporting.BeduiV2.Components.Nodes.InExpChatSelectionNode)
		local v = if props.store then props.store[props.node.storeAs] else nil
		local id = if type(v) == "table" then v.id else nil
		return React.createElement(
			InExpChatSelectionNode,
			Dash.join(props.node, {
				initialValue = id,
				isSubmitting = props.isSubmitting,
				goBack = props.goBack,
				onNext = function(_: string?, arg)
					if props.onNext then
						props.onNext({
							store = if props.node.storeAs then { [props.node.storeAs] = arg } else {},
						})
					end
				end,
			})
		)
	elseif props.node.type == "inExpConfirmation" then
		local InExpConfirmationNode = require(GenericAbuseReporting.BeduiV2.Components.Nodes.InExpConfirmationNode)
		return React.createElement(
			InExpConfirmationNode,
			Dash.join(props.node, {
				isSubmitting = props.isSubmitting,
				onNext = props.onNext and function(p)
					props.onNext({
						store = if props.node.storeAs
							then {
								[props.node.storeAs.didBlockUser] = p.didBlockUser,
								[props.node.storeAs.didMuteUser] = p.didMuteUser,
							}
							else {},
					})
				end or nil,
			})
		)
	elseif props.node.type == "inExpSceneSelection" then
		local InExpSceneSelectionNode = require(GenericAbuseReporting.BeduiV2.Components.Nodes.InExpSceneSelectionNode)
		return React.createElement(
			InExpSceneSelectionNode,
			Dash.join(props.node, {
				onNext = if props.onNext
					then function()
						props.onNext({})
					end
					else nil,

				onFailure = props.onFailure,
				goBack = props.goBack,
				onExternalSubmit = props.onExternalSubmit,
			})
		)
	end
	if FFlagAbuseReportInExpPlayerListV3 and props.node.type == "inExpUserSelection" then
		local InExpUserSelectionNode = require(GenericAbuseReporting.BeduiV2.Components.Nodes.InExpUserSelectionNode)
		local v = if props.store then props.store[props.node.storeAs] else nil
		local id = if type(v) == "table" then v.id else nil
		return React.createElement(
			InExpUserSelectionNode,
			Dash.join(props.node, {
				initialValue = id,
				isSubmitting = props.isSubmitting,
				onNext = if props.onNext
					then function(_: string?, p)
						if props.onNext then
							props.onNext({
								store = if props.node.storeAs then { [props.node.storeAs] = p } else {},
							})
						end
					end
					else nil,

				goBack = props.goBack,
			})
		)
	end
	sendEvent({
		sub_event_type = TelemetryEventType.Error,
		error_detail = if FFlagAbuseReportImproveErrorEvents
			then {
				error_message = "Unknown node type",
				error_metadata = { node_type = tostring(props.node.type) },
			}
			else { error_message = `Unknown node type: {props.node.type}` },
	})
	return React.createElement(React.Fragment)
end

return React.memo(ContentNode)