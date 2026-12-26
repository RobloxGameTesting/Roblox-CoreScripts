local Package = script.Parent.Parent
local parent = Package.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.RobloxAppLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local React = require(parent.React)
local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)
local Style = require(parent.Style)

local FoundationProvider = Foundation.FoundationProvider
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme

local CapturesContext = require(Package.Context.CapturesContext)
local CapturesPolicy = require(Package.App.CapturesPolicy)
local Constants = require(Package.Constants)
local Types = require(Package.Types)

local function makeWrapWithProviders(store, p)
	local function fn(name: string?, children)
		if not name then
			return children
		end

		return React.createElement("Folder", { Name = name }, children)
	end

	local function wrapWithProviders(target, value, p2, name: string?, p3)
		local children
		if p3 and p3.withFoundationProvider == false then
			children = p2
		else
			children = {
				FoundationProvider = React.createElement(
					FoundationProvider,
					{ colorMode = Foundation.Enums.ColorMode.Dark },
					{ p2 }
				),
			}
		end

		return Roact.mount(
			React.createElement(RoactRodux.StoreProvider, { store = store }, {
				PolicyProvider = Roact.createElement(CapturesPolicy.Provider, {
					policy = { CapturesPolicy.Mapper },
				}, {
					StyleProvider = React.createElement(
						StyleProviderWithDefaultTheme,
						{ withDarkTheme = true },
						{
							LocalizationProvider = Roact.createElement(
								LocalizationProvider,
								{
									localization = Localization.new(p.LocalizationService.RobloxLocaleId),
								},
								{
									ContextProvider = Roact.createElement(CapturesContext.Provider, {
										value = value,
									}, {
										Portal = Roact.createElement(
											Roact.Portal,
											{ target = target },
											fn(name, children)
										),
									}),
								}
							),
						}
					),
				}),
			}),
			nil,
			Constants.ReactName
		)
	end

	return wrapWithProviders
end

return makeWrapWithProviders