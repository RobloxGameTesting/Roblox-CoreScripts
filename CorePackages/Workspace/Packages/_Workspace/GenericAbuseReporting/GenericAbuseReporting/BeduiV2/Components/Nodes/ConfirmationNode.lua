local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local SharedFlags = require(parent.SharedFlags)
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local Toggle = Foundation.Toggle
local View = Foundation.View

local AbuseReportAnalyticsContext = require(GenericAbuseReporting.BeduiV2.Analytics.AbuseReportAnalyticsContext)
local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)
local Eyebrow = require(GenericAbuseReporting.BeduiV2.Components.Eyebrow)
local Footer = require(GenericAbuseReporting.BeduiV2.Components.Footer)
local LayoutSlots = require(GenericAbuseReporting.BeduiV2.Components.LayoutSlots)
local TextWithTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.TextWithTranslation)
local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)
local useArTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation).useArTranslation
local useOpenLink = require(GenericAbuseReporting.BeduiV2.Hooks.useOpenLink)
local userBlock = require(GenericAbuseReporting.BeduiV2.Api.userBlock)

local blockUser = userBlock.blockUser
local formatErrorDetailForAnalytics = analyticsService.formatErrorDetailForAnalytics
local isBlockedUser = userBlock.isBlockedUser
local TelemetryEventType = analyticsService.TelemetryEventType
local unblockUser = userBlock.unblockUser
local useAbuseReportAnalytics = AbuseReportAnalyticsContext.useAbuseReportAnalytics
local useLayoutSlots = LayoutSlots.useLayoutSlots

local FFlagAbuseReportImproveErrorEvents = require(GenericAbuseReporting.Flags.FFlagAbuseReportImproveErrorEvents)
local FFlagAbuseReportOptimisticBlockToggle = require(GenericAbuseReporting.Flags.FFlagAbuseReportOptimisticBlockToggle)
local FFlagSupportSubmissionOnAllReportNodes = SharedFlags.FFlagSupportSubmissionOnAllReportNodes

local function useBlockToggle(blockToggle)
	local blockToggleState, setBlockToggleState = React.useState(blockToggle and "Loading" or "Hidden")
	local isBlocked, setIsBlocked = React.useState(false)
	local state
	local setState
	if FFlagAbuseReportOptimisticBlockToggle then
		state, setState = React.useState(false)
	end
	local sendEvent = useAbuseReportAnalytics().sendEvent
	local roactService = useRoactService(RoactNetworking)

	React.useEffect(function()
		if blockToggle and blockToggle.userId then
			isBlockedUser(roactService, blockToggle.userId)
				:andThen(function(p)
					local responseBody = p.responseBody
					setBlockToggleState(responseBody and "Hidden" or "Visible")
				end)
				:catch(function(err)
					setBlockToggleState("Hidden")
					sendEvent({
						sub_event_type = TelemetryEventType.Error,
						error_detail = if FFlagAbuseReportImproveErrorEvents
							then formatErrorDetailForAnalytics("isBlockedUser failed", err, {
								includeResponseBody = true,
							})
							else {
								error_message = "isBlockedUser: " .. Dash.pretty(err, { depth = 10 }),
							},
					})
				end)
			sendEvent({ sub_event_type = TelemetryEventType.IsUserBlockAvailable })
		else
			setBlockToggleState("Hidden")
		end
	end, { blockToggle and blockToggle.userId, sendEvent, roactService })

	local handleBlockToggleChange = React.useCallback(
		function()
			if blockToggle == nil or blockToggle.userId == nil then
				return
			end

			if FFlagAbuseReportOptimisticBlockToggle then
				if state then
					return
				end

				if setState then
					setState(true)
				end
				setIsBlocked(not isBlocked)
			end

			local result

			if isBlocked then
				result = unblockUser(roactService, blockToggle.userId)
					:andThen(function()
						setIsBlocked(false)
					end)
					:catch(function(err)
						if FFlagAbuseReportOptimisticBlockToggle then
							setIsBlocked(true)
						end
						setBlockToggleState("Error")
						sendEvent({
							sub_event_type = TelemetryEventType.Error,
							error_detail = if FFlagAbuseReportImproveErrorEvents
								then formatErrorDetailForAnalytics("unblockUser failed", err, {
									includeResponseBody = true,
								})
								else {
									error_message = "unblockUser: " .. Dash.pretty(err, {
										depth = 10,
									}),
								},
						})
					end)
				sendEvent({ sub_event_type = TelemetryEventType.DidUnblockUser })
			else
				result = blockUser(roactService, blockToggle.userId)
					:andThen(function()
						if not FFlagAbuseReportOptimisticBlockToggle then
							sendEvent({ sub_event_type = TelemetryEventType.DidBlockUser })
						end
						setIsBlocked(true)
					end)
					:catch(function(err)
						if FFlagAbuseReportOptimisticBlockToggle then
							setIsBlocked(false)
						end
						setBlockToggleState("Error")
						sendEvent({
							sub_event_type = TelemetryEventType.Error,
							error_detail = if FFlagAbuseReportImproveErrorEvents
								then formatErrorDetailForAnalytics("blockUser failed", err, {
									includeResponseBody = true,
								})
								else {
									error_message = "blockUser: " .. Dash.pretty(err, { depth = 10 }),
								},
						})
					end)
				if FFlagAbuseReportOptimisticBlockToggle then
					sendEvent({ sub_event_type = TelemetryEventType.DidBlockUser })
				end
			end
			if FFlagAbuseReportOptimisticBlockToggle then
				result:finally(function()
					if setState then
						setState(false)
					end
				end)
			end
		end,
		{ sendEvent, roactService, blockToggle and blockToggle.userId, isBlocked, state }
	)

	return {
		blockToggleState = blockToggleState,
		handleBlockToggleChange = handleBlockToggleChange,
		isBlocked = isBlocked,
		isBlockRequestInFlight = state,
	}
