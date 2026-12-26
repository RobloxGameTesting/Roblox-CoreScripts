local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useDefaultTags = Foundation.Hooks.useDefaultTags
local View = Foundation.View

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)
local TextWithTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.TextWithTranslation)
local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)

local LinkOpenedSource = analyticsService.LinkOpenedSource

local function Footer(props)
	local tag = useDefaultTags(props.additionalTag, "col gap-small size-full-0 auto-y")

	if not props.footerItems or #props.footerItems == 0 then
		return nil
	end

	local children = {}
	for layoutOrder, footerItem in ipairs(props.footerItems) do
		table.insert(
			children,
			React.createElement(TextWithTranslation, {
				input = footerItem.label,
				linkId = footerItem.id,
				linkSource = LinkOpenedSource.Footer,
				tag = "auto-xy text-body-small",
				layoutOrder = layoutOrder,
			})
		)
	end

	return React.createElement(View, {
		padding = props.padding,
		tag = tag,
		LayoutOrder = props.layoutOrder,
	}, children)
end

return React.memo(Footer)