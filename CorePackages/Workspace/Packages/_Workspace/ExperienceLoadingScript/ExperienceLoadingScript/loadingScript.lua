local ExperienceLoadingScript = script:FindFirstAncestor("ExperienceLoadingScript")
local parent = ExperienceLoadingScript.Parent

local Foundation = require(parent.Foundation)
local ColorMode = Foundation.Enums.ColorMode

local Players = require(parent.MockableProxyServices).Players
local ReplicatedFirst = require(parent.MockableProxyServices).ReplicatedFirst
local RunService = require(parent.MockableProxyServices).RunService
local VRService = require(parent.MockableProxyServices).VRService
local SplashScreenManager = require(parent.SplashScreenManager).SplashScreenManager
local IsVRAppBuild = require(parent.AppCommonLib).IsVRAppBuild

local LoadingScreenMilestones = require(parent.ProgressLoading.LoadingScreenMilestones)
local AbortReason = LoadingScreenMilestones.AbortReason
local FFlagLoadingScreenMilestones = require(parent.SharedFlags).FFlagLoadingScreenMilestones
local FFlagLoadingScreenControlMilestones = require(parent.SharedFlags).FFlagLoadingScreenControlMilestones
local FFlagTiltLoadingScreenEnterExitHold = require(parent.SharedFlags).FFlagTiltLoadingScreenEnterExitHold

local FFlagTiltLoadingScreenDismissOnLoaded = require(parent.SharedFlags).FFlagTiltLoadingScreenDismissOnLoaded
local isTiltLoadingScreenEnabled = require(parent.ProgressLoading).isTiltLoadingScreenEnabled
local FFlagLoadingScreenSharedUniverseId = require(parent.SharedFlags).FFlagLoadingScreenSharedUniverseId
local FFlagLoadingScreenRatingBadge = require(parent.SharedFlags).FFlagLoadingScreenRatingBadge

local createJoiningUniverseId = require(parent.ProgressLoading.createJoiningUniverseId)
local createRatingDisplay = require(parent.ProgressLoading.createRatingDisplay)
local createRatingDisplayController = require(parent.ProgressLoading.createRatingDisplayController)
local RatingDisplayTypes = require(parent.ProgressLoading.RatingDisplayTypes)
local Signals = require(parent.Signals)
local FFlagGameJoinRatingDisplayController = require(parent.ProgressLoading.FFlagGameJoinRatingDisplayController)

local FFlagExperienceGuidelinesRatingDisplayStore = require(parent.DataHydration.FFlagExperienceGuidelinesRatingDisplayStore)

local CoreGui = game:GetService("CoreGui")

local Game = require(parent.MockableProxyServices).game
local waitProxy = require(parent.MockableProxyServices).waitProxy
local settingsProxy = require(parent.MockableProxyServices).settingsProxy

game:DefineFastInt("FPSAwareSplashScreenTimeout", 30)

local UIBlox = require(parent.UIBlox)
local UIBloxInGameConfig = require(parent.CoreScriptsInitializer).UIBloxInGameConfig
UIBlox.init(UIBloxInGameConfig)

local Constants = UIBlox.App.Style.Constants

local UiModeStyleProvider = require(parent.Style).UiModeStyleProvider

local Create = require(parent.AppCommonLib).Create
local LoadingScreen = require(ExperienceLoadingScript.LoadingScreen)
local LoadingScreenReducer = require(ExperienceLoadingScript.Reducers.LoadingScreenReducer)
local LoggingProtocol = require(parent.LoggingProtocol)
local ProgressLoadingConstants = require(parent.ProgressLoading.Constants)

local function GenerateDevGUIBlackoutCurtain()
	local screenGui = Create("ScreenGui")({
		Name = "DevGUIBlackoutCurtain",
		DisplayOrder = 8,
		IgnoreGuiInset = true,
	})

	Create("Frame")({
		Name = "BlackFrame",
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0,
		Size = UDim2.fromScale(10, 10),
		Position = UDim2.fromOffset(0, 0),
		Active = true,
		Parent = screenGui,
	})
	screenGui.Parent = CoreGui

	return screenGui
end

