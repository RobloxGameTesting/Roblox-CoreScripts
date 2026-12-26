local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)
local useArTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation).useArTranslation

local Badge = Foundation.Badge
local BadgeVariant = Foundation.Enums.BadgeVariant

local function RecentlyLeftBadge(props)
	local translateIntoString = useArTranslation().translateIntoString

	return React.createElement(Badge, {
		text = translateIntoString(props.text),
		variant = BadgeVariant.Neutral,
		LayoutOrder = props.layoutOrder,
	})
end

return React.memo(RecentlyLeftBadge)