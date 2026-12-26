local UserInputService = game:GetService("UserInputService")
local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local parent = InExperienceSideSheet.Parent

local Signals = require(parent.Signals)

local Responsive = require(parent.Responsive)
local GetInputModeStore = Responsive.GetInputModeStore
local Input = Responsive.Input

local Foundation = require(parent.Foundation)
local IconName = Foundation.Enums.IconName

local Enums = require(InExperienceSideSheet.Common.Enums)
local Constants = require(InExperienceSideSheet.Common.Constants)
local Types = require(InExperienceSideSheet.Common.Types)

local isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch
local SharedFlags = require(parent.SharedFlags)
local FFlagPioneerLeaveLogsOut = SharedFlags.FFlagPioneerLeaveLogsOut
local FFlagShowSwitchServerButton = SharedFlags.FFlagShowSwitchServerButton
local getPioneerLeaveCopy = require(InExperienceSideSheet.Common.getPioneerLeaveCopy)

local GetSwitchServerStore = require(parent.SwitchServer).GetSwitchServerStore

local GetActionBindingsStore = require(InExperienceSideSheet.Stores.GetActionBindingsStore)
local Flags = require(InExperienceSideSheet.Flags)
local FFlagPioneerLogoutButtonLabel = Flags.FFlagPioneerLogoutButtonLabel
local FFlagPioneerSwitchServerNextToRespawn = Flags.FFlagPioneerSwitchServerNextToRespawn
local FFlagSideSheetEmphasizeLeave = Flags.FFlagSideSheetEmphasizeLeave

local ButtonWidth = Enums.ButtonWidth

local byImage = {
	["rbxasset://textures/ui/Controls/DefaultController/ButtonX@2x.png"] = IconName.XboxX,
	["rbxasset://textures/ui/Controls/DefaultController/ButtonY@2x.png"] = IconName.XboxY,
	["rbxasset://textures/ui/Controls/XboxController/ButtonX@2x.png"] = IconName.XboxX,
	["rbxasset://textures/ui/Controls/XboxController/ButtonY@2x.png"] = IconName.XboxY,
	["rbxasset://textures/ui/Controls/PlayStationController/ButtonSquare@2x.png"] = IconName.PsSquare,
	["rbxasset://textures/ui/Controls/PlayStationController/ButtonTriangle@2x.png"] = IconName.PsTriagle,
}

local function getIsSwitchServerButtonHidden(player): boolean
	return not GetSwitchServerStore(player).shouldEnableSwitchServer(player)
end

local function createRespawnButtonConfig(sessionActionBindings, getShortcutIcon, setShortcutIcon)
	return {
		name = "RespawnButton",
		label = "CoreScripts.InGameMenu.QuickActions.Respawn",
		keyboardIcon = IconName.SquareTextR,
		gamepadKeyCode = Enum.KeyCode.ButtonY,
		getShortcutIcon = getShortcutIcon,
		setShortcutIcon = setShortcutIcon,
		getOnActivated = sessionActionBindings[Enums.ActionBinding.Respawn].getOnActivated,
		getIsEnabled = sessionActionBindings[Enums.ActionBinding.Respawn].getIsEnabled,
		width = if FFlagShowSwitchServerButton or isPioneerLaunch() and FFlagPioneerSwitchServerNextToRespawn
			then ButtonWidth.Half
			else ButtonWidth.Full,
		testId = FFlagSideSheetEmphasizeLeave and "--in-experience-side-sheet-button-respawn" or nil,
	}
end

local function createLeaveButtonConfig(
	sessionActionBindings,
	getShortcutIcon,
	setShortcutIcon,
	pioneerLaunch: boolean,
	isEmphasized: boolean
)
	return {
		name = "LeaveButton",
		label = if FFlagPioneerLogoutButtonLabel then getPioneerLeaveCopy.getPioneerLeaveButtonKey(pioneerLaunch)
			elseif pioneerLaunch and not FFlagPioneerLeaveLogsOut then Constants.LocalizationKeys.QuitButton
			else "CoreScripts.InGameMenu.LeaveGame",

		keyboardIcon = IconName.SquareTextL,
		gamepadKeyCode = Enum.KeyCode.ButtonX,
		getShortcutIcon = getShortcutIcon,
		setShortcutIcon = setShortcutIcon,
		getOnActivated = sessionActionBindings[Enums.ActionBinding.Leave].getOnActivated,
		getIsEnabled = sessionActionBindings[Enums.ActionBinding.Leave].getIsEnabled,
		width = if pioneerLaunch and not FFlagShowSwitchServerButton and not FFlagPioneerSwitchServerNextToRespawn
			then ButtonWidth.Half
			else ButtonWidth.Full,
		isEmphasized = isEmphasized,
		testId = FFlagSideSheetEmphasizeLeave and "--in-experience-side-sheet-button-leave" or nil,
	}
