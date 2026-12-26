local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local Players = game:GetService("Players")

local ArgCheck = require(parent.ArgCheck)
local Cryo = require(parent.Cryo)
local Dash = require(parent.Dash)
local React = require(parent.React)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local Empty = Foundation.Empty
local FillBehavior = Foundation.Enums.FillBehavior
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton
local UIBlox = require(parent.UIBlox)
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useTokens = Foundation.Hooks.useTokens

local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)
local AbuseReportBeduiContextStatus = AbuseReportBeduiTypes.AbuseReportBeduiContextStatus
local AbuseCategory = require(GenericAbuseReporting.Enums.AbuseCategory)
local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)
local BeduiAnalytics = require(GenericAbuseReporting.Bedui.Utils.BeduiAnalytics)
local createReport = require(GenericAbuseReporting.Bedui.Utils.createReport)
local getReportBody = require(GenericAbuseReporting.Bedui.Utils.getReportBody)
local getReportTags = require(GenericAbuseReporting.Bedui.Utils.getReportTags)
local InnerContentConfigType = AbuseReportBeduiTypes.InnerContentConfigType
local sendAnalyticsEvent = BeduiAnalytics.sendAnalyticsEvent
local SingleStepContainer = require(GenericAbuseReporting.Bedui.SingleStepContainer)
local SingleStepInnerContentRenderer = require(GenericAbuseReporting.Bedui.SingleStepInnerContentRenderer)
local Stepper = require(GenericAbuseReporting.Common.Stepper)
local TelemetryEventType = BeduiAnalytics.TelemetryEventType
local submitReport = require(GenericAbuseReporting.Bedui.Utils.submitReport)
local submitReportV1 = require(GenericAbuseReporting.Bedui.Utils.submitReportV1)
local useAnalyticsContext = require(GenericAbuseReporting.Bedui.Provider.useAnalyticsContext)
local useBeduiData = require(GenericAbuseReporting.Bedui.Provider.useBeduiData)
local useFormData = require(GenericAbuseReporting.Bedui.Provider.useFormData)
local validateBeduiData = require(GenericAbuseReporting.Bedui.Provider.validateBeduiData)
local ValueToAbuseCategory = require(GenericAbuseReporting.Enums.ValueToAbuseCategory)

local SharedFlags = require(parent.SharedFlags)
local FFlagAddThumbnailSelectorReport = SharedFlags.FFlagAddThumbnailSelectorReport
local FFlagGenericAbuseReportingUnifyReportTags = require(GenericAbuseReporting.Flags.FFlagGenericAbuseReportingUnifyReportTags)

