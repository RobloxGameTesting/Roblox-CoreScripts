local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ButtonVariant = Foundation.Enums.ButtonVariant
local Coachmark = Foundation.Coachmark
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide

local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)
local useArTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation).useArTranslation

local function AbuseReportTooltip(props, ref)
	local translateIntoString = useArTranslation().translateIntoString

	local onActivated = React.useCallback(function()
		props.onClose()
	end, { props.onClose })

	return React.createElement(Coachmark, {
		title = translateIntoString(props.tooltipTitle),
		text = translateIntoString(props.tooltipText),
		isOpen = props.isOpen,
		align = PopoverAlign.End,
		side = PopoverSide.Bottom,
		onClose = props.onClose,
		actions = if props.buttonLabel
			then {
				{
					text = translateIntoString(props.buttonLabel),
					onActivated = onActivated,
					variant = ButtonVariant.Emphasis,
				},
			}
			else nil,

		LayoutOrder = props.layoutOrder,
		ref = ref,
	}, props.children)
end

return React.memo(React.forwardRef(AbuseReportTooltip))