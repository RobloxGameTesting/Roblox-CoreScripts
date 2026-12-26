local Package = script.Parent.Parent.Parent.Parent
local dependencies = require(Package.dependencies)

local t = dependencies.t
local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local withLocalization = dependencies.withLocalization
local RoactRodux = dependencies.RoactRodux

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local withStyle = UIBlox.Style.withStyle
local TextKeys = require(Package.Common.TextKeys)
local Constants = require(Package.Common.Constants)
local getFFlagPassNavigationToContactsRevoked = require(Package.Flags.getFFlagPassNavigationToContactsRevoked)

local ContactsRevokedAccessDialog = Roact.PureComponent:extend("ContactsRevokedAccessDialog")

ContactsRevokedAccessDialog.validateProps = t.strictInterface({
	navigation = t.table,
	screenSize = t.Vector2,
})

function ContactsRevokedAccessDialog:render()
	return withLocalization({
		titleText = TextKeys.CONTACTS_LIST_TITLE,
		revokedFlow = TextKeys.CONTACTS_REVOKED_FLOW,
		closeModalOk = TextKeys.CLOSE_MODAL_OK,
	})(function(data)
		return withStyle(function(_)
			local props = self.props

			local navigation = props.navigation
			local param = navigation.getParam(Constants.CLOSE_MODAL)
				or getFFlagPassNavigationToContactsRevoked() and navigation.pop
			return Roact.createElement(InteractiveAlert, {
				title = data.titleText,
				screenSize = props.screenSize,
				buttonStackInfo = {
					buttons = {
						{
							buttonType = ButtonType.Secondary,
							props = {
								onActivated = function()
									param()
								end,
								text = data.closeModalOk,
							},
						},
					},
					buttonHeight = 48,
					forcedFillDirection = Enum.FillDirection.Vertical,
				},
				bodyText = data.revokedFlow,
			})
		end)
	end)
end

return RoactRodux.connect(function(p)
	return { screenSize = p.ScreenSize }
end, nil)(ContactsRevokedAccessDialog)