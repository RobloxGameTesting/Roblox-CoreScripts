local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local SlideTransitionContext = require(GenericAbuseReporting.BeduiV2.Components.SlideTransitionContext)
local Subtitle = require(GenericAbuseReporting.BeduiV2.Components.Subtitle)
local TextWithTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.TextWithTranslation)
local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)

local Sheet = Foundation.Sheet
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local useIsSlideAnimating = SlideTransitionContext.useIsSlideAnimating

local context = React.createContext(false)

local function overlaidControlsProvider(p)
	return React.createElement(context.Provider, { value = p.value }, p.children)
end

local function useShouldUseOverlaidControls() -- 1 equivalent call inferred from this helper
	return React.useContext(context)
end

local title = React.forwardRef(function(p, _)
	return React.createElement(TextWithTranslation, {
		input = p.input,
		tag = "size-full-0 auto-y text-heading-medium",
		layoutOrder = p.layoutOrder,
	})
end)

local title2 = React.forwardRef(function(props, _)
	return React.createElement(View, {
		tag = "col gap-xsmall size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
	}, {
		Title = React.createElement(TextWithTranslation, {
			input = props.input,
			tag = "size-full-0 auto-y text-title-large",
			layoutOrder = props.layoutOrder,
		}),
		Subtitle = props.subtitle and React.createElement(Subtitle, {
			subtitle = props.subtitle,
			layoutOrder = if props.layoutOrder then props.layoutOrder + 1 else 2,
		}),
	})
end)

local layout = React.forwardRef(function(props, ref)
	return React.createElement(React.Fragment, nil, {
		Content = React.createElement(
			Sheet.Content,
			{ ref = ref, isContentFullBleed = props.isContentFullBleed },
			props.body
		),
		Actions = if props.actions ~= nil then React.createElement(Sheet.Actions, nil, props.actions) else nil,
	})
end)

local contentInset = React.forwardRef(function(p, _)
	return React.createElement(View, {
		tag = "col gap-medium size-full-0 auto-y padding-x-xlarge",
		LayoutOrder = p.layoutOrder,
	}, p.children)
end)

local sheetSlots = {
	Title = title,
	Layout = layout,
	ContentInset = contentInset,
}

local layout2 = React.forwardRef(function(p, ref)
	local paddingtoplarge = useShouldUseOverlaidControls() -- inferred equivalent call
	local tokens = useTokens()
	local isSlideAnimating = useIsSlideAnimating()
	local scrollBarImageTransparency = isSlideAnimating:map(function(flag: boolean)
		return if flag then 1 else 0
	end)

	return React.createElement(View, { tag = "col size-full", ref = ref }, {
		BodyWrapper = React.createElement(
			View,
			{
				tag = "fill size-full-0",
				LayoutOrder = 1,
			},
			React.createElement(
				"ScrollingFrame",
				{
					Size = UDim2.new(1, 0, 1, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.new(1, 0, 0, 0),
					ZIndex = 2,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Selectable = false,
					ScrollBarThickness = 1,
					ScrollBarImageTransparency = scrollBarImageTransparency,
				},
				React.createElement(
					View,
					{
						tag = {
							["align-x-center size-full-0 auto-y margin-bottom-medium"] = true,
							["padding-top-large"] = paddingtoplarge,
						},
					},
					React.createElement(View, {
						Size = if paddingtoplarge then UDim2.new(0, 468 * tokens.Config.UI.Scale, 0, 0) else nil,

						tag = {
							["col gap-medium auto-y"] = true,
							["size-full-0"] = not paddingtoplarge,
						},
					}, {
						Body = p.body,

						LandscapeActions = if paddingtoplarge and p.actions ~= nil
							then React.createElement(
								View,
								{ tag = "auto-xy padding-bottom-small padding-top-small", LayoutOrder = 1000 },
								p.actions
							)
							else nil,
					})
				)
			)
		),

		PortraitActionsWrapper = if not paddingtoplarge and p.actions ~= nil
			then React.createElement(
				View,
				{
					tag = "align-x-center size-full-0 auto-y padding-bottom-small",
					LayoutOrder = 2,
				},
				React.createElement(
					View,
					{ tag = "row gap-medium position-bottom-center size-full-0 auto-y", ZIndex = 2 },
					p.actions
				)
			)
			else nil,
	})
end)

local contentInset2 = React.forwardRef(function(p, _)
	return React.createElement(View, {
		tag = "col gap-medium size-full-0 auto-y",
		LayoutOrder = p.layoutOrder,
	}, p.children)
end)

local inlineSlots = {
	Title = title2,
	Layout = layout2,
	ContentInset = contentInset2,
}
local context2 = React.createContext(sheetSlots)

local function layoutSlotsProvider(p)
	return React.createElement(context2.Provider, { value = p.slots }, p.children)
end

local function useLayoutSlots()
	return React.useContext(context2)
end

return {
	sheetSlots = sheetSlots,
	inlineSlots = inlineSlots,
	LayoutSlotsProvider = layoutSlotsProvider,
	useLayoutSlots = useLayoutSlots,
	OverlaidControlsProvider = overlaidControlsProvider,
	useShouldUseOverlaidControls = useShouldUseOverlaidControls,
	INLINE_LANDSCAPE_WIDTH = 468,
}