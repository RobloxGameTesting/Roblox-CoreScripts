local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AppCommonLib = require(parent.AppCommonLib)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Cryo = require(parent.Cryo)

local View = Foundation.View
local Chip = Foundation.Chip
local Divider = Foundation.Divider
local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens
local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant
local IconName = Foundation.Enums.IconName

local useAiOverviewExpansion = require(script.Parent.useAiOverviewExpansion)

local function SduiAiOverview(props)
	local tokens = useTokens()
	local preferences = usePreferences()
	local localization = useLocalization({ expandButtonText = "CommonUI.Controls.Action.ShowMore" })

	local result = React.useMemo(
		function()
			return {
				index = props.index,
				scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
				verticalScrollingFrameRef = props.verticalScrollingFrameRef,
				startRow = props.startRow or props.index,
			}
		end,
		{ props.index, props.scrollViewPositionChangedSignal, props.verticalScrollingFrameRef, props.startRow }
	)

	local callback = React.useCallback(function(items)
		if items and typeof(items) == "table" then
			local elements = {}
			for k, item in items do
				local extraLocalProps = item.props and item.props.extraLocalProps or {}
				elements[k] = React.cloneElement(item, {
					extraLocalProps = Cryo.Dictionary.join(extraLocalProps, result),
				})
			end
			return elements
		end
		return items
	end, { result })

	local children = React.useMemo(function()
		return callback(props.content)
	end, { props.content, callback })

	local children2 = React.useMemo(function()
		return callback(props.footer)
	end, { props.footer, callback })

	local headerGap = props.headerGap or tokens.Gap.Small
	local sectionGap = props.sectionGap or tokens.Gap.Large
	local hasHeader = props.titleComponent ~= nil or props.descriptionComponent ~= nil
	local hasExpandableBody = props.content ~= nil or props.footer ~= nil
	local expandButtonText = props.expandButtonText or localization.expandButtonText
	local backgroundStyle = props.backgroundStyle or tokens.Color.Surface.Surface_0
	local size_1000 = tokens.Size.Size_1000

	local aiOverviewExpansion = useAiOverviewExpansion({
		buttonHeight = size_1000,
		compactHeight = props.compactHeight,
		hasHeader = hasHeader,
		hasExpandableBody = hasExpandableBody,
		sectionGap = sectionGap,
		reducedMotion = preferences.reducedMotion,
	})

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		layout = {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, sectionGap),
		},
		backgroundStyle = props.backgroundStyle,
		LayoutOrder = props.layoutOrder,
		sizeConstraint = if aiOverviewExpansion.shouldReserveCompactHeight
			then {
				MinSize = Vector2.new(0, props.compactHeight),
			}
			else nil,

		testId = props.testId or "--sdui-ai-overview",
	}, {
		Header = if hasHeader
			then React.createElement(View, {
				tag = "size-full-0 auto-y",
				layout = {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, headerGap),
				},
				LayoutOrder = 1,
				onAbsoluteSizeChanged = aiOverviewExpansion.onHeaderAbsoluteSizeChanged,
			}, {
				Title = if props.titleComponent
					then React.createElement(
						View,
						{ tag = "size-full-0 auto-y", LayoutOrder = 1, testId = "--sdui-ai-overview-title" },
						{ Slot = props.titleComponent }
					)
					else nil,

				Description = if props.descriptionComponent
					then React.createElement(
						View,
						{ tag = "size-full-0 auto-y", LayoutOrder = 2, testId = "--sdui-ai-overview-description" },
						{ Slot = props.descriptionComponent }
					)
					else nil,
			})
			else nil,

		Body = if hasExpandableBody
			then React.createElement(
				View,
				{ tag = "col size-full-0 auto-y", LayoutOrder = 2 },
				{
					Inner = React.createElement(View, {
						tag = {
							clip = aiOverviewExpansion.useCompactViewport,
							["no-clip"] = not aiOverviewExpansion.useCompactViewport,
							["auto-none"] = aiOverviewExpansion.useCompactViewport,
							["auto-y"] = not aiOverviewExpansion.useCompactViewport,
						},
						Size = if aiOverviewExpansion.useCompactViewport
							then aiOverviewExpansion.animatedViewportHeight:map(function(value: number)
								return UDim2.new(1, 0, 0, math.ceil(value))
							end)
							else UDim2.fromScale(1, 0),
					}, {
						Content = React.createElement(View, {
							tag = "size-full-0 auto-y",
							layout = {
								FillDirection = Enum.FillDirection.Vertical,
								SortOrder = Enum.SortOrder.LayoutOrder,
								Padding = UDim.new(0, sectionGap),
							},
							onAbsoluteSizeChanged = aiOverviewExpansion.onContentAbsoluteSizeChanged,
						}, {
							Content = if children
								then React.createElement(View, {
									tag = "size-full-0 auto-y",
									layout = {
										FillDirection = Enum.FillDirection.Vertical,
										SortOrder = Enum.SortOrder.LayoutOrder,
										Padding = UDim.new(0, sectionGap),
									},
									LayoutOrder = 3,
									testId = "--sdui-ai-overview-content",
								}, children)
								else nil,

							Footer = if children2
								then React.createElement(View, {
									tag = "size-full-0 auto-y",
									layout = {
										FillDirection = Enum.FillDirection.Vertical,
										SortOrder = Enum.SortOrder.LayoutOrder,
										Padding = UDim.new(0, sectionGap),
									},
									LayoutOrder = 4,
									testId = "--sdui-ai-overview-footer",
								}, children2)
								else nil,
						}),

						FadeOverlay = if aiOverviewExpansion.isCompact
							then React.createElement(View, {
								tag = "position-bottom-left anchor-bottom-left",
								backgroundStyle = backgroundStyle,
								Size = aiOverviewExpansion.animatedViewportHeight:map(function(value: number)
									return UDim2.new(1, 0, 0, math.ceil(value * 0.25))
								end),
								ZIndex = 2,
							}, {
								Gradient = React.createElement("UIGradient", {
									Rotation = 90,
									Transparency = NumberSequence.new({
										NumberSequenceKeypoint.new(0, 1),
										NumberSequenceKeypoint.new(1, 0),
									}),
								}),
							})
							else nil,
					}),
				}
			)
			else nil,

		ToggleButton = if aiOverviewExpansion.isCompact
			then React.createElement(
				View,
				{ tag = "row align-y-center gap-xsmall size-full-0 auto-y", LayoutOrder = 3 },
				{
					LeadingLine = React.createElement(
						View,
						{ tag = "grow", LayoutOrder = 1 },
						{ Divider = React.createElement(Divider) }
					),
					ChipOutline = React.createElement(
						View,
						{ tag = "auto-xy stroke-default radius-circle", LayoutOrder = 2 },
						{
							Chip = React.createElement(Chip, {
								text = expandButtonText,
								trailing = IconName.ChevronLargeDown,
								size = ChipSize.Large,
								variant = ChipVariant.Utility,
								onActivated = aiOverviewExpansion.onExpand,
								testId = "--sdui-ai-overview-toggle",
							}),
						}
					),
					TrailingLine = React.createElement(
						View,
						{ tag = "grow", LayoutOrder = 3 },
						{ Divider = React.createElement(Divider) }
					),
				}
			)
			else nil,
	})
end

return React.memo(SduiAiOverview)