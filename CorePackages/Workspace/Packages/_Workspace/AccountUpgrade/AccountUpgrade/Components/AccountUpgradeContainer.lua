local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent
local React = require(parent.React)

local AccountUpgradeView = require(script.Parent.AccountUpgradeView)
local useAccountUpgradeViewModel = require(script.Parent.useAccountUpgradeViewModel)
local FFlagEnableDesktopSsoSignupDialog = require(AccountUpgrade.Flags.FFlagEnableDesktopSsoSignupDialog)

local function AccountUpgradeContainer(props)
	local accountUpgradeViewModel = useAccountUpgradeViewModel(props)
	if FFlagEnableDesktopSsoSignupDialog and props.isHidden then
		return nil
	end
	return React.createElement(AccountUpgradeView, accountUpgradeViewModel)
end

return AccountUpgradeContainer