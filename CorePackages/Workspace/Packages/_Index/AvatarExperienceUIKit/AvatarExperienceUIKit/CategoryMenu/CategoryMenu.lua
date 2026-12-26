local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Badge = Foundation.Badge
local Coachmark = Foundation.Coachmark
local IconButton = Foundation.IconButton
local View = Foundation.View
local BadgeVariant = Foundation.Enums.BadgeVariant
local InputSize = Foundation.Enums.InputSize
local IconVariant = Foundation.Enums.IconVariant
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCategoryMenuVisualFixes = AvatarExperienceFlags.FFlagAXCategoryMenuVisualFixes
local FFlagAXMigrateAllTabToSduiDev = AvatarExperienceFlags.FFlagAXMigrateAllTabToSduiDev
local defineFastFlag = game:DefineFastFlag("AXCategoryMenuBadgePositionTokens2", false)

local TabGroup = require(AvatarExperienceUIKit.TabGroup.TabGroup)

local CategoryMenuButtonsLocationEnum = require(script.Parent.CategoryMenuButtonsLocationEnum)

local layout = {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalFlex = Enum.UIFlexAlignment.Fill,
}

local layout2 = {
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
}

local flexItem = { FlexMode = Enum.UIFlexMode.Fill }

local function CategoryMenuButtonGroup(props)
	local tokens = if defineFastFlag then Foundation.Hooks.useTokens() else nil
	local backgroundColor3 = props.BackgroundColor3
	local backgroundTransparency = props.BackgroundTransparency
	local children = React.useMemo(function()
		local children = {
			FlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.None }),
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		}
		if props.buttons then
			for layoutOrder, button in props.buttons do
				local text = `Button-{button.id}`
				if defineFastFlag then
					local badgeCount = button.badgeCount
					local flag = typeof(badgeCount) == "number" and badgeCount > 0

					local v
					if FFlagAXMigrateAllTabToSduiDev then
						v = IconVariant.Regular
					else
						v = IconVariant.Filled
					end
					local iconVariant = button.iconVariant or v

					children[text] = React.createElement(View, {
						LayoutOrder = layoutOrder,
						AutomaticSize = Enum.AutomaticSize.XY,
					}, {
						IconButton = React.createElement(IconButton, {
							onActivated = button.onActivated,
							icon = { name = button.icon, variant = iconVariant },
							size = InputSize.Medium,
							isDisabled = button.isDisabled,
							BackgroundColor3 = backgroundColor3,
							BackgroundTransparency = if backgroundTransparency ~= nil then backgroundTransparency else 1,
						}),

						CountBadge = if flag
							then React.createElement(Badge, {
								text = badgeCount > 99 and "99+" or tostring(badgeCount),
								variant = BadgeVariant.Contrast,
								AnchorPoint = Vector2.new(1, 0),

								Position = if tokens
									then UDim2.new(1, tokens.Gap.XXSmall, 0, -tokens.Gap.XXSmall)
									else UDim2.new(1, 0, 0, -4),
								ZIndex = 2,
							})
							else nil,
					})
				else
					children[text] = React.createElement(IconButton, {
						onActivated = button.onActivated,
						LayoutOrder = layoutOrder,
						icon = { name = button.icon, variant = IconVariant.Filled },
						size = InputSize.Small,
						isDisabled = button.isDisabled,
						BackgroundColor3 = backgroundColor3,
						BackgroundTransparency = if backgroundTransparency ~= nil then backgroundTransparency else 1,
					})
				end
			end
		end
		return children
	end, { props.buttons, backgroundColor3, backgroundTransparency, tokens })

	local padding
	if defineFastFlag then
		local paddingRight = props.paddingRight
		padding = React.useMemo(function()
			return if paddingRight then { right = paddingRight } else nil
		end, { paddingRight })
	end

	return React.createElement(View, {
		AutomaticSize = Enum.AutomaticSize.XY,
		LayoutOrder = props.LayoutOrder,
		padding = padding,
	}, children)
end

