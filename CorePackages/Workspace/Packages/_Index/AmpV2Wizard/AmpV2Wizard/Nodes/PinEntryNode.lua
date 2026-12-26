local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text

local Types = require(AmpV2Wizard.Types)
local FullPageChrome = require(AmpV2Wizard.FullPageChrome)
local CodeInput = require(AmpV2Wizard.CodeInput)
local OdpAnalytics = require(AmpV2Wizard.OdpAnalytics)

local function PinEntryNode(props)
	local props2 = props.props
	local report = props.report
	local transitions = props.transitions
	local odpAnalytics = OdpAnalytics.useOdpAnalytics(props.ctx)

	local state, setState = React.useState("")
	local state2, setState2 = React.useState(false)

	local ref = React.useRef(false)
	local ref2 = React.useRef(nil)

	local ref3 = React.useRef(false)
	React.useEffect(function()
		if not ref3.current then
			ref3.current = true
			odpAnalytics.pinEntryShown()
		end
	end, { odpAnalytics })

	local ref4 = React.useRef(0)

	React.useEffect(function()
		setState("")
		setState2(false)
		ref.current = false
		ref4.current = 0
	end, { props2 })

	local ref5 = React.useRef(nil)
	React.useEffect(function()
		if ref5.current == props2 then
			return
		end
		ref5.current = props2
		if props2.error ~= nil and props2.error ~= "" then
			odpAnalytics.pinEntryIncorrect()
		end
	end, { props2, odpAnalytics })

	local onChanged = React.useCallback(function(p: string)
		if #p ~= ref4.current then
			ref4.current = #p
			odpAnalytics.pinEntryDigitsChanged(#p)
		end
		setState(p)
	end, { odpAnalytics })

	local onComplete = React.useCallback(function(pin: string)
		report("Success", { pin = pin })
	end, { report })

	local onActivated = React.useCallback(function()
		local current = ref2.current
		if current ~= nil then
			current.releaseFocus()
		end

		odpAnalytics.pinEntryForgotPin()
		report("ForgotPin")
	end, { report, odpAnalytics })

	local callback = React.useCallback(function()
		local current = ref2.current
		if current ~= nil then
			current.releaseFocus()
		end
		report("Back")
	end, { report })

	local callback2 = React.useCallback(function()
		local current = ref2.current
		if current ~= nil then
			current.releaseFocus()
		end
		report("Cancel")
	end, { report })

	local onActivated2 = React.useCallback(function()
		local current = not ref.current
		ref.current = current
		odpAnalytics.pinEntryRevealToggled(current)
		setState2(current)
	end, { odpAnalytics })

	local content = React.createElement(
		View,
		{ tag = "col gap-xlarge size-full-0 auto-y padding-y-xlarge" },
		{
			Copy = React.createElement(
				View,
				{ tag = "col gap-none size-full-0 auto-y padding-x-xlarge", LayoutOrder = 1 },
				{
					Title = React.createElement(Text, {
						Text = props2.title,
						tag = "size-full-0 auto-y text-heading-medium text-wrap text-align-x-left content-emphasis",
						LayoutOrder = 1,
					}),
					Description = React.createElement(Text, {
						Text = props2.description,
						tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-left content-default",
						LayoutOrder = 2,
					}),
					ForgotPin = React.createElement(Text, {
						Text = `<u>{props2.forgotPinLabel}</u>`,
						RichText = true,
						onActivated = onActivated,
						tag = "auto-xy text-body-large text-align-x-left content-default",
						LayoutOrder = 3,
					}),
				}
			),
			Field = React.createElement(
				View,
				{ tag = "col gap-none size-full-0 auto-y padding-x-xlarge", LayoutOrder = 2 },
				{
					Label = React.createElement(
						View,
						{
							tag = "row flex-between align-y-center gap-xsmall size-full-0 auto-y padding-bottom-small",
							LayoutOrder = 1,
						},
						{
							InputLabel = React.createElement(Text, {
								Text = props2.inputLabel,
								tag = "auto-xy text-title-medium text-align-x-left content-emphasis",
								LayoutOrder = 1,
							}),
							RevealToggle = React.createElement(Text, {
								Text = if state2 then props2.hidePinLabel else props2.showPinLabel,
								onActivated = onActivated2,
								tag = "auto-xy text-title-medium content-default",
								LayoutOrder = 2,
							}),
						}
					),
					Input = React.createElement(CodeInput, {
						value = state,
						onChanged = onChanged,
						length = 6,
						onComplete = onComplete,
						isMasked = not state2,
						controlRef = ref2,
						LayoutOrder = 2,
					}),
					Error = if props2.error ~= nil and props2.error ~= ""
						then React.createElement(Text, {
							Text = props2.error,
							tag = "size-full-0 auto-y padding-top-small text-body-small text-wrap text-align-x-left content-system-alert",
							LayoutOrder = 3,
						})
						else nil,
				}
			),
		}
	)

	return React.createElement(FullPageChrome, {
		title = props2.headerTitle,
		onBack = if transitions ~= nil and transitions.Back ~= nil then callback else nil,
		onClose =
			if transitions ~= nil and transitions.Back == nil and transitions.Cancel ~= nil then callback2 else nil,
	}, { Content = content })
end

return PinEntryNode