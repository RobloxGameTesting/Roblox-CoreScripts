local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)
local Motion = require(parent.Motion)
local Constants = require(script.Parent.Parent.Constants)
local shouldHoldForExit = require(script.Parent.Parent.shouldHoldForExit)
local FFlagLoadingScreenMilestones = require(parent.SharedFlags).FFlagLoadingScreenMilestones
local FFlagTiltLoadingScreenDismissOnLoaded = require(parent.SharedFlags).FFlagTiltLoadingScreenDismissOnLoaded
local FFlagLoadingScreenRatingBadge = require(parent.SharedFlags).FFlagLoadingScreenRatingBadge
local Players = require(parent.MockableProxyServices).Players
local ReplicatedFirst = require(parent.MockableProxyServices).ReplicatedFirst
local Game = require(parent.MockableProxyServices).game
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local Types = require(ProgressLoading.LoadingScreenMilestones.Types)
local RatingDisplayTypes = require(ProgressLoading.RatingDisplay.RatingDisplayTypes)

local ANIMATION = Constants.ANIMATION

local state = Motion.createState(
	{ reveal = 1 },
	{
		default = Motion.transition({ duration = ANIMATION.chromeFadeIn }),
	}
)

local state2 = Motion.createState(
	{ reveal = 0 },
	{
		default = Motion.transition({ duration = ANIMATION.closeDur }),
	}
)

