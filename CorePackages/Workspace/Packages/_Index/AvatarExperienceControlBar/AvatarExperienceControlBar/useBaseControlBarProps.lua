local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local RoactGamepad = require(parent.RoactGamepad)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

local useTokens = Foundation.Hooks.useTokens
local debounce = AvatarExperienceCommon.Utils.debounce

local FFlagAXFixVRControlBarFlicker = require(parent.AvatarExperienceFlags).FFlagAXFixVRControlBarFlicker

local ControlBarTypes = require(AvatarExperienceControlBar.ControlBarTypes)

local keyCodeSet = {
	[Enum.KeyCode.Up] = true,
	[Enum.KeyCode.Down] = true,
	[Enum.KeyCode.Left] = true,
	[Enum.KeyCode.Right] = true,
	[Enum.KeyCode.DPadDown] = true,
	[Enum.KeyCode.DPadUp] = true,
	[Enum.KeyCode.DPadLeft] = true,
	[Enum.KeyCode.DPadRight] = true,
	[Enum.KeyCode.Thumbstick1] = true,
}

local function useBaseControlBarProps(props)
	local tokens = useTokens()

	local ref = React.useRef(false)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local menuItemsRefCache = RoactGamepad.useRefCache()

	local callback = React.useCallback(function()
		local result = {}
		local childrenById = {}
		if props.config then
			for _, value in props.config do
				if value.children then
					childrenById[value.id] = value.children
				end
				value.ref = menuItemsRefCache[value.id]
				table.insert(result, value)
			end
		end
		return result, childrenById
	end, { props.config })

	local v, v2 = callback()
	local menus, setMenus = React.useState(v)
	local submenus, setSubmenus = React.useState(v2)
	local activeMenuItemId, setActiveMenuItemId = React.useState("")

	React.useEffect(function()
		local v, v3 = callback()
		setMenus(v)
		setSubmenus(v3)
	end, { callback })

	React.useEffect(function()
		if props.onActiveMenuItemChanged then
			props.onActiveMenuItemChanged(activeMenuItemId, submenus[activeMenuItemId] ~= nil)
		end
	end, { activeMenuItemId, submenus })

	local submenuItems = React.useMemo(function()
		return submenus[activeMenuItemId]
	end, { activeMenuItemId, submenus })

	local udim = React.useMemo(function(): UDim2?
		local menuItemsRef = menuItemsRefCache[activeMenuItemId]
		if menuItemsRef and menuItemsRef.current and ref2.current and ref3.current then
			local absolutePosition = menuItemsRef.current.AbsolutePosition
			local currentAbsolutePosition = ref2.current.AbsolutePosition
			local absoluteSize = ref3.current.AbsoluteSize

			local offset = absolutePosition - currentAbsolutePosition

			offset += Vector2.new(absoluteSize.X + tokens.Size.Size_50, 0)
			return UDim2.new(0, offset.X, 0, offset.Y)
		end
		return nil
	end, { activeMenuItemId })

	local callback2 = React.useCallback(
		debounce(function()
			ref.current = false
		end, 0.1),
		{}
	)

	local onMenuItemActivated = React.useCallback(function(p: string)
		setActiveMenuItemId(p == activeMenuItemId and "" or p)
		ref.current = true
		callback2()
	end, { activeMenuItemId })

	local onSubmenuItemActivated = React.useCallback(function(_: string)
		setActiveMenuItemId("")
		ref.current = true
		callback2()
	end, {})

	local onInputEnded = React.useCallback(function(input)
		if activeMenuItemId ~= "" and not ref.current and not keyCodeSet[input.KeyCode] then
			setActiveMenuItemId("")
		end
		if not FFlagAXFixVRControlBarFlicker then
			ref.current = false
		end
	end, { activeMenuItemId })

	return {
		activeMenuItemId = activeMenuItemId,
		menus = menus,
		submenus = submenus,
		submenuItems = submenuItems,
		submenuPosition = udim,
		onMenuItemActivated = onMenuItemActivated,
		onSubmenuItemActivated = onSubmenuItemActivated,
		onInputEnded = onInputEnded,
		containerRef = ref2,
		iconMenuRef = ref3,
		menuItemsRefCache = menuItemsRefCache,
		LayoutOrder = props.LayoutOrder,
	}
end

return useBaseControlBarProps