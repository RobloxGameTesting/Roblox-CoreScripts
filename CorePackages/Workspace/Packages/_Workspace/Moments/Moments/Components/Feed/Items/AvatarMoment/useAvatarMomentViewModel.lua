local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local MomentsCommon = require(parent.MomentsCommon)

local AvatarMomentView = require(script.Parent.AvatarMomentView)
local decodeInlineMomentScene = require(script.Parent.decodeInlineMomentScene)
local FeedContext = require(Moments.Components.Feed.FeedContext)
local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local MomentContext = require(Moments.Components.Feed.Items.Moment.MomentContext)
local MomentsHostContext = require(Moments.MomentsHostContext)
local observeGuiOnScreen = require(script.Parent.observeGuiOnScreen)
local VerticalPager = require(Moments.Components.VerticalPager)
local getAvatarSceneStage = require(script.Parent.getAvatarSceneStage)
local FFlagProfileRenderAvatarMoments = SharedFlags.FFlagProfileRenderAvatarMoments
local FFlagMomentsAvatarSceneStage = require(Moments.Flags.FFlagMomentsAvatarSceneStage)
local FFlagMomentsAvatarUnthrottleFramerate = require(Moments.Flags.FFlagMomentsAvatarUnthrottleFramerate)
local useAvatarMomentFramerateHold = require(script.Parent.useAvatarMomentFramerateHold)

local cframe = CFrame.new(0, 2000, 0)

local function disposeMomentScene(p) -- 6 equivalent calls inferred from this helper
	pcall(function()
		p.root.Parent = nil
	end)
	pcall(p.dispose)
end

local function saveCamera(instance) -- 1 equivalent call inferred from this helper
	return {
		instance = instance,
		cframe = instance.CFrame,
		focus = instance.Focus,
		fieldOfView = instance.FieldOfView,
		fieldOfViewMode = instance.FieldOfViewMode,
		cameraType = instance.CameraType,
	}
end

local function restoreCamera(data) -- 1 equivalent call inferred from this helper
	if data == nil or data.instance.Parent == nil or Workspace.CurrentCamera ~= data.instance then
		return
	end
	data.instance.CFrame = data.cframe
	data.instance.Focus = data.focus
	data.instance.FieldOfView = data.fieldOfView
	data.instance.FieldOfViewMode = data.fieldOfViewMode
	data.instance.CameraType = data.cameraType
end

