local UserInputService = game:GetService("UserInputService")

local appShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = appShortcutBar.Parent
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local UIBlox = require(parent.UIBlox)
local useFocusedTextBox = require(parent.FocusNavigationUtils).useFocusedTextBox
local ShortcutBar = UIBlox.App.Navigation.ShortcutBar
local defineFastFlag = game:DefineFastFlag("DisableAppShortcutBarAndroidTV", false)

local FFlagEnableStickyShortcutBarOnAllPlatformsIxpEnabled = require(appShortcutBar.Flags).FFlagEnableStickyShortcutBarOnAllPlatformsIxpEnabled
local FFlagUnifyShortcutBarUnifiedIXPExposure = require(parent.SharedFlags).FFlagUnifyShortcutBarUnifiedIXPExposure
local useStickyShortcutBarExposureLogging = require(appShortcutBar.Hooks.useStickyShortcutBarExposureLogging)

function AppShortcutBar(props)
	local position = if props.Position then props.Position else UDim2.fromScale(0.5, 0)
	local anchorPoint = if props.AnchorPoint then props.AnchorPoint else Vector2.new(0.5, 0)
	local focusedTextBox = useFocusedTextBox()
	local lastInput = Responsive.useLastInput()
	local state, setState = React.useState(
		lastInput ~= Responsive.Input.Directional
			or UserInputService:GamepadSupports(UserInputService:GetLastInputType(), Enum.KeyCode.Thumbstick1)
	)

	if defineFastFlag then
		React.useEffect(function()
			local lastInputTypeChangedConnection = UserInputService.LastInputTypeChanged:Connect(function()
				setState(
					lastInput ~= Responsive.Input.Directional or UserInputService:GamepadSupports(
						UserInputService:GetLastInputType(),
						Enum.KeyCode.Thumbstick1
					)
				)
			end)
			return function()
				lastInputTypeChangedConnection:Disconnect()
			end
		end, { lastInput })
	end

	local v = #props.items > 0 and not focusedTextBox and (not defineFastFlag or state)
	local flag = not Responsive.useBreakpointXOrSmaller(Responsive.Keys.Small)
	local flag2 = not Responsive.useBreakpointYOrSmaller(Responsive.Keys.XSmall)
	local v2 = v and flag and flag2

	if FFlagEnableStickyShortcutBarOnAllPlatformsIxpEnabled and not FFlagUnifyShortcutBarUnifiedIXPExposure then
		useStickyShortcutBarExposureLogging(v2)
	end

	return React.createElement(
		"Frame",
		{
			Position = UDim2.fromScale(0, 0),
			Size = if props.Size then props.Size else UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		},
		if v2 then React.createElement(ShortcutBar, {
			items = props.items,
			position = position,
			anchorPoint = anchorPoint,
		}) else nil
	)
end

return AppShortcutBar