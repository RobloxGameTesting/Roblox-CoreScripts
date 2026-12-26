local ExperienceLoadingScript = script:FindFirstAncestor("ExperienceLoadingScript")
local parent = ExperienceLoadingScript.Parent

local ExperienceService = game:GetService("ExperienceService")

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local Responsive = require(parent.Responsive)
local LoggingProtocol = require(parent.LoggingProtocol)
local Game = require(parent.MockableProxyServices).game

local GetGameProductInfo = require(ExperienceLoadingScript.Thunks.GetGameProductInfo)
local GetIsSubjectToChinaPolicies = require(ExperienceLoadingScript.Thunks.GetIsSubjectToChinaPolicies)
local GetUniverseId = require(ExperienceLoadingScript.Thunks.GetUniverseId)

local GetFFlagReportFirstExperienceCancelled = require(ExperienceLoadingScript.Flags.GetFFlagReportFirstExperienceCancelled)
local FFlagLoadingScreenControlMilestones = require(parent.SharedFlags).FFlagLoadingScreenControlMilestones
local FFlagLoadingScreenRatingBadge = require(parent.SharedFlags).FFlagLoadingScreenRatingBadge
local LoadingScreenMilestones = require(parent.ProgressLoading.LoadingScreenMilestones)

local QueueExperimentation = require(parent.SocialExperiments).QueueExperimentation

local ProgressLoading = require(parent.ProgressLoading)
local LoadingScreenView = ProgressLoading.LoadingScreenView
local PlaceLauncherState = ProgressLoading.PlaceLauncherState

local createNetworking = ProgressLoading.createNetworking

local function LoadingScreenWrapper(props)
	local placeId = useSelector(function(p)
		return p.gameIds and p.gameIds.placeId or props.placeId
	end)
	local universeId = useSelector(function(p)
		return p.gameIds and p.gameIds.universeId or 0
	end)
	local productInfo = useSelector(function(p)
		return p.productInfo
	end)
	local isSubjectToChinaPolicies = useSelector(function(p)
		return p.isSubjectToChinaPolicies
	end)
	local dispatch = useDispatch()

	local shouldStartFadeOut, setShouldStartFadeOut = React.useState(false)

	local ref = React.useRef(nil)
	ref.current = Responsive.usePreferredInput()

	React.useEffect(function()
		dispatch(GetUniverseId(createNetworking, placeId))
		dispatch(GetGameProductInfo(placeId))
		dispatch(GetIsSubjectToChinaPolicies())
	end, { placeId, dispatch })

	local ratingDisplay = if FFlagLoadingScreenRatingBadge then props.ratingDisplay else nil
	React.useEffect(function()
		local function startFadeOut() -- 1 equivalent call inferred from this helper
			setShouldStartFadeOut(true)
		end
		local loadedConnection = Game.Loaded:Connect(function()
			if ratingDisplay then
				ratingDisplay.requestDismiss(startFadeOut)
			else
				startFadeOut() -- inferred equivalent call
			end
		end)
		return function()
			loadedConnection:Disconnect()
		end
	end, { ratingDisplay })

	React.useEffect(function()
		if not (QueueExperimentation.isInExperiment() and ExperienceService:GetFollowUserId() > 0 and placeId > 0) then
			return
		end
		if ExperienceService:GetPlaceJoinState() == PlaceLauncherState.Queued then
			QueueExperimentation.logExposure()
			return
		end
		local placeJoinStateChangedConnection = ExperienceService.PlaceJoinStateChanged:Connect(function(p)
			if p == PlaceLauncherState.Queued then
				QueueExperimentation.logExposure()
			end
		end)
		return function()
			placeJoinStateChangedConnection:Disconnect()
		end
	end, { placeId })

	return React.createElement(LoadingScreenView, {
		placeId = placeId,
		universeId = universeId,
		productInfo = productInfo,
		isSubjectToChinaPolicies = isSubjectToChinaPolicies,
		preferredInputRef = ref,
		shouldStartFadeOut = shouldStartFadeOut,
		manageRobloxGuiFocus = true,
		milestones = if FFlagLoadingScreenControlMilestones then props.milestones else nil,
		ratingDisplay = ratingDisplay,
		onCloseButtonActivated = function()
			if FFlagLoadingScreenControlMilestones and props.milestones then
				props.milestones.abort(LoadingScreenMilestones.AbortReason.Cancelled)
			end
			if ratingDisplay then
				ratingDisplay.controller.abort()
			end
			if GetFFlagReportFirstExperienceCancelled then
				LoggingProtocol.default:logEventOnce("first_experience_cancelled")
			end
			Game:Shutdown()
		end,
		onGamepadCancel = function()
			if not Game:IsLoaded() or ratingDisplay and not shouldStartFadeOut then
				if FFlagLoadingScreenControlMilestones and props.milestones then
					props.milestones.abort(LoadingScreenMilestones.AbortReason.Cancelled)
				end
				if ratingDisplay then
					ratingDisplay.controller.abort()
				end
				Game:Shutdown()
			end
		end,
	})
end

return LoadingScreenWrapper