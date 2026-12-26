local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local Foundation = require(parent.Foundation)
local Menu = Foundation.Menu
local InputSize = Foundation.Enums.InputSize
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign

local udim = UDim.new(0, 300)

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function DropdownMenu(props)
	local isOpen = props.isOpen
	local onClose = props.onClose

	local eventHandlers = React.useMemo(function()
		local byNavigateBack = {}
		byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(function(object)
				onClose()
				object:cancel()
			end),
		}
		return byNavigateBack
	end, { onClose })

	local ref = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isFocusable = isOpen,
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	local items = React.useMemo(function()
		return Cryo.List.map(props.items, function(item)
			local onActivated = item.onActivated
			if not onActivated then
				return item
			end
			return Cryo.Dictionary.join(item, {
				onActivated = function(p)
					onClose()
					onActivated(p)
				end,
			})
		end)
	end, { props.items, onClose })

	if not isOpen then
		return nil
	end

	return React.createElement(Menu, {
		isOpen = props.isOpen,
		anchorRef = props.anchorRef,
		width = props.width or udim,
		size = props.size or InputSize.Medium,
		side = props.side or PopoverSide.Bottom,
		align = props.align or PopoverAlign.End,
		onPressedOutside = onClose,
		onActivated = onClose,
		ref = ref,
		items = items,
	})
end

return DropdownMenu