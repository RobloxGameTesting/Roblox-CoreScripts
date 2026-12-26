local GuiService = game:GetService("GuiService")

local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local AppBlox = require(parent.AppBlox)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Responsive = require(parent.Responsive)
local SharedFlags = require(parent.SharedFlags)

local getOverflowMenuSignalStore = AppBlox.getOverflowMenuSignalStore
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local GetInputModeStore = Responsive.GetInputModeStore

local FFlagLuaAppFixExplicitFeedbackConsoleTelemetry = SharedFlags.FFlagLuaAppFixExplicitFeedbackConsoleTelemetry
local FFlagLuaAppGameTileOverflowMenuFocusTransferFix = SharedFlags.FFlagLuaAppGameTileOverflowMenuFocusTransferFix

local v = { [Enum.KeyCode.ButtonStart] = FocusNavigationEventNameEnum.OpenQuickMenu }

local navigateBacks = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function useGameTileOverflowMenuFocusNavigation(p: string, current: boolean?, p2, callback)
	local state, setState = React.useState(nil)
	local ref = React.useRef(false)

	local v2, v3 = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.OpenQuickMenu] = {
				handler = InputHandlers.onRelease(function()
					getOverflowMenuSignalStore().openMenu(p)
					if FFlagLuaAppFixExplicitFeedbackConsoleTelemetry and callback then
						callback(false)
					end
				end),
			},
		}, {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function()
					getOverflowMenuSignalStore().closeMenu(p)
					if FFlagLuaAppFixExplicitFeedbackConsoleTelemetry and callback then
						callback(true)
					end
				end),
			},
		}
	end, { p, if FFlagLuaAppFixExplicitFeedbackConsoleTelemetry then callback else nil })

	local eventMap = ReactFocusNavigation.useEventMap(v)
	local eventMap2 = ReactFocusNavigation.useEventMap(navigateBacks)

	local eventHandlerMap = ReactFocusNavigation.useEventHandlerMap(v2, eventMap)

	local eventHandlerMap2 = ReactFocusNavigation.useEventHandlerMap(v3, eventMap2)

	React.useEffect(function()
		if eventHandlerMap and p2 then
			eventHandlerMap(p2.current)
		end
	end, { eventHandlerMap, p2 })

	React.useEffect(function()
		if eventHandlerMap2 then
			eventHandlerMap2(state)
		end
	end, { eventHandlerMap2, state })

	React.useEffect(function()
		local lastInputType = GetInputModeStore(false).getLastInputType(false)
		if lastInputType == Responsive.Input.Directional and current and state then
			GuiService:Select(state)
		end
	end, { state })

	local ref2 = React.useRef(current)
	React.useEffect(
		function()
			if ref2.current ~= current then
				ref2.current = current
				if not current and not ref.current then
					local overflowMenuSignalStore = getOverflowMenuSignalStore()
					if overflowMenuSignalStore.getIsMenuOpen(p) then
						local selectedCoreObject = GuiService.SelectedCoreObject

						local isDescendant = FFlagLuaAppGameTileOverflowMenuFocusTransferFix
							and state
							and selectedCoreObject
							and selectedCoreObject:IsDescendantOf(state)

						if
							p2
							and p2.current
							and selectedCoreObject
							and not selectedCoreObject:IsDescendantOf(p2.current)
							and (not FFlagLuaAppGameTileOverflowMenuFocusTransferFix or not isDescendant)
						then
							overflowMenuSignalStore.closeMenu(p)
						end
					else
						overflowMenuSignalStore.closeMenu(p)
					end
				end
			end
		end,
		{
			current,
			p,
			p2,
			if FFlagLuaAppGameTileOverflowMenuFocusTransferFix then state else nil,
		}
	)

	local callback2 = React.useCallback(function()
		if state and GuiService.SelectedCoreObject and GuiService.SelectedCoreObject:IsDescendantOf(state) then
			ref.current = true
		elseif ref.current ~= false then
			ref.current = false
			getOverflowMenuSignalStore().closeMenu(p)
		end
	end, { state, p })

	React.useLayoutEffect(function()
		local selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
			:Connect(callback2)
		callback2()

		return function()
			if selectedCoreObjectChangedConnection then
				selectedCoreObjectChangedConnection:Disconnect()
			end
		end
	end, { callback2 })

	return setState
end

return useGameTileOverflowMenuFocusNavigation