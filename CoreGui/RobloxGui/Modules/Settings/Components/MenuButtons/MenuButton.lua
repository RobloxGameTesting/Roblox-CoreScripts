local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Utility = require(RobloxGui.Modules.Settings.Utility)
local React = require(CorePackages.Packages.React)
local Foundation = require(CorePackages.Packages.Foundation)
local Responsive = require(CorePackages.Workspace.Packages.Responsive)

local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image
local PopoverSide = Foundation.Enums.PopoverSide

local TraversalHistoryMenu = require(RobloxGui.Modules.Settings.Components.Traversal.TraversalHistoryMenu)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagAddTraversalHistoryReactMenuButtons = require(RobloxGui.Modules.Settings.Flags.FFlagAddTraversalHistoryReactMenuButtons)
local FFlagIEMFocusNavSupportNewButtons = require(RobloxGui.Modules.Settings.Flags.FFlagIEMFocusNavSupportNewButtons)
local FFlagGamepadIconSupportCheck = SharedFlags.FFlagGamepadIconSupportCheck

local function fn(transparency: number): number -- 3 equivalent calls inferred from this helper
	return transparency + (1 - transparency) * 0.5
end

local function KeyLabelIcon(text: string?, isDisabled: boolean)
	local tokens = useTokens()

	return React.createElement(View, {
		LayoutOrder = 1,
		backgroundStyle = {
			Color3 = tokens.Color.ActionStandard.Background.Color3,
			Transparency = if isDisabled
				then fn(tokens.Color.ActionStandard.Background.Transparency) -- inferred equivalent call
				else tokens.Color.ActionStandard.Background.Transparency,
		},
		tag = "size-1000-700 row align-x-center align-y-center radius-medium",
	}, {
		HotkeyText = React.createElement(Text, {
			Text = text,
			textStyle = {
				Color3 = tokens.Color.ActionStandard.Foreground.Color3,
				Transparency = if isDisabled
					then fn(tokens.Color.ActionStandard.Foreground.Transparency) -- inferred equivalent call
					else tokens.Color.ActionStandard.Foreground.Transparency,
			},
			tag = "text-title-small",
		}),
	})
end

local function Hint(props)
	if Utility:IsSmallTouchScreen() then
		return nil
	elseif props.lastInput == Responsive.Input.Pointer or props.lastInput == Responsive.Input.Directional then
		local flag = props.lastInput ~= Responsive.Input.Directional

		return React.createElement(Image, {
			Image = if props.lastInput == Responsive.Input.Directional
				then props.gamepadButtonImageHint
				else props.keyboardButtonImageHint,
			imageStyle = {
				Color3 = props.foregroundStyle.Color3,
				Transparency = if props.isDisabled then 0.5 else props.foregroundStyle.Transparency,
			},
			tag = {
				["size-700"] = not flag and props.isSmall,
				["size-800"] = not flag and not props.isSmall,
				["size-900"] = flag and props.isSmall,
				["size-1000"] = flag and not props.isSmall,
			},
		})
	elseif props.lastInput == Responsive.Input.Pointer then
		return KeyLabelIcon(props.keyboardHint, props.isDisabled)
	elseif props.lastInput == Responsive.Input.Directional then
		return React.createElement(Image, {
			Image = props.gamepadButtonImageHint,
			imageStyle = {
				Color3 = props.foregroundStyle.Color3,
				Transparency = if props.isDisabled then 0.5 else props.foregroundStyle.Transparency,
			},
			tag = {
				["size-600"] = not props.isSmall,
				["size-500"] = props.isSmall,
			},
		})
	end
	return nil
end

local function ButtonText(props)
	return React.createElement(Text, {
		Text = props.text,
		LayoutOrder = 2,
		textStyle = {
			Color3 = props.foregroundStyle.Color3,
			Transparency = if props.isDisabled then 0.5 else props.foregroundStyle.Transparency,
		},
		tag = {
			["auto-x"] = true,
			["text-title-medium"] = not props.isSmall,
			["text-title-small"] = props.isSmall,
			["content-action-standard"] = not props.isEmphasized,
			["content-action-soft-emphasis"] = props.isEmphasized,
		},
	})
end

local function supportsButton(lastInput: string, gamepadButton)
	if not FFlagGamepadIconSupportCheck or not gamepadButton or lastInput ~= Responsive.Input.Directional then
		return true
	end
	return UserInputService:GamepadSupports(UserInputService:GetLastInputType(), gamepadButton)
end

