local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Otter = require(parent.Otter)
local React = require(parent.React)

local ReactOtter = require(parent.ReactOtter)

local Icon = BuilderIcons.Icon

local Divider = require(Foundation.Components.Divider)
local ComponentsIcon = require(Foundation.Components.Icon)
local Text = require(Foundation.Components.Text)

local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local usePreferences = require(Foundation.Providers.Preferences.usePreferences)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local useAccordion = require(script.Parent.Parent.useAccordion)
local useTokens = require(Foundation.Providers.Style.useTokens)

local InputPlacement = require(Foundation.Enums.InputPlacement)
local InputSize = require(Foundation.Enums.InputSize)

local Tokens = require(Foundation.Providers.Style.Tokens)

local useAccordionItemVariants = require(script.Parent.Parent.useAccordionItemVariants)

local options = {
	hasDivider = true,
	isExpanded = false,
}

local function getCommonEaseConfig(tokens) -- 1 equivalent call inferred from this helper
	return {
		easingStyle = tokens.Ease.StandardOut,
		duration = tokens.Time.Time_300,
	}
end

local function AccordionItem(p, ref)
	local result = withDefaults(p, options)
	local tokens = useTokens()
	local preferences = usePreferences()
	local reducedMotion = preferences.reducedMotion
	local commonEaseConfig = React.useMemo(function()
		return getCommonEaseConfig(tokens) -- inferred equivalent call
	end, { tokens })

	local state, setState = React.useState(result.isExpanded)

	local ref2 = React.useRef(false)
	local rotation, fn = ReactOtter.useAnimatedBinding(0)
	local animatedBinding, fn2 = ReactOtter.useAnimatedBinding(0, function()
		if ref2.current then
			setState(false)
			ref2.current = false
		end
	end)
	local ref3 = React.useRef(nil)
	local callback = React.useCallback(function()
		if reducedMotion then
			fn2((ReactOtter.instant(0)))
			fn((ReactOtter.instant(0)))
			setState(false)
			ref2.current = false
			return
		end

		ref2.current = true
		fn2(ReactOtter.ease(0, commonEaseConfig))
		fn(ReactOtter.ease(0, commonEaseConfig))
	end, { reducedMotion, commonEaseConfig })

	local onAbsoluteSizeChanged = React.useCallback(function()
		if ref3 and ref3.current and state then
			if reducedMotion then
				fn2((ReactOtter.instant(ref3.current.AbsoluteSize.Y)))
			else
				fn2(ReactOtter.ease(ref3.current.AbsoluteSize.Y, commonEaseConfig))
			end
		end
	end, { ref3, state, reducedMotion, commonEaseConfig })

	React.useEffect(function()
		if state and not result.isExpanded then
			callback()
		else
			setState(result.isExpanded)
		end
	end, { result.isExpanded })

	React.useEffect(function()
		if state then
			if reducedMotion then
				fn((ReactOtter.instant(-180)))
			else
				fn(ReactOtter.ease(-180, commonEaseConfig))
			end
		end
	end, { state, reducedMotion, commonEaseConfig })

	local accordion = useAccordion()
	local onAccordionItemActivated = accordion.onAccordionItemActivated
	local itemSize = accordion.itemSize
	local isContained = accordion.isContained
	local chevronPosition = accordion.chevronPosition

	local accordionItemVariants = useAccordionItemVariants(tokens, itemSize, isContained)
	local isStart = chevronPosition == InputPlacement.Start
	local layoutOrder = if isStart then 3 else 1
	local layoutOrder2 = if isStart then 1 else 3

	local callback2 = React.useCallback(function()
		if state then
			callback()
		else
			setState(true)
		end
	end, { state })

	local onActivated
	if result.onActivated then
		onActivated = result.onActivated
	elseif onAccordionItemActivated then
		onActivated = onAccordionItemActivated(result.id, state)
	else
		onActivated = callback2
	end

	result.testId = `{accordion.testId}--item-{result.id}`

	local sizefull0 = result.description ~= nil
	local title = React.createElement(Text, {
		LayoutOrder = 2,
		Text = result.text,
		tag = {
			[accordionItemVariants.text.tag] = true,
			grow = not sizefull0,
			["size-full-0"] = sizefull0,
		},
		testId = `{result.testId}--title`,
	})

	local icon = if result.icon then result.icon else result.leadingIcon

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = accordionItemVariants.container.tag,
			AutomaticSize = Enum.AutomaticSize.Y,
			stateLayer = accordionItemVariants.container.stateLayer,
			ref = ref,
		}),
		{
			Header = React.createElement(View, {
				LayoutOrder = 1,
				tag = accordionItemVariants.header.tag,
				AutomaticSize = if sizefull0 then Enum.AutomaticSize.Y else nil,
				onActivated = onActivated,
				testId = `{result.testId}--header`,
			}, {
				Icon = if icon
					then React.createElement(ComponentsIcon, {
						LayoutOrder = layoutOrder,
						name = if type(icon) == "table" then icon.name else icon,
						variant = if type(icon) == "table" then icon.variant else nil,
						style = accordionItemVariants.icon.style,
						size = accordionItemVariants.icon.size,
						testId = `{result.testId}--leading-icon`,
					})
					else nil,

				Title = if not sizefull0 then title else nil,
				TextContainer = if sizefull0
					then React.createElement(View, {
						LayoutOrder = 2,
						tag = accordionItemVariants.textContainer.tag,
						testId = `{result.testId}--text-container`,
					}, {
						Title = title,
						Description = React.createElement(Text, {
							LayoutOrder = 3,
							Text = result.description,
							TextWrapped = false,
							TextTruncate = Enum.TextTruncate.AtEnd,
							tag = accordionItemVariants.description.tag,
							testId = `{result.testId}--description`,
						}),
					})
					else nil,

				CollapseIcon = React.createElement(View, {
					tag = "auto-xy",
					LayoutOrder = layoutOrder2,
					testId = `{result.testId}--collapse-icon-container`,
				}, {
					Icon = React.createElement(ComponentsIcon, {
						name = Icon.ChevronLargeDown,
						Rotation = rotation,
						style = accordionItemVariants.icon.style,
						size = accordionItemVariants.icon.size,
						testId = `{result.testId}--collapse-icon`,
					}),
				}),
			}),
			Content = if state
				then React.createElement(
					View,
					{
						tag = "col",
						LayoutOrder = 2,
						testId = `{result.testId}--content`,
						Size = if animatedBinding
							then animatedBinding:map(function(yOffset)
								return UDim2.new(1, 0, 0, yOffset)
							end)
							else nil,
						ClipsDescendants = true,
					},
					{
						AnimatedContainer = React.createElement(View, {
							tag = accordionItemVariants.content.tag,
							ref = ref3,
							onAbsoluteSizeChanged = onAbsoluteSizeChanged,
							flexItem = { FlexMode = Enum.UIFlexMode.None },
							testId = `{result.testId}--animated-content`,
						}, { result.children }),
					}
				)
				else nil,

			Divider = if result.hasDivider
				then React.createElement(Divider, {
					LayoutOrder = 3,
					testId = `{result.testId}--divider`,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(AccordionItem))