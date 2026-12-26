local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local CorePackages = game:GetService("CorePackages")
local GamepadService = game:GetService("GamepadService")
local gameSettings = UserSettings().GameSettings

local Chrome = script:FindFirstAncestor("Chrome")
local ChromeShared = script:FindFirstAncestor("ChromeShared")
local FocusSelectExpChat = require(ChromeShared.Utility.FocusSelectExpChat)
local Service = require(ChromeShared.Service)
local GuiService = game:GetService("GuiService")
local Constants = require(ChromeShared.Unibar.Constants)
local RespawnUtils = require(Chrome.Integrations.RespawnUtils)
local FocusUtils = require(CorePackages.Workspace.Packages.Chrome).FocusUtils

local ExpChat = require(CorePackages.Workspace.Packages.ExpChat)
local focusNavigationStore = ExpChat.Stores.GetFocusNavigationStore(false)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagChromeShortcutAddRespawnLeaveToIEM = SharedFlags.FFlagChromeShortcutAddRespawnLeaveToIEM
local FFlagChromeShortcutRemoveLeaveOnRespawnPage = SharedFlags.FFlagChromeShortcutRemoveLeaveOnRespawnPage
local FFlagChromeShortcutRemoveRespawnOnLeavePage = SharedFlags.FFlagChromeShortcutRemoveRespawnOnLeavePage
local FFlagConsoleChatUseChromeFocusUtils = SharedFlags.FFlagConsoleChatUseChromeFocusUtils
local FFlagChromeShortcutChatOpenKeyboard = SharedFlags.FFlagChromeShortcutChatOpenKeyboard
local FFlagAddSwitchTabHintsToIEM = SharedFlags.FFlagAddSwitchTabHintsToIEM
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)

local Flags = Chrome.Flags
local FFlagRespawnChromeShortcutTelemetry = require(Flags.FFlagRespawnChromeShortcutTelemetry)
local FFlagLeaveActionChromeShortcutTelemetry = require(Flags.FFlagLeaveActionChromeShortcutTelemetry)
local FFlagLeaveChromeShortcutTelemetry = require(Flags.FFlagLeaveChromeShortcutTelemetry)
local FFlagRespawnActionChromeShortcutTelemetry = require(Flags.FFlagRespawnActionChromeShortcutTelemetry)
local ChromeSharedFlags = require(ChromeShared.Flags)
local FFlagRemoveLeaveShortcutFromLeaveConfirm = ChromeSharedFlags.FFlagRemoveLeaveShortcutFromLeaveConfirm

local FFlagRemoveRespawnShortcutFromRespawnConfirmation = ChromeSharedFlags.FFlagRemoveRespawnShortcutFromRespawnConfirmation

local ChatSelector = if FFlagEnableConsoleExpControls then require(RobloxGui.Modules.ChatSelector) else nil
local leaveGame = require(RobloxGui.Modules.Settings.leaveGame)

local FFlagLeaveGameButtonKeepsFocusWhileLeaving = require(RobloxGui.Modules.Settings.Flags.FFlagLeaveGameButtonKeepsFocusWhileLeaving)
local PioneerUtils = require(CorePackages.Workspace.Packages.PioneerUtils)
local FFlagPioneerLeaveLogsOut = SharedFlags.FFlagPioneerLeaveLogsOut

local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local getSideSheetVisibility = InExperienceSideSheet.getSideSheetVisibility
local toggleSideSheet = InExperienceSideSheet.toggleSideSheet

local FFlagShowUnibarOnVirtualCursor = SharedFlags.FFlagShowUnibarOnVirtualCursor

