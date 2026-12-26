local ChromeShared = script:FindFirstAncestor("ChromeShared")

local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local GamepadConnector = require(ChromeShared.Parent.Parent.TopBar.Components.GamepadConnector)

local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local shortcutBar = UIBlox.App.Navigation.ShortcutBar
local Chrome = require(CorePackages.Workspace.Packages.Chrome)
local Constants = require(ChromeShared.Unibar.Constants)
local ViewportUtil = require(ChromeShared.Service.ViewportUtil)
local useObservableValue = require(ChromeShared.Hooks.useObservableValue)
local useTokens = Foundation.Hooks.useTokens
local useDrawerAnimating = require(CorePackages.Workspace.Packages.Drawer).Hooks.useDrawerAnimating

local Service = require(ChromeShared.Service)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial
local FFlagGamepadIconSupportCheck = SharedFlags.FFlagGamepadIconSupportCheck
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)
local FFlagEnableDrawerAnimatingHook = SharedFlags.FFlagEnableDrawerAnimatingHook

local getSideSheetVisibility = require(CorePackages.Workspace.Packages.InExperienceSideSheet).getSideSheetVisibility

function ChromeShortcutBar(_)
	local state, setState = React.useState({})
	local state2, setState2 = React.useState({})
	local state3, setState3 = React.useBinding(false)
	local tokens = useTokens()

	local observableValue = useObservableValue(ViewportUtil.screenSize)
	local ref = React.useRef(0)

	local function checkOverflow()
		if ref.current > observableValue.X then
			local index = 1

			for k, state4 in state do
				if state4.displayPriority <= state[index].displayPriority then
					index = k
				end
			end

			local clone = table.clone(state)
			table.remove(clone, index)
			setState2(clone)
		end
	end

	React.useEffect(function()
		setState2({})
		checkOverflow()
	end, { observableValue })

	React.useEffect(function()
		local function updateShortcuts()
			if FFlagGamepadIconSupportCheck and not GamepadConnector:getGamepadActive():get() then
				return
			end
			local currentShortcuts = Service:getCurrentShortcuts()
			setState(currentShortcuts)
			setState2({})
		end

		Service:onShortcutBarChanged():connect(updateShortcuts)
		if FFlagGamepadIconSupportCheck then
			UserInputService.LastInputTypeChanged:Connect(updateShortcuts)
		end

		if not isSpatial() then
			local showTopBar = GamepadConnector:getShowTopBar()
			local gamepadActive = GamepadConnector:getGamepadActive()

			if FFlagEnableConsoleExpControls then
				local function shouldHideShortcutBar() -- 1 equivalent call inferred from this helper
					Service:setHideShortcutBar("TopBar", not showTopBar:get() or not gamepadActive:get())
				end
				shouldHideShortcutBar() -- inferred equivalent call
				showTopBar:connect(shouldHideShortcutBar)
				gamepadActive:connect(shouldHideShortcutBar)
			else
				local function shouldShowShortcutBar()
					setState3(showTopBar:get() and gamepadActive:get())
				end

				showTopBar:connect(shouldShowShortcutBar)
				gamepadActive:connect(shouldShowShortcutBar)
			end
		end
	end, {})

	if isSideSheetEnabled and FFlagEnableDrawerAnimatingHook then
		local sideSheetVisibility = getSideSheetVisibility(false)

		local drawerAnimating = useDrawerAnimating()

		React.useEffect(function()
			Service:setHideShortcutBar("SideSheet", sideSheetVisibility or drawerAnimating)
		end, { sideSheetVisibility, drawerAnimating })
	end

	local state4 = if #state2 > 0 then state2 else state
	local items = {}

	for _, state5 in state4 do
		if not state5.label then
			continue
		end
		local item = { icon = "", text = "" }
		if state5.icon then
			item.icon = state5.icon
		end
		item.text = state5.label

		table.insert(items, item)
	end

	return ReactRoblox.createPortal({
		Name = React.createElement("ScreenGui", {
			Name = "ShortcutBar",
			DisplayOrder = Constants.SHORTCUTBAR_DISPLAYORDER,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Enabled = if FFlagEnableConsoleExpControls then nil else state3,
		}, {
			React.createElement("Frame", {
				Name = "ShortcutBarWrapper",
				AutomaticSize = Enum.AutomaticSize.XY,
				Position = UDim2.new(0.5, 0, 1, if tokens then -tokens.Gap.Medium else 0),
				AnchorPoint = Vector2.new(0.5, 1),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				[React.Change.AbsoluteSize] = function(guiObject)
					ref.current = guiObject.AbsoluteSize.X
					checkOverflow()
				end,
			}, {
				Layout = React.createElement("UIListLayout"), React.createElement(shortcutBar, {
					items = items,
				}),
			}),
		}),
	}, CoreGui)
end

return ChromeShortcutBar