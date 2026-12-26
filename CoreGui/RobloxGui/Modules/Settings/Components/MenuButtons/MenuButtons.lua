local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Utility = require(RobloxGui.Modules.Settings.Utility)

local Constants = require(
	RobloxGui.Modules:WaitForChild("InGameMenu"):WaitForChild("Resources"):WaitForChild("Constants")
)
local React = require(CorePackages.Packages.React)
local Foundation = require(CorePackages.Packages.Foundation)
local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local Responsive = require(CorePackages.Workspace.Packages.Responsive)
local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization

local MenuButton = require(script.Parent.MenuButton)

local useSignalState = SignalsReact.useSignalState
local useLastInput = Responsive.useLastInput

local View = Foundation.View

local FFlagAddTraversalHistoryReactMenuButtons = require(RobloxGui.Modules.Settings.Flags.FFlagAddTraversalHistoryReactMenuButtons)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagGamepadIconSupportCheck = SharedFlags.FFlagGamepadIconSupportCheck
local FFlagIEMFocusNavSupportNewButtons = require(RobloxGui.Modules.Settings.Flags.FFlagIEMFocusNavSupportNewButtons)

local function createMenuButtons(list, lastInput: string, isSmall: boolean)
	local children = {}
	for i = 1, #list do
		children["MenuButtonContainer" .. i] = React.createElement(View, {
			tag = "fill row align-y-center",
			LayoutOrder = i,
			SelectionGroup = if FFlagIEMFocusNavSupportNewButtons then true else nil,
		}, {
			MenuButton = React.createElement(MenuButton, {
				text = list[i].text,
				lastInput = lastInput,
				keyboardButtonImageHint = list[i].hint.keyboardButtonImage,
				gamepadButton = if FFlagGamepadIconSupportCheck then list[i].hint.gamepadButton else nil,
				gamepadButtonImageHint = list[i].hint.gamepadButtonImage,
				onActivated = list[i].onActivated,
				layoutOrder = 1,
				isEmphasized = list[i].isEmphasized,
				isSmall = isSmall,
				isDisabled = list[i].getIsDisabled(),
				addTraversalHistoryMenu =
					if FFlagAddTraversalHistoryReactMenuButtons then list[i].addTraversalHistoryMenu else nil,
				currentPageChangeSignal =
					if FFlagAddTraversalHistoryReactMenuButtons then list[i].currentPageChangeSignal else nil,
				buttonRef = if FFlagIEMFocusNavSupportNewButtons then list[i].buttonRef else nil,
			}),
		})
	end
	return children
end