end

local function ConfirmationNode(props)
	local translateIntoString = useArTranslation().translateIntoString
	local openLink = useOpenLink()
	local sendEvent = useAbuseReportAnalytics().sendEvent

	local blockToggle = props.blockToggle
	local blockToggle2 = useBlockToggle(blockToggle)
	local blockToggleState = blockToggle2.blockToggleState
	local handleBlockToggleChange = blockToggle2.handleBlockToggleChange
	local isBlocked = blockToggle2.isBlocked
	local isBlockRequestInFlight = blockToggle2.isBlockRequestInFlight

	local layoutSlots = useLayoutSlots()
	local title = layoutSlots.Title
	local layout = layoutSlots.Layout

	React.useEffect(function()
		if props.helpline and props.helpline.href then
			sendEvent({ sub_event_type = TelemetryEventType.HelplineShown })
		end
	end, { props.helpline and props.helpline.href, sendEvent })

	local onActivated = React.useCallback(function()
		if props.onNext then
			props.onNext()
		end
	end, { props.onNext })

	local onActivated2 = React.useCallback(
		function()
			if props.helpline and props.helpline.href then
				openLink(translateIntoString(props.helpline.heading or ""), props.helpline.href)
				sendEvent({ sub_event_type = TelemetryEventType.HelplineOpened })
			end
		end,
		{
			props.helpline and props.helpline.href,
			openLink,
			translateIntoString,
			props.helpline and props.helpline.heading,
			sendEvent,
		}
	)

	local children = {
		Eyebrow = React.createElement(Eyebrow, {
			eyebrow = props.eyebrow,
			layoutOrder = 0,
		}),
		Title = React.createElement(title, {
			input = props.title,
			subtitle = props.subtitle,
			layoutOrder = 1,
		}),
		Message = React.createElement(TextWithTranslation, {
			input = props.message,
			tag = "size-full-0 auto-y text-body-small",
			layoutOrder = 2,
		}),
		ToggleContainer = if props.blockToggle and blockToggleState == "Visible"
			then React.createElement(View, {
				onActivated = handleBlockToggleChange,
				tag = "col gap-xsmall size-full-0 auto-y padding-large radius-medium bg-action-standard",
				LayoutOrder = 3,
				testId = "ConfirmationNode.BlockToggleContainer",
			}, {
				TextContainer = React.createElement(
					View,
					{ tag = "row flex-x-between gap-small size-full-0 auto-y", LayoutOrder = 1 },
					{
						Label = React.createElement(TextWithTranslation, {
							input = props.blockToggle.label or "",
							tag = "auto-xy text-title-large content-emphasis",
							layoutOrder = 1,
						}),
						Toggle = React.createElement(Toggle, {
							isChecked = isBlocked,
							isDisabled = isBlockRequestInFlight,
							onActivated = handleBlockToggleChange,
							label = "",
							Selectable = false,
							LayoutOrder = 2,
							testId = "ConfirmationNode.BlockToggle",
						}),
					}
				),
				Description = if props.blockToggle.description
					then React.createElement(TextWithTranslation, {
						input = props.blockToggle.description or "",
						tag = "auto-xy text-body-small text-wrap",
						layoutOrder = 2,
					})
					else nil,
			})
			else nil,

		Error = if blockToggleState == "Error" and props.blockToggle
			then React.createElement(TextWithTranslation, {
				input = props.blockToggle.errorLabel or "",
				tag = "align-x-left size-full-0 auto-y padding-bottom-medium text-body-small content-system-alert",
				layoutOrder = 3,
			})
			else nil,

		InformationContainer = if props.helpline and props.helpline.heading and blockToggleState ~= "Loading"
			then React.createElement(
				View,
				{ tag = "col gap-medium size-full-0 auto-y", LayoutOrder = 4 },
				{
					InformationHeader = React.createElement(TextWithTranslation, {
						input = props.helpline.heading,
						tag = "auto-xy text-title-small content-emphasis",
						layoutOrder = 1,
					}),
					ViewInformationButton = if props.helpline and props.helpline.href
						then React.createElement(Button, {
							text = translateIntoString(props.helpline.buttonText),
							icon = "icons/navigation/externallink",
							variant = ButtonVariant.Standard,
							width = UDim.new(1, 0),
							onActivated = onActivated2,
							LayoutOrder = 2,
						})
						else nil,
				}
			)
			else nil,

		Footer = if props.footerItems
			then React.createElement(Footer, {
				footerItems = props.footerItems,
				additionalTag = "padding-top-medium",
				layoutOrder = 5,
			})
			else nil,
	}

	local actions
	if props.onNext then
		actions = React.createElement(Button, {
			text = translateIntoString(props.nextButtonText),
			variant = ButtonVariant.Emphasis,
			fillBehavior = FillBehavior.Fill,
			isLoading = if FFlagSupportSubmissionOnAllReportNodes then props.isSubmitting else false,
			isDisabled = if FFlagSupportSubmissionOnAllReportNodes then props.isSubmitting else false,
			onActivated = onActivated,
		})
	end

	return React.createElement(layout, {
		body = React.createElement(React.Fragment, nil, children),
		actions = actions,
	})
end

return React.memo(ConfirmationNode)