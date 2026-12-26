local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Button = Foundation.Button
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant

local function validateSteps(steps): (string, boolean)
	if not steps or type(steps) ~= "table" then
		return "Steps must not be nil and be a table", false
	end
	for stepId, step in pairs(steps) do
		if stepId ~= step.stepId then
			return `Step id mismatch: key {stepId} does not match step.stepId {step.stepId}`, false
		end
	end
	return "", true
end

local function Stepper(props)
	local state, setState = React.useState(props.currentStep)
	local state2, setState2 = React.useState({ props.currentStep })

	local callback = React.useCallback(function(message)
		if props.onErrorCallback then
			props.onErrorCallback(message)
		else
			warn(message)
		end
	end, { props.onErrorCallback })

	React.useEffect(function()
		local v, v2 = validateSteps(props.steps)
		if not v2 then
			callback(v)
		end
	end, { props.steps, props.onErrorCallback, callback })

	local step = React.useMemo(function()
		return props.steps and props.steps[state]
	end, { state, props.steps })

	local callback2 = React.useCallback(function(key): boolean
		if not props.steps[key] then
			return false
		end
		setState(key)

		local index = table.find(state2, key)
		if index then
			setState2(function(list)
				if #list == 0 then
					return list
				end
				return Cryo.List.removeRange(list, index + 1, #list)
			end)
		else
			setState2(function(p)
				local clone = table.clone(p)
				table.insert(clone, key)
				return clone
			end)
		end
		return true
	end, { props.steps, state2 })

	local onActivated = React.useCallback(function()
		if not step or step.validateState and not step.validateState() then
			return
		end

		if callback2(step.predefinedNextStepId) and step.onStepContinue then
			step.onStepContinue()
		end
	end, { step, callback2 })

	local onActivated2 = React.useCallback(function()
		local entry = state2[#state2 - 1]
		if entry and callback2(entry) and step and step.onStepCancel then
			step.onStepCancel()
		end
	end, { state2, step, callback2 })

	if step == nil then
		return nil
	end
	return (React.createElement(
		View,
		{ tag = "auto-xy col flex-between" },
		{
			ContentContainer = React.createElement(
				View,
				{ tag = "size-full-0 auto-y", LayoutOrder = 0 },
				step.content
			),
			ButtonRow = React.createElement(View, {
				tag = `size-full-0 auto-y padding-y-small gap-small row {step.stepStyle and step.stepStyle.buttonXAlignment}`,
				LayoutOrder = 1,
			}, {
				BackButton = if step.labels and step.labels.backButton
					then React.createElement(Button, {
						onActivated = onActivated2,
						text = step.labels.backButton,
						variant = step.stepStyle and step.stepStyle.backButton and step.stepStyle.backButton.variant
							or ButtonVariant.Text,
						fillBehavior = step.stepStyle
							and step.stepStyle.backButton
							and step.stepStyle.backButton.fillBehavior
							or nil,
						LayoutOrder = 0,
					})
					else nil,

				ContinueButton = if step.labels and step.labels.continueButton
					then React.createElement(Button, {
						onActivated = onActivated,
						text = step.labels.continueButton,
						variant = step.stepStyle
							and step.stepStyle.continueButton
							and step.stepStyle.continueButton.variant
							or ButtonVariant.Standard,
						fillBehavior = step.stepStyle
							and step.stepStyle.continueButton
							and step.stepStyle.continueButton.fillBehavior
							or nil,
						LayoutOrder = 1,
					})
					else nil,
			}),

			FooterContainer = if step.footer
				then React.createElement(
					View,
					{ tag = "size-full-0 auto-y col", LayoutOrder = 2 },
					{
						Divider = React.createElement(View, {
							tag = "size-full-50 bg-shift-100 padding-bottom-medium",
							LayoutOrder = 0,
						}),
						Footer = React.createElement(
							View,
							{ tag = "auto-xy padding-top-medium" },
							step.footer
						),
					}
				)
				else nil,
		}
	))
end

return React.memo(Stepper)