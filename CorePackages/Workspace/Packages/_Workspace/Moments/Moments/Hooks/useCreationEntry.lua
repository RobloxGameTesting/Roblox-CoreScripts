local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local AppTabBarRodux = require(parent.AppTabBarRodux)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local MomentsCommon = require(parent.MomentsCommon)

local SetTabBarVisible = AppTabBarRodux.Actions.SetTabBarVisible
local Analytics = MomentsCommon.Analytics
local FunnelEventNames = Analytics.FunnelEventNames

local createGalleryCaptureSource = require(Moments.Capture.createGalleryCaptureSource)
local isStudio = require(parent.MomentsCommon.isStudio)
local hasGalleryApi = require(Moments.Capture.hasGalleryApi)
local logCreationEntryResolved = require(Moments.Analytics.logCreationEntryResolved)
local FFlagMomentsCreationEntryOutcome = require(Moments.Flags.FFlagMomentsCreationEntryOutcome)
local FFlagMomentsCreationGalleryExitAnalytics = MomentsCommon.Flags.FFlagMomentsCreationGalleryExitAnalytics

local function useCreationEntry(entry)
	local isCreating, setIsCreating = React.useState(false)
	local state, setState = React.useState(false)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(false)

	local dispatch = useDispatch()
	local flag = entry == nil or entry.manageTabBarVisibility ~= false

	local studio = isStudio()
	local galleryApi = hasGalleryApi()
	local v = studio or not galleryApi

	local onCreatePressed = React.useCallback(function()
		local sessionId = if FFlagMomentsCreationEntryOutcome
			then Analytics.SessionManager.getSessionId(FunnelEventNames.FunnelTypes.CreationFlow)
			else nil

		if v then
			setIsCreating(true)
			if FFlagMomentsCreationEntryOutcome then
				logCreationEntryResolved.log(logCreationEntryResolved.Outcome.GalleryUnavailable, sessionId)
			end
			return
		end

		if ref2.current then
			if FFlagMomentsCreationEntryOutcome then
				logCreationEntryResolved.log(logCreationEntryResolved.Outcome.RequestInFlight, sessionId)
			end
			return
		end
		ref2.current = true
		task.spawn(function()
			ref.current = createGalleryCaptureSource(nil, function(list, p, p2, total)
				ref2.current = false
				if p and #list == 0 then
					setState(true)
				else
					setIsCreating(true)
				end
				if FFlagMomentsCreationEntryOutcome then
					logCreationEntryResolved.log(
						logCreationEntryResolved.resolveGalleryOutcome(p, #list, p2),
						sessionId,
						if FFlagMomentsCreationGalleryExitAnalytics and p and total ~= nil then {
							eligible = #list,
							total = total,
						} else nil
					)
				end
			end)
		end)
	end, { v })

	React.useEffect(function()
		if flag and isCreating then
			dispatch(SetTabBarVisible(false))
		end
		return function()
			if flag and isCreating then
				dispatch(SetTabBarVisible(true))
			end
		end
	end, { isCreating, dispatch, flag })

	local onExitCreation = React.useCallback(function()
		ref.current = nil
		setIsCreating(false)
	end, {})

	local onExitFtux = React.useCallback(function()
		ref.current = nil
		setState(false)
	end, {})

	return {
		isCreating = isCreating,
		showFtux = not v and state,
		captureSource = if v then nil else ref.current,
		onCreatePressed = onCreatePressed,
		onExitCreation = onExitCreation,
		onExitFtux = onExitFtux,
	}
end

return useCreationEntry