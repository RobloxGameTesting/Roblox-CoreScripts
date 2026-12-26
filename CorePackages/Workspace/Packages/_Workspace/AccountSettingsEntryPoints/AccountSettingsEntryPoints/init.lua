local AccountSettingsPage = require(script.AccountSettingsPage)
local LeaveRobloxConfirmation = require(script.LeaveRobloxConfirmation)
local openAccountSettings = require(script.openAccountSettings)

return {
	["jest.config"] = script["jest.config"],
	Page = AccountSettingsPage,
	openAccountSettings = openAccountSettings,
	QrDialogHost = function(p)
		return require(script.QrDialogHost)(p)
	end,

	registerLeaveRobloxConfirmation = LeaveRobloxConfirmation.register,

	registerAccountSettingsEntryPointsActions = function()
		require(script.Sdui.registerAccountSettingsEntryPointsActions)()
	end,

	Demo = {
		openAccountSettingsQrCode = function(a, b)
			openAccountSettings(a, b, { internal = { presentation = "QrCode" } })
		end,
		openAccountSettingsExternalBrowser = function(a, b)
			openAccountSettings(a, b, { internal = { presentation = "ExternalBrowser" } })
		end,
	},
}