local v = {
	keyCode = Enum.KeyCode.ButtonX,
	activated = function()
		local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
		local leaveGamePage = SettingsHub.Instance.LeaveGamePage
		local function switchToLeavePage() -- 2 equivalent calls inferred from this helper
			local v = { used_shortcut = true }
			SettingsHub.Instance:SwitchToPage(leaveGamePage, true, nil, nil, nil, v)
		end

		if SettingsHub:GetVisibility() then
			if SettingsHub.Instance.Pages.CurrentPage == leaveGamePage then
				local hasShowLeaving = FFlagLeaveGameButtonKeepsFocusWhileLeaving and leaveGamePage.ShowLeaving ~= nil
				if hasShowLeaving and not leaveGamePage.ShowLeaving(true) then
					return
				end
				if FFlagPioneerLeaveLogsOut and PioneerUtils.isPioneerLaunch() then
					leaveGame(false, {
						leaveReason = PioneerUtils.PioneerLeaveReason.Logout,
						inhibitAppRating = true,
						telemetryFields =
							if FFlagLeaveActionChromeShortcutTelemetry then { used_shortcut = true } else nil,

						keepSelection = if hasShowLeaving then true else nil,
					})
					if FFlagLeaveGameButtonKeepsFocusWhileLeaving and leaveGamePage.ShowLeaving then
						leaveGamePage.ShowLeaving(false)
					end
				elseif FFlagLeaveActionChromeShortcutTelemetry then
					leaveGame(true, {
						telemetryFields = { used_shortcut = true },
						keepSelection = if hasShowLeaving then true else nil,
					})
				else
					leaveGame(true, if hasShowLeaving then { keepSelection = true } else nil)
				end
			elseif FFlagLeaveChromeShortcutTelemetry then
				switchToLeavePage() -- inferred equivalent call
			else
				SettingsHub:SwitchToPage(leaveGamePage, true)
			end
		else
			if FFlagConsoleChatUseChromeFocusUtils and focusNavigationStore.getChatInputBarFocused(false) then
				focusNavigationStore.unfocusChatInputBar()
			end

			if FFlagRespawnChromeShortcutTelemetry then
				SettingsHub:SetVisibility(true)
				switchToLeavePage() -- inferred equivalent call
			else
				SettingsHub:SetVisibility(true, false, leaveGamePage)
			end
		end
	end,
}

local v2 = {
	keyCode = Enum.KeyCode.ButtonY,
	integration = "respawn",
	activated = function()
		local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)

		if
			SettingsHub:GetVisibility()
			and SettingsHub.Instance.Pages.CurrentPage == SettingsHub.Instance.ResetCharacterPage
		then
			if FFlagRespawnActionChromeShortcutTelemetry then
				SettingsHub.Instance.ResetCharacterPage.ResetFunction({
					resetTelemetryFields = { used_shortcut = true },
				})
			else
				SettingsHub.Instance.ResetCharacterPage.ResetFunction()
			end
		else
			if FFlagConsoleChatUseChromeFocusUtils and focusNavigationStore.getChatInputBarFocused(false) then
				focusNavigationStore.unfocusChatInputBar()
			end

			if FFlagRespawnChromeShortcutTelemetry then
				RespawnUtils.respawnPage({ usedShortcut = true })
			else
				Service:activate("respawn")
			end
		end
	end,
}

local function activateBack()
	local menuIconSelectedSignal = FFlagEnableConsoleExpControls and FocusUtils.MenuIconSelectedSignal:get()
	local v = not FFlagConsoleChatUseChromeFocusUtils or Service:inFocusNav():get()
	local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
	if SettingsHub:GetVisibility() then
		SettingsHub.Instance:PopMenu(false, true)
		if not SettingsHub:GetVisibility() then
			Service:selectMenuIcon()
		end
		return Enum.ContextActionResult.Sink
	elseif v or menuIconSelectedSignal then
		local selected = Service:currentSubMenu():get()
		if selected then
			Service:toggleSubMenu(selected)
			Service:setSelected(selected)
		else
			Service:disableFocusNav()
			Service:setShortcutBar(nil)
			GuiService.SelectedCoreObject = nil
			if FFlagEnableConsoleExpControls then
				FocusUtils.MenuIconSelectedSignal:set(false)
			end
		end
		return Enum.ContextActionResult.Sink
	elseif FFlagConsoleChatUseChromeFocusUtils and focusNavigationStore.getChatInputBarFocused(false) then
		FocusUtils.FocusOnChrome(function()
			focusNavigationStore.unfocusChatInputBar()
		end, "chat")
		return Enum.ContextActionResult.Sink
	end
