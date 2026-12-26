local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local SignalsReact = require(parent.SignalsReact)
local MomentsCommon = require(parent.MomentsCommon)
local Localization = require(parent.Localization)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local SharedFlags = require(parent.SharedFlags)
local FFlagSocialFollowAttribution = SharedFlags.FFlagSocialFollowAttribution

local FollowAttribution = if FFlagSocialFollowAttribution then require(parent.SocialCommon.FollowAttribution) else nil

local Analytics = MomentsCommon.Analytics
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent
local EventNames = Analytics.EventNames
local useLocalization = Localization.Hooks.useLocalization

local makeFeedActionFields = require(Moments.Analytics.makeFeedActionFields)

local Foundation = require(parent.Foundation)

local Dialog = Foundation.Dialog
local Loading = Foundation.Loading
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconSize = Foundation.Enums.IconSize
local Radius = Foundation.Enums.Radius
local ThumbnailType = Foundation.Enums.ThumbnailType
local ThumbnailSize = Foundation.Enums.ThumbnailSize
local ControlState = Foundation.Enums.ControlState
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local getRbxThumb = Foundation.Utility.getRbxThumb
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useTokens = Foundation.Hooks.useTokens

local useUsername = require(Moments.Hooks.useUsername)
local useCreatorVerified = require(Moments.Hooks.useCreatorVerified)
local FFlagMomentsCreatorFollow = SharedFlags.FFlagMomentsCreatorFollow
local FFlagLuaAppAddTestIdsForArrow = SharedFlags.FFlagLuaAppAddTestIdsForArrow
local FFlagMomentsFlushDwellBeforeNavigation = require(Moments.Flags.FFlagMomentsFlushDwellBeforeNavigation)
local NavigationDestinationType = require(Moments.Enums.NavigationDestinationType)
local FFlagMomentsNavigationEvent = require(Moments.Flags.FFlagMomentsNavigationEvent)
local FFlagMomentsCreatorFollowPreference = require(Moments.Flags.FFlagMomentsCreatorFollowPreference)
local FFlagMomentsHideFollowSuccessToast = require(Moments.Flags.FFlagMomentsHideFollowSuccessToast)
local SignalActionType = require(Moments.Enums.SignalActionType)
local SignalPreferenceType = require(Moments.Enums.SignalPreferenceType)

local Following = require(parent.DataHydration.Following)
local FollowingStore = Following.FollowingStore
local FollowingUpdateErrorTypeEnum = Following.FollowingUpdateErrorTypeEnum
local ImageWithSkeleton = require(Moments.Components.ImageWithSkeleton)
local FeedContext = require(Moments.Components.Feed.FeedContext)
local GetToastStore = require(Moments.Stores.GetToastStore)
local useMomentsHost = require(Moments.MomentsHostContext).useMomentsHost
local MomentContext = require(script.Parent.Parent.Parent.MomentContext)
local createMomentStore = require(script.Parent.Parent.Parent.createMomentStore)
local getColorStyleWithTransparency = require(Moments.Utils.getColorStyleWithTransparency)
local getLocalUserId = require(Moments.Utils.getLocalUserId)

local vector2 = Vector2.new(120, 16)
local v = { Color3 = Color3.new(1, 1, 1), Transparency = 0 }

local result = utf8.char(57344)

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local options = {
	cancel = "Feature.Groups.Action.Cancel",
	follow = "Feature.Groups.Action.Follow",
	followed = "Feature.Friends.Label.Followed",
	following = "Feature.Friends.Label.Following",
	somethingIsWrong = "Feature.Toast.NetworkingError.SomethingIsWrong",
	unfollow = "Feature.Groups.Action.Unfollow",
	unfollowed = "Feature.Friends.Label.Unfollowed",
	userNotPassedCaptchaError = "Feature.Friends.Error.UserNotPassedCaptcha",
}

local function showFollowToast(title: string) -- 3 equivalent calls inferred from this helper
	GetToastStore(false).triggerToast({
		title = title,
		text = "",
	})
end

local creatorFollowLogger
local function getCreatorFollowLogger() -- 11 equivalent calls inferred from this helper
	if creatorFollowLogger == nil then
		creatorFollowLogger = require(parent.Loggers).Logger:new("Moments.CreatorFollow")
	end
	return creatorFollowLogger
end

