local Package = script.Parent.Parent
local ReactRoblox = require(Package.ReactRoblox)
local React = require(Package.React)
local UIBlox = require(Package.UIBlox)
local FFlagKeepSideSheetOpenBesideMenu = require(Package.SharedFlags.FFlagKeepSideSheetOpenBesideMenu)

local Toast = UIBlox.App.Dialog.Toast

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(Package.InExperienceLocales).Localization
local LocalizationProvider = require(Package.Localization).LocalizationProvider
local StyleProviderWithDefaultTheme = require(Package.Style).StyleProviderWithDefaultTheme

local root

local function fn(toastContent)
	return React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			StyleProvider = React.createElement(StyleProviderWithDefaultTheme, {}, {
				ToastWrapper = React.createElement("ScreenGui", {
					IgnoreGuiInset = true,
					ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
					ResetOnSpawn = false,
					DisplayOrder = 12,
				}, {
					Toast = React.createElement(Toast, {
						duration = 3,
						toastContent = toastContent,
					}),
				}),
			}),
		}
	)
end

local function fn2(p)
	return React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			StyleProvider = React.createElement(StyleProviderWithDefaultTheme, {}, {
				ToastWrapper = React.createElement("ScreenGui", {
					IgnoreGuiInset = true,
					ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
					ResetOnSpawn = false,
					DisplayOrder = p.displayOrder or 12,
				}, {
					Toast = React.createElement(Toast, {
						duration = 3,
						toastContent = p.toastContent,
					}),
				}),
			}),
		}
	)
end

return function(toastContent, displayOrder: number?)
	if not root then
		local uiBloxToast = Instance.new("Folder")
		uiBloxToast.Name = "UIBloxToast"
		uiBloxToast.Parent = game:GetService("CoreGui")
		root = ReactRoblox.createRoot(uiBloxToast)
	end

	if FFlagKeepSideSheetOpenBesideMenu then
		root:render(React.createElement(fn2, {
			toastContent = toastContent,
			displayOrder = displayOrder,
		}))
		return
	end

	root:render(React.createElement(fn, toastContent))
end