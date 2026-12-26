local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Settings = RobloxGui.Modules.Settings
local Utility = require(Settings.Utility)
local Theme = require(Settings.Theme)
local onAccountManagementButtonActivated = require(Settings.onAccountManagementButtonActivated)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local udim = UDim2.new(0.6, -10, 0, 35)
local udim_2 = UDim2.new(0.4, 10, 0.5, 0)

return function(p, p2, p3, p4)
	local styledButton, v, fn = Utility:MakeStyledButton(
		"AccountManagementButton",
		RobloxTranslator:FormatByKey("CommonUI.Messages.Action.View"),
		udim,
		function()
			onAccountManagementButtonActivated(p3, p4)
		end,
		p
	)

	v.Font = Theme.font(Enum.Font.SourceSans)
	styledButton.Size = udim
	styledButton.AnchorPoint = Vector2.new(0, 0.5)
	styledButton.Position = udim_2

	p.AccountManagementFrame = Utility:AddNewRowObject(
		p,
		RobloxTranslator:FormatByKey("CoreScripts.InGameMenu.GameSettings.AccountManagement"),
		styledButton,
		nil,
		nil,
		RobloxTranslator:FormatByKey("CoreScripts.InGameMenu.GameSettings.AccountManagementDescription")
	)
	p.AccountManagementFrame.LayoutOrder = p2.AccountManagementFrame
	fn(p.AccountManagementFrame)

	return p.AccountManagementFrame, styledButton
end