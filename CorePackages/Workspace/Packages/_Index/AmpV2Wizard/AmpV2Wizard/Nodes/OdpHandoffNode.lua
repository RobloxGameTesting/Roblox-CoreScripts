local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Button = Foundation.Button
local ScrollView = Foundation.ScrollView
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local Types = require(AmpV2Wizard.Types)
local FullPageChrome = require(AmpV2Wizard.FullPageChrome)
local ODPTiltedCardsArt = require(AmpV2Wizard.ODPTiltedCardsArt)
local OdpAnalytics = require(AmpV2Wizard.OdpAnalytics)
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local function OdpHandoffNode(props)
	local props2 = props.props
	local report = props.report
	local transitions = props.transitions
	local odpAnalytics = OdpAnalytics.useOdpAnalytics(props.ctx)
	local ref = React.useRef(false)
	React.useEffect(function()
		if not ref.current then
			ref.current = true
			odpAnalytics.handoffShown()
		end
	end, { odpAnalytics })

	local onActivated = React.useCallback(function()
		odpAnalytics.handoffContinue()
		report("Continue")
	end, { report, odpAnalytics })

	local callback = React.useCallback(function()
		odpAnalytics.handoffBack()
		report("Back")
	end, { report, odpAnalytics })

	local hasBack = transitions ~= nil and transitions.Back ~= nil

	local callback2 = React.useCallback(function()
		report("Cancel")
	end, { report })

	local hasCancel = transitions ~= nil and transitions.Cancel ~= nil

	local content = React.createElement(View, { tag = "col size-full" }, {
		Body = React.createElement(ScrollView, {
			LayoutOrder = 1,
			flexItem = { FlexMode = Enum.UIFlexMode.Fill },
			Size = UDim2.fromScale(1, 0),
			scroll = {
				ScrollingDirection = Enum.ScrollingDirection.Y,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.fromScale(0, 1),
			},
		}, {
			Content = React.createElement(
				View,
				{ tag = "col gap-none size-full-0 auto-y" },
				{
					Hero = React.createElement(ODPTiltedCardsArt, { LayoutOrder = 1 }),
					Copy = React.createElement(
						View,
						{ tag = "col gap-xlarge size-full-0 auto-y padding-x-xlarge padding-y-xlarge", LayoutOrder = 2 },
						{
							Intro = React.createElement(
								View,
								{ tag = "col gap-none size-full-0 auto-y", LayoutOrder = 1 },
								{
									Title = React.createElement(Text, {
										testId = FFlagLuaAppAddTestIdsForArrow and "amp-v2-wizard-odp-handoff-title"
											or nil,
										Text = props2.title,
										tag = "size-full-0 auto-y text-heading-medium text-wrap text-align-x-left content-emphasis",
										LayoutOrder = 1,
									}),
									Description = if props2.description ~= nil and props2.description ~= ""
										then React.createElement(Text, {
											testId = FFlagLuaAppAddTestIdsForArrow
												and "amp-v2-wizard-odp-handoff-description"
												or nil,

											Text = props2.description,
											tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-left content-default",
											LayoutOrder = 2,
										})
										else nil,
								}
							),
						}
					),
				}
			),
		}),

		Footer = React.createElement(
			View,
			{ tag = "col gap-small size-full-0 auto-y padding-x-xlarge padding-bottom-large", LayoutOrder = 2 },
			{
				Continue = React.createElement(Button, {
					text = props2.continueLabel or "",
					onActivated = onActivated,
					variant = ButtonVariant.Emphasis,
					size = InputSize.Medium,
					width = UDim.new(1, 0),
					LayoutOrder = 1,
				}),
			}
		),
	})

	return React.createElement(FullPageChrome, {
		title = props2.headerTitle,
		onBack = if hasBack then callback else nil,
		onClose = if not hasBack and hasCancel then callback2 else nil,
	}, { Content = content })
end

return OdpHandoffNode