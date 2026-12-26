local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Empty = Foundation.Empty
local Sheet = Foundation.Sheet
local View = Foundation.View

local function DynamicReportV2Error()
	local localization = useLocalization({ errorText = "Feature.AbuseReportDialog.Label.GeneralError" })
	return React.createElement(React.Fragment, nil, {
		Content = React.createElement(Sheet.Content, {}, {
			Center = React.createElement(
				View,
				{ tag = "align-x-center align-y-center size-full" },
				{
					Empty = React.createElement(Empty, {
						icon = {
							name = "icons/status/oof_xlarge",
							size = "XLarge",
						},
						text = localization.errorText,
					}),
				}
			),
		}),
	})
end

return React.memo(DynamicReportV2Error)