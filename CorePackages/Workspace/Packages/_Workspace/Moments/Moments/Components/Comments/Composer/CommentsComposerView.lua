local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Composer = require(parent.AppBlox.Composer)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local useLocalization = Localization.Hooks.useLocalization

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local v = { placeholder = "Feature.Moments.Label.WriteComment" }

local function CommentsComposerView(props)
	local localization = useLocalization(v)

	return React.createElement(Composer, {
		width = UDim.new(1, 0),
		size = InputSize.Medium,
		minLines = 1,
		maxLines = 5,
		label = "",
		placeholder = localization.placeholder,
		text = props.text,
		hint = props.errorMessage,
		hasError = props.errorMessage ~= nil,
		isDisabled = props.isInputDisabled,
		onChanged = props.onTextChanged,
		onReturnPressed = props.onSubmit,
		testId = "moments-comments-composer",
		trailingElement = React.createElement(
			Foundation.View,
			{ tag = "size-800-1000" },
			{
				SubmitHitArea = React.createElement(Foundation.View, {
					tag = "position-center-center anchor-center-center size-1000-1000",
					isDisabled = not props.isSubmitEnabled,
					onActivated = props.onSubmit,
					selection = { Selectable = false },
					stateLayer = { affordance = StateLayerAffordance.None },
					testId = "moments-comments-composer-submit-hit-area",
				}, {
					SubmitButton = React.createElement(Foundation.IconButton, {
						icon = IconName.ArrowMediumUp,
						variant = if props.isSubmitEnabled then ButtonVariant.Emphasis else ButtonVariant.Standard,
						size = InputSize.XSmall,
						isCircular = true,
						isDisabled = not props.isSubmitEnabled,
						onActivated = props.onSubmit,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						testId = "moments-comments-composer-submit",
					}),
				}),
			}
		),
	})
end

return CommentsComposerView