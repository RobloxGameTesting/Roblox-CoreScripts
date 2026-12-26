local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)
local RunService = game:GetService("RunService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local LoadingScreenMilestones = require(ProgressLoading.LoadingScreenMilestones.LoadingScreenMilestones)
local Constants = require(ProgressLoading.LoadingScreenMilestones.Constants)
local FFlagLoadingScreenMilestones = require(parent.SharedFlags).FFlagLoadingScreenMilestones

local function useDeferredLoadingLifecycle(flag: boolean, instance, current, current2: number?)
	local state, setState = React.useState(nil)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(current)
	ref2.current = current
	local ref3 = React.useRef(current2)
	ref3.current = current2
	local ref4 = React.useRef(false)
	local callback = React.useCallback(function(a: boolean?, b: boolean?)
		if ref4.current then
			return
		end
		ref4.current = true
		if ref.current then
			ref.current.abort(Constants.AbortReason.Cancelled)
		end
		if ref2.current then
			ref2.current(a, b)
		end
	end, {})

	React.useEffect(function()
		if not flag then
			return
		end
		RunService:SetRobloxGuiFocused(true)
		local current
		local connections = {}
		local fn
		if FFlagLoadingScreenMilestones then
			current = LoadingScreenMilestones.start({
				page = Constants.Page.TiltLoadingScreen,
				host = Constants.Host.DeferredJoin,
				destinationUniverseId = ref3.current,
				holdEnabled = false,
				reducedMotion = UserGameSettings.ReducedMotion,
			})
			ref.current = current
			setState(current)
			if current then
				current.record(Constants.Milestone.ScreenVisible)
			end
			if current and instance then
				local function onLoadingStateChanged()
					if ref4.current then
						return
					end
					local prefetchDownloadStatus = instance:GetPrefetchDownloadStatus()
					if
						prefetchDownloadStatus == Enum.PrefetchDownloadStatus.InProgress
						or instance.PregameLoadingScreenOnly
					then
						return
					end
					if prefetchDownloadStatus == Enum.PrefetchDownloadStatus.Completed then
						current.dismissRequested(Constants.DismissSource.NormalReady)
						current.record(Constants.Milestone.DismissStarted)
						current.record(Constants.Milestone.ScreenHidden)
						current.complete()
					else
						current.abort(Constants.AbortReason.Unmounted)
					end
				end
				fn = onLoadingStateChanged
				table.insert(connections, instance.PrefetchDownloadStatusChanged:Connect(onLoadingStateChanged))
				table.insert(
					connections,
					instance:GetPropertyChangedSignal("PregameLoadingScreenOnly"):Connect(onLoadingStateChanged)
				)

				onLoadingStateChanged()
			end
		end
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
			if current then
				if fn then
					fn()
				end
				current.abort(Constants.AbortReason.Unmounted)
			end
			RunService:SetRobloxGuiFocused(false)
		end
	end, { flag, instance })

	return state, callback
end

return useDeferredLoadingLifecycle