end

function registerShortcuts()
	Service:registerShortcut({
		id = "leave",
		label = "CoreScripts.TopBar.Leave",
		keyCode = v.keyCode,
		integration = nil,
		actionName = "UnibarGamepadLeaveGame",
		activated = v.activated,
	})

	Service:registerShortcut({
		id = "respawn",
		label = "CoreScripts.InGameMenu.QuickActions.Respawn",
		keyCode = v2.keyCode,
		integration = v2.integration,
		actionName = "UnibarGamepadRespawn",
		activated = v2.activated,
	})

	if FFlagChromeShortcutAddRespawnLeaveToIEM then
		Service:registerShortcut({
			id = "leave_in_experience_menu",
			label = nil,
			keyCode = v.keyCode,
			integration = nil,
			actionName = "IEMGamepadLeaveGame",
			activated = v.activated,
		})

		Service:registerShortcut({
			id = "respawn_in_experience_menu",
			label = nil,
			keyCode = v2.keyCode,
			integration = v2.integration,
			actionName = "IEMGamepadRespawn",
			activated = v2.activated,
		})
	end

	Service:registerShortcut({
		id = "chat",
		label = "CoreScripts.TopBar.Chat",
		keyCode = if FFlagChromeShortcutChatOpenKeyboard then Enum.KeyCode.ButtonL2 else Enum.KeyCode.ButtonR1,
		integration = "chat",
		actionName = "UnibarGamepadChat",
		activated = if FFlagEnableConsoleExpControls
			then function()
				local visibility = ChatSelector:GetVisibility()
				if FFlagChromeShortcutChatOpenKeyboard then
					if FFlagConsoleChatUseChromeFocusUtils and focusNavigationStore.getChatInputBarFocused(false) then
						FocusUtils.FocusOnChrome(function()
							focusNavigationStore.unfocusChatInputBar()
						end, "chat")
						ChatSelector:SetVisible(false)
						gameSettings.ChatVisible = false
					else
						ChatSelector:SetVisible(true)
						gameSettings.ChatVisible = true
						ChatSelector:FocusChatBar()
						FocusSelectExpChat("chat")
					end
				else
					ChatSelector:SetVisible(not visibility)
					if not visibility then
						FocusSelectExpChat("chat")
					elseif
						FFlagConsoleChatUseChromeFocusUtils
						and focusNavigationStore.getChatInputBarFocused(false)
					then
						FocusUtils.FocusOnChrome(function()
							focusNavigationStore.unfocusChatInputBar()
						end, "chat")
					end
				end
			end
			else nil,
	})

	Service:registerShortcut({
		id = "tiltMenu",
		label = "CoreScripts.TopBar.Menu",
		keyCode = Enum.KeyCode.ButtonR2,
		integration = nil,
		actionName = "UnibarGamepadMenu",
		activated = function()
			local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
			if SettingsHub:GetVisibility() then
				SettingsHub:SetVisibility(false)
			else
				if FFlagConsoleChatUseChromeFocusUtils and focusNavigationStore.getChatInputBarFocused(false) then
					focusNavigationStore.unfocusChatInputBar()
				end
				if isSideSheetEnabled then
					if not getSideSheetVisibility() then
						toggleSideSheet(true)
					end
				else
					SettingsHub:SetVisibility(true)
				end
			end
		end,
	})

	Service:registerShortcut({
		id = "back",
		label = "CoreScripts.TopBar.Back",
		keyCode = Enum.KeyCode.ButtonB,
		displayPriority = if FFlagEnableConsoleExpControls then -10 else nil,
		integration = nil,
		actionName = "UnibarGamepadBack",
		activated = activateBack,
	})

	if FFlagRemoveLeaveShortcutFromLeaveConfirm or FFlagRemoveRespawnShortcutFromRespawnConfirmation then
		Service:registerShortcut({
			id = "back-invisible",
			label = nil,
			keyCode = Enum.KeyCode.ButtonB,
			actionName = "UnibarGamepadBackInvisible",
			activated = activateBack,
		})
	end

	Service:registerShortcut({
		id = "close",
		label = nil,

		keyCode = Enum.KeyCode.ButtonStart,
		actionName = "UnibarGamepadClose",
		activated = function()
			local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
			SettingsHub:SetVisibility(false)
			Service:disableFocusNav()
			Service:setShortcutBar(nil)
			GuiService.SelectedCoreObject = nil
		end,
	})

	Service:registerShortcut({
		id = "virtualCursor",
		label = nil,

		keyCode = Enum.KeyCode.ButtonSelect,
		actionName = "VirtualCursorShortcut",
		activated = function()
			Service:disableFocusNav()
			Service:setShortcutBar(nil)
			GuiService.SelectedCoreObject = nil
			GamepadService.GamepadCursorEnabled = true
		end,
	})

	Service:registerShortcut({
		id = "tiltMenuPreviousTab",
		label = "CoreScripts.InGameMenu.Controls.PreviousTab",
		keyCode = Enum.KeyCode.ButtonL1,
		integration = nil,
		actionName = nil,
		activated = nil,
	})

	Service:registerShortcut({
		id = "tiltMenuNextTab",
		label = "CoreScripts.InGameMenu.Controls.NextTab",
		keyCode = Enum.KeyCode.ButtonR1,
		integration = nil,
		actionName = nil,
		activated = nil,
	})
