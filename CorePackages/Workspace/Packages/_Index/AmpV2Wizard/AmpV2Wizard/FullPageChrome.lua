local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Divider = Foundation.Divider
local HeaderBar = Foundation.HeaderBar
local IconName = Foundation.Enums.IconName

local FFlagAmpV2WizardFullPageHeaderAlign = require(AmpV2Wizard.FFlagAmpV2WizardFullPageHeaderAlign)
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local function FullPageChrome(props)
	local onBack = props.onBack
	local onClose = props.onClose
	local title = props.title

	local element = React.createElement(HeaderBar.Root, { LayoutOrder = 1 }, {
		Leading = if onBack ~= nil or title ~= nil and title ~= ""
			then React.createElement(HeaderBar.Leading, nil, {
				Actions = if onBack ~= nil
					then React.createElement(HeaderBar.Actions, {
						actions = {
							{
								id = "back",
								icon = IconName.ChevronLargeLeft,
								onActivated = onBack,
							},
						},
					})
					else nil,

				Title = if title ~= nil and title ~= ""
					then React.createElement(Text, {
						testId = FFlagLuaAppAddTestIdsForArrow and "amp-v2-wizard-full-page-header-title" or nil,
						Text = title,
						tag = "auto-xy text-heading-medium content-emphasis",
						LayoutOrder = 2,
					})
					else nil,
			})
			else nil,

		Trailing = if onClose ~= nil
			then React.createElement(HeaderBar.Trailing, nil, {
				Actions = React.createElement(HeaderBar.Actions, {
					actions = {
						{
							id = "close",
							icon = IconName.X,
							onActivated = onClose,
						},
					},
				}),
			})
			else nil,
	})

	if FFlagAmpV2WizardFullPageHeaderAlign then
		return React.createElement(
			View,
			{ tag = "col align-x-center size-full bg-surface-0", testId = "amp-v2-wizard-full-page" },
			{
				Column = React.createElement(View, {
					tag = "col fill size-full-0",
					testId = "amp-v2-wizard-full-page-column",
					sizeConstraint = { MaxSize = Vector2.new(480, math.huge) },
				}, {
					Header = React.createElement(
						View,
						{
							tag = "size-full-0 auto-y padding-x-small",
							LayoutOrder = 1,
							testId = "amp-v2-wizard-full-page-header",
						},
						{ Bar = element }
					),
					Content = React.createElement(
						View,
						{ tag = "col fill size-full-0", LayoutOrder = 2, testId = "amp-v2-wizard-full-page-content" },
						props.children
					),
				}),
			}
		)
	end

	return React.createElement(
		View,
		{ tag = "col align-x-center size-full bg-surface-0", testId = "amp-v2-wizard-full-page" },
		{
			Header = element,
			HeaderDivider = React.createElement(Divider, { LayoutOrder = 2 }),
			Content = React.createElement(View, {
				tag = "col fill size-full-0",
				LayoutOrder = 3,
				sizeConstraint = { MaxSize = Vector2.new(480, math.huge) },
			}, props.children),
		}
	)
end

return FullPageChrome