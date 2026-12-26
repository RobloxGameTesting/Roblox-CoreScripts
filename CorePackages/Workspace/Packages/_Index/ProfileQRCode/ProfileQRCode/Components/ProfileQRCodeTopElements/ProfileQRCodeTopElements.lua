local IXPService = game:GetService("IXPService")
local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local RoactAppExperiment = require(parent.RoactAppExperiment)
local Localization = require(parent.Localization)
local UIBlox = require(parent.UIBlox)
local Toast = UIBlox.App.Dialog.Toast

local EventNames = require(ProfileQRCode.Analytics.EventNames)
local ProfileQRCodeTopBar = require(ProfileQRCode.Components.ProfileQRCodeTopBar)
local QRCodeFriendRequestNotification = require(ProfileQRCode.Components.QRCodeFriendRequestNotification)
local FriendAcceptedSnackbar = require(ProfileQRCode.Components.FriendAcceptedSnackbar)
local TextKeys = require(ProfileQRCode.Common.TextKeys)
local useAcceptFriendUrl = require(ProfileQRCode.Networking.useAcceptFriendUrl)
local useAnalytics = require(ProfileQRCode.Analytics.useAnalytics)
local useGetUsersInfoUrl = require(ProfileQRCode.Networking.useGetUsersInfoUrl)
local useLocalization = Localization.Hooks.useLocalization
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local FriendsNetworking = require(parent.FriendsNetworking)
local Images = UIBlox.App.ImageSet.Images

local SignalREvents = require(ProfileQRCode.Common.SignalREvents)

local getFStringProfileQRCodeFriendRequestAlertsExperimentKey = require(ProfileQRCode.Flags.getFStringProfileQRCodeFriendRequestAlertsExperimentKey)

local getFStringProfileQRCodeFriendRequestAlertsLayer = require(ProfileQRCode.Flags.getFStringProfileQRCodeFriendRequestAlertsLayer)
local FFlagQRCodeFriendRequestNotificationV2 = require(ProfileQRCode.Flags.FFlagQRCodeFriendRequestNotificationV2)

local FFlagQRCodeHideBannerForTrustedFriendRequest = require(ProfileQRCode.Flags.FFlagQRCodeHideBannerForTrustedFriendRequest)

local iconsactionsfriendsfriendAdd = Images["icons/actions/friends/friendAdd"]

