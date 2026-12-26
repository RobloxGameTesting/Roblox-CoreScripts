local SocialBlockingModal = script:FindFirstAncestor("SocialBlockingModal")
local parent = SocialBlockingModal.Parent

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local useOverlay = Foundation.Hooks.useOverlay
local useTokens = Foundation.Hooks.useTokens
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local RobloxAppHooks = require(parent.RobloxAppHooks)
local useScreenSize = RobloxAppHooks.useScreenSize
local useLocalUserId = RobloxAppHooks.useLocalUserId

local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local AppPage = require(parent.RobloxAppEnums).AppPage
local Url = require(parent.Http).Url

local UIBlox = require(parent.UIBlox)
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector

local UserProfiles = require(parent.UserProfiles)
local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)
local OpenDynamicAbuseReport = require(parent.GenericAbuseReporting.OpenDynamicAbuseReport)

local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay

local myUserBlockingNetworking = require(SocialBlockingModal.Networking.myUserBlockingNetworking)
local useShowToastOnError = require(script.Parent.useShowToastOnError)

local Analytics = require(script.Parent.Parent.Analytics)
local useSocialBlockingModalAnalytics = Analytics.useSocialBlockingModalAnalytics
local EventNames = Analytics.EventNames

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local FFlagEnableAbuseReportRevampFlow = require(parent.SharedFlags).FFlagEnableAbuseReportRevampFlow
local FFlagDisableBlockAndReport = require(parent.SharedFlags).FFlagDisableBlockAndReport
local FFlagEnableMomentsCommentBlocking = require(parent.SharedFlags).FFlagEnableMomentsCommentBlocking
local FFlagMomentsBlockingModalInOverlay = require(parent.SharedFlags).FFlagMomentsBlockingModalInOverlay

local function BlockingModal()
	local navigation = useNavigation()

	local param = navigation.getParam("navProps")
	local userId = param.userId
	local onBlockSuccess = param.onBlockSuccess
	local openReportUser = param.openReportUser
	local disableReportOption = if FFlagDisableBlockAndReport then param.disableReportOption else nil

	local currentUserId = useLocalUserId()
	local dispatch = useDispatch()
	local screenSize = useScreenSize()

	local layerCollector = useLayerCollector()
	if not screenSize and layerCollector and layerCollector.absoluteSize then
		screenSize = layerCollector.absoluteSize
	end

	local callback = React.useCallback(function()
		navigation.pop()
	end, { navigation })

	local fireAnalyticsEvent = useSocialBlockingModalAnalytics({ userId = userId }).fireAnalyticsEvent

	React.useEffect(function()
		fireAnalyticsEvent(EventNames.SocialBlockingModalSeen)
	end, { userId })

	local showToastOnError = useShowToastOnError()

	local callback2 = React.useCallback(function()
		if FFlagEnableMomentsCommentBlocking and param.onBlockConfirmed then
			param.onBlockConfirmed()
		end
		dispatch(myUserBlockingNetworking.BlockUserById.API({
			userId = userId,
			currentUserId = currentUserId,
		}))
			:andThen(function()
				if onBlockSuccess then
					onBlockSuccess()
				end
			end)
			:catch(function(err)
				showToastOnError(err)
				if FFlagEnableMomentsCommentBlocking and param.onBlockFailed then
					param.onBlockFailed()
				end
			end)

		callback()
	end, { onBlockSuccess, param, callback, userId, currentUserId, dispatch, showToastOnError })

	local onActivated = React.useCallback(function()
		fireAnalyticsEvent(EventNames.SocialBlockingModalBlockPressed)
		callback2()
	end, { callback2, userId, fireAnalyticsEvent })

	local onActivated2 = React.useCallback(
		function()
			fireAnalyticsEvent(EventNames.SocialBlockingModalBlockAndReportPressed)
			callback2()

			if openReportUser then
				openReportUser()
			elseif FFlagEnableAbuseReportRevampFlow then
				dispatch(OpenDynamicAbuseReport({
					abuseVector = AbuseVector.UserProfile,
					targetId = userId,
					onClose = function()
						dispatch(closeCentralOverlay())
					end,
				}))
			else
				local v = {
					name = AppPage.GenericWebPage,
					detail = `{Url.BASE_URL}abusereport/userprofile?id={userId}`,
					extraProps = { title = "" },
				}

				if FFlagSignalsNavP3Dispatch then
					navigationCommands.down(navigationCommands.fromLegacyPage(v))
				else
					dispatch(navigateDown(v))
				end
			end
		end,
		{
			callback2,
			dispatch,
			userId,
			fireAnalyticsEvent,
			openReportUser,
		}
	)

	local onActivated3 = React.useCallback(function()
		fireAnalyticsEvent(EventNames.SocialBlockingModalCancelPressed)
		callback()
	end, { callback, fireAnalyticsEvent })

	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = { userId },
		query = UserProfiles.Queries.userProfilesCombinedNameByUserIds,
	})

	local combinedName
	if userProfilesFetch.data then
		combinedName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, userId)
	end

	local localization = useLocalization({
		title = {
			"Feature.BlockingModal.Heading.BlockUser",
			DisplayName = combinedName,
		},
		bodyText = "Feature.BlockingModal.Message.BlockConfirmation.FriendsRename",
		cancelBtnText = "Feature.BlockingModal.Action.Cancel",
		blockBtnText = "Feature.BlockingModal.Action.Block",
		blockAndReportBtnText = "Feature.BlockingModal.Action.BlockAndReport",
	})

	local buttons = React.useMemo(
		function()
			local list = {}
			table.insert(list, {
				buttonType = ButtonType.Secondary,
				props = {
					text = localization.cancelBtnText,
					onActivated = onActivated3,
				},
			})

			if not FFlagDisableBlockAndReport or not disableReportOption then
				table.insert(list, {
					buttonType = ButtonType.Alert,
					props = {
						text = localization.blockAndReportBtnText,
						onActivated = onActivated2,
					},
				})
			end

			table.insert(list, {
				buttonType = ButtonType.Alert,
				props = {
					text = localization.blockBtnText,
					onActivated = onActivated,
				},
			})

			return list
		end,
		{
			localization,
			onActivated3,
			onActivated2,
			disableReportOption,
			onActivated,
		}
	)
	local blockingModalScreen = React.createElement(InteractiveAlert, {
		screenSize = screenSize,
		title = localization.title,
		bodyText = localization.bodyText,
		richText = true,
		isRoactGamepadEnabled = false,
		buttonStackInfo = {
			buttons = buttons or {},
		},
	})

	local blockingModal = React.createElement(FocusRoot, {
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		isIsolated = true,
		isAutoFocusRoot = true,
	}, { BlockingModalScreen = blockingModalScreen })

	if FFlagMomentsBlockingModalInOverlay and param.presentInOverlay then
		local overlay = useOverlay()

		local tokens = useTokens()
		if overlay ~= nil then
			return ReactRoblox.createPortal(
				React.createElement(View, {
					tag = "size-full",
					ZIndex = 300,
					backgroundStyle = tokens.Color.Common.Backdrop,

					stateLayer = { affordance = StateLayerAffordance.None },
					onActivated = function() end,
				}, { BlockingModal = blockingModal }),
				overlay
			)
		end
	end

	return blockingModal
end

return BlockingModal