local function createLoggedChallengeNetwork(creatorId: number) -- 1 equivalent call inferred from this helper
	local middleware = require(parent.GenericChallenges).Middleware
	return middleware.createChallengeNetwork(function(p)
		getCreatorFollowLogger():debug("captcha required creatorId={}", creatorId) -- inferred equivalent call
		local interceptChallenge = middleware.InterceptChallenge(p)
		getCreatorFollowLogger():debug("captcha opened creatorId={}", creatorId) -- inferred equivalent call
		return interceptChallenge:andThen(function(p)
			getCreatorFollowLogger():debug("captcha completed creatorId={}", creatorId) -- inferred equivalent call
			return p
		end, function(message)
			getCreatorFollowLogger():warning("captcha failed creatorId={} error={}", creatorId, tostring(message)) -- inferred equivalent call
			error(message)
		end)
	end)
end

local function UnfollowConfirmationDialog(props)
	local localization = useLocalization({
		title = {
			"Feature.Moments.Title.UnfollowConfirmationDialog",
			username = props.creatorUsername,
		},
	})
	local onCancel = props.onCancel
	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onCancel()
					object:cancel()
				end),
			},
		}
	end, { onCancel })
	local ref = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	return React.createElement(Dialog.Root, {
		ref = ref,
		disablePortal = false,
		size = Foundation.Enums.DialogSize.Medium,
		hasBackdrop = true,
		testId = "moments-creator-unfollow-dialog",
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			text = localization.title,
			LayoutOrder = 1,
		}),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 2,
			actions = {
				{
					text = props.unfollowText,
					variant = ButtonVariant.Alert,
					onActivated = props.onConfirm,
					testId = "moments-creator-unfollow-confirm",
				},
				{
					text = props.cancelText,
					variant = ButtonVariant.Standard,
					onActivated = props.onCancel,
					testId = "moments-creator-unfollow-cancel",
				},
			},
		}),
	})
end

