local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Button = require(Foundation.Components.Button)
local Card = require(Foundation.Components.Card)
local Types = require(Foundation.Components.Types)

local BannerSize = require(Foundation.Enums.BannerSize)
local BannerVariant = require(Foundation.Enums.BannerVariant)
local ButtonVariant = require(Foundation.Enums.ButtonVariant)
local CardDensity = require(Foundation.Enums.CardDensity)
local CardHeaderSize = require(Foundation.Enums.CardHeaderSize)
local CardVariant = require(Foundation.Enums.CardVariant)
local InputSize = require(Foundation.Enums.InputSize)

local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local Thumbnail = require(script.Parent.Subcomponents.Thumbnail)
local UpsellContent = require(script.Parent.Subcomponents.UpsellContent)

local variants = {
	[BannerVariant.Standard] = CardVariant.Standard,
	[BannerVariant.Emphasis] = CardVariant.Emphasis,
}

local v = {
	size = BannerSize.Medium,
	variant = BannerVariant.Emphasis,
	density = CardDensity.Default,
	testId = "--foundation-banner",
}

local function Banner(props, ref)
	local result = withDefaults(props, v)
	local primary = if props.actions then props.actions.primary else nil

	local state = {
		variant = variants[result.variant],
		density = result.density,
		headerSize = if result.density == CardDensity.Compact then CardHeaderSize.Small else CardHeaderSize.Medium,
		onActivated = if primary then primary.onActivated else nil,
		ref = ref,
	}

	local children

	if props.size == BannerSize.Small then
		children = {
			UpsellContent = React.createElement(UpsellContent, {
				density = result.density,
				title = result.title,
				description = result.description,
				thumbnail = props.thumbnail,
				onActivated = if primary then primary.onActivated else nil,
				onClose = if primary then nil else props.onClose,
				testId = result.testId,
			}),
		}
	else
		local secondary = if props.actions then props.actions.secondary else nil
		if props.onClose then
			state.onClose = props.onClose
		end
		state.title = result.title
		state.description = result.description
		state.lineClamp = {
			description = if result.density == CardDensity.Compact then 2 else 3,
		}
		if typeof(props.media) == "table" then
			state.media = { image = props.media.image, width = props.media.width }
		else
			state.media = props.media
		end
		if secondary then
			children = {
				SecondaryAction = React.createElement(Button, {
					text = secondary.text,
					onActivated = secondary.onActivated,
					variant = ButtonVariant.SoftEmphasis,
					size = InputSize.Small,
					LayoutOrder = 1,
					testId = `{result.testId}--secondary-action`,
				}),
			}
		else
			children = nil
		end
	end
	return React.createElement(Card, withCommonProps(result, state), children)
end

return React.memo(React.forwardRef(Banner))