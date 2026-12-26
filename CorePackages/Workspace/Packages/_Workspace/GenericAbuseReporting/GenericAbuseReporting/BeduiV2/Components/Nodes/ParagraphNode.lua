local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local Eyebrow = require(GenericAbuseReporting.BeduiV2.Components.Eyebrow)
local Footer = require(GenericAbuseReporting.BeduiV2.Components.Footer)
local LayoutSlots = require(GenericAbuseReporting.BeduiV2.Components.LayoutSlots)
local TextWithTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.TextWithTranslation)
local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)
local useArTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation).useArTranslation

local useLayoutSlots = LayoutSlots.useLayoutSlots

local FFlagSupportSubmissionOnAllReportNodes = SharedFlags.FFlagSupportSubmissionOnAllReportNodes

local function ParagraphNode(props)
	local translateIntoString = useArTranslation().translateIntoString

	local layoutSlots = useLayoutSlots()
	local title = layoutSlots.Title
	local layout = layoutSlots.Layout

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
		Paragraph = React.createElement(TextWithTranslation, {
			input = props.paragraph,
			tag = "size-full-0 auto-y text-body-small",
			layoutOrder = 2,
		}),
		Footer = if props.footerItems
			then React.createElement(Footer, {
				footerItems = props.footerItems,
				additionalTag = "padding-top-medium",
				layoutOrder = 3,
			})
			else nil,
	}

	local actions
	if props.onNext then
		actions = React.createElement(Button, {
			text = translateIntoString(props.nextButtonText),
			variant = ButtonVariant.Emphasis,
			fillBehavior = Foundation.Enums.FillBehavior.Fill,
			isLoading = if FFlagSupportSubmissionOnAllReportNodes then props.isSubmitting else false,
			isDisabled = if FFlagSupportSubmissionOnAllReportNodes then props.isSubmitting else false,
			onActivated = props.onNext,
		})
	end

	return React.createElement(layout, {
		body = React.createElement(React.Fragment, nil, children),
		actions = actions,
	})
end

return React.memo(ParagraphNode)