end

local function createSwitchServerButtonConfig(sessionActionBindings)
	return {
		name = Constants.SessionActionButtonNames.SwitchServer,
		label = "CoreScripts.InGameMenu.PeoplePage.SwitchServer",
		getOnActivated = sessionActionBindings[Enums.ActionBinding.SwitchServer].getOnActivated,
		getIsEnabled = sessionActionBindings[Enums.ActionBinding.SwitchServer].getIsEnabled,
		getIsHidden = getIsSwitchServerButtonHidden,
		width = ButtonWidth.Half,
		testId = FFlagSideSheetEmphasizeLeave and "--in-experience-side-sheet-button-switch-server" or nil,
	}
end

local function createSessionActionButtonsStore()
	local sessionActionBindings = GetActionBindingsStore().sessionActionBindings
	local pioneerLaunch = isPioneerLaunch()

	local signal, setShortcutIcon = Signals.createSignal(nil)
	local signal2, setShortcutIcon2 = Signals.createSignal(nil)

	local leaveButtonConfig = createLeaveButtonConfig(
		sessionActionBindings,
		signal,
		setShortcutIcon,
		pioneerLaunch,
		FFlagSideSheetEmphasizeLeave
	)

	local respawnButtonConfig = createRespawnButtonConfig(sessionActionBindings, signal2, setShortcutIcon2)

	local sessionActionButtonConfigs = {}
	if FFlagShowSwitchServerButton or pioneerLaunch and FFlagPioneerSwitchServerNextToRespawn then
		if FFlagSideSheetEmphasizeLeave then
			table.insert(sessionActionButtonConfigs, leaveButtonConfig)
		end

		table.insert(sessionActionButtonConfigs, createSwitchServerButtonConfig(sessionActionBindings))
		table.insert(sessionActionButtonConfigs, respawnButtonConfig)

		if not FFlagSideSheetEmphasizeLeave then
			table.insert(sessionActionButtonConfigs, leaveButtonConfig)
		end
	else
		if FFlagSideSheetEmphasizeLeave then
			table.insert(sessionActionButtonConfigs, leaveButtonConfig)
		else
			table.insert(sessionActionButtonConfigs, respawnButtonConfig)
		end

		if pioneerLaunch then
			table.insert(sessionActionButtonConfigs, createSwitchServerButtonConfig(sessionActionBindings))
		end

		if FFlagSideSheetEmphasizeLeave then
			table.insert(sessionActionButtonConfigs, respawnButtonConfig)
		else
			table.insert(sessionActionButtonConfigs, leaveButtonConfig)
		end
	end

	local gamepadConnectedConnection
	local effect = Signals.createEffect(function(p)
		local lastInputType = GetInputModeStore(p).getLastInputType(p)

		if gamepadConnectedConnection then
			gamepadConnectedConnection:Disconnect()
		end

		if lastInputType == Input.Directional then
			local function setGamepadIcons()
				for _, sessionActionButtonConfig in sessionActionButtonConfigs do
					if
						not sessionActionButtonConfig.setShortcutIcon
						or not sessionActionButtonConfig.gamepadKeyCode
					then
						continue
					end

					local image = UserInputService:GetImageForKeyCode(sessionActionButtonConfig.gamepadKeyCode)
					sessionActionButtonConfig.setShortcutIcon(byImage[image])
				end
			end

			gamepadConnectedConnection = UserInputService.GamepadConnected:Connect(function(_)
				setGamepadIcons()
			end)

			setGamepadIcons()
		elseif lastInputType == Input.Pointer then
			for _, sessionActionButtonConfig in sessionActionButtonConfigs do
				if sessionActionButtonConfig.keyboardIcon and sessionActionButtonConfig.setShortcutIcon then
					sessionActionButtonConfig.setShortcutIcon(sessionActionButtonConfig.keyboardIcon)
				end
			end
		else
			for _, sessionActionButtonConfig in sessionActionButtonConfigs do
				if sessionActionButtonConfig.setShortcutIcon then
					sessionActionButtonConfig.setShortcutIcon(nil)
				end
			end
		end
	end)

	local function cleanUp()
		if gamepadConnectedConnection then
			gamepadConnectedConnection:Disconnect()
		end
		if effect then
			effect()
		end
	end

	return {
		sessionActionButtonConfigs = sessionActionButtonConfigs,
		cleanUp = cleanUp,
	}
end

return createSessionActionButtonsStore