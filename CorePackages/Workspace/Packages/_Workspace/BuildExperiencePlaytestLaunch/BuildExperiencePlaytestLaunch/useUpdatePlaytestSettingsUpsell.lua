local BuildExperiencePlaytestLaunch = script:FindFirstAncestor("BuildExperiencePlaytestLaunch")

local parent = BuildExperiencePlaytestLaunch.Parent
local CentralOverlay = require(parent.CentralOverlay)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local useAppPolicy = UniversalAppPolicy.useAppPolicy
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useNavigation = Navigation.useNavigation
local useLocalization = Localization.Hooks.useLocalization

local AppPage = RobloxAppEnums.AppPage
local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay

local DialogSize = Foundation.Enums.DialogSize

local function useUpdatePlaytestSettingsUpsell()
	local dispatch = useDispatch()
	local navigation = useNavigation()

	local appPolicy = useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)

	local localization = useLocalization({
		title = "Feature.Build.Action.Settings",
		body = "Feature.Build.Message.UpdateSettingsToPlaytest",
		updateSettings = "Feature.Build.Action.OpenSettings",
		cancel = "Feature.Build.Action.Cancel",
		ok = "CommonUI.Controls.Action.OK",
	})

	local callback = React.useCallback(
		function()
			dispatch(SetCentralOverlay(CentralOverlayType.ConfirmationDialog, {
				title = localization.title,
				body = localization.body,
				confirmButtonText = localization.updateSettings,

				cancelButtonText = if appPolicy then localization.cancel else localization.ok,
				hideConfirmButton = not appPolicy,
				size = DialogSize.Small,
				orientButtonsVertically = true,
				showCloseButton = false,
				onConfirm = function()
					dispatch(CloseCentralOverlay())
					if navigation ~= nil then
						navigation.push(AppPage.GenericWebPage, {
							detail = UrlBuilder.static.settings.account(),
							extraProps = { title = localization.updateSettings },
						})
					end
				end,
				onCancel = function()
					dispatch(CloseCentralOverlay())
				end,
			}))
		end,
		{
			dispatch,
			navigation,
			appPolicy,
			localization.title,
			localization.body,
			localization.updateSettings,
			localization.cancel,
			localization.ok,
		}
	)

	return callback
end

return useUpdatePlaytestSettingsUpsell