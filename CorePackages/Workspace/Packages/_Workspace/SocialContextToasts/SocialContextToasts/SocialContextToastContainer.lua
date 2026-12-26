local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")
local SocialContextToasts = script:FindFirstAncestor("SocialContextToasts")
local parent = SocialContextToasts.Parent

local Localization = require(parent.RobloxAppLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider

local SocialContextToastDispatcher = require(SocialContextToasts.SocialContextToastDispatcher)
local ToastRoot = require(SocialContextToasts.ToastRoot)
local ToastTypes = require(SocialContextToasts.Enums.ToastTypes)

local ConfirmationModalRoot = require(SocialContextToasts.ConfirmationModalRoot)
local DisplayOrder = require(parent.DisplayOrder)
local ReactRoblox = require(parent.ReactRoblox)
local React = require(parent.React)
local Rodux = require(parent.Rodux)
local RoactRodux = require(parent.RoactRodux)
local Cryo = require(parent.Cryo)

local DisplayOrderEnum = DisplayOrder.DisplayOrderEnum

local StyleProviderWithDefaultTheme = require(parent.Style).StyleProviderWithDefaultTheme

local function renderWithStyleProvider(children) -- 1 equivalent call inferred from this helper
	return React.createElement(StyleProviderWithDefaultTheme, {}, children)
end

local function SocialContextToastContainer(props, gameId, placeId)
	local socialContextToast = Instance.new("Folder")
	socialContextToast.Name = "SocialContextToast"
	socialContextToast.Parent = CoreGui

	local v = {
		ToastContent = { toastType = ToastTypes.None },
	}

	local reducer = Rodux.createReducer({}, {
		SetToastContent = function(text, toastContent)
			text = Cryo.Dictionary.join(text, { ToastContent = toastContent.toastContent })
			return text
		end,
		SetConfirmationModal = function(p, confirmationModal)
			p = Cryo.Dictionary.join(p, {
				ConfirmationModal = {
					isOpen = confirmationModal.isConfirmationModalOpen,
					closeCallback = confirmationModal.closeCallback,
				},
			})
			return p
		end,
	})

	local store = Rodux.Store.new(reducer, v, { Rodux.thunkMiddleware })

	local element = React.createElement(RoactRodux.StoreProvider, { store = store }, {
		StyleProvider = renderWithStyleProvider({ -- inferred equivalent call
			LocalizationProvider = React.createElement(
				LocalizationProvider,
				{
					localization = Localization.new(LocalizationService.RobloxLocaleId),
				},
				{
					SocialContextToastGUI = React.createElement("ScreenGui", {
						DisplayOrder = DisplayOrderEnum.SocialContextToastContainer,
						ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
					}, {
						ToastDispatcher = React.createElement(SocialContextToastDispatcher, {
							services = props,
							gameId = gameId,
							placeId = placeId,
						}),
						ToastRoot = React.createElement(ToastRoot, {
							analyticsProps = { eventIngest = props.eventIngest, gameId = gameId, placeId = placeId },
						}),
						ConfirmationModalRoot = React.createElement(ConfirmationModalRoot),
					}),
				}
			),
		}),
	})
	local root = ReactRoblox.createRoot(socialContextToast)
	root:render(element)

	return element
end

return SocialContextToastContainer