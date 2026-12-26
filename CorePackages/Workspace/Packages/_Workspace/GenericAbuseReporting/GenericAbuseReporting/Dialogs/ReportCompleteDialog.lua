local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useLocalizedStrings = require(GenericAbuseReporting.LocalizationKeys.useLocalizedStrings)
local MODAL_POSITION_OFFSET = require(GenericAbuseReporting.Common.MODAL_POSITION_OFFSET)
local getModalPlacement = require(GenericAbuseReporting.Common.getModalPlacement)
local FFlagAbuseReportCenteredDialogs = require(GenericAbuseReporting.Flags.FFlagAbuseReportCenteredDialogs)

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector

local function ReportCompleteDialog(props)
	local v = props.localizationKeys and useLocalization(props.localizationKeys) or useLocalizedStrings()
	local layerCollector = useLayerCollector()
	local absoluteSize = layerCollector.absoluteSize

	local modalPlacement
	if FFlagAbuseReportCenteredDialogs then
		modalPlacement = getModalPlacement(layerCollector.insets.top, props.isCentered)
	end

	return React.createElement(InteractiveAlert, {
		screenSize = Vector2.new(absoluteSize.X, absoluteSize.Y - layerCollector.insets.top),
		title = v.completeTitle,
		bodyText = v.completeDescription,
		anchorPoint = if FFlagAbuseReportCenteredDialogs then modalPlacement.anchorPoint else Vector2.new(0.5, 0),
		position = if FFlagAbuseReportCenteredDialogs
			then modalPlacement.position
			else UDim2.new(0.5, 0, 0, layerCollector.insets.top + MODAL_POSITION_OFFSET),
		buttonStackInfo = props.buttonStackInfo or {
			buttons = {
				{
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = props.onDismiss,
						text = v.completeClose,
					},
				},
			},
		},
		middleContent = props.middleContent,
	})
end

return ReportCompleteDialog