local function ReportFlowHandler(props)
	local tokens = useTokens()
	local formDataKeysWithError, setFormDataKeysWithError = React.useState({})
	local beduiData = useBeduiData()
	local formData = useFormData().formData
	local additionalReportTags = useFormData().additionalReportTags
	local roactService = useRoactService(RoactNetworking)

	local context = useAnalyticsContext()
	local isReportSubmitted = context.isReportSubmitted
	local setIsReportSubmitted = context.setIsReportSubmitted

	local layerCollector = useLayerCollector()
	local absoluteSize = layerCollector.absoluteSize
	local flag = absoluteSize.X < 540

	local result = React.useMemo(function()
		return beduiData == nil or beduiData.status == AbuseReportBeduiContextStatus.Loading
	end, { beduiData })

	local result2 = React.useMemo(function(): boolean
		if result or beduiData == nil then
			return true
		end
		local success, result2 = validateBeduiData(beduiData.beduiData)
		if not success then
			sendAnalyticsEvent({
				eventType = TelemetryEventType.Error,
				context = context,
				meta = {
					error = `ReportFlowHandler - Invalid Bedui data: {tostring(result2)}`,
				},
			})
			return true
		end
		return beduiData.status == AbuseReportBeduiContextStatus.Error
	end, { beduiData, result, validateBeduiData, sendAnalyticsEvent, context })

	local callback = React.useCallback(function(p): boolean
		if p == nil then
			return true
		end

		local flag = false
		if p.type == InnerContentConfigType.ConfigurableComponentList then
			for _, component in p.configurableComponentList.components do
				if not component.isOptional and formData[component.formDataKey] == nil then
					flag = true
					setFormDataKeysWithError(Cryo.List.join(formDataKeysWithError, { component.formDataKey }))
				end
			end
		end
		return not flag
	end, { formData, formDataKeysWithError })

	local callback2 = React.useCallback(
		function()
			local localPlayer = Players.LocalPlayer
			if localPlayer == nil then
				sendAnalyticsEvent({
					eventType = TelemetryEventType.Error,
					context = context,
					meta = { error = "ReportFlowHandler - LocalPlayer is nil" },
				})

				return
			end

			if props.abuseVector == AbuseVector.AdV2 then
				local reportBody = getReportBody({
					abuseVector = props.abuseVector,
					formData = formData,
					localPlayerUserId = localPlayer.UserId,
					targetIdStr = props.targetId,
					additionalReportTags = additionalReportTags,
				})
				submitReportV1(roactService, reportBody)
					:andThen(function(_)
						sendAnalyticsEvent({
							eventType = TelemetryEventType.Submitted,
							context = context,
						})
						if props.onSubmit then
							props.onSubmit()
						end
					end)
					:catch(function(err)
						local pretty = Dash.pretty(err, { depth = 10 })
						sendAnalyticsEvent({
							eventType = TelemetryEventType.Error,
							context = context,
							meta = {
								error = `ReportFlowHandler - Submitting v1 report: {pretty}`,
							},
						})
					end)
			elseif FFlagGenericAbuseReportingUnifyReportTags or FFlagAddThumbnailSelectorReport then
				local reportTags = getReportTags({
					formData = formData,
					localPlayerUserId = tostring(localPlayer.UserId),
					abuseVector = props.abuseVector,
					targetId = props.targetId,
					custom = props.custom,
					additionalReportTags = additionalReportTags,
				})

				submitReport(roactService, reportTags)
					:andThen(function(_)
						sendAnalyticsEvent({
							eventType = TelemetryEventType.Submitted,
							context = context,
						})
						if props.onSubmit then
							props.onSubmit()
						end
					end)
					:catch(function(err)
						local pretty = Dash.pretty(err, { depth = 10 })
						sendAnalyticsEvent({
							eventType = TelemetryEventType.Error,
							context = context,
							meta = {
								error = `ReportFlowHandler - Submitting report: {pretty}`,
							},
						})
					end)
			else
				local report = createReport({
					abuseCategory = ValueToAbuseCategory[formData.legacy_abuse_category]
						or formData.abuse_category
						or AbuseCategory.ABUSE_CATEGORY_INVALID,
					abuseVector = props.abuseVector,
					comment = formData.free_comment,
					submitterId = tostring(localPlayer.UserId),
					targetId = props.targetId,
					custom = props.custom,
				})
				submitReport(roactService, report)
					:andThen(function(_)
						sendAnalyticsEvent({
							eventType = TelemetryEventType.Submitted,
							context = context,
						})
					end)
					:catch(function(err)
						local pretty = Dash.pretty(err, { depth = 10 })
						sendAnalyticsEvent({
							eventType = TelemetryEventType.Error,
							context = context,
							meta = {
								error = `ReportFlowHandler - Submitting report: {pretty}`,
							},
						})
					end)
			end
		end,
		{
			formData,
			Players.LocalPlayer,
			props.abuseVector,
			props.targetId,
			sendAnalyticsEvent,
			context,
		}
	)

	local steps = React.useMemo(
		function()
			if result then
				return {}
			end
			if result2 or not beduiData.beduiData or not beduiData.beduiData.nodes then
				sendAnalyticsEvent({
					eventType = TelemetryEventType.Error,
					context = context,
					meta = { error = "ReportFlowHandler - Invalid Bedui data or no nodes found" },
				})

				return {}
			end

			local result3 = {}
			for _, node in beduiData.beduiData.nodes do
				local node2 = Dash.joinDeep({}, node)

				local innerContentConfig = node2.innerContentConfig
				local footerContentConfig = flag and node.footerContentConfig
				if footerContentConfig then
					innerContentConfig = {
						type = innerContentConfig.type,
						configurableComponentList = {
							components = Cryo.List.join(
								innerContentConfig.configurableComponentList.components,
								node2.footerContentConfig.configurableComponentList.components
							),
						},
					}
				end

				if result3[node2.stepId] ~= nil then
					sendAnalyticsEvent({
						eventType = TelemetryEventType.Error,
						context = context,
						meta = {
							error = `ReportFlowHandler - Duplicate stepId found: {tostring(node2.stepId)}`,
						},
					})
					return {}
				end

				result3[node2.stepId] = {
					stepId = node2.stepId,
					predefinedNextStepId = node2.actionInfo.predefinedNextStepId,
					content = React.createElement(SingleStepContainer, {
						node = node2,
						contentConfig = innerContentConfig,
						formDataKeysWithError = formDataKeysWithError,
					}),
					footer = if node2.footerContentConfig and not footerContentConfig
						then React.createElement(SingleStepInnerContentRenderer, {
							contentConfig = node2.footerContentConfig,
							formDataKeysWithError = formDataKeysWithError,
						})
						else nil,

					labels = { continueButton = node2.actionInfo.actionLabel },
					onStepCancel = nil,
					onStepContinue = function()
						ArgCheck.assert(isReportSubmitted == false, "Report should only be able to be submitted once")
						if isReportSubmitted then
							sendAnalyticsEvent({
								eventType = TelemetryEventType.Error,
								context = context,
								meta = {
									error = `ReportFlowHandler - Report already submitted for stepId: {tostring(node2.stepId)}`,
								},
							})
						end
						if node2.actionInfo.shouldSubmit and not isReportSubmitted then
							callback2()
							setIsReportSubmitted(true)
						end
					end,
					validateState = function()
						return callback(innerContentConfig)
					end,
					stepStyle = {
						continueButton = {
							variant =
								if node2.actionInfo.shouldSubmit then ButtonVariant.Emphasis else ButtonVariant.Standard,
							fillBehavior = if flag then FillBehavior.Fill else FillBehavior.Fit,
						},
						buttonXAlignment = "align-x-right",
					},
				}
			end
			return result3
		end,
		{
			result,
			result2,
			beduiData,
			formDataKeysWithError,
			flag,
			callback2,
			callback,
			isReportSubmitted,
			sendAnalyticsEvent,
			context,
		}
	)

	if result then
		return (React.createElement(Skeleton, {
			radius = Radius.Medium,
			Size = UDim2.new(1, 0, 0, tokens.Size.Size_2500),
		}))
	end
	if result2 or not next(steps) then return (React.createElement(Empty, {})) end
	if next(steps) and beduiData.beduiData then
		return (React.createElement(Stepper, {
			currentStep = beduiData.beduiData.rootStepId,
			steps = steps,
		}))
	end
	return nil
end

return React.memo(ReportFlowHandler)