local function MenuButton(props)
	local tokens = useTokens()
	local ref
	if FFlagIEMFocusNavSupportNewButtons then
		ref = props.buttonRef
	elseif FFlagAddTraversalHistoryReactMenuButtons then
		ref = React.useRef(nil)
	end

	local background
	if props.isEmphasized then
		background = tokens.Color.ActionSoftEmphasis.Background
	else
		background = tokens.Color.ActionStandard.Background
	end
	local foreground
	if props.isEmphasized then
		foreground = tokens.Color.ActionSoftEmphasis.Foreground
	else
		foreground = tokens.Color.ActionStandard.Foreground
	end

	local state, setState = React.useState(supportsButton(props.lastInput, props.gamepadButton))

	React.useEffect(function()
		local lastInputTypeChangedConnection
		if FFlagGamepadIconSupportCheck and props.gamepadButton then
			lastInputTypeChangedConnection = UserInputService.LastInputTypeChanged:Connect(function()
				setState(supportsButton(props.lastInput, props.gamepadButton))
			end)
		end

		return function()
			if lastInputTypeChangedConnection then
				lastInputTypeChangedConnection:Disconnect()
			end
		end
	end, { props.gamepadButton, props.lastInput })

	local flag = props.lastInput ~= Responsive.Input.Directional

	return React.createElement(View, {
		onActivated = props.onActivated,
		isDisabled = props.isDisabled,
		LayoutOrder = props.layoutOrder,
		backgroundStyle = {
			Color3 = background.Color3,
			Transparency = if props.isDisabled then fn(background.Transparency) else background.Transparency, -- inferred equivalent call
		},
		tag = {
			["fill auto-x row align-y-center align-x-center gap-small radius-medium"] = true,
			["size-0-1200"] = not props.isSmall,
			["size-0-1000"] = props.isSmall,
			["bg-action-standard"] = not props.isEmphasized,
			["bg-action-soft-emphasis"] = props.isEmphasized,
		},
		ref = if FFlagAddTraversalHistoryReactMenuButtons or FFlagIEMFocusNavSupportNewButtons then ref else nil,
		Selectable = if FFlagIEMFocusNavSupportNewButtons then true else nil,
	}, {
		Button = if FFlagAddTraversalHistoryReactMenuButtons
			then React.createElement(
				View,
				{ tag = "auto-xy row align-y-center align-x-center grow gap-small" },
				{
					Hint = if not FFlagGamepadIconSupportCheck or state
						then React.createElement(Hint, {
							lastInput = props.lastInput,
							gamepadButtonImageHint = props.gamepadButtonImageHint,
							keyboardButtonImageHint = props.keyboardButtonImageHint,
							isDisabled = props.isDisabled,
							foregroundStyle = foreground,
							isSmall = props.isSmall,
						})
						else nil,
					ButtonText = React.createElement(ButtonText, {
						text = props.text,
						isDisabled = props.isDisabled,
						foregroundStyle = foreground,
						isEmphasized = props.isEmphasized,
						isSmall = props.isSmall,
					}),
				}
			)
			else nil,
		Hint = if (not FFlagGamepadIconSupportCheck or state) and not FFlagAddTraversalHistoryReactMenuButtons
			then (if Utility:IsSmallTouchScreen() then nil elseif props.lastInput == Responsive.Input.Pointer or props.lastInput == Responsive.Input.Directional then React.createElement(Image, {
				Image = if props.lastInput == Responsive.Input.Directional
					then props.gamepadButtonImageHint
					else props.keyboardButtonImageHint,
				imageStyle = {
					Color3 = foreground.Color3,
					Transparency = if props.isDisabled then 0.5 else foreground.Transparency,
				},
				tag = {
					["size-700"] = not flag and props.isSmall,
					["size-800"] = not flag and not props.isSmall,
					["size-900"] = flag and props.isSmall,
					["size-1000"] = flag and not props.isSmall,
				},
			}) elseif props.lastInput == Responsive.Input.Pointer then KeyLabelIcon(props.keyboardHint, props.isDisabled) elseif props.lastInput == Responsive.Input.Directional then React.createElement(Image, {
				Image = props.gamepadButtonImageHint,
				imageStyle = {
					Color3 = foreground.Color3,
					Transparency = if props.isDisabled then 0.5 else foreground.Transparency,
				},
				tag = {
					["size-600"] = not props.isSmall,
					["size-500"] = props.isSmall,
				},
			}) else nil)
			else nil,

		ButtonText = if not FFlagAddTraversalHistoryReactMenuButtons
			then React.createElement(Text, {
				Text = props.text,
				LayoutOrder = 2,
				textStyle = {
					Color3 = foreground.Color3,
					Transparency = if props.isDisabled then 0.5 else foreground.Transparency,
				},
				tag = {
					["auto-x"] = true,
					["text-title-medium"] = not props.isSmall,
					["text-title-small"] = props.isSmall,
					["content-action-standard"] = not props.isEmphasized,
					["content-action-soft-emphasis"] = props.isEmphasized,
				},
			})
			else nil,
		TraversalHistoryMenu = if FFlagAddTraversalHistoryReactMenuButtons and props.addTraversalHistoryMenu
			then React.createElement(TraversalHistoryMenu, {
				anchorRef = ref,
				idleButtonStateIsDown = true,
				currentPageChangeSignal = props.currentPageChangeSignal,
				isDarkOnDarkMode = true,
				menuSide = if props.isSmall then PopoverSide.Bottom else PopoverSide.Top,
			})
			else nil,
	})
end

return React.memo(MenuButton)