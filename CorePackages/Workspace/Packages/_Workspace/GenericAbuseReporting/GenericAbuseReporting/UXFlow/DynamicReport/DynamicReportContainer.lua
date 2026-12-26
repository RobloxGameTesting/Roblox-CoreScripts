local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)
local layerCollectorProvider = require(parent.UIBlox).Core.Layout.LayerCollector.LayerCollectorProvider

local AbuseReportAnalyticsProvider = require(GenericAbuseReporting.Bedui.Provider.AbuseReportAnalyticsProvider)
local AbuseReportBeduiProvider = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiProvider)
local AbuseReportFormDataProvider = require(GenericAbuseReporting.Bedui.Provider.AbuseReportFormDataProvider)
local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)
local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)
local DynamicReport = require(GenericAbuseReporting.UXFlow.DynamicReport.DynamicReport)
local DynamicReportV2Container = require(GenericAbuseReporting.UXFlow.DynamicReportV2.DynamicReportV2Container)

local SharedFlags = require(parent.SharedFlags)
local FFlagAddThumbnailSelectorReport = SharedFlags.FFlagAddThumbnailSelectorReport
local FFlagEnableMomentsCommentReporting = SharedFlags.FFlagEnableMomentsCommentReporting
local FFlagEnableGroupAnnouncementReporting = SharedFlags.FFlagEnableGroupAnnouncementReporting
local FFlagAbuseReportAttributes = SharedFlags.FFlagAbuseReportAttributes

local function DynamicReportV2Adapter(props)
	local targetId = props.targetId
	local result = React.useMemo(function()
		if targetId == nil then
			return nil
		end
		assert(type(targetId) == "string", "DynamicReportV2 requires a string targetId")
		return { targetId = targetId }
	end, { targetId })

	return React.createElement(DynamicReportV2Container, {
		abuseVector = props.abuseVector,
		attributes = if targetId ~= nil then result else props.attributes,
		analyticsTargetId = if targetId ~= nil then targetId else props.analyticsTargetId,
		onClose = props.onClose,
		onSubmit = props.onSubmit,
		onCustomSubmit = props.onCustomSubmit,
		clientActionHandlers = props.clientActionHandlers,
		custom = props.custom,
	})
end

local function DynamicReportContainer(props)
	if
		FFlagAbuseReportAttributes
		and props.targetId ~= nil
		and (props.attributes ~= nil or props.analyticsTargetId ~= nil)
	then
		error("targetId is mutually exclusive with attributes and analyticsTargetId")
	end

	if
		props.abuseVector == AbuseVector.UserProfile
		or props.abuseVector == AbuseVector.MomentsFeed
		or FFlagEnableMomentsCommentReporting and props.abuseVector == AbuseVector.MomentComment
		or props.abuseVector == AbuseVector.GameTile
		or FFlagEnableGroupAnnouncementReporting and props.abuseVector == AbuseVector.GroupAnnouncement
	then
		if FFlagAbuseReportAttributes then
			return React.createElement(DynamicReportV2Adapter, props)
		end
		local props2 = {
			abuseVector = props.abuseVector,
			targetId = props.targetId,
			onClose = props.onClose,
			onSubmit = props.onSubmit,
			onCustomSubmit = props.onCustomSubmit,
			clientActionHandlers = props.clientActionHandlers,
			custom = props.custom,
		}
		return React.createElement(DynamicReportV2Container, props2)
	end
	if FFlagAbuseReportAttributes then
		assert(props.targetId ~= nil, "attributes are only supported by the Dynamic Report V2 flow")
	end
	return React.createElement(layerCollectorProvider, {}, {
		AbuseReportBeduiProvider = React.createElement(AbuseReportBeduiProvider, {
			abuseVector = props.abuseVector,
		}, {
			AbuseReportFormDataProvider = React.createElement(AbuseReportFormDataProvider, {
				custom = if FFlagAddThumbnailSelectorReport then props.custom else nil,
			}, {
				AbuseReportAnalyticsProvider = React.createElement(
					AbuseReportAnalyticsProvider,
					{ abuseVector = props.abuseVector },
					{
						DynamicReport = React.createElement(DynamicReport, {
							abuseVector = props.abuseVector,
							targetId = props.targetId,
							onClose = props.onClose,
							onSubmit = props.onSubmit,
							custom = props.custom,
						}),
					}
				),
			}),
		}),
	})
end

return React.memo(DynamicReportContainer)