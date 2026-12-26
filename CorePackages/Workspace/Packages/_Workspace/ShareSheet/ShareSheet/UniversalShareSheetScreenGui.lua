local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local AppCommonLib = require(parent.AppCommonLib)
local Foundation = require(parent.Foundation)
local InExperienceLocales = require(parent.InExperienceLocales)
local Localization = require(parent.Localization)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local SignalsReact = require(parent.SignalsReact)

local FFlagShareSheetFoundationDevice = require(script.Parent.Flags.FFlagShareSheetFoundationDevice)
local UniversalShareSheetHost = require(script.Parent.Components.UniversalShareSheet.UniversalShareSheetHost)

local GetLocalizationServiceStore = Localization.GetLocalizationServiceStore
local localization = InExperienceLocales.Localization
local LocalizationProvider = Localization.LocalizationProvider

local function UniversalShareSheetScreenGui()
	local gui, setGui = React.useState(nil)
	local localizationServiceStore = GetLocalizationServiceStore()
	local signalState = SignalsReact.useSignalState(localizationServiceStore.getRobloxLocaleId)
	local localization2 = React.useMemo(function()
		return localization.new(signalState)
	end, { signalState })

	return React.createElement("ScreenGui", {
		DisplayOrder = 15,
		IgnoreGuiInset = true,
		Name = "UniversalShareSheetScreenGui",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ref = setGui,
	}, {
		FoundationProvider = React.createElement(Foundation.FoundationProvider, {
			colorMode = Foundation.Enums.ColorMode.Dark,
			device = if FFlagShareSheetFoundationDevice then AppCommonLib.getDeviceType() else nil,
		}, {
			LocalizationProvider = React.createElement(LocalizationProvider, {
				localization = localization2,
			}, {
				OverlayProvider = if gui ~= nil
					then React.createElement(Foundation.OverlayProvider, { gui = gui }, {
						Host = React.createElement(UniversalShareSheetHost),
					})
					else nil,
			}),
		}),
	})
end

local function mount(parent)
	local universalShareSheetScreenGuiRoot = Instance.new("Folder")
	universalShareSheetScreenGuiRoot.Name = "UniversalShareSheetScreenGuiRoot"
	universalShareSheetScreenGuiRoot.Parent = parent

	local root = ReactRoblox.createRoot(universalShareSheetScreenGuiRoot)
	root:render(React.createElement(UniversalShareSheetScreenGui))

	return root
end

return { mount = mount }