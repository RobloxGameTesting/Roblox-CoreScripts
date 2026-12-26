local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local React = require(parent.React)
local AXCommon = require(parent.AXCommon)
local AXTooltip = AXCommon.Components.AXTooltip
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local ItemCard = AvatarExperienceUIKit.ItemCardComponents.ItemCard
local ItemCardHeader = AvatarExperienceUIKit.ItemCardComponents.ItemCardHeader
local SlotItemCardFooter = require(script.Parent.SlotItemCardFooter)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local ReactOtter = require(parent.ReactOtter)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXSlotBasedEditorCategoryTooltip = AvatarExperienceFlags.FFlagAXSlotBasedEditorCategoryTooltip

local tooltipStorageKey = game:DefineFastString("AXSlotBasedEditorCategoryTooltipKey", "SlotEditorSecondCategory")

local options = {
	dampingRatio = 1,
	frequency = 1,
}

local forwardRef = React.forwardRef(function(props, ref)
	local tokens = useTokens()
	local backgroundTransparency, fn = ReactOtter.useAnimatedBinding(1)
	local state, setState = React.useState(false)

	local onStateChanged = React.useCallback(
		function(p)
			if p == Foundation.Enums.ControlState.Default then
				setState(false)
			elseif p == Foundation.Enums.ControlState.Hover then
				setState(true)
			end
		end,
		{}
	)

	React.useEffect(function()
		local transparency = if state then tokens.Color.Stroke.Emphasis.Transparency else 1
		fn(ReactOtter.spring(transparency, options))
	end, { state })

	local ref2, callback
	if FFlagAXSlotBasedEditorCategoryTooltip then
		ref2 = React.createRef()

		callback = React.useCallback(function()
			if ref2.current then
				ref2.current()
			end
			if props.onActivated then
				props.onActivated()
			end
		end, { props.onActivated })
	end

	return React.createElement(ItemCard, {
		Size = props.Size or UDim2.fromOffset(tokens.Size.Size_2500, 0),
		LayoutOrder = props.LayoutOrder,
		AutomaticSize = Enum.AutomaticSize.Y,
		onActivated = if FFlagAXSlotBasedEditorCategoryTooltip then callback else props.onActivated,
		ref = ref,
		headerSlot = React.createElement(
			ItemCardHeader,
			{
				LayoutOrder = 1,
				BackgroundTransparency = 1,
			},
			React.createElement(View, {
				onStateChanged = onStateChanged,
				stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
				onActivated = if FFlagAXSlotBasedEditorCategoryTooltip then callback else props.onActivated,
				Size = UDim2.fromScale(1, 1),
				backgroundStyle = { Transparency = 1 },
				selection = { Selectable = false },
				padding = {
					top = UDim.new(0, tokens.Padding.XXSmall),
					bottom = UDim.new(0, tokens.Padding.XXSmall),
					left = UDim.new(0, tokens.Padding.XXSmall),
					right = UDim.new(0, tokens.Padding.XXSmall),
				},
			}, {
				CornerRadius = React.createElement("UICorner", {
					CornerRadius = UDim.new(0, tokens.Radius.Medium),
				}),
				HeaderSlot = props.renderHeaderSlot(),
				HoverFrame = React.createElement("Frame", {
					Size = UDim2.fromScale(1, 1),
					ZIndex = 2,
					BackgroundTransparency = backgroundTransparency,
				}, {
					CornerRadius = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, tokens.Radius.Medium),
					}),
				}),
				BorderFrame = React.createElement("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = tokens.Color.Surface.Surface_200.Color3,
					BackgroundTransparency = props.BackgroundTransparency or 0,
				}, {
					CornerRadius = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, tokens.Radius.Medium),
					}),
					Stroke = React.createElement("UIStroke", {
						Color = tokens.Color.Stroke.Default.Color3,
						Transparency = if props.isActive
							then tokens.Color.Selection.End.Transparency
							else tokens.Color.State.Press.Transparency,
						Thickness = tokens.Stroke.Thick,
					}),
				}),
				AXTooltip = FFlagAXSlotBasedEditorCategoryTooltip and React.createElement(AXTooltip, {
					popoverSide = "Top",
					tooltipLocalizationKey = "Feature.Avatar.Tooltip.CustomizeOverhaulSubcategories",
					tooltipStorageKey = tooltipStorageKey,
					dismissTooltipRef = ref2,
					showTooltip = props.showSecondCategoryTooltip,
				}),
			})
		),
		footerSlot = React.createElement(SlotItemCardFooter, {
			LayoutOrder = 2,
			title = props.title,
			TextXAlignment = Enum.TextXAlignment.Center,
		}),
	})
end)

return forwardRef