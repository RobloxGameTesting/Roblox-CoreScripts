local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local AccessoryType = require(Foundation.Enums.AccessoryType)
local CardDensity = require(Foundation.Enums.CardDensity)
local CardHeaderSize = require(Foundation.Enums.CardHeaderSize)
local CardHeight = require(Foundation.Enums.CardHeight)
local CardMediaPlacement = require(Foundation.Enums.CardMediaPlacement)
local CardVariant = require(Foundation.Enums.CardVariant)
local ControlState = require(Foundation.Enums.ControlState)

local CardActions = require(script.Parent.Subcomponents.CardActions)
local CardHeader = require(script.Parent.Subcomponents.CardHeader)
local CardMedia = require(script.Parent.Subcomponents.CardMedia)
local Types = require(script.Parent.Types)
local Types2 = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local cardMediaLayout = require(script.Parent.cardMediaLayout)
local constants = require(script.Parent.constants)
local useCardBody = require(script.Parent.useCardBody)
local useCardVariants = require(script.Parent.useCardVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	variant = CardVariant.Standard,
	density = CardDensity.Default,
	height = CardHeight.Fit,
	testId = "--foundation-card",
}

local function isEmpty(p: string?): boolean -- 2 equivalent calls inferred from this helper
	return p == nil or #p == 0
end

local function resolveBadge(text)
	local text2
	if typeof(text) == "string" then
		text2 = { type = AccessoryType.Badge, text = text }
	else
		text2 = text
	end

	if text2 == nil or isEmpty(text2.text) and isEmpty(text2.icon) then -- inferred equivalent call
		return nil
	end
	return text2
end

local function Card(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local headerSize = result.headerSize or constants.DEFAULT_HEADER_SIZES[result.density]

	local badge = resolveBadge(result.badge)
	local hasTitle = result.title ~= nil or result.description ~= nil or badge ~= nil
	local resolved = cardMediaLayout.resolve(result.media)
	local isEnd = resolved ~= nil and resolved.placement == CardMediaPlacement.End
	local isBackground = resolved ~= nil and resolved.placement == CardMediaPlacement.Background
	local hasOnOverflow = result.onOverflow ~= nil or result.onClose ~= nil
	local isInline = hasTitle and not isEnd
	local isFill = result.height == CardHeight.Fill

	local variantProps = useCardVariants(
		tokens, result.variant, result.density, headerSize, result.height, resolved, isInline
	)
	local state, setState = React.useState(0)
	local state2, setState2 = React.useBinding(ControlState.Initialize)
	local hasOnActivated = isBackground and result.onActivated ~= nil
	local cardBody = useCardBody(isBackground, cardMediaLayout.needsMeasuredHeight(resolved))

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end, {})

	local element
	if hasOnOverflow then
		element = React.createElement(CardActions, {
			testId = result.testId,
			variantProps = variantProps,
			onOverflow = result.onOverflow,
			onClose = result.onClose,
			overflowRef = result.overflowRef,
			isOverMedia = isEnd or isBackground,
			isInline = isInline,
		})
	end

	local bottomHeight = cardMediaLayout.getBottomHeight(resolved, cardBody.width)
	local y = state + bottomHeight

	local element2
	if resolved then
		element2 = React.createElement(CardMedia, {
			image = resolved.image,
			width = cardMediaLayout.getSideMediaWidth(
				resolved,
				cardBody.width / cardBody.scale,
				cardBody.height / cardBody.scale
			),
			placement = resolved.placement,
			bodyAbsoluteSize = cardBody.bodyAbsoluteSize,
			scrimType = resolved.scrimType,
			controlState = if hasOnActivated then state2 else nil,
			isFillHeight = isFill,
			bottomHeight = bottomHeight,
			tag = variantProps.media.tag,
			testId = result.testId,
		})
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = variantProps.container.tag,
			sizeConstraint = if isFill then { MinSize = Vector2.new(0, y) } else nil,
			onActivated = result.onActivated,
			onStateChanged = if hasOnActivated then setState2 else nil,
			ref = ref,
		}),
		{
			Body = React.createElement(View, {
				tag = variantProps.body.tag,
				ref = cardBody.sizeProps.ref,

				onAbsoluteSizeChanged = cardBody.sizeProps.onAbsoluteSizeChanged,
			}, {
				Content = React.createElement(View, {
					tag = variantProps.content.tag,
					onAbsoluteSizeChanged = onAbsoluteSizeChanged,
					LayoutOrder = 1,
				}, {
					Header = if hasTitle
						then React.createElement(CardHeader, {
							testId = result.testId,
							headerSize = headerSize,
							badge = badge,
							eyebrow = result.eyebrow,
							icon = result.icon,
							title = result.title,
							description = result.description,
							descriptionLineClamp = if result.lineClamp then result.lineClamp.description else nil,
							actions = if isInline then element else nil,
						})
						else nil,

					Children = if result.children
						then React.createElement(View, {
							tag = variantProps.children.tag,
							LayoutOrder = 2,
							testId = `{result.testId}--content`,
						}, result.children)
						else nil,
				}),

				Media = if isBackground then nil else element2,
			}),
			ImmersiveBackground = if isBackground then element2 else nil,
			Actions = if isInline then nil else element,
		}
	)
end

return React.memo(React.forwardRef(Card))