local function CategoryMenu(props, ref)
	local ref2 = React.useRef(nil)
	local tokens = Foundation.Hooks.useTokens()

	local controllerRef
	if FFlagAXCategoryMenuVisualFixes then
		local ref3 = React.useRef(nil)
		controllerRef = ref3
		local ref4 = React.useRef(false)
		React.useEffect(function()
			if not ref4.current then
				ref4.current = true
				return
			end
			local current = ref3.current
			if current then
				current.setOffset(0)
			end
		end, { props.activeCategoryId })
	end

	local activeTooltipIdx = props.activeTooltipIdx
	local tooltips = props.tooltips
	local tooltip = if activeTooltipIdx and tooltips then tooltips[activeTooltipIdx] else nil
	local items = React.useMemo(function()
		local result = {}
		if tooltip then
			for _, category in props.categories do
				if category.id == tooltip.anchorId then
					local clone = table.clone(category)
					clone.ref = ref2
					table.insert(result, clone)
				else
					table.insert(result, category)
				end
			end
			return result
		end
		return props.categories
	end, { props.categories, tooltip })

	local v
	if props.categoryBackgroundStyle then
		v = props.categoryBackgroundStyle
	else
		v = tokens.Color.Common.NavigationBar
	end

	local v2
	if props.subcategoryBackgroundStyle then
		v2 = props.subcategoryBackgroundStyle
	else
		v2 = tokens.Color.Common.NavigationBar
	end

	local v3
	if props.buttonsLocation then
		v3 = props.buttonsLocation
	else
		v3 = CategoryMenuButtonsLocationEnum.SubcategoriesStart
	end

	local hasButtons = if props.buttons then #props.buttons > 0 else false

	local udim = if defineFastFlag then UDim.new(0, tokens.Padding.Medium) else nil

	local subcategories = props.subcategories
	local v4 = if subcategories then #subcategories > 0 else false
	return React.createElement(View, {
		ref = ref,
		Position = props.Position,
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		layout = layout2,
	}, {
		CategoryRow = React.createElement(View, {
			LayoutOrder = 1,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			layout = layout,
		}, {
			ButtonsStart = if hasButtons and v3 == CategoryMenuButtonsLocationEnum.CategoriesStart
				then React.createElement(CategoryMenuButtonGroup, {
					LayoutOrder = 1,
					buttons = props.buttons,
					BackgroundColor3 = v.Color3,
					BackgroundTransparency = v.Transparency,
				})
				else nil,

			Categories = React.createElement(View, {
				LayoutOrder = 2,
				Size = UDim2.new(0, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				flexItem = flexItem,
			}, {
				TabGroup = React.createElement(TabGroup, {
					items = items,
					activeTabId = props.activeCategoryId,
					onTabActivated = props.onCategoryActivated,
					tabFontStyle = props.categoryFontStyle,
					tabPadding = props.categoryPadding,
					tabTextStyle = props.categoryTextStyle,
					tabActiveTextStyle = props.categoryActiveTextStyle,
					BackgroundColor3 = v.Color3,
					BackgroundTransparency = v.Transparency,
				}),
			}),
			ButtonsEnd = if hasButtons and v3 == CategoryMenuButtonsLocationEnum.CategoriesEnd
				then React.createElement(CategoryMenuButtonGroup, {
					LayoutOrder = 3,
					buttons = props.buttons,
					BackgroundColor3 = v.Color3,
					BackgroundTransparency = v.Transparency,
					paddingRight = udim,
				})
				else nil,
		}),

		SubcategoryRow = if v4 or hasButtons
			then React.createElement(View, {
				LayoutOrder = 2,
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				layout = layout,
			}, {
				ButtonsStart = if hasButtons and v3 == CategoryMenuButtonsLocationEnum.SubcategoriesStart
					then React.createElement(CategoryMenuButtonGroup, {
						LayoutOrder = 1,
						buttons = props.buttons,
						BackgroundColor3 = v2.Color3,
						BackgroundTransparency = v2.Transparency,
					})
					else nil,

				Subcategories = if v4
					then React.createElement(View, {
						LayoutOrder = 2,
						Size = UDim2.new(0, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						flexItem = flexItem,
					}, {
						TabGroup = React.createElement(TabGroup, {
							items = subcategories or {},
							activeTabId = props.activeSubcategoryId,
							onTabActivated = props.onSubcategoryActivated,
							tabFontStyle = props.subcategoryFontStyle,
							tabPadding = props.subcategoryPadding,
							tabTextStyle = props.subcategoryTextStyle,
							tabActiveTextStyle = props.subcategoryActiveTextStyle,
							BackgroundColor3 = v2.Color3,
							BackgroundTransparency = v2.Transparency,
							controllerRef = controllerRef,
						}),
					})
					else nil,

				ButtonsEnd = if hasButtons and v3 == CategoryMenuButtonsLocationEnum.SubcategoriesEnd
					then React.createElement(CategoryMenuButtonGroup, {
						LayoutOrder = 3,
						buttons = props.buttons,
						BackgroundColor3 = v2.Color3,
						BackgroundTransparency = v2.Transparency,
						paddingRight = udim,
					})
					else nil,
			})
			else nil,

		ToolTip = if tooltip
			then React.createElement(Coachmark, {
				LayoutOrder = 3,
				title = tooltip.title,
				text = tooltip.text,
				isOpen = tooltip.isOpen,
				side = tooltip.side or PopoverSide.Bottom,
				align = tooltip.align or PopoverAlign.Center,
				anchorRef = ref2,
				onClose = tooltip.onClose,
				actions = tooltip.actions,
			})
			else nil,
	})
end

return React.forwardRef(CategoryMenu)