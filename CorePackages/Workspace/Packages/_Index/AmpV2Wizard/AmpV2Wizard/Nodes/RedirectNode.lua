local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local AppPage = require(parent.RobloxAppEnums).AppPage
local Types = require(AmpV2Wizard.Types)
local WizardSpinner = require(AmpV2Wizard.WizardSpinner)
local withAnalyticsSessionId = require(AmpV2Wizard.withAnalyticsSessionId)

local function RedirectNode(props)
	local report = props.report
	local props2 = props.props
	local analyticsSessionId = props.ctx.analyticsSessionId
	local navigation = useNavigation()

	React.useEffect(function()
		local url = props2.url
		if type(url) ~= "string" or url == "" then
			report("__invalidRedirect__")
			return
		end

		local onTerminalRedirect = props.ctx.onTerminalRedirect
		if
			onTerminalRedirect ~= nil
			and props.transitions ~= nil
			and props.transitions.Done ~= nil
			and props.transitions.Done.kind == "Exit"
		then
			onTerminalRedirect(withAnalyticsSessionId(url, analyticsSessionId), props2.title or "")

			report("Done")
			return
		end

		navigation.push(AppPage.GenericWebPage, {
			detail = withAnalyticsSessionId(url, analyticsSessionId),
			extraProps = {
				title = props2.title or "",
				onClose = function()
					report("Done")
				end,
			},
		})
	end, { props2, report })

	return React.createElement(WizardSpinner)
end

return RedirectNode