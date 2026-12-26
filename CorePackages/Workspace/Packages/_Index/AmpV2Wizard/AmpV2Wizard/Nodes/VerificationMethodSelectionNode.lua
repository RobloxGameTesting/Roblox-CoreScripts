local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Button = Foundation.Button
local InputLabel = Foundation.InputLabel
local ScrollView = Foundation.ScrollView
local OptionSelectorGroup = Foundation.OptionSelectorGroup
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local Types = require(AmpV2Wizard.Types)
local OdpAnalytics = require(AmpV2Wizard.OdpAnalytics)
local FullPageChrome = require(AmpV2Wizard.FullPageChrome)
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local icons = {
	FAE = "square-person",
	IDV = "rectangle-person-with-three-horizontal-lines",
	CCV = "credit-card",
}

local function VerificationMethodSelectionNode(props)
	local props2 = props.props
	local report = props.report
	local methods = props2.methods or {}
	local odpAnalytics = OdpAnalytics.useOdpAnalytics(props.ctx)

	local id = if methods[1] ~= nil then methods[1].id else nil
	local state, setState = React.useState(id)

	React.useEffect(function()
		odpAnalytics.verificationMethodSelectorShown(id)
	end, {})

	local onActivated = React.useCallback(function()
		if state ~= nil then
			odpAnalytics.verificationMethodContinue(state)
			report(state)
		end
	end, { state, report, odpAnalytics })

	local callback = React.useCallback(function()
		odpAnalytics.verificationMethodBack()
		report("Back")
	end, { report, odpAnalytics })

	local onValueChanged = React.useCallback(function(p: string?)
		if p ~= nil then
			odpAnalytics.verificationMethodSelected(p)
			setState(p)
		end
	end, { setState, odpAnalytics })

	local children = {}
	for layoutOrder, method in methods do
		children[method.id] = React.createElement(OptionSelectorGroup.Item, {
			value = method.id,
			label = method.label,
			description = method.description,
			icon = icons[method.id],
			LayoutOrder = layoutOrder,
		})
	end

	local body = React.createElement(
		View,
		{ tag = "col gap-xlarge size-full-0 auto-y" },
		{
			TitleAndBody = React.createElement(
				View,
				{ tag = "col gap-xsmall size-full-0 auto-y", LayoutOrder = 1 },
				{
					Title = React.createElement(Text, {
						testId = FFlagLuaAppAddTestIdsForArrow and "amp-v2-wizard-verification-method-title" or nil,
						Text = props2.title,
						tag = "size-full-0 auto-y text-heading-medium text-wrap text-align-x-left text-align-y-top content-emphasis",
						LayoutOrder = 1,
					}),
					Description = React.createElement(Text, {
						testId = FFlagLuaAppAddTestIdsForArrow and "amp-v2-wizard-verification-method-description"
							or nil,
						Text = props2.description,
						tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-left text-align-y-top content-default",
						LayoutOrder = 2,
					}),
				}
			),
			Options = React.createElement(
				View,
				{ tag = "col gap-small size-full-0 auto-y padding-x-xsmall", LayoutOrder = 2 },
				{
					OptionsLabel = React.createElement(InputLabel, {
						Text = props2.optionsLabel,
						LayoutOrder = 1,
					}),
					OptionList = React.createElement(OptionSelectorGroup.Root, {
						value = state,
						onValueChanged = onValueChanged,
						LayoutOrder = 2,
					}, {
						Items = React.createElement(
							View,
							{ tag = "col gap-medium size-full-0 auto-y" },
							children
						),
					}),
				}
			),
		}
	)

	local hasBack = props.transitions ~= nil and props.transitions.Back ~= nil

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
				{ tag = "col gap-none size-full-0 auto-y padding-x-xlarge padding-y-xlarge" },
				{ Body = body }
			),
		}),
		Footer = if state ~= nil
			then React.createElement(
				View,
				{ tag = "col gap-small size-full-0 auto-y padding-x-xlarge padding-bottom-large", LayoutOrder = 2 },
				{
					Continue = React.createElement(Button, {
						text = props2.continueLabel,
						onActivated = onActivated,
						variant = ButtonVariant.Emphasis,
						size = InputSize.Medium,
						width = UDim.new(1, 0),
						LayoutOrder = 1,
					}),
				}
			)
			else nil,
	})

	return React.createElement(FullPageChrome, {
		title = props2.headerTitle,
		onBack = if hasBack then callback else nil,
	}, { Content = content })
end

return VerificationMethodSelectionNode