local function MenuButtons(props)
	local gapxsmall = React.useState(Utility:IsSmallTouchScreen())

	useSignalState(props.getCanRespawn)

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	if FFlagIEMFocusNavSupportNewButtons then
		React.useEffect(function()
			if props.setResumeMenuButton then
				props.setResumeMenuButton(ref2.current)
			end
		end, { props.setResumeMenuButton })
	end

	local gamepadButtonImage, setGamepadButtonImage = React.useBinding("")
	local gamepadButtonImage2, setGamepadButtonImage2 = React.useBinding("")
	local gamepadButtonImage3, setGamepadButtonImage3 = React.useBinding("")

	local localization = useLocalization({
		LeaveGame = Constants.LeaveGameLocalizedKey,
		Respawn = Constants.RespawnLocalizedKey,
		Resume = Constants.ResumeLocalizedKey,
	})
	local lastInput = useLastInput()

	local result = React.useMemo(function()
		return {
			{
				name = "LeaveGameButton",
				text = localization.LeaveGame,
				hint = {
					keyboard = "L",
					keyboardButtonImage = "icons/controls/keys/key_l",
					gamepadButton = Enum.KeyCode.ButtonX,
					gamepadButtonImage = gamepadButtonImage,
					setGamepadButtonImage = setGamepadButtonImage,
				},
				isEmphasized = false,
				getIsDisabled = function(): boolean
					return false
				end,
				onActivated = function()
					props.onLeaveGame(Constants.AnalyticsMenuButtonSource)
				end,
				hotkeys = { Enum.KeyCode.L, Enum.KeyCode.ButtonX },
				hotkeyFunc = function()
					props.onLeaveGame(Constants.AnalyticsMenuHotkeySource)
				end,
				addTraversalHistoryMenu = if FFlagAddTraversalHistoryReactMenuButtons then true else nil,
				currentPageChangeSignal =
					if FFlagAddTraversalHistoryReactMenuButtons then props.currentPageChangeSignal else nil,
				buttonRef = ref,
			},
			{
				name = "ResetButton",
				text = localization.Respawn,
				hint = {
					keyboard = "R",
					keyboardButtonImage = "icons/controls/keys/key_r",
					gamepadButton = Enum.KeyCode.ButtonY,
					gamepadButtonImage = gamepadButtonImage2,
					setGamepadButtonImage = setGamepadButtonImage2,
				},
				isEmphasized = false,
				getIsDisabled = function(): boolean
					return not props.getCanRespawn(false)
				end,
				onActivated = function()
					props.onRespawn(Constants.AnalyticsMenuButtonSource)
				end,
				hotkeys = { Enum.KeyCode.R, Enum.KeyCode.ButtonY },
				hotkeyFunc = function()
					props.onRespawn(Constants.AnalyticsMenuHotkeySource)
				end,
			},
			{
				name = "ResumeButton",
				text = localization.Resume,
				hint = {
					keyboard = "ESC",
					keyboardButtonImage = "icons/controls/keys/key_esc",
					gamepadButton = Enum.KeyCode.ButtonStart,
					gamepadButtonImage = gamepadButtonImage3,
					setGamepadButtonImage = setGamepadButtonImage3,
				},
				isEmphasized = true,
				getIsDisabled = function(): boolean
					return false
				end,
				onActivated = function()
					props.onResume(Constants.AnalyticsMenuButtonSource)
				end,
				hotkeyFunc = function()
					props.onResume(Constants.AnalyticsMenuHotkeySource)
				end,
				hotkeys = { Enum.KeyCode.ButtonB, Enum.KeyCode.ButtonStart },
				buttonRef = if FFlagIEMFocusNavSupportNewButtons then ref2 else nil,
			},
		}
	end, { localization, props.onLeaveGame, props.onRespawn, props.onResume, props.getCanRespawn })

	local callback = React.useCallback(function(list)
		if not props.getVisibility() then
			return
		end

		for i = 1, #list do
			if list[i].hotkeyFunc ~= nil then
				ContextActionService:BindCoreAction(
					list[i].name,
					list[i].hotkeyFunc,
					false,
					unpack(list[i].hotkeys)
				)
			end
		end
	end, {})

	local callback2 = React.useCallback(function(list)
		for i = 1, #list do
			ContextActionService:UnbindCoreAction(list[i].name)
		end
	end, {})

	local callback3 = React.useCallback(function(list)
		local function fn(callback, getIsDisabled) -- 2 equivalent calls inferred from this helper
			return function()
				if not getIsDisabled() then
					callback2(list)
					callback()
				end
			end
		end

		local function fn2(hotkeyFunc, getIsDisabled) -- 1 equivalent call inferred from this helper
			return function(_, userInputState, _)
				if userInputState == Enum.UserInputState.Begin then
					fn(hotkeyFunc, getIsDisabled)() -- inferred equivalent call
				end
			end
		end

		for i = 1, #list do
			list[i].onActivated = fn(list[i].onActivated, list[i].getIsDisabled) -- inferred equivalent call
			list[i].hotkeyFunc = fn2(list[i].hotkeyFunc, list[i].getIsDisabled) -- inferred equivalent call
			list[i].hint.setGamepadButtonImage(
				UserInputService:GetImageForKeyCode(list[i].hint.gamepadButton)
			)
		end

		props.setAddMenuKeyBindings(function()
			callback(list)
		end)
		props.setRemoveMenuKeyBindings(function()
			callback2(list)
		end)

		return list
	end, {})

	local list = React.useMemo(function()
		return callback3(result)
	end, { result })

	React.useEffect(function()
		local gamepadConnectedConnection = UserInputService.GamepadConnected:Connect(function()
			for i = 1, #list do
				list[i].hint.setGamepadButtonImage(
					UserInputService:GetImageForKeyCode(list[i].hint.gamepadButton)
				)
			end
		end)

		return function()
			gamepadConnectedConnection:Disconnect()
		end
	end, { list })

	return React.createElement(View, {
		tag = {
			["size-full row align-y-center"] = true,
			["gap-small"] = not gapxsmall,
			["gap-xsmall"] = gapxsmall,
		},
	}, createMenuButtons(list, lastInput, gapxsmall))
end

return MenuButtons