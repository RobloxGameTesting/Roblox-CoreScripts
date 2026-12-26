local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local TextWithTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.TextWithTranslation)
local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)

local function Eyebrow(props)
	if not props.eyebrow then
		return nil
	end

	return React.createElement(TextWithTranslation, {
		input = props.eyebrow,
		tag = "size-full-0 auto-y text-label-large",
		LayoutOrder = props.layoutOrder,
	})
end

return React.memo(Eyebrow)