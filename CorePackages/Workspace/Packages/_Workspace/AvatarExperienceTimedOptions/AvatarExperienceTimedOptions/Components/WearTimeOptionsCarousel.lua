local AvatarExperienceTimedOptions = script:FindFirstAncestor("AvatarExperienceTimedOptions")
local parent = AvatarExperienceTimedOptions.Parent

local React = require(parent.React)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local View = Foundation.View
local Enums = Foundation.Enums

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local WearTimeOptionButton = require(script.Parent.WearTimeOptionButton)

local axTooltip = require(parent.AvatarExperienceUIKit).AXTooltipComponents.AXTooltip

local function WearTimeOptionsCarousel(props)
	local tokens = useTokens()

	local localization = useLocalization({
		wearTimeOptions = "Feature.Durables.ItemDetails.WearTimeOptions.Title",
		tooltipText = "Feature.Durables.FTUX.Tooltip",
	})

	local isOpen, setIsOpen = React.useState(false)
	React.useEffect(function()
		local thread = task.delay(5, function()
			setIsOpen(false)
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	local state, setState = React.useState(function()
		for k, option in props.options do
			if option.selected then
				return k
			end
		end
		return 1
	end)

	local children = React.useMemo(
		function()
			local children = {}
			for layoutOrder, option in props.options do
				children[layoutOrder] = React.createElement(WearTimeOptionButton, {
					option = {
						days = option.days,
						price = option.price,
						selected = layoutOrder == state,
					},
					onActivated = function()
						setState(layoutOrder)

						if props.onOptionActivated then
							props.onOptionActivated(layoutOrder)
						end
					end,
					LayoutOrder = layoutOrder,
				})
			end
			return children
		end,
		{
			props.options,
			state,
			props.onOptionActivated,
		}
	)

	local children2 = React.createElement(
		View,
		{ tag = "row gap-medium align-y-center auto-xy" },
		{
			Options = React.createElement(React.Fragment, nil, children),
		}
	)

	local carouselContainer
	if props.useWrapping then
		carouselContainer = React.createElement(
			View,
			{ tag = "row wrap gap-medium align-y-center size-full-0 auto-y", LayoutOrder = 2, wrap = true },
			children
		)
	else
		carouselContainer = React.createElement(View, {
			tag = "size-full-0",
			Size = UDim2.new(1, 0, 0, tokens.Size.Size_1200),
			LayoutOrder = 2,
		}, {
			ScrollingFrame = React.createElement("ScrollingFrame", {
				Size = UDim2.new(1, 0, 1, 0),
				CanvasSize = UDim2.new(0, 0, 0, tokens.Size.Size_1200),
				AutomaticCanvasSize = Enum.AutomaticSize.X,
				ScrollBarThickness = 0,
				ScrollingDirection = Enum.ScrollingDirection.X,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				ClipsDescendants = false,
				ElasticBehavior = Enum.ElasticBehavior.Always,
				Selectable = false,
			}, children2),
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "size-full-0 auto-y col gap-medium",
	}, {
		Heading = React.createElement(
			View,
			{ tag = "auto-xy row gap-xxsmall align-y-center", LayoutOrder = 1 },
			{
				HeadingText = React.createElement(Text, {
					Text = localization.wearTimeOptions,
					textStyle = tokens.Color.Content.Emphasis,
					fontStyle = {
						Font = tokens.Typography.TitleLarge.Font,
						FontSize = tokens.FontSize.FontSize_500,
					},
					AutomaticSize = Enum.AutomaticSize.XY,
					LayoutOrder = 1,
				}),
				InfoIconContainer = React.createElement(
					View,
					{ tag = "auto-xy", LayoutOrder = 2 },
					{
						InfoIcon = React.createElement(Foundation.IconButton, {
							icon = Enums.IconName.CircleI,
							size = Enums.IconSize.Small,
							onActivated = function()
								setIsOpen(true)
							end,
						}),
						Tooltip = React.createElement(axTooltip, {
							isOpen = isOpen,
							popoverSide = "Top",
							tooltipText = localization.tooltipText,
							maxWidth = tokens.Size.Size_1200 * 3,
							onTooltipActivated = function()
								setIsOpen(false)
							end,
						}),
					}
				),
			}
		),
		CarouselContainer = carouselContainer,
	})
end

return WearTimeOptionsCarousel