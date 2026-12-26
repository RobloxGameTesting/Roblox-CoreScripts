local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local FillBehavior = require(Foundation.Enums.FillBehavior)
local Icon = require(Foundation.Components.Icon)
local InputSize = require(Foundation.Enums.InputSize)

local StepperStepState = require(Foundation.Enums.StepperStepState)

local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)

local useStepperVariants = require(script.Parent.useStepperVariants)

local icon = BuilderIcons.Icon
local IconVariant = BuilderIcons.IconVariant

local function StepItem(props, ref)
	local tokens = useTokens()
	local isFill = props.fillBehavior == FillBehavior.Fill
	local stepperVariants = useStepperVariants(tokens, props.size, props.stepState, isFill)

	return React.createElement(View, {
		tag = stepperVariants.container.tag,
		testId = props.testId,
		LayoutOrder = props.LayoutOrder,
	}, {
		Measure = React.createElement(View, {
			LayoutOrder = 1,
			tag = "size-full",
			ref = ref,
		}),
		Content = React.createElement(View, {
			LayoutOrder = 2,
			tag = stepperVariants.content.tag,
			padding = stepperVariants.content.padding,
			testId = `{props.testId}--content`,
		}, {
			IndicatorOuter = React.createElement(View, {
				LayoutOrder = 1,
				tag = stepperVariants.indicatorOuter.tag,
				testId = `{props.testId}--indicator-outer`,
			}, {
				Indicator = React.createElement(View, {
					tag = stepperVariants.indicatorInner.tag,
					testId = `{props.testId}--indicator`,
				}, {
					StepIndex = if props.stepState == StepperStepState.Complete
						then React.createElement(Icon, {
							name = icon.Check,
							style = tokens.Inverse.Content.Emphasis,
							size = stepperVariants.icon.size,
							variant = IconVariant.Filled,
							testId = `{props.testId}--check`,
						})
						else React.createElement(Text, {
							Text = tostring(props.index),
							tag = stepperVariants.index.tag,
							testId = `{props.testId}--index`,
						}),
				}),
			}),
			TextColumn = React.createElement(View, {
				LayoutOrder = 2,
				tag = stepperVariants.textColumn.tag,
				padding = stepperVariants.textColumn.padding,
				testId = `{props.testId}--text-column`,
			}, {
				Label = React.createElement(Text, {
					LayoutOrder = 1,
					Text = props.step.label,
					tag = stepperVariants.label.tag,
					testId = `{props.testId}--label`,
				}),
				Description = if props.step.description
					then React.createElement(Text, {
						LayoutOrder = 2,
						Text = props.step.description,
						tag = stepperVariants.description.tag,
						testId = `{props.testId}--description`,
					})
					else nil,
			}),
		}),
	})
end

return React.memo(React.forwardRef(StepItem))