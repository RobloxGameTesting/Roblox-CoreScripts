local BuildExperiencePlaytestLaunch = script:FindFirstAncestor("BuildExperiencePlaytestLaunch")

local parent = BuildExperiencePlaytestLaunch.Parent
local CentralOverlay = require(parent.CentralOverlay)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local SharedFlags = require(parent.SharedFlags)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useNavigation = Navigation.useNavigation
local useLocalization = Localization.Hooks.useLocalization

local AppPage = RobloxAppEnums.AppPage
local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay

local DialogSize = Foundation.Enums.DialogSize

local FFlagLuaAppPlaytestTrustedFriendsRefetchPlayability = SharedFlags.FFlagLuaAppPlaytestTrustedFriendsRefetchPlayability

local function useTrustedFriendsPlaytestUpsell(userId: string?, callback)
	local dispatch = useDispatch()
	local navigation = useNavigation()

	local localization = useLocalization({
		title = "Feature.Friends.TrustedFriend.Label.AddTrustedFriend",
		body = "Feature.Build.Message.TrustedFriendsRequiredForPlaytest",
		add = "Feature.Friends.Action.Add",
		cancel = "Feature.Build.Action.Cancel",
		ok = "CommonUI.Controls.Action.OK",
	})

	local flag = navigation ~= nil and userId ~= nil

	local callback2 = React.useCallback(
		function()
			dispatch(SetCentralOverlay(CentralOverlayType.ConfirmationDialog, {
				title = localization.title,
				body = localization.body,
				confirmButtonText = localization.add,

				cancelButtonText = if flag then localization.cancel else localization.ok,
				hideConfirmButton = not flag,
				showCloseButton = false,
				size = DialogSize.Small,
				orientButtonsVertically = true,
				onConfirm = function()
					dispatch(CloseCentralOverlay())
					if flag then
						navigation.push(AppPage.TrustedContactsModal, {
							props = {
								userId = userId,
								onRequestAccepted =
									if FFlagLuaAppPlaytestTrustedFriendsRefetchPlayability then callback else nil,
							},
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
			userId,
			if FFlagLuaAppPlaytestTrustedFriendsRefetchPlayability then callback else nil,
			flag,
			localization.title,
			localization.body,
			localization.add,
			localization.cancel,
			localization.ok,
		}
	)

	return callback2
end

return useTrustedFriendsPlaytestUpsell