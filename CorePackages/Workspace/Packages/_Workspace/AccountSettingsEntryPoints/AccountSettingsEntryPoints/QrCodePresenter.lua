local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")

local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local ReactRoblox = require(parent2.ReactRoblox)
local Foundation = require(parent2.Foundation)

local FFlagAccountSettingsQrDialogFocusNavigation = require(parent2.SharedFlags).FFlagAccountSettingsQrDialogFocusNavigation

local AccountSettingsPage = require(parent.AccountSettingsPage)

local currentValue
local currentHost

local function restoreSelection(selectedCoreObject) -- 1 equivalent call inferred from this helper
	if selectedCoreObject and selectedCoreObject:IsDescendantOf(game) and GuiService.SelectedCoreObject == nil then
		GuiService.SelectedCoreObject = selectedCoreObject
	end
end

local function hide()
	local currentValue2 = currentValue
	if not currentValue2 then
		return
	end
	currentValue = nil
	if currentValue2.host then
		currentValue2.host(nil)
	end
	if currentValue2.root then
		currentValue2.root:unmount()
	end
	if currentValue2.teardownFocusNavigation then
		currentValue2.teardownFocusNavigation()
	end
	if currentValue2.container then
		currentValue2.container:Destroy()
	end
	if FFlagAccountSettingsQrDialogFocusNavigation and currentValue2.root then
		restoreSelection(currentValue2.previousSelection) -- inferred equivalent call
	end
	if currentValue2.onClosed then
		currentValue2.onClosed()
	end
end

local function attachHost(host)
	currentHost = host
	return function()
		if currentHost == host then
			currentHost = nil
		end
		local currentValue2 = currentValue
		if currentValue2 and currentValue2.host == host then
			currentValue = nil
			if currentValue2.onClosed then
				currentValue2.onClosed()
			end
		end
	end
end

local function show(page, onClosed)
	local currentValue2 = currentValue
	hide()

	local v = {
		onClosed = onClosed,
		previousSelection = if currentValue2 and currentValue2.host
			then currentValue2.previousSelection
			else GuiService.SelectedCoreObject,
	}
	currentValue = v

	local function requestClose()
		task.defer(function()
			if currentValue == v then
				hide()
			end
		end)
	end

	if FFlagAccountSettingsQrDialogFocusNavigation and currentHost then
		local host = currentHost
		v.host = host
		host({
			page = page,
			onClose = requestClose,
			previousSelection = v.previousSelection,
		})
		return
	end

	local AccountSettingsQrDialog = require(parent.AccountSettingsQrDialog)

	local accountSettingsQrCode = Instance.new("Folder")
	accountSettingsQrCode.Name = "AccountSettingsQrCode"
	accountSettingsQrCode.Parent = CoreGui
	v.container = accountSettingsQrCode

	local root = ReactRoblox.createRoot(accountSettingsQrCode)
	v.root = root

	local foundation = React.createElement(
		Foundation.FoundationProvider,
		{ colorMode = Foundation.Enums.ColorMode.Dark },
		{
			QrDialog = React.createElement(AccountSettingsQrDialog, {
				page = page,
				onClose = requestClose,
			}),
		}
	)

	if FFlagAccountSettingsQrDialogFocusNavigation then
		local ReactFocusNavigation = require(parent2.ReactFocusNavigation)
		local FocusNavigationUtils = require(parent2.FocusNavigationUtils)

		local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
		function v.teardownFocusNavigation()
			focusNavigationService:teardown()
		end

		root:render(React.createElement(
			ReactFocusNavigation.FocusNavigationContext.Provider,
			{ value = focusNavigationService },
			{
				FocusRegistry = React.createElement(FocusNavigationUtils.FocusNavigableSurfaceRegistry.Provider, nil, {
					Foundation = foundation,
				}),
			}
		))
		return
	end

	root:render(foundation)
end

return {
	show = show,
	hide = hide,
	attachHost = attachHost,
	restoreSelection = restoreSelection,
}