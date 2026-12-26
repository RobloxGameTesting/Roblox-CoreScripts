local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local LocalizationService = game:GetService("LocalizationService")

local React = require(CorePackages.Packages.React)
local Roact = require(CorePackages.Packages.Roact)
local UIBlox = require(CorePackages.Packages.UIBlox)

local InGameMenuConstants = require(RobloxGui.Modules.InGameMenuConstants)
local ControllerBar = UIBlox.App.Bar.ControllerBar

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization

local useSelector = require(CorePackages.Workspace.Packages.RoactUtils).Hooks.RoactRodux.useSelector

local _ = {
	back = "CoreScripts.TopBar.Back",
	leave = "CoreScripts.TopBar.Leave",
	respawn = "CoreScripts.TopBar.Respawn",
	showChat = "CoreScripts.TopBar.ShowChat",
	hideChat = "CoreScripts.TopBar.HideChat",
}

local function QuickMenuControllerBar(props)
	local localization = Localization.new(LocalizationService.RobloxLocaleId)

	local rightHints = {
		{
			text = localization:Format("CoreScripts.TopBar.Respawn"),
			keyCode = Enum.KeyCode.ButtonY,
		},
		{
			text = localization:Format("CoreScripts.TopBar.Leave"),
			keyCode = Enum.KeyCode.ButtonX,
		},
	}

	if props.chatMenuEnabled then
		local callback = React.useCallback(function(p)
			return p.chat.visible
		end)

		local result = useSelector(callback)
		local text = result and "CoreScripts.TopBar.HideChat" or "CoreScripts.TopBar.ShowChat"
		table.insert(rightHints, 1, {
			text = localization:Format(text),
			keyCode = Enum.KeyCode.ButtonR1,
		})
	end

	return React.createElement(Roact.Portal, { target = CoreGui }, {
		QuickMenuControllerBar = React.createElement(
			"ScreenGui",
			{ DisplayOrder = InGameMenuConstants.DisplayOrder.ControllerBar },
			{
				ControllerBar = React.createElement(ControllerBar, {
					leftHint = {
						text = localization:Format("CoreScripts.TopBar.Back"),
						keyCode = Enum.KeyCode.ButtonB,
					},
					rightHints = rightHints,
				}),
			}
		),
	})
end

return QuickMenuControllerBar