local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Icon = BuilderIcons.Icon

local ButtonVariant = require(Foundation.Enums.ButtonVariant)

local InputSize = require(Foundation.Enums.InputSize)

local LinkVariant = require(Foundation.Enums.LinkVariant)

local ComponentsIcon = require(Foundation.Components.Icon)
local IconButton = require(Foundation.Components.IconButton)
local Link = require(Foundation.Components.Link)
local Menu = require(Foundation.Components.Menu)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local BreadcrumbAccessory = require(script.Parent.BreadcrumbAccessory)

local useBreadcrumbVariants = require(script.Parent.useBreadcrumbVariants)

local useTokens = require(Foundation.Providers.Style.useTokens)

local v = {
	size = InputSize.Medium,
	testId = "--foundation-breadcrumb",
}

local function BreadcrumbItem(props)
	local item = props.item
	local variantProps = props.variantProps
	local testId = props.testId

	local text
	if props.isCurrent or item.onActivated == nil then
		text = React.createElement(Text, {
			Text = item.text,
			tag = if props.isCurrent then variantProps.current.tag else variantProps.label.tag,
			LayoutOrder = 1,
			testId = `{testId}--text`,
		})
	else
		text = React.createElement(Link, {
			text = item.text,
			onActivated = item.onActivated,
			variant = LinkVariant.Standard,
			size = props.size,
			hasUnderline = false,
			LayoutOrder = 1,
			testId = `{testId}--link`,
		})
	end

	return React.createElement(View, {
		tag = variantProps.item.tag,
		ref = item.ref,
		onActivated = if props.hasDropdown then props.onDropdownActivated else nil,
		LayoutOrder = props.LayoutOrder,
		testId = testId,
	}, {
		Leading = if item.leading ~= nil
			then React.createElement(BreadcrumbAccessory, {
				config = item.leading,
				variant = variantProps.accessory,
				LayoutOrder = 1,
				testId = `{testId}--leading`,
			})
			else nil,

		ItemText = React.createElement(View, {
			tag = variantProps.itemText.tag,
			LayoutOrder = 2,
		}, {
			Text = text,
			Chevron = if props.hasDropdown
				then React.createElement(ComponentsIcon, {
					name = Icon.ChevronLargeDown,
					size = variantProps.accessory.iconSize,
					style = variantProps.accessory.style,
					LayoutOrder = 2,
					testId = `{testId}--chevron`,
				})
				else nil,
		}),
	})
end

local function Breadcrumb(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local variantProps = useBreadcrumbVariants(tokens, result.size)

	local index = #result.items
	local flag = index > 4
	local ref2 = React.useRef(nil)
	local isOpen, setIsOpen = React.useState(false)

	React.useEffect(function()
		if not flag then
			setIsOpen(false)
		end
	end, { flag })

	local onActivated = React.useCallback(function()
		setIsOpen(function(flag)
			return not flag
		end)
	end, {})
	local onPressedOutside = React.useCallback(function()
		setIsOpen(false)
	end, {})

	local onActivated2 = React.useCallback(function(key)
		setIsOpen(false)
		local item = result.items[key]
		if item and item.onActivated then
			item.onActivated()
		end
	end, { result.items })

	local result2 = React.useMemo(function()
		if flag then
			return {
				{ item = result.items[1], index = 1 },
				{ overflow = true },
				{ item = result.items[index], index = index },
			}
		end
		local result2 = {}
		for index2, item in result.items do
			table.insert(result2, { item = item, index = index2 })
		end
		return result2
	end, { result.items, index, flag })

	local items = React.useMemo(function()
		local result3 = {}
		if flag then
			for i = 2, index - 1 do
				local item = result.items[i]
				table.insert(result3, {
					id = i,
					text = item.text,
					isDisabled = item.onActivated == nil,
				})
			end
		end
		return result3
	end, { result.items, index, flag })

	local children = {}
	for i, v2 in result2 do
		if v2.overflow then
			children.Overflow = React.createElement(IconButton, {
				icon = Icon.ThreeDotsHorizontal,
				onActivated = onActivated,
				ref = ref2,
				size = variantProps.overflow.size,
				variant = ButtonVariant.Standard,
				LayoutOrder = 2 * i - 1,
				testId = `{result.testId}--overflow`,
			})
		else
			local item = v2.item
			local index2 = v2.index
			local isCurrent = index2 == index
			children[`Item{index2}`] = React.createElement(BreadcrumbItem, {
				item = item,
				isCurrent = isCurrent,
				hasDropdown = isCurrent and result.onDropdownActivated ~= nil,
				onDropdownActivated = if isCurrent then result.onDropdownActivated else nil,
				size = result.size,
				variantProps = variantProps,
				LayoutOrder = 2 * i - 1,
				testId = item.testId or `{result.testId}--item-{index2}`,
			})
		end

		if i ~= #result2 then
			local v3 = v2.overflow and "overflow" or v2.index
			children[`Separator{v3}`] = React.createElement(View, {
				tag = variantProps.separator.tag,
				LayoutOrder = 2 * i,
				testId = `{result.testId}--separator-{v3}`,
			}, {
				Slash = React.createElement(Text, {
					Text = "/",
					tag = variantProps.separator.textTag,
					LayoutOrder = 1,
					testId = `{result.testId}--separator-{v3}--text`,
				}),
			})
		end
	end

	if flag then
		children.OverflowMenu = React.createElement(Menu, {
			isOpen = isOpen,
			items = items,
			size = result.size,
			anchorRef = ref2,
			onActivated = onActivated2,
			onPressedOutside = onPressedOutside,
			LayoutOrder = #result2 * 2,
			testId = `{result.testId}--overflow-menu`,
		})
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = variantProps.container.tag,
			ref = ref,
		}),
		children
	)
end

return React.memo(React.forwardRef(Breadcrumb))