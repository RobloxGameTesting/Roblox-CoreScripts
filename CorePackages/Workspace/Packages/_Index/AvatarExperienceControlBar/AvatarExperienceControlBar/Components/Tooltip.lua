local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Popover = Foundation.Popover
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens
local ControlBarTypes = require(AvatarExperienceControlBar.ControlBarTypes)
local CompactTooltipContent = require(script.Parent.CompactTooltipContent)
local FFlagMeProfileEntryTooltipEnabled = require(parent.AvatarExperienceFlags).FFlagMeProfileEntryTooltipEnabled

local function Tooltip(props)
	local tokens = useTokens()
	local compact = FFlagMeProfileEntryTooltipEnabled and props.compact == true
	local side = props.side or PopoverSide.Right
	local result
	if FFlagMeProfileEntryTooltipEnabled then
		result = React.useMemo(function()
			return { position = side, offset = tokens.Size.Size_150 }
		end, { side, tokens.Size.Size_150 })
		React.useEffect(function()
			if props.open and props.onShown then
				props.onShown()
			end
		end, { props.open, props.onShown })
	end

	return React.createElement(Popover.Root, {
		isOpen = props.open or false,
	}, {
		Anchor = React.createElement(Popover.Anchor, {
			LayoutOrder = if FFlagMeProfileEntryTooltipEnabled then props.LayoutOrder else nil,
			Visible = if FFlagMeProfileEntryTooltipEnabled then props.Visible else nil,
		}, props.children),
		Content = React.createElement(
			Popover.Content,
			{
				align = props.align or (if compact then PopoverAlign.Start else PopoverAlign.Center),
				side = if compact then result else side,
				backgroundStyle =
					if compact then tokens.Inverse.Surface.Surface_0 else tokens.Color.OverMedia.OverMedia_0,
				radius = props.radius or (if compact then Radius.Medium else Radius.Small),
				selectionGroup = if compact then false else nil,
			},
			if compact then React.createElement(CompactTooltipContent, {
				bodyText = props.bodyText,
				onDismiss = props.onDismiss,
			}) else React.createElement(
				Foundation.View,
				{ tag = "col gap-small auto-xy padding-medium" },
				{
					Title = if props.titleText
						then React.createElement(Foundation.Text, {
							Text = props.titleText,
							tag = "auto-xy text-title-medium content-emphasis",
						})
						else nil,

					Subtitle = if props.bodyText
						then React.createElement(Foundation.Text, {
							Text = props.bodyText,
							tag = "auto-xy text-body-small",
						})
						else nil,
				}
			)
		),
	})
end

return Tooltip