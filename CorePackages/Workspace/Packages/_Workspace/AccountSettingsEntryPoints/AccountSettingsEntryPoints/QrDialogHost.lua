local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)

local QrCodePresenter = require(parent.QrCodePresenter)

local function QrDialogHost(_)
	local current, setCurrent = React.useState(nil)

	React.useEffect(function()
		return QrCodePresenter.attachHost(setCurrent)
	end, {})

	local ref = React.useRef(nil)
	React.useEffect(function()
		local refCurrent = ref.current
		ref.current = current
		if refCurrent and current == nil then
			QrCodePresenter.restoreSelection(refCurrent.previousSelection)
		end
	end, { current })

	if current == nil then
		return nil
	end

	local AccountSettingsQrDialog = require(parent.AccountSettingsQrDialog)

	return React.createElement(
		"Folder",
		{ Name = "AccountSettingsQrCode" },
		{
			FoundationProvider = React.createElement(
				Foundation.FoundationProvider,
				{ colorMode = Foundation.Enums.ColorMode.Dark },
				{
					QrDialog = React.createElement(AccountSettingsQrDialog, {
						page = current.page,
						onClose = current.onClose,
					}),
				}
			),
		}
	)
end

return QrDialogHost