local function mountTiltLoadingScreen(placeId, callback, p, getJoiningUniverseId)
	local React = require(parent.React)
	local ReactRoblox = require(parent.ReactRoblox)
	local tiltLoadingScreen = require(parent.ProgressLoading).TiltLoadingScreen

	local robloxLoadingGUI = Instance.new("Folder")
	robloxLoadingGUI.Name = "RobloxLoadingGUI"
	robloxLoadingGUI.Parent = CoreGui

	local root = ReactRoblox.createRoot(robloxLoadingGUI)
	local done = false
	local function unmount() -- 1 equivalent call inferred from this helper
		if FFlagLoadingScreenMilestones and p then
			p.abort(AbortReason.Unmounted)
		end
		root:unmount()
		robloxLoadingGUI:Destroy()
	end
	local function onCancel(a: boolean?, b: boolean?)
		if done or b and Game:IsLoaded() then
			return
		end
		done = true
		if FFlagLoadingScreenMilestones and p then
			p.abort(AbortReason.Cancelled)
		end
		if a then
			LoggingProtocol.default:logEventOnce("first_experience_cancelled")
		end
		Game:Shutdown()
	end

	root:render(React.createElement(tiltLoadingScreen, {
		milestones = if FFlagLoadingScreenMilestones then p else nil,
		placeId = placeId,
		getJoiningUniverseId = getJoiningUniverseId,
		onCancel = onCancel,
		onDismissComplete = function()
			if FFlagTiltLoadingScreenDismissOnLoaded then
				callback()
				return
			end
			if FFlagLoadingScreenMilestones and p then
				p.complete()
			end
			unmount() -- inferred equivalent call
			callback()
			LoggingProtocol.default:logEventOnce("first_experience_interactive")
		end,
	}))

	return unmount
end

