local LocalizationService = game:GetService("LocalizationService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Package = script.Parent.Parent.Parent
local React = require(Package.React)
local ReactRoblox = require(Package.ReactRoblox)
local ReactOtter = require(Package.ReactOtter)
local useState = React.useState
local useEffect = React.useEffect
local useMemo = React.useMemo

local Localization = require(Package.InExperienceLocales).Localization
local LocalizationProvider = require(Package.Localization).LocalizationProvider
local StyleProviderWithDefaultTheme = require(Package.Style).StyleProviderWithDefaultTheme

local SettingsShowSignal = require(Package.CoreScriptsCommon).SettingsShowSignal

local GetFFlagManagerAddDisplayOrderAndBackgroundDismiss = require(script.Parent.Parent.Flags.GetFFlagManagerAddDisplayOrderAndBackgroundDismiss)

local GetFFlagEnablePushNotificationsUpsellModal = require(Package.SharedFlags).GetFFlagEnablePushNotificationsUpsellModal
local GetFFlagNotificationModalSetMenuIsOpen = require(Package.SharedFlags).GetFFlagNotificationModalSetMenuIsOpen

local options = {
	stiffness = 400,
	damping = 40,
	mass = 1,
}

return function(props)
	local state, setState = useState({})
	local state2, setState2 = useState(GuiService.MenuIsOpen)

	useEffect(function()
		local connection = if GetFFlagNotificationModalSetMenuIsOpen()
			then SettingsShowSignal:connect(function(flag: boolean)
				if flag then
					if props.CloseModal then
						props.CloseModal()
					end
					setState2(true)
				else
					setState2(false)
				end
			end)
			else GuiService.MenuOpened:Connect(function()
				if props.CloseModal then
					props.CloseModal()
				end
				setState2(true)
			end)

		local menuClosedConnection = if GetFFlagNotificationModalSetMenuIsOpen()
			then nil
			else GuiService.MenuClosed:Connect(function()
				setState2(false)
			end)

		return function()
			if GetFFlagNotificationModalSetMenuIsOpen() then
				connection:disconnect()
			else
				connection:Disconnect()
				if menuClosedConnection ~= nil then
					menuClosedConnection:Disconnect()
				end
			end
		end
	end, {})

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0, function()
		if state ~= props then
			setState(props)
		end
	end)

	useEffect(function()
		local inputBeganConnection
		if props.ModalKey then
			setState(props)

			inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
				if
					(input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.ButtonB)
					and UserInputService:GetFocusedTextBox() == nil
					and props.CloseModal
				then
					props.CloseModal()
				end
			end)
		end

		return function()
			if inputBeganConnection then
				inputBeganConnection:Disconnect()
			end
		end
	end, { props })

	local result = useMemo(function()
		return if props.ModalKey ~= nil and not state2 then 1 else 0
	end, { props.ModalKey, state2 })

	useEffect(function()
		fn(ReactOtter.spring(result, options))
		if GetFFlagNotificationModalSetMenuIsOpen() then
			if props.Params and props.Params.BlockNonCoreUserInput and result == 1 then
				GuiService:SetMenuIsOpen(true, "NotificationModal")
			else
				GuiService:SetMenuIsOpen(false, "NotificationModal")
			end
		end
	end, { result })

	return React.createElement("ScreenGui", {
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ResetOnSpawn = false,
		DisplayOrder = GetFFlagManagerAddDisplayOrderAndBackgroundDismiss()
			and state.Params
			and state.Params.DisplayOrder
			or 0,

		Enabled = animatedBinding:map(function(value)
			return value > 0
		end),
	}, {
		Background = React.createElement("Frame", {
			BackgroundColor3 = Color3.new(0, 0, 0),
			Size = UDim2.new(1, 0, 1, 0),
			BorderSizePixel = 1,
			BackgroundTransparency = animatedBinding:map(function(value: number)
				return 1 - value * 0.5
			end),
			ZIndex = 0,
		}),

		Container = React.createElement("TextButton", {
			ZIndex = 1,
			Text = "",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Modal = true,
			Selectable = false,
			Position = animatedBinding:map(function(value)
				return UDim2.new(0, 0, 1 - value, 0)
			end),

			[ReactRoblox.Event.Activated] = function()
				local disableBackgroundDismiss
				if GetFFlagManagerAddDisplayOrderAndBackgroundDismiss() then
					disableBackgroundDismiss = state.Params and state.Params.DisableBackgroundDismiss
				end

				if props.CloseModal and not disableBackgroundDismiss then
					props.CloseModal()
				end
			end,
		}, {
			LocalizationProvider = React.createElement(LocalizationProvider, {
				localization = if GetFFlagEnablePushNotificationsUpsellModal()
					then state.Params and state.Params.Localization or Localization.new(
						LocalizationService.RobloxLocaleId
					)
					else Localization.new(LocalizationService.RobloxLocaleId),
			}, {
				StyleProvider = React.createElement(StyleProviderWithDefaultTheme, {}, {
					ModalComponent = if state.Component
						then React.createElement(
							state.Component,
							state.Params and state.Params.Props or {}
						)
						else nil,
				}),
			}),
		}),
	})
end