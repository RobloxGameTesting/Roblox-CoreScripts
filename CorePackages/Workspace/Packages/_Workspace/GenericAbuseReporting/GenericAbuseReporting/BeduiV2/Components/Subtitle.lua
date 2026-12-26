local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local getIconRichText = Foundation.Utility.getIconRichText
local IconName = Foundation.Enums.IconName
local Text = Foundation.Text

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local useArTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation).useArTranslation

local function Subtitle(props)
	local translateIntoString = useArTranslation().translateIntoString

	local result = React.useMemo(function()
		if props.subtitle and props.subtitle.leading then
			local entry = IconName[props.subtitle.leading]
			if entry then
				return getIconRichText(entry)
			end
		end
		return ""
	end, { props.subtitle })

	if not props.subtitle then
		return nil
	end

	return React.createElement(Text, {
		Text = `{result} {translateIntoString(props.subtitle.text)}`,
		RichText = true,
		tag = "auto-xy text-body-medium content-default",
		LayoutOrder = props.layoutOrder,
	})
end

return React.memo(Subtitle)