end

function configureShortcutBars()
	Service:configureShortcutBar(
		Constants.UNIBAR_SHORTCUTBAR_ID,
		if FFlagShowUnibarOnVirtualCursor then { "leave", "respawn", "chat", "tiltMenu", "back", "virtualCursor" } else {
			"leave", "respawn", "chat", "tiltMenu", "back",
		}
	)

	Service:configureShortcutBar(
		Constants.TILTMENU_SHORTCUTBAR_ID,
		if FFlagAddSwitchTabHintsToIEM then {
			"leave_in_experience_menu",
			"respawn_in_experience_menu",
			"back-invisible",
			"close",
		} elseif FFlagChromeShortcutAddRespawnLeaveToIEM then {
			"leave_in_experience_menu",
			"respawn_in_experience_menu",
			"tiltMenuPreviousTab",
			"tiltMenuNextTab",
			"back",
			"close",
		} else { "tiltMenuPreviousTab", "tiltMenuNextTab", "back", "close" }
	)

	if not FFlagChromeShortcutRemoveRespawnOnLeavePage or not FFlagChromeShortcutRemoveLeaveOnRespawnPage then
		Service:configureShortcutBar(Constants.TILTMENU_DIALOG_SHORTCUTBAR_ID, { "leave", "respawn", "back", "close" })
	end

	if FFlagRemoveLeaveShortcutFromLeaveConfirm then
		Service:configureShortcutBar(Constants.TILTMENU_LEAVE_DIALOG_SHORTCUTBAR_ID, { "back-invisible", "close" })
	elseif FFlagChromeShortcutRemoveRespawnOnLeavePage then
		Service:configureShortcutBar(Constants.TILTMENU_LEAVE_DIALOG_SHORTCUTBAR_ID, { "leave", "back", "close" })
	end

	if FFlagRemoveRespawnShortcutFromRespawnConfirmation then
		Service:configureShortcutBar(Constants.TILTMENU_RESPAWN_DIALOG_SHORTCUTBAR_ID, { "back-invisible", "close" })
	elseif FFlagChromeShortcutRemoveLeaveOnRespawnPage then
		Service:configureShortcutBar(Constants.TILTMENU_RESPAWN_DIALOG_SHORTCUTBAR_ID, { "respawn", "back", "close" })
	end
end

return function()
	registerShortcuts()
	configureShortcutBars()
end