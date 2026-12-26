local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local LocalizationService = game:GetService("LocalizationService")

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local StyleProviderWithDefaultTheme = require(parent.Style).StyleProviderWithDefaultTheme
local Localization = require(parent.RobloxAppLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local useLocalization = require(parent.Localization).Hooks.useLocalization
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local Images = UIBlox.App.ImageSet.Images
local Toast = UIBlox.App.Dialog.Toast
local GetFFlagNotificationModalSetMenuIsOpen = require(parent.SharedFlags).GetFFlagNotificationModalSetMenuIsOpen

local OpenModal = require(parent.NotificationModalsManager).OpenModal
local CloseModal = require(parent.NotificationModalsManager).CloseModal
local InExperienceProviderContainer = require(parent.InExperienceContainer).InExperienceProviderContainer
local InGameUpsellContainer = require(PhoneUpsell.Components.InGame.InGameUpsellContainer)

local root

local function fn(p)
	local localization = useLocalization({ titleKey = "Feature.VerificationUpsell.Heading.PhoneNumberVerified" })
	local style = useStyle()
	return React.createElement(React.Fragment, {}, {
		PhoneToast = React.createElement(Toast, {
			toastContent = {
				iconColorStyle = {
					Color = style.Tokens.Color.System.Success.Color3,
					Transparency = 0,
				},
				iconImage = Images["icons/status/success_large"],
				toastTitle = localization.titleKey,
				onDismissed = p.onDismissed,
			},
			duration = 3,
		}),
	})
end

local function openPhoneUpsell(props)
	if root == nil then
		local phoneUpsellToasts = Instance.new("Folder")
		phoneUpsellToasts.Name = "PhoneUpsellToasts"
		phoneUpsellToasts.Parent = game:GetService("CoreGui")
		root = ReactRoblox.createRoot(phoneUpsellToasts)
	end
	OpenModal("PHONE_UPSELL_KEY", InExperienceProviderContainer, {
		Props = {
			children = React.createElement(
				InGameUpsellContainer,
				Cryo.Dictionary.join(props, {
					closeUpsell = function()
						CloseModal("PHONE_UPSELL_KEY")
						if props.closeUpsell then
							props.closeUpsell()
						end
					end,
					onSuccess = function()
						CloseModal("PHONE_UPSELL_KEY")
						if props.onSuccessBeforeToast then
							props.onSuccessBeforeToast()
						end
						root:render(React.createElement("ScreenGui", {
							IgnoreGuiInset = true,
							ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
							ResetOnSpawn = false,
							DisplayOrder = 0,
							Enabled = true,
						}, {
							ContainerFrame = React.createElement("Frame", {
								BackgroundTransparency = 1,
								Size = UDim2.new(1, 0, 1, 0),
							}, {
								LocalizationProvider = React.createElement(
									LocalizationProvider,
									{
										localization = Localization.new(LocalizationService.RobloxLocaleId),
									},
									{
										StyleProvider = React.createElement(StyleProviderWithDefaultTheme, {}, {
											Frame = React.createElement(
												"Frame",
												{ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0) },
												{
													Toast = React.createElement(fn, {
														onDismissed = function()
															if props.onSuccess then
																props.onSuccess()
															end
															root:unmount()
														end,
													}, {}),
												}
											),
										}),
									}
								),
							}),
						}))
					end,
				})
			),
		},
		DisableBackgroundDismiss = true,
		BlockNonCoreUserInput = GetFFlagNotificationModalSetMenuIsOpen(),
	})
end

return { openPhoneUpsell = openPhoneUpsell }