local Constants2 = require(ProgressLoading.LoadingScreenMilestones.Constants)
local AbortReason = Constants2.AbortReason
local Milestone = Constants2.Milestone
local DismissSource = Constants2.DismissSource
local function useExperienceLoadingLifecycle(flag: boolean, p, current, current2)
	local ref = if FFlagLoadingScreenMilestones then React.useRef(p) else nil
	local ref2 = if FFlagLoadingScreenRatingBadge then React.useRef(current2) else nil
	if ref2 then
		ref2.current = current2
	end
	local isVisible, setIsVisible = React.useState(function(): boolean
		if not flag then
			return true
		end
		return not ReplicatedFirst:IsDefaultLoadingGuiRemoved()
	end)
	local isDismissing, setIsDismissing = React.useState(false)
	local motion, current3 = Motion.useMotion(state)
	local ref3 = React.useRef(motion.reveal)
	local ref4 = React.useRef(current3)
	ref4.current = current3
	local ref5 = React.useRef(current)
	ref5.current = current
	local ref6 = React.useRef(nil)
	local onEnterComplete = React.useCallback(function()
		if ref6.current then
			ref6.current()
		end
	end, {})

	React.useEffect(function()
		if not flag then
			return
		end
		local current = if ref then ref.current else nil
		if FFlagLoadingScreenMilestones and current then
			current.record(Milestone.ScreenVisible)
		end
		local connections = {}
		local flag2 = false
		local flag3 = false
		local thread
		local thread2
		local thread3
		local flag4 = false
		local flag5 = false

		local isVisible2 = isVisible

		local function startDismiss()
			if FFlagLoadingScreenRatingBadge and (flag3 or flag2) then
				return
			end
			if FFlagLoadingScreenMilestones and current then
				current.record(Milestone.DismissStarted)
			end
			flag2 = true
			setIsDismissing(true)

			local function fadeChrome()
				thread = nil
				if flag3 then
					return
				end
				ref4.current(state2, {
					onAnimationComplete = function(p)
						if p ~= true or flag3 then
							return
						end
						if FFlagLoadingScreenMilestones and current then
							current.record(Milestone.ScreenHidden)
						end
						if not FFlagTiltLoadingScreenDismissOnLoaded then
							ReplicatedFirst:SetDefaultLoadingGuiRemoved()
						end
						setIsVisible(false)
						if ref5.current then
							ref5.current()
						end
					end,
				})
			end

			if UserGameSettings.ReducedMotion then
				fadeChrome()
			else
				thread = task.delay(ANIMATION.closeDur, fadeChrome)
			end
		end

		local function doDismiss() -- 4 equivalent calls inferred from this helper
			local current = if ref2 then ref2.current else nil
			if FFlagLoadingScreenRatingBadge and isVisible2 and current then
				current.requestDismiss(startDismiss)
			else
				startDismiss()
			end
		end

		function ref6.current()
			if flag3 or flag2 then
				return
			end
			if not shouldHoldForExit(UserGameSettings.ReducedMotion) then
				flag4 = true
				if flag5 then
					doDismiss() -- inferred equivalent call
				end
				return
			end
			thread3 = task.delay(ANIMATION.enterExitHold, function()
				thread3 = nil
				if flag3 or flag2 then
					return
				end
				flag4 = true
				if FFlagLoadingScreenMilestones and current then
					current.record(Milestone.DismissGateReleased)
				end
				if flag5 then
					doDismiss() -- inferred equivalent call
				end
			end)
		end

		local function dismiss() -- 4 equivalent calls inferred from this helper
			if flag2 then
				return
			end

			if not shouldHoldForExit(UserGameSettings.ReducedMotion) then
				doDismiss() -- inferred equivalent call
			elseif flag4 then
				doDismiss() -- inferred equivalent call
			else
				flag5 = true
			end
		end

		local function waitForCharacterAndDismiss() -- 2 equivalent calls inferred from this helper
			if thread2 then
				return
			end
			thread2 = task.spawn(function()
				if Players.CharacterAutoLoads then
					local localPlayer = Players.LocalPlayer
					if not localPlayer then
						Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
						localPlayer = Players.LocalPlayer
					end
					if not localPlayer.Character then
						localPlayer.CharacterAdded:Wait()
					end
				end
				thread2 = nil
				if flag3 then
					return
				end
				if FFlagLoadingScreenMilestones and current then
					current.dismissRequested(DismissSource.NormalReady)
				end
				dismiss() -- inferred equivalent call
			end)
		end

		local function handleFinishedReplicating() -- 1 equivalent call inferred from this helper
			if Game:IsLoaded() then
				waitForCharacterAndDismiss() -- inferred equivalent call
				return
			end
			local loadedConnection
			loadedConnection = Game.Loaded:Connect(function()
				loadedConnection:Disconnect()
				waitForCharacterAndDismiss() -- inferred equivalent call
			end)
			table.insert(connections, loadedConnection)
		end

		local function dismissOnLoaded() -- 1 equivalent call inferred from this helper
			if FFlagLoadingScreenMilestones and current then
				current.dismissRequested(DismissSource.NormalReady)
			end
			dismiss() -- inferred equivalent call
		end

		if FFlagTiltLoadingScreenDismissOnLoaded then
			table.insert(connections, Game.Loaded:Connect(dismissOnLoaded))
		else
			table.insert(connections, ReplicatedFirst.FinishedReplicating:Connect(handleFinishedReplicating))
		end
		table.insert(
			connections,
			ReplicatedFirst.RemoveDefaultLoadingGuiSignal:Connect(function()
				if FFlagLoadingScreenMilestones and current then
					current.dismissRequested(DismissSource.DeveloperOverride)
				end
				dismiss() -- inferred equivalent call
			end)
		)

		if FFlagTiltLoadingScreenDismissOnLoaded then
			if Game:IsLoaded() then
				dismissOnLoaded() -- inferred equivalent call
			end
		elseif ReplicatedFirst:IsFinishedReplicating() then
			handleFinishedReplicating() -- inferred equivalent call
		end

		if ReplicatedFirst:IsDefaultLoadingGuiRemoved() then
			if FFlagLoadingScreenMilestones and current then
				current.dismissRequested(DismissSource.DeveloperOverride)
			end
			dismiss() -- inferred equivalent call
		end

		return function()
			flag3 = true
			if FFlagLoadingScreenMilestones and current then
				current.abort(AbortReason.Unmounted)
			end
			ref6.current = nil
			if thread3 then
				task.cancel(thread3)
			end
			if thread then
				task.cancel(thread)
			end
			if thread2 and coroutine.status(thread2) ~= "dead" then
				task.cancel(thread2)
			end
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { flag })

	return {
		isVisible = isVisible,
		isDismissing = isDismissing,
		chromeReveal = ref3.current,
		onEnterComplete = onEnterComplete,
		milestones = if ref then ref.current else nil,
	}
end

return useExperienceLoadingLifecycle