local function loadingScript(placeId, p, p2: number?, flag: boolean?)
	local joiningUniverseId
	if FFlagLoadingScreenSharedUniverseId and not VRService.VREnabled and not IsVRAppBuild() then
		joiningUniverseId = createJoiningUniverseId(placeId, p2)
	end
	local ratingDisplayController
	local function destroyJoiningUniverseId() -- 4 equivalent calls inferred from this helper
		if ratingDisplayController then
			ratingDisplayController.destroy()
			ratingDisplayController = nil
		end
		if joiningUniverseId then
			joiningUniverseId.destroy()
			joiningUniverseId = nil
		end
	end
	if FFlagGameJoinRatingDisplayController and FFlagExperienceGuidelinesRatingDisplayStore and joiningUniverseId then
		ratingDisplayController = createRatingDisplayController({
			showedMaturityRating = flag == true,
			getUniverseId = joiningUniverseId.getUniverseId,
		})
	end
	local ratingDisplay
	if FFlagLoadingScreenRatingBadge and ratingDisplayController and not isTiltLoadingScreenEnabled() then
		ratingDisplay = createRatingDisplay({
			controller = ratingDisplayController,
			displayOrder = ProgressLoadingConstants.RATING_DISPLAY_ORDER,
		})
	end

	local effect

	local function destroyRatingDisplay(flag: boolean) -- 1 equivalent call inferred from this helper
		local previousRatingDisplay = ratingDisplay
		ratingDisplay = nil
		if not previousRatingDisplay then
			return
		end

		ratingDisplayController = nil
		local currentJoiningUniverseId
		local function destroy() -- 1 equivalent call inferred from this helper
			if effect then
				effect()
				effect = nil
			end
			if flag then
				previousRatingDisplay.controller.abort()
			else
				previousRatingDisplay.controller.destroy()
			end
			previousRatingDisplay.destroy()
			if currentJoiningUniverseId then
				currentJoiningUniverseId.destroy()
			end
		end
		local function isCarried(phase): boolean -- 2 equivalent calls inferred from this helper
			return phase == "WaitingForPresentation" or phase == "Displaying"
		end

		if flag or not isCarried(previousRatingDisplay.controller.getPhase(false)) then -- inferred equivalent call
			destroy() -- inferred equivalent call
			return
		end

		currentJoiningUniverseId = joiningUniverseId
		joiningUniverseId = nil
		effect = Signals.createEffect(function(p)
			if not isCarried(previousRatingDisplay.controller.getPhase(p)) then -- inferred equivalent call
				task.spawn(destroy)
			end
		end)
	end

	local v = true
	local flag2 = false
	local flag3 = false

	local fn
	local tree
	local fn2
	local flag4 = false
	local result

	local devGUIBlackoutCurtain = GenerateDevGUIBlackoutCurtain()

	local Roact

	local function fn3() -- 4 equivalent calls inferred from this helper
		if devGUIBlackoutCurtain then
			devGUIBlackoutCurtain.Enabled = false
			devGUIBlackoutCurtain:Destroy()
			devGUIBlackoutCurtain = nil
		end
	end

	local function fn4(placeId)
		Roact = require(parent.Roact)
		local Rodux = require(parent.Rodux)
		local RoactRodux = require(parent.RoactRodux)
		local store = Rodux.Store.new(LoadingScreenReducer, {}, { Rodux.thunkMiddleware })

		local loadingScreenUI = Roact.createElement(LoadingScreen, {
			placeId = placeId,
			milestones = if FFlagLoadingScreenControlMilestones then result else nil,
			ratingDisplay = ratingDisplay,
		})
		local children = Roact.createElement(RoactRodux.StoreProvider, { store = store }, {
			Roact.createElement(UiModeStyleProvider, {
				style = {
					themeName = ColorMode.Dark,
					fontName = Constants.FontName.Gotham,
				},
			}, { loadingScreenUI = loadingScreenUI }),
		})
		children = Roact.createElement("Folder", nil, children)
		local result2 = Roact.mount(children, CoreGui, "RobloxLoadingGUI")

		RunService.Heartbeat:Wait()
		devGUIBlackoutCurtain.Enabled = false
		return result2
	end

	local function fn5()
		if FFlagTiltLoadingScreenDismissOnLoaded and fn2 then
			fn2()
			fn2 = nil
			return
		end
		if Roact then
			waitProxy(0.6)
			if tree ~= nil then
				if FFlagLoadingScreenControlMilestones and result then
					result.record(LoadingScreenMilestones.Milestone.ScreenHidden)
					result.complete()
				end

				Roact.unmount(tree)
				tree = nil
			end
		end
	end

	local function fn6(p: number)
		v = false

		fn5()

		SplashScreenManager.initialize(p / 2, game:GetFastInt("FPSAwareSplashScreenTimeout"), p)
		SplashScreenManager.addStatusChangeListener(function(p)
			v = p
			if v and fn then
				fn()
			end
		end)
		devGUIBlackoutCurtain.Enabled = true

		local LoadingScreen3D = require(ExperienceLoadingScript.LoadingScreen3D)
		LoadingScreen3D.Parent = devGUIBlackoutCurtain
	end

	local function fn7() -- 2 equivalent calls inferred from this helper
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
	end

	local function onFinishedReplicating()
		if Game:IsLoaded() then
			if FFlagLoadingScreenControlMilestones and result then
				result.dismissRequested(LoadingScreenMilestones.DismissSource.NormalReady)
			end
			if FFlagLoadingScreenRatingBadge and ratingDisplay then
				ratingDisplay.controller.setLoadingReady()
			end
			fn7() -- inferred equivalent call
			flag2 = true
			if fn then
				fn()
			end
		else
			local loadedConnection
			loadedConnection = Game.Loaded:Connect(function()
				loadedConnection:Disconnect()
				loadedConnection = nil
				if FFlagLoadingScreenControlMilestones and result then
					result.dismissRequested(LoadingScreenMilestones.DismissSource.NormalReady)
				end
				if FFlagLoadingScreenRatingBadge and ratingDisplay then
					ratingDisplay.controller.setLoadingReady()
				end
				fn7() -- inferred equivalent call
				flag2 = true
				if fn then
					fn()
				end
			end)
		end
	end

	if VRService.VREnabled or IsVRAppBuild() then
		fn6(p)
	elseif isTiltLoadingScreenEnabled() then
		if ReplicatedFirst:IsDefaultLoadingGuiRemoved() then
			if FFlagLoadingScreenSharedUniverseId then
				destroyJoiningUniverseId() -- inferred equivalent call
			end
			fn3() -- inferred equivalent call
			ReplicatedFirst:SetDefaultLoadingGuiRemoved()
			LoggingProtocol.default:logEventOnce("first_experience_interactive")
			return
		end
		local vREnabledChangedConnection
		local flag5 = true
		local function cleanUpTilt() -- 3 equivalent calls inferred from this helper
			flag5 = false
			if vREnabledChangedConnection then
				vREnabledChangedConnection:Disconnect()
				vREnabledChangedConnection = nil
			end
			fn3() -- inferred equivalent call
		end
		local result2
		if FFlagLoadingScreenMilestones then
			result2 = LoadingScreenMilestones.start({
				page = LoadingScreenMilestones.Page.TiltLoadingScreen,
				holdEnabled = FFlagTiltLoadingScreenEnterExitHold,
				reducedMotion = UserSettings():GetService("UserGameSettings").ReducedMotion,
			})
		end
		local function onTiltDismissComplete()
			if FFlagTiltLoadingScreenDismissOnLoaded then
				flag4 = true
				if fn then
					fn()
				end
			else
				cleanUpTilt() -- inferred equivalent call
			end
		end
		local unmount = mountTiltLoadingScreen(
			placeId,
			onTiltDismissComplete,
			result2,
			if FFlagLoadingScreenSharedUniverseId and joiningUniverseId then joiningUniverseId.getUniverseId else nil
		)
		if FFlagTiltLoadingScreenDismissOnLoaded then
			fn2 = function()
				if FFlagLoadingScreenMilestones and result2 then
					result2.complete()
				end
				unmount()
				cleanUpTilt() -- inferred equivalent call
			end
		end

		local function transitionToVR() -- 2 equivalent calls inferred from this helper
			if not flag5 then
				return
			end
			if FFlagLoadingScreenMilestones and result2 then
				result2.abort(AbortReason.VRHandoff)
			end
			cleanUpTilt() -- inferred equivalent call
			unmount()
			if FFlagLoadingScreenSharedUniverseId then
				destroyJoiningUniverseId() -- inferred equivalent call
			end
			if FFlagTiltLoadingScreenDismissOnLoaded then
				fn2 = nil
				fn = nil
			end
			loadingScript(placeId, p)
		end

		vREnabledChangedConnection = VRService:GetPropertyChangedSignal("VREnabled"):Connect(function()
			if VRService.VREnabled then
				transitionToVR() -- inferred equivalent call
			end
		end)

		if VRService.VREnabled then
			transitionToVR() -- inferred equivalent call
		end

		if flag5 then
			RunService.Heartbeat:Wait()
			if flag5 then
				devGUIBlackoutCurtain.Enabled = false
			end
		end
		if not FFlagTiltLoadingScreenDismissOnLoaded or not flag5 then
			return
		end
	else
		VRService:GetPropertyChangedSignal("VREnabled"):Connect(function()
			if VRService.VREnabled then
				if FFlagLoadingScreenControlMilestones and result then
					result.abort(AbortReason.VRHandoff)
				end

				if FFlagLoadingScreenRatingBadge then
					destroyRatingDisplay(true) -- inferred equivalent call
				end
				fn6(p)
			end
		end)

		if FFlagLoadingScreenControlMilestones and not ReplicatedFirst:IsDefaultLoadingGuiRemoved() then
			result = LoadingScreenMilestones.start({
				page = LoadingScreenMilestones.Page.LoadingScreenView,
				holdEnabled = false,
				reducedMotion = UserSettings():GetService("UserGameSettings").ReducedMotion,
			})
		end
		tree = fn4(placeId)
	end

	local flag5 = false
	local function allowRatingDismiss()
		if not ratingDisplay then
			return
		end
		flag5 = true

		task.spawn(function()
			if fn then
				fn()
			end
		end)
	end

	fn = function()
		if VRService.VREnabled then
			if v or settingsProxy().Rendering.QualityLevel ~= Enum.QualityLevel.Automatic then
				if FFlagLoadingScreenSharedUniverseId then
					destroyJoiningUniverseId() -- inferred equivalent call
				end
				fn3() -- inferred equivalent call
				ReplicatedFirst:SetDefaultLoadingGuiRemoved()
				LoggingProtocol.default:logEventOnce("first_experience_interactive")
			end
		elseif flag2 or flag3 then
			if FFlagTiltLoadingScreenDismissOnLoaded and fn2 and not flag4 then
				return
			end

			if FFlagLoadingScreenRatingBadge and ratingDisplay and tree and not flag5 then
				ratingDisplay.requestDismiss(allowRatingDismiss)
				return
			end
			fn5()
			if FFlagLoadingScreenRatingBadge then
				destroyRatingDisplay(false)
			end
			if FFlagLoadingScreenSharedUniverseId then
				destroyJoiningUniverseId() -- inferred equivalent call
			end
			fn3() -- inferred equivalent call
			ReplicatedFirst:SetDefaultLoadingGuiRemoved()
			LoggingProtocol.default:logEventOnce("first_experience_interactive")
		end
	end

	ReplicatedFirst.FinishedReplicating:Connect(onFinishedReplicating)
	if ReplicatedFirst:IsFinishedReplicating() then
		onFinishedReplicating()
	end

	ReplicatedFirst.RemoveDefaultLoadingGuiSignal:Connect(function()
		if FFlagLoadingScreenControlMilestones and result then
			result.dismissRequested(LoadingScreenMilestones.DismissSource.DeveloperOverride)
		end
		flag3 = true
		if fn then
			fn()
		end
	end)
	if ReplicatedFirst:IsDefaultLoadingGuiRemoved() then
		if FFlagLoadingScreenControlMilestones and result then
			result.dismissRequested(LoadingScreenMilestones.DismissSource.DeveloperOverride)
		end
		flag3 = true
		if fn then
			fn()
		end
	end
end

return loadingScript