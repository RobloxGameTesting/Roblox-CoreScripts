local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Text = Foundation.Text
local View = Foundation.View

local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)
local createTextWithLinks = require(GenericAbuseReporting.Bedui.Utils.createTextWithLinks)
local WebViewLink = require(GenericAbuseReporting.Bedui.Components.WebViewLink)

local function Paragraph(props)
	local textWithLinks = React.useMemo(function()
		return createTextWithLinks(props.component.paragraph.text, props.component.paragraph.links)
	end, { props.component.paragraph.text, props.component.paragraph.links })

	local children = React.useMemo(function()
		if not props.component.paragraph.links then
			return {}
		end

		local children = {}
		for _, link in props.component.paragraph.links do
			table.insert(
				children,
				React.createElement(WebViewLink, {
					component = {
						componentType = "link",
						isOptional = true,
						formDataKey = nil,
						link = link,
					},
				})
			)
		end

		return children
	end, { props.component })

	return React.createElement(View, {
		tag = "size-full-0 auto-y col",
		LayoutOrder = props.layoutOrder,
	}, {
		Text = React.createElement(Text, {
			Text = textWithLinks,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			tag = "auto-xy padding-bottom-small",
			LayoutOrder = 0,
		}),
		Links = React.createElement(
			View,
			{ tag = "size-full-0 auto-y col wraps", LayoutOrder = 1 },
			children
		),
	})
end

return React.memo(Paragraph)