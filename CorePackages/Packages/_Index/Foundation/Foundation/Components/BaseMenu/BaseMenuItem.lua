local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Logger = require(Foundation.Utility.Logger)
local React = require(parent.React)

local Constants = require(Foundation.Constants)

local Icon = require(Foundation.Components.Icon)
local Popover = require(Foundation.Components.Popover)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local useTokens = require(Foundation.Providers.Style.useTokens)

local useBindable = require(Foundation.Utility.useBindable)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local ReactUtils = require(parent.ReactUtils)
local useComposedRef = ReactUtils.useComposedRef

local InputSize = require(Foundation.Enums.InputSize)
local PopoverAlign = require(Foundation.Enums.PopoverAlign)
local PopoverSide = require(Foundation.Enums.PopoverSide)
local Radius = require(Foundation.Enums.Radius)

local BaseMenuItemAccessory = require(script.Parent.BaseMenuItemAccessory)
local BaseMenuContext = require(script.Parent.BaseMenuContext)
local BaseMenuScrollContainer = require(script.Parent.BaseMenuScrollContainer)

local useBaseMenuItemVariants = require(script.Parent.useBaseMenuItemVariants)
local useMenuItemHover = require(script.Parent.useMenuItemHover)

local v = { isChecked = false }

local function resolveAccessory(iconName) -- 2 equivalent calls inferred from this helper
	if iconName == nil then
		return nil
	end
	if type(iconName) == "string" then
		return { iconName = iconName }
	end
	return iconName
end

local function getContainerPadding(container, flag: boolean)
	local check = if flag then container.paddingLeftWithCheck else container.paddingLeftWithoutCheck
	return {
		left = UDim.new(0, check or 0),
		right = UDim.new(0, container.paddingRight or 0),
	}
end