local function CreatorAttribution(props)
	local tokens = useTokens()
	local moment = MomentContext.useMoment()

	local data = moment.store.getData(false)

	local localization
	local v2
	local isNotReady
	local state
	local state2
	local state3
	local setState
	local setState2
	local setState3
	local ref
	if FFlagMomentsCreatorFollow then
		localization = useLocalization(options)

		local isFollowing = React.useMemo(function()
			return FollowingStore.get().GetIsFollowing(tostring(data.creatorId))
		end, { data.creatorId })

		v2 = SignalsReact.useSignalState(isFollowing.data) == true

		isNotReady = SignalsReact.useSignalState(isFollowing.status) == "NotReady"

		state, setState = React.useState(false)

		state3, setState2 = React.useState(nil)

		state2, setState3 = React.useState(false)

		ref = React.useRef(false)
	end

	local state4, setState4 = React.useState(false)
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)

	React.useEffect(function()
		fn(ReactOtter.ease(if state4 then 0.6 else 0, {
			duration = if state4 then 0.05 else 0.03,
			easingStyle = Enum.EasingStyle.Quad,
		}))
	end, { state4 })

	local animationRatio = moment.animationRatio
	local mapped = React.joinBindings({ animationRatio, animatedBinding }):map(function(list)
		local remaining = 1 - list[1]
		local remaining2 = 1 - list[2]
		return 1 - remaining * remaining2
	end)

	local creatorUsername = useUsername(data.creatorId)

	local creatorVerified = useCreatorVerified(data.creatorId)

	local openProfile = useMomentsHost().openProfile
	local feedOptional
	if FFlagMomentsCreatorFollow or FFlagMomentsFlushDwellBeforeNavigation then
		feedOptional = FeedContext.useFeedOptional()
	end

	local callback = React.useCallback(
		function()
			if openProfile ~= nil then
				local feedActionFields = makeFeedActionFields(data.momentId, data.feedItemId, data.feedSessionId)
				if feedActionFields ~= nil then
					fireAnalyticsEvent(EventNames.ProfileCreatorInfoTapped, feedActionFields)
				end
				if FFlagMomentsFlushDwellBeforeNavigation and feedOptional ~= nil then
					feedOptional.flushView(
						if FFlagMomentsNavigationEvent then NavigationDestinationType.CreatorProfile else nil
					)
				end
				openProfile(data.creatorId)
			end
		end,
		if FFlagMomentsFlushDwellBeforeNavigation then {
			openProfile,
			feedOptional,
			data.creatorId,
			data.momentId,
			data.feedItemId,
			data.feedSessionId,
		} else { openProfile, data.creatorId, data.momentId, data.feedItemId, data.feedSessionId }
	)

	local size_800 = tokens.Size.Size_800

	local text = if creatorUsername and creatorVerified then `{creatorUsername} {result}` else creatorUsername

	local fn2 = if FFlagMomentsCreatorFollow
		then React.useCallback(function(flag: boolean)
			if ref.current then
				return
			end

			local currentLocalization = localization
			ref.current = true
			setState2(flag)
			setState(true)
			getCreatorFollowLogger():debug("request started creatorId={}", data.creatorId) -- inferred equivalent call

			local success, result = pcall(function()
				local loggedChallengeNetwork = createLoggedChallengeNetwork(data.creatorId) -- inferred equivalent call
				getCreatorFollowLogger():debug("challenge network ready creatorId={}", data.creatorId) -- inferred equivalent call
				local followingStore = FollowingStore.get()

				local v
				if flag then
					v = followingStore.Follow(tostring(data.creatorId), loggedChallengeNetwork)
				else
					v = followingStore.Unfollow(tostring(data.creatorId), loggedChallengeNetwork)
				end
				getCreatorFollowLogger():debug("request dispatched creatorId={}", data.creatorId) -- inferred equivalent call
				return v
			end)
			if not success then
				ref.current = false
				setState2(nil)
				setState(false)
				getCreatorFollowLogger():warning( -- inferred equivalent call
					"request setup failed creatorId={} error={}",
					data.creatorId,
					tostring(result)
				)
				showFollowToast(currentLocalization.somethingIsWrong) -- inferred equivalent call
				return
			end

			return result:andThen(function()
				ref.current = false
				setState2(nil)
				setState(false)
				if FFlagSocialFollowAttribution and flag then
					FollowAttribution.reportFollowSuccess({
						surface = FollowAttribution.Surface.Moments,
						source = FollowAttribution.Source.MomentsFeed,
					})
				end
				local feedItemId = data.feedItemId

				if
					feedOptional ~= nil
					and (FFlagMomentsCreatorFollowPreference or feedItemId ~= nil and feedItemId ~= "")
				then
					local success, result = pcall(function()
						if FFlagMomentsCreatorFollowPreference then
							local logPreference = feedOptional.logPreference
							assert(
								logPreference ~= nil,
								"Expected preference telemetry when follow preferences are enabled"
							)

							logPreference(
								if flag then SignalPreferenceType.AddFollow else SignalPreferenceType.RemoveFollow,
								{
									targetId = tostring(data.creatorId),
									itemId = if feedItemId ~= nil and feedItemId ~= "" then feedItemId else nil,
									tracingId = data.feedSessionId,
								}
							)
						elseif feedItemId ~= nil and feedItemId ~= "" then
							feedOptional.logAction(
								if flag then SignalActionType.AddFollow else SignalActionType.RemoveFollow,
								{ itemId = feedItemId, tracingId = data.feedSessionId },
								{}
							)
						end
					end)
					if not success then
						getCreatorFollowLogger():warning( -- inferred equivalent call
							"preference signal failed creatorId={} error={}",
							data.creatorId,
							tostring(result)
						)
					end
				end
				getCreatorFollowLogger():debug("request succeeded creatorId={}", data.creatorId) -- inferred equivalent call
				if not FFlagMomentsHideFollowSuccessToast then
					showFollowToast(if flag then currentLocalization.followed else currentLocalization.unfollowed) -- inferred equivalent call
				end
			end, function(err)
				ref.current = false
				setState2(nil)
				setState(false)
				local errorType
				if type(err) == "table" and err.errorType ~= nil then
					errorType = tostring(err.errorType)
				else
					errorType = "Unknown"
				end

				local responseCode
				if type(err) == "table" and err.responseCode ~= nil then
					responseCode = tostring(err.responseCode)
				else
					responseCode = "Unknown"
				end

				getCreatorFollowLogger():warning( -- inferred equivalent call
					"request failed creatorId={} errorType={} responseCode={}",
					data.creatorId,
					errorType,
					responseCode
				)

				showFollowToast(if errorType == FollowingUpdateErrorTypeEnum.Captcha then currentLocalization.userNotPassedCaptchaError else currentLocalization.somethingIsWrong) -- inferred equivalent call
			end)
		end, { data.creatorId, data.feedItemId, data.feedSessionId, feedOptional, localization })
		else nil

	local onActivated = if FFlagMomentsCreatorFollow
		then React.useCallback(function()
			if v2 then
				setState3(true)
				return
			end
			return fn2(true)
		end, { v2, fn2 })
		else nil

	local onConfirm = if FFlagMomentsCreatorFollow
		then React.useCallback(function()
			setState3(false)
			return fn2(false)
		end, { fn2 })
		else nil

	local v3 = if not FFlagMomentsCreatorFollow then nil elseif state3 ~= nil then not state3 else v2

	local isDisabled = if FFlagMomentsCreatorFollow then isNotReady or state else nil

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,

		testId = (FFlagMomentsFlushDwellBeforeNavigation or FFlagLuaAppAddTestIdsForArrow)
			and "--moments-creator-attribution"
			or nil,
		tag = "row align-x-left align-y-center gap-small auto-xy",

		stateLayer = { affordance = StateLayerAffordance.None },
		onActivated = if openProfile ~= nil then callback else nil,
		onStateChanged = function(p)
			setState4(p == ControlState.Pressed or p == ControlState.SelectedPressed)
		end,
	}, {
		Avatar = React.createElement(ImageWithSkeleton, {
			LayoutOrder = 1,
			Image = getRbxThumb(ThumbnailType.AvatarHeadShot, data.creatorId, ThumbnailSize.Medium),
			Size = UDim2.fromOffset(size_800, size_800),
			radius = Radius.Circle,
			backgroundStyle = mapped:map(function(value: number)
				return getColorStyleWithTransparency(tokens.Color.Shift.Shift_300, value)
			end),
			imageStyle = mapped:map(function(value: number)
				return getColorStyleWithTransparency(v, value)
			end),
		}),

		Username = if text
			then React.createElement(Text, {
				LayoutOrder = 2,
				tag = "auto-xy text-title-large text-align-x-left text-align-y-center text-truncate-end content-emphasis",
				Text = text,
				testId = FFlagLuaAppAddTestIdsForArrow and "--moments-creator-username" or nil,
				textStyle = mapped:map(function(value: number)
					return getColorStyleWithTransparency(tokens.Color.Content.Emphasis, value)
				end),
			})
			else React.createElement(Skeleton, {
				LayoutOrder = 2,
				radius = Radius.Medium,
				Size = UDim2.fromOffset(vector2.X, vector2.Y),
			}),
		FollowAction = if FFlagMomentsCreatorFollow and data.creatorId ~= getLocalUserId()
			then React.createElement(View, {
				LayoutOrder = 3,
				tag = "row align-x-center align-y-center size-0-600 auto-x padding-x-small radius-small",
				backgroundStyle = mapped:map(function(value: number)
					return getColorStyleWithTransparency(tokens.Color.ActionStandard.Background, value)
				end),
				isDisabled = isDisabled,
				onActivated = onActivated,
				stroke = {
					Color = tokens.Color.Content.Emphasis.Color3,
					Transparency = mapped:map(function(value: number)
						return getColorStyleWithTransparency(tokens.Color.Content.Emphasis, value).Transparency or 0
					end),
					Thickness = if isDisabled then 0 else tokens.Stroke.Standard,
					BorderStrokePosition = Enum.BorderStrokePosition.Inner,
				},
				testId = "moments-creator-follow-button",
			}, {
				Label = React.createElement(Text, {
					Text = if v3 then localization.following else localization.follow,
					tag = "auto-xy text-label-small content-system-contrast",
					testId = "moments-creator-follow-button--text",
					textStyle = mapped:map(function(value: number)
						return getColorStyleWithTransparency(
							tokens.Color.System.Contrast,
							if isDisabled then 1 else value
						)
					end),
				}, {
					Loading = if isDisabled
						then React.createElement(Loading, {
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
							size = IconSize.XSmall,
						})
						else nil,
				}),
			})
			else nil,

		UnfollowDialog = if FFlagMomentsCreatorFollow and state2
			then React.createElement(UnfollowConfirmationDialog, {
				cancelText = localization.cancel,
				creatorUsername = creatorUsername or tostring(data.creatorId),
				onCancel = function()
					setState3(false)
				end,
				onConfirm = onConfirm,
				unfollowText = localization.unfollow,
			})
			else nil,
	})
end

return React.memo(CreatorAttribution)