local function fn(props)
	local localization = useLocalization({ friendAdded = TextKeys.FriendAdded })
	local analytics = useAnalytics()
	local profileQRCodeFriendRequestAlertsEnabled = props.profileQRCodeFriendRequestAlertsEnabled

	local robloxEventReceiver = props.robloxEventReceiver
	local state, setState = React.useState(false)

	local state2, setState2
	local state3, setState3
	local state4, setState4
	local onDismissed

	if FFlagQRCodeFriendRequestNotificationV2 then
		state2, setState2 = React.useState("")
		state3, setState3 = React.useState(false)
		state4, setState4 = React.useState(false)
		onDismissed = React.useCallback(function()
			setState4(false)
			setState3(false)
		end, {})
	end

	local v, fn2 = React.useReducer(function(p, p2)
		if p2.type == "addItemToQueue" then
			IXPService:LogUserLayerExposure(getFStringProfileQRCodeFriendRequestAlertsLayer())

			return Cryo.List.join(p, { p2.newUserId })
		elseif p2.type == "removeItemFromQueue" then
			return Cryo.List.removeIndex(p, 1)
		end
		return p
	end, {})

	local localUserId = useLocalUserId()
	local getUsersInfoUrl = useGetUsersInfoUrl()
	local acceptFriendUrl = useAcceptFriendUrl()

	local fn3
	if FFlagQRCodeFriendRequestNotificationV2 then
		fn3 = function(eventArgs)
			local userId = tostring(eventArgs.UserId1)
			if userId == localUserId then
				userId = tostring(eventArgs.UserId2)
			end
			return userId
		end
	end

	local function friendshipNotificationReceived(p)
		if
			FFlagQRCodeHideBannerForTrustedFriendRequest
			and p.Type == SignalREvents.FriendshipRequested
			and p.EventArgs.TrustedFriendSource == "QrCrossAge"
		then
			return
		end

		if
			p.Type == SignalREvents.FriendshipRequested
			and p.EventArgs.SourceType == FriendsNetworking.Enums.FriendshipOriginSourceType.QrCode.rawValue()
		then
			local userId = tostring(p.EventArgs.UserId1)
			if userId == localUserId then
				userId = tostring(p.EventArgs.UserId2)
			end

			getUsersInfoUrl(userId):andThen(function()
				fn2({ type = "addItemToQueue", newUserId = userId })
			end)
		elseif p.Type == SignalREvents.FriendshipCreated and FFlagQRCodeFriendRequestNotificationV2 then
			local userId = fn3(p.EventArgs)

			getUsersInfoUrl(userId):andThen(function()
				setState2(userId)
				setState4(true)
				setState3(p.EventArgs.IsTrustedFriend)
			end)
		end
	end

	React.useEffect(function()
		robloxEventReceiver:observeEvent(SignalREvents.FriendshipNotifications, function(p)
			friendshipNotificationReceived(p)
		end)
	end, { robloxEventReceiver })

	return React.createElement("Frame", {
		Size = if FFlagQRCodeFriendRequestNotificationV2 then UDim2.new(1, 0, 1, 0) else UDim2.new(1, 0, 0, 56),
		BackgroundTransparency = 1,
		ZIndex = 3,
		LayoutOrder = 1,
	}, {
		TopBarWrapper = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, {
			Layout = if not FFlagQRCodeFriendRequestNotificationV2
				then React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					SortOrder = Enum.SortOrder.LayoutOrder,
				})
				else nil,

			TopBar = React.createElement(ProfileQRCodeTopBar, {
				appStorageService = props.appStorageService,
				layoutOrder = 1,
				onClose = props.onClose,
				openQrCodeScanner = props.openQrCodeScanner,
			}),
		}),

		FriendAcceptToastFrame = if profileQRCodeFriendRequestAlertsEnabled and state and not FFlagQRCodeFriendRequestNotificationV2
			then React.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 100,
			}, {
				FriendAcceptToast = React.createElement(Toast, {
					toastContent = {
						toastTitle = localization.friendAdded,
						iconImage = iconsactionsfriendsfriendAdd,
						onDismissed = function()
							setState(false)
						end,
					},
					duration = 3,
					show = true,
				}),
			})
			else nil,

		FriendsInviteFrame = if profileQRCodeFriendRequestAlertsEnabled and #v > 0 and not state
			then React.createElement("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 0, 0, 24),
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 100,
			}, {
				Padding = React.createElement("UIPadding", {
					PaddingRight = UDim.new(0, 28),
					PaddingLeft = UDim.new(0, 28),
				}),
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				FriendsInvite = React.createElement(QRCodeFriendRequestNotification, {
					notificationQueueSize = #v,
					onAccept = function(p)
						acceptFriendUrl(localUserId, p)
							:andThen(function()
								fn2({ type = "removeItemFromQueue", newUserId = "0" })
								if not FFlagQRCodeFriendRequestNotificationV2 then
									setState(true)
								end
							end)
							:catch(function() end)
						analytics.fireEvent(EventNames.QRPageFriendRequestBannerAccepted, {
							qrCodeBannerQueueSize = #v,
						})
					end,
					onClose = function()
						fn2({ type = "removeItemFromQueue", newUserId = "0" })
						analytics.fireEvent(EventNames.QRPageFriendRequestBannerDismissed, {
							qrCodeBannerQueueSize = #v,
						})
					end,
					userId = tostring(v[1]),
				}),
			})
			else nil,

		FriendAcceptedSnackbar = if state4 and FFlagQRCodeFriendRequestNotificationV2
			then React.createElement(FriendAcceptedSnackbar, {
				acceptedFriendUserId = state2,
				newFriendIsTrusted = state3,
				onDismissed = onDismissed,
			})
			else nil,
	})
end

fn = RoactAppExperiment.connectUserLayer({ getFStringProfileQRCodeFriendRequestAlertsLayer() }, function(dict, _)
	local v = dict[getFStringProfileQRCodeFriendRequestAlertsLayer()] or {}
	return {
		profileQRCodeFriendRequestAlertsEnabled = v[getFStringProfileQRCodeFriendRequestAlertsExperimentKey()],
	}
end, false)(fn)

return fn