local function BaseMenuItem(p, p2)
	local result = withDefaults(p, v)
	local baseMenu = React.useContext(BaseMenuContext)

	local hasLeading = if result.menuHasLeading ~= nil then result.menuHasLeading else baseMenu.hasLeading == true
	local v2 = if result.menuHasCheck ~= nil then result.menuHasCheck else result.isChecked == true

	local tokens = useTokens()
	local size = result.size or baseMenu.size
	local depth = baseMenu.depth

	local isSubmenu = result.children ~= nil
	local isOpen = isSubmenu and baseMenu.hoverOpenPath[depth] == result.id

	local accessory = resolveAccessory(result.leading or result.icon) -- inferred equivalent call
	local accessory2 = resolveAccessory(result.trailing) -- inferred equivalent call
	local hasMaxHeight = baseMenu.maxHeight ~= nil
	local baseMenuItemVariants = useBaseMenuItemVariants(tokens, size, hasMaxHeight)

	local ref = React.useRef(nil)
	local flag = result.isChecked == true and not isSubmenu
	local hasLeading2, setHasLeading = React.useState(false)
	local setHasLeading2 = React.useCallback(function()
		setHasLeading(true)
	end, {})

	local flag2 = accessory ~= nil
	React.useEffect(function()
		if flag2 and baseMenu.setHasLeading then
			baseMenu.setHasLeading()
		end
	end, { flag2, baseMenu.setHasLeading })

	useMenuItemHover({
		itemRef = ref,
		id = result.id,
		depth = depth,
		isSubmenu = isSubmenu,
		isDisabled = result.isDisabled,
		hoverOpenAtDepth = baseMenu.hoverOpenAtDepth,
		hoverCloseAtDepth = baseMenu.hoverCloseAtDepth,
	})

	local onActivated = React.useCallback(
		function()
			if isSubmenu then
				if result.isDisabled then
					return
				end

				if baseMenu.hoverOpenAtDepth and not isOpen then
					baseMenu.hoverOpenAtDepth(depth, result.id, true)
				end
			else
				if baseMenu.hoverReset then
					baseMenu.hoverReset()
				end

				local onActivated = if result.onActivated then result.onActivated else baseMenu.onActivated

				if onActivated then
					onActivated(result.id)
				else
					Logger:warning("Menu should have either onActivated on itself or on all of its children")
				end

				if depth > 1 and baseMenu.onNestedLeafActivated then
					baseMenu.onNestedLeafActivated()
				end
			end
		end,
		{
			isSubmenu,
			result.isDisabled,
			isOpen,
			depth,
			result.id,
			result.onActivated,
			baseMenu.onActivated,
			baseMenu.onNestedLeafActivated,
			baseMenu.hoverOpenAtDepth,
			baseMenu.hoverReset,
		}
	)

	local onPressedOutside = React.useCallback(function()
		if baseMenu.hoverReset then
			baseMenu.hoverReset()
		end
	end, { baseMenu.hoverReset })

	local maxHeight = useBindable(baseMenu.maxHeight)

	local cursor = React.useMemo(function()
		return {
			radius = UDim.new(0, tokens.Radius.Small),
			offset = tokens.Size.Size_200,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { tokens })

	local ref2 = useComposedRef(ref, p2)

	local containerPadding = getContainerPadding(baseMenuItemVariants.container, v2)
	local layout = {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}
	local gap = baseMenuItemVariants.wrapper and baseMenuItemVariants.wrapper.gap or 0

	local check
	if v2 then
		check = React.createElement(View, {
			LayoutOrder = 1,
			tag = `{baseMenuItemVariants.slotAlign.tag} {baseMenuItemVariants.check.tag}`,
			testId = `{result.testId}--check-column`,
		}, {
			Check = if flag
				then React.createElement(Icon, {
					name = BuilderIcons.Icon.Check,
					style = baseMenuItemVariants.check.style,
					size = baseMenuItemVariants.check.size,
					testId = `{result.testId}--checkmark`,
				})
				else nil,
		})
	end

	local leading
	if accessory ~= nil then
		leading = React.createElement(BaseMenuItemAccessory, {
			LayoutOrder = 1,
			accessory = accessory,
			iconVariant = baseMenuItemVariants.icon,
			size = size,
			tokens = tokens,
			testId = `{result.testId}--leading`,
		})
	elseif hasLeading then
		leading = React.createElement(View, {
			LayoutOrder = 1,
			tag = `{baseMenuItemVariants.slotAlign.tag} {baseMenuItemVariants.icon.tag}`,
		})
	end

	local title = React.createElement(Text, {
		LayoutOrder = 2,
		Text = result.text,
		tag = baseMenuItemVariants.text.tag,
	})

	local trailing
	if isSubmenu then
		trailing = React.createElement(Icon, {
			LayoutOrder = 3,
			name = BuilderIcons.Icon.ChevronSmallRight,
			style = baseMenuItemVariants.check.style,
			size = baseMenuItemVariants.chevron.size,
			testId = `{result.testId}--chevron`,
		})
	elseif accessory2 ~= nil then
		trailing = React.createElement(BaseMenuItemAccessory, {
			LayoutOrder = 3,
			accessory = accessory2,
			iconVariant = baseMenuItemVariants.icon,
			size = size,
			tokens = tokens,
			testId = `{result.testId}--trailing`,
		})
	end

	local element = React.createElement(
		View,
		withCommonProps(result, {
			GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
			isDisabled = result.isDisabled,
			onActivated = onActivated,
			selection = {
				Selectable = not result.isDisabled,
			},
			cursor = cursor,
			tag = baseMenuItemVariants.container.tag,
			padding = containerPadding,
			layout = layout,
			ref = ref2,
		}),
		{
			Check = check,
			Wrapper = React.createElement(View, {
				LayoutOrder = 2,
				tag = "auto-xy",
				flexItem = { FlexMode = Enum.UIFlexMode.Fill },
				layout = {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, gap),
					SortOrder = Enum.SortOrder.LayoutOrder,
				},
			}, {
				Leading = leading,
				Title = title,
				Trailing = trailing,
			}),
		}
	)

	local value = React.useMemo(
		function()
			return {
				onActivated = baseMenu.onActivated,
				onNestedLeafActivated = baseMenu.onNestedLeafActivated,
				size = size,
				hasLeading = hasLeading2,
				setHasLeading = setHasLeading2,
				hoverOpenPath = baseMenu.hoverOpenPath,
				hoverOpenAtDepth = baseMenu.hoverOpenAtDepth,
				hoverCloseAtDepth = baseMenu.hoverCloseAtDepth,
				hoverReset = baseMenu.hoverReset,
				depth = depth + 1,
				maxHeight = baseMenu.maxHeight,
			}
		end,
		{
			baseMenu.onActivated,
			baseMenu.onNestedLeafActivated,
			size,
			hasLeading2,
			baseMenu.hoverOpenPath,
			baseMenu.hoverOpenAtDepth,
			baseMenu.hoverCloseAtDepth,
			baseMenu.hoverReset,
			depth,
			baseMenu.maxHeight,
		}
	)

	if not isSubmenu then
		return element
	end

	local standard = tokens.Stroke.Standard
	local groupPaddingSize = baseMenuItemVariants.groupPadding.size

	local children = React.createElement(BaseMenuContext.Provider, { value = value }, result.children)

	local children2
	if hasMaxHeight then
		children2 = React.createElement(BaseMenuScrollContainer, {
			maxHeight = maxHeight,
			scrollViewProps = { tag = baseMenuItemVariants.submenuContent.tag },
		}, children)
	else
		children2 = React.createElement(View, { tag = baseMenuItemVariants.submenuContent.tag }, children)
	end

	return React.createElement(React.Fragment, nil, {
		Item = element,
		Submenu = React.createElement(Popover.Root, {
			isOpen = isOpen,
			testId = `{result.testId}--submenu`,
		}, {
			Anchor = React.createElement(Popover.Anchor, { anchorRef = ref }),
			Content = React.createElement(Popover.Content, {
				side = {
					position = PopoverSide.Right,
					offset = groupPaddingSize / 2 + standard,
				},
				align = {
					position = PopoverAlign.Start,
					offset = -groupPaddingSize,
				},
				hasArrow = false,
				onPressedOutside = onPressedOutside,
				backgroundStyle = tokens.Color.Surface.Surface_200,
				radius = Radius.Medium,
			}, children2),
		}),
	})
end

return React.memo(React.forwardRef(BaseMenuItem))