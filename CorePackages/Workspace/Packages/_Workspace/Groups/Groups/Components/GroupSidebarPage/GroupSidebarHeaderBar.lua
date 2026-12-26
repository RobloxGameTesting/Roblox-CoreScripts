local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local IconName = Foundation.Enums.IconName

local function backButton(props, layoutOrder: number?)
	return React.createElement(Foundation.IconButton, {
		icon = IconName.ChevronLargeLeft,
		size = Foundation.Enums.InputSize.Medium,
		variant = Foundation.Enums.ButtonVariant.Utility,
		isCircular = true,
		onActivated = props.onBack,
		LayoutOrder = layoutOrder,
		testId = "GroupSidebar.Back",
	})
end

local function createAction(props, create)
	return React.createElement(Foundation.View, {
		tag = "row align-y-center auto-xy",
		LayoutOrder = 3,
	}, {
		Tooltip = React.createElement(Foundation.Tooltip, { title = props.createLabel or "" }, {
			Create = create,
		}),
	})
end

local function CompactHeaderBar(props)
	return React.createElement(Foundation.View, {
		tag = "col size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
		testId = "GroupSidebar.Header",
	}, {
		Bar = React.createElement(
			Foundation.View,
			{ tag = "row align-y-center gap-small size-full-1400 padding-x-medium", LayoutOrder = 1 },
			{
				Back = backButton(props, 1),
				Label = React.createElement(
					Foundation.View,
					{ tag = "row align-y-center fill size-0-full", LayoutOrder = 2 },
					{
						Title = React.createElement(Foundation.Text, {
							Text = props.title,
							tag = "size-full-0 auto-y text-heading-medium text-align-x-left text-truncate-end content-emphasis",
							testId = "GroupSidebar.Title",
						}),
					}
				),
				Actions = createAction(
					props,
					React.createElement(Foundation.IconButton, {
						icon = IconName.PlusSmall,
						size = Foundation.Enums.InputSize.Medium,
						variant = Foundation.Enums.ButtonVariant.Utility,
						isCircular = true,
						onActivated = props.onCreate,
						isDisabled = not props.canCreate,
						testId = "GroupSidebar.Create",
					})
				),
			}
		),
		Divider = React.createElement(
			Foundation.View,
			{ tag = "size-full-0 auto-y padding-x-large padding-top-xsmall", LayoutOrder = 2 },
			{
				Line = React.createElement(Foundation.Divider, {}),
			}
		),
	})
end

local function GroupSidebarHeaderBar(props)
	local tokens = Foundation.Hooks.useTokens()
	if props.isCompactTouch then
		return React.createElement(CompactHeaderBar, props)
	end
	local udim = UDim.new(0, tokens.Padding.Medium)
	return React.createElement(Foundation.View, {
		tag = "col size-full-0 auto-y",
		padding = { top = udim, left = udim, right = udim },
		LayoutOrder = props.LayoutOrder,
		testId = "GroupSidebar.Header",
	}, {
		Bar = React.createElement(
			Foundation.View,
			{ tag = "row align-y-center size-full-1000 padding-left-xsmall padding-right-small", LayoutOrder = 1 },
			{
				Back = React.createElement(Foundation.View, {
					tag = "size-1000-1000",
					LayoutOrder = 1,
				}, {
					Button = backButton(props),
				}),
				Label = React.createElement(
					Foundation.View,
					{ tag = "fill size-0-full padding-x-small", LayoutOrder = 2 },
					{
						Title = React.createElement(Foundation.Text, {
							Text = props.title,
							tag = "size-full text-title-large text-align-x-left text-truncate-end content-emphasis",
							testId = "GroupSidebar.Title",
						}),
					}
				),
				Actions = createAction(
					props,
					React.createElement(Foundation.View, {
						tag = "col align-x-center align-y-center size-600-600 radius-small",
						onActivated = if props.canCreate then props.onCreate else nil,
						isDisabled = not props.canCreate,

						GroupTransparency = if props.canCreate then nil else 0.5,
						testId = "GroupSidebar.Create",
					}, {
						Icon = React.createElement(Foundation.Icon, {
							name = IconName.PlusSmall,
							size = Foundation.Enums.IconSize.Large,

							style = tokens.Color.Content.Emphasis,
						}),
					})
				),
			}
		),
		Divider = React.createElement(Foundation.View, {
			tag = "size-full-0 auto-y",
			padding = {
				top = udim,
				left = UDim.new(0, tokens.Padding.XSmall),
				right = UDim.new(0, tokens.Padding.XSmall),
			},
			LayoutOrder = 2,
		}, {
			Line = React.createElement(Foundation.Divider, {}),
		}),
	})
end

return GroupSidebarHeaderBar