local function useAvatarMomentViewModel(p)
	local feed = FeedContext.useFeed()
	local getCurrentIndex = feed.getCurrentIndex
	assert(getCurrentIndex ~= nil, "Avatar Moments require the flag-gated feed index")
	local signalState = SignalsReact.useSignalState(getCurrentIndex)
	local ref = React.useRef(0)
	local moment = p.item.moment
	local current = MomentsCommon.Media.useMomentMediaController(moment.momentId)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return current ~= nil and current.getState(p).isPlaying
		end)
	end, { current })
	local current2 = SignalsReact.useSignalState(computed)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(false)

	local avatarMomentFramerateHold =
		if FFlagMomentsAvatarUnthrottleFramerate then useAvatarMomentFramerateHold(ref3) else nil

	local callback = React.useCallback(function(current: boolean)
		local refCurrent = ref2.current
		if refCurrent == nil or ref3.current == current then
			return
		end
		ref3.current = current
		if current then
			refCurrent.playhead.play()
		else
			refCurrent.playhead.pause()
		end
		if avatarMomentFramerateHold ~= nil then
			avatarMomentFramerateHold.refresh()
		end
	end, { avatarMomentFramerateHold })
	local v = feed.isPlaybackActive and signalState == p.index
	local feedItemId = moment.recommendationMetadata.feedItemId

	local ref4 = if FFlagProfileRenderAvatarMoments or FFlagMomentsAvatarSceneStage then React.useRef(nil) else nil

	local ref5 = if FFlagMomentsAvatarSceneStage then React.useRef(nil) else nil

	local ref6 = if FFlagMomentsAvatarSceneStage then React.useRef(nil) else nil

	local momentsHost = if FFlagProfileRenderAvatarMoments then MomentsHostContext.useMomentsHost() else nil
	local flag = momentsHost == nil or momentsHost.isTopShell ~= false

	local v2 = if FFlagProfileRenderAvatarMoments then flag and signalState == p.index else v

	React.useEffect(
		function()
			if FFlagMomentsAvatarSceneStage then
				return
			end
			if not v2 or current == nil then
				return
			end
			local setExternalBaseReadiness = current.setExternalBaseReadiness
			assert(setExternalBaseReadiness ~= nil, "Avatar Moments require external-base readiness")
			setExternalBaseReadiness("Loading")

			ref.current += 1
			local refCurrent = ref.current
			local v
			local fn
			local data
			local renderSteppedConnection
			local currentAvatarMomentCamera

			local function showScene()
				local v3 = v
				if v3 == nil or renderSteppedConnection ~= nil then
					return
				end
				local currentCamera = Workspace.CurrentCamera
				if currentCamera == nil then
					local avatarMomentCamera = Instance.new("Camera")
					avatarMomentCamera.Name = "AvatarMomentCamera"
					avatarMomentCamera.Parent = Workspace
					Workspace.CurrentCamera = avatarMomentCamera
					currentAvatarMomentCamera = avatarMomentCamera
					currentCamera = avatarMomentCamera
				end
				local currentCamera2 = currentCamera
				data = saveCamera(currentCamera2) -- inferred equivalent call
				v3.root.Parent = Workspace
				v3.root:PivotTo(cframe)

				local function updateCamera() -- 1 equivalent call inferred from this helper
					if Workspace.CurrentCamera ~= currentCamera2 then
						return
					end
					currentCamera2.CameraType = Enum.CameraType.Scriptable
					currentCamera2.FieldOfViewMode = v3.camera.FieldOfViewMode
					currentCamera2.FieldOfView = v3.camera.FieldOfView
					currentCamera2.CFrame = cframe * v3.camera.CFrame
					currentCamera2.Focus = cframe * v3.camera.Focus
				end
				updateCamera() -- inferred equivalent call

				renderSteppedConnection = RunService.RenderStepped:Connect(updateCamera)
				if avatarMomentFramerateHold ~= nil then
					avatarMomentFramerateHold.setShown(true)
				end
			end

			local function hideScene()
				local v3 = v
				if v3 == nil or renderSteppedConnection == nil then
					return
				end
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
				if avatarMomentFramerateHold ~= nil then
					avatarMomentFramerateHold.setShown(false)
				end
				v3.root.Parent = nil
				restoreCamera(data) -- inferred equivalent call
				data = nil
				if currentAvatarMomentCamera ~= nil then
					if Workspace.CurrentCamera == currentAvatarMomentCamera then
						Workspace.CurrentCamera = nil
					end
					currentAvatarMomentCamera:Destroy()
					currentAvatarMomentCamera = nil
				end
			end

			task.spawn(function()
				local stage = "validate-outfit"
				local success, result = pcall(function()
					local source = p.item.outfit.source
					if source.type ~= "outfit" then
						error("Inline Avatar Moment requires an outfit annotation")
					end

					stage = "decode-inline-scene"
					local inlineMomentScene = decodeInlineMomentScene(p.item.rbxmData, source.id)

					stage = "create-moment-scene"
					return require(parent.MomentScenes).createMomentScene({
						type = inlineMomentScene.type,
						args = inlineMomentScene.args,
					})
				end)
				if refCurrent ~= ref.current then
					if success and result ~= nil then
						disposeMomentScene(result) -- inferred equivalent call
					end
					return
				end
				if not success or result == nil then
					MomentsCommon.Analytics.fireAnalyticsEvent(
						MomentsCommon.Analytics.EventNames.AvatarMomentLoadFailed,
						{
							stage = stage,
							recommendationSource = feed.recommendationSource or "unknown",
							momentId = moment.momentId,
							feedItemId = feedItemId or "unknown",
						}
					)
					setExternalBaseReadiness("Failed", `Avatar scene {stage} failed: {tostring(result)}`)
					return
				end

				local current3 = if ref4 ~= nil then ref4.current else nil
				if FFlagProfileRenderAvatarMoments and current3 == nil then
					MomentsCommon.Analytics.fireAnalyticsEvent(
						MomentsCommon.Analytics.EventNames.AvatarMomentLoadFailed,
						{
							stage = "attach-page",
							recommendationSource = feed.recommendationSource or "unknown",
							momentId = moment.momentId,
							feedItemId = feedItemId or "unknown",
						}
					)
					setExternalBaseReadiness("Failed", "Avatar scene attach-page failed: page ref was not attached")
					disposeMomentScene(result) -- inferred equivalent call
					return
				end

				v = result
				ref2.current = result
				ref3.current = false
				if FFlagProfileRenderAvatarMoments then
					fn = observeGuiOnScreen(current3, function(flag: boolean)
						if flag then
							showScene()
						else
							hideScene()
						end
					end)
				else
					showScene()
				end
				setExternalBaseReadiness("Ready")
				callback(current.getState(false).isPlaying)
			end)

			return function()
				ref.current += 1
				if fn ~= nil then
					fn()
					fn = nil
				end
				hideScene()
				local current = v
				v = nil
				if current ~= nil then
					setExternalBaseReadiness("Loading")
					if ref2.current == current then
						ref2.current = nil
						ref3.current = false
					end
					disposeMomentScene(current) -- inferred equivalent call
				end
			end
		end,
		{
			v2,
			current,
			p.item.rbxmData,
			p.item.outfit.source,
			moment.momentId,
			feedItemId,
			feed.recommendationSource,
			callback,
			avatarMomentFramerateHold,
		}
	)

	if FFlagMomentsAvatarSceneStage then
		React.useEffect(function()
			local current = if ref4 ~= nil then ref4.current else nil
			if current == nil then
				return nil
			end
			return getAvatarSceneStage().trackPage(current)
		end, {})

		local getIsVisible = VerticalPager.usePagerItem().getIsVisible

		local signalState2 = SignalsReact.useSignalState(getIsVisible)

		local ref7 = React.useRef({ readiness = "Loading", failureReason = nil })

		local ref8 = React.useRef(current)
		ref8.current = current

		local ref9 = React.useRef(current2)
		ref9.current = current2

		local callback2 = React.useCallback(function(readiness: string, failureReason: string?)
			ref7.current = { readiness = readiness, failureReason = failureReason }
			local current = ref8.current
			if current ~= nil then
				local setExternalBaseReadiness = current.setExternalBaseReadiness
				assert(setExternalBaseReadiness ~= nil, "Avatar Moments require external-base readiness")
				setExternalBaseReadiness(readiness, failureReason)
			end
		end, {})

		React.useEffect(function()
			if current ~= nil then
				local refCurrent = ref7.current
				callback2(refCurrent.readiness, refCurrent.failureReason)
			end
		end, { current, callback2 })

		React.useEffect(
			function()
				if not signalState2 then
					return
				end
				callback2("Loading")

				ref.current += 1
				local current = ref.current
				local v
				local fn

				task.spawn(function()
					local stage = "validate-outfit"
					local success, result = pcall(function()
						local source = p.item.outfit.source
						if source.type ~= "outfit" then
							error("Inline Avatar Moment requires an outfit annotation")
						end

						stage = "decode-inline-scene"
						local inlineMomentScene = decodeInlineMomentScene(p.item.rbxmData, source.id)

						stage = "create-moment-scene"
						return require(parent.MomentScenes).createMomentScene({
							type = inlineMomentScene.type,
							args = inlineMomentScene.args,
						})
					end)
					if current ~= ref.current then
						if success and result ~= nil then
							disposeMomentScene(result) -- inferred equivalent call
						end
						return
					end
					if not success or result == nil then
						MomentsCommon.Analytics.fireAnalyticsEvent(
							MomentsCommon.Analytics.EventNames.AvatarMomentLoadFailed,
							{
								stage = stage,
								recommendationSource = feed.recommendationSource or "unknown",
								momentId = moment.momentId,
								feedItemId = feedItemId or "unknown",
							}
						)
						callback2("Failed", `Avatar scene {stage} failed: {tostring(result)}`)
						return
					end

					local current3 = if ref4 ~= nil then ref4.current else nil
					local current4 = if ref5 ~= nil then ref5.current else nil
					local current5 = if ref6 ~= nil then ref6.current else nil
					if current3 == nil or current4 == nil or current5 == nil then
						MomentsCommon.Analytics.fireAnalyticsEvent(
							MomentsCommon.Analytics.EventNames.AvatarMomentLoadFailed,
							{
								stage = "attach-page",
								recommendationSource = feed.recommendationSource or "unknown",
								momentId = moment.momentId,
								feedItemId = feedItemId or "unknown",
							}
						)
						callback2("Failed", "Avatar scene attach-page failed: page refs were not attached")
						disposeMomentScene(result) -- inferred equivalent call
						return
					end

					v = result
					ref2.current = result
					ref3.current = false
					fn = getAvatarSceneStage().register({
						scene = result,
						page = current3,
						viewportFrame = current4,
						worldModel = current5,
					})
					if avatarMomentFramerateHold ~= nil then
						avatarMomentFramerateHold.trackPage(current3)
					end
					callback2("Ready")
					callback(ref9.current)
				end)

				return function()
					ref.current += 1
					if avatarMomentFramerateHold ~= nil then
						avatarMomentFramerateHold.untrackPage()
					end
					if fn ~= nil then
						fn()
						fn = nil
					end
					local current = v
					v = nil
					if current ~= nil then
						callback2("Loading")
						if ref2.current == current then
							ref2.current = nil
							ref3.current = false
						end
						disposeMomentScene(current) -- inferred equivalent call
					end
				end
			end,
			{
				signalState2,
				p.item.rbxmData,
				p.item.outfit.source,
				moment.momentId,
				feedItemId,
				feed.recommendationSource,
				callback2,
				callback,
				avatarMomentFramerateHold,
			}
		)
	end

	React.useEffect(function()
		callback(current2)
	end, { current2, callback })

	local recommendationMetadata = moment.recommendationMetadata
	local data = React.useMemo(
		function()
			return {
				kind = "avatar",
				momentId = moment.momentId,
				creatorId = moment.creatorId,
				creatorIsVerified = nil,
				description = moment.metadata.description,
				isModerated = moment.isModerated == true,
				commentCount = nil,
				feedItemId = recommendationMetadata.feedItemId,
				feedSessionId = recommendationMetadata.tracingId,
				contentType = "Avatar",
				outfit = p.item.outfit,
			}
		end,
		{
			moment,
			p.item.outfit,
			recommendationMetadata.feedItemId,
			recommendationMetadata.tracingId,
		}
	)

	return {
		data = data,
		moment = moment,
		pageRef = ref4,
		viewportFrameRef = ref5,
		worldModelRef = ref6,
	}
end

return useAvatarMomentViewModel