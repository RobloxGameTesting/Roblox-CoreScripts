local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")

local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent

local React = require(parent.React)
local AppBlox = require(parent.AppBlox)
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Responsive = require(parent.Responsive)

local FFlagLuaAppCollectionHeaderMenuFocusFix = require(parent.SharedFlags).FFlagLuaAppCollectionHeaderMenuFocusFix

local NavigateBack = FocusNavigationUtils.FocusNavigationEventNameEnum.NavigateBack
local NavigateBacks = {
	[Enum.KeyCode.ButtonB] = NavigateBack,
	[Enum.KeyCode.Escape] = NavigateBack,
}

local function useMenuKey() -- 1 equivalent call inferred from this helper
	local result = React.useState(function()
		return `collection-header-menu-{HttpService:GenerateGUID(false)}`
	end)
	return result
end

local function useMenuFocusNavigation(menuKey: string)
	local state
	local setState
	local lastInput
	if not FFlagLuaAppCollectionHeaderMenuFocusFix then
		state, setState = React.useState(nil)
		lastInput = Responsive.useLastInput()
	end

	local callback = React.useCallback(function()
		AppBlox.getOverflowMenuSignalStore().closeMenu(menuKey)
	end, { menuKey })

	React.useEffect(function()
		return callback
	end, { callback })

	local eventMap = ReactFocusNavigation.useEventMap(NavigateBacks)
	local result = React.useMemo(function()
		return {
			[NavigateBack] = {
				handler = InputHandlers.onRelease(if FFlagLuaAppCollectionHeaderMenuFocusFix then function(object)
					object:cancel()
					callback()
				end else callback),
			},
		}
	end, { callback })
	local eventHandlerMap = ReactFocusNavigation.useEventHandlerMap(result, eventMap)

	if not FFlagLuaAppCollectionHeaderMenuFocusFix then
		React.useEffect(function()
			if state and lastInput == Responsive.Input.Directional then
				GuiService:Select(state)
			end
		end, { state, lastInput })

		React.useEffect(function()
			if not state then
				return nil
			end
			local flag = false
			local function onSelectionChanged() -- 1 equivalent call inferred from this helper
				local selectedCoreObject = GuiService.SelectedCoreObject
				if selectedCoreObject and selectedCoreObject:IsDescendantOf(state) then
					flag = true
				elseif flag then
					callback()
				end
			end
			onSelectionChanged() -- inferred equivalent call
			local selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
				:Connect(onSelectionChanged)
			return function()
				selectedCoreObjectChangedConnection:Disconnect()
			end
		end, { state, callback })
	end

	return React.useCallback(function(p)
		if type(eventHandlerMap) == "function" then
			eventHandlerMap(p)
		end
		if not FFlagLuaAppCollectionHeaderMenuFocusFix then
			setState(p)
		end
	end, { eventHandlerMap })
end

local function CollectionHeaderMenu(props)
	local menuKey = useMenuKey() -- inferred equivalent call
	local setFocusRef = useMenuFocusNavigation(menuKey)

	return React.createElement(AppBlox.OverflowMenu, {
		anchorPoint = props.anchorPoint,
		menuKey = menuKey,
		menuItems = props.menuItems,
		setFocusRef = setFocusRef,
		hasOverflowButton = true,
		shouldShowAnchor = true,
		buttonTag = "auto-xy",
	})
end

return React.memo(CollectionHeaderMenu)