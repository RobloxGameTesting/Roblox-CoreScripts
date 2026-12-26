local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local CreateTemporaryOverlay = require(script.Parent.CreateTemporaryOverlay)
local AimAlignmentProbe = require(script.Parent.AimAlignmentProbe)
local RecordedReticleAlignment = require(script.Parent.RecordedReticleAlignment)
local RecordedScreenContext = require(script.Parent.RecordedScreenContext)
local defineFastFlag = game:DefineFastFlag("ExperienceStateReplayAimAlignmentProbe", false)

local defineFastFlag2 = game:DefineFastFlag("ExperienceStateReplayCenterRecordedReticle", false)

local FFlagExperienceStateReplayRestoreRecordedClothing = require(script.Parent.Parent.Flags.FFlagExperienceStateReplayRestoreRecordedClothing)

local FFlagExperienceStateReplayUseRecordedCurrentCamera = require(script.Parent.Parent.Flags.FFlagExperienceStateReplayUseRecordedCurrentCamera)

local FFlagExperienceStateReplayRecordedViewportEvent = require(script.Parent.Parent.Flags.FFlagExperienceStateReplayRecordedViewportEvent)

local RecordedPlaybackCamera = {}

function RecordedPlaybackCamera.create()
	local statesByFirstPersonViewmodel = {}
	local firstPersonViewmodel
	local flag = false
	local descendantAddedConnection
	local descendantRemovingConnection
	local currentFirstPersonViewmodelSet = {}
	local v
	local instance
	local hasSyncedRecordedCamera = false
	local lastCFrame
	local count = 0

	local v2

	local v3 = false
	local flag2 = false
	local count2 = 0
	local recordedReticleAlignment = RecordedReticleAlignment.create()

	local v4 = if FFlagExperienceStateReplayRecordedViewportEvent and (defineFastFlag2 or defineFastFlag)
		then RecordedScreenContext.start()
		else nil

	local flag3 = false
	local lastFoundCharacter
	local localTransparencyModifiers = {}
	local classNames = {
		"BasePart",
		"Decal",
		"Beam",
		"ParticleEmitter",
		"Trail",
	}

	local function clearRecordedPovCameraState() -- 2 equivalent calls inferred from this helper
		if v ~= nil then
			local camera = v.camera
			if camera.Parent ~= nil then
				camera.CameraType = v.cameraType
				camera.CameraSubject = v.cameraSubject
				camera.Focus = v.focus
				camera.FieldOfView = v.fieldOfView
			end
			v = nil
		end

		instance = nil
	end

	local function captureRecordedPovCameraState(camera)
		if v ~= nil and v.camera == camera then
			return
		end
		clearRecordedPovCameraState() -- inferred equivalent call

		lastCFrame = nil
		count = 0
		if v2 ~= nil and v2.camera ~= camera then
			v2 = nil
		end
		v = {
			camera = camera,
			cameraType = camera.CameraType,
			cameraSubject = camera.CameraSubject,
			focus = camera.Focus,
			fieldOfView = camera.FieldOfView,
		}
	end

	local function restoreViewmodelPart(part, part2) -- 3 equivalent calls inferred from this helper
		local originalProperty = part.originalProperties[part2]
		if originalProperty ~= nil then
			if originalProperty.anchored ~= nil and part2:IsA("BasePart") then
				part2.Anchored = originalProperty.anchored
			end
			part2.LocalTransparencyModifier = originalProperty.localTransparencyModifier
		end
	end

	local function hasLocalTransparencyModifier(part): boolean -- 1 equivalent call inferred from this helper
		for _, className in classNames do
			if part:IsA(className) then
				return true
			end
		end
		return false
	end

	local function removeCachedViewmodelPart(state, descendant) -- 1 equivalent call inferred from this helper
		local partIndex = state.partIndices[descendant]
		if partIndex == nil then
			return
		end

		local part = state.parts[#state.parts]
		state.parts[partIndex] = part
		state.parts[#state.parts] = nil
		state.partIndices[descendant] = nil
		if part ~= descendant then
			state.partIndices[part] = partIndex
		end
		state.originalProperties[descendant] = nil
	end

	local function getViewmodelParts(firstPersonViewmodel)
		local state = statesByFirstPersonViewmodel[firstPersonViewmodel]
		if state ~= nil then
			return state.parts
		end

		local state2 = {
			parts = {},
			partIndices = {},
			originalProperties = {},
		}
		local function addPart(part)
			if hasLocalTransparencyModifier(part) and state2.partIndices[part] == nil then -- inferred equivalent call
				table.insert(state2.parts, part)
				state2.partIndices[part] = #state2.parts
				state2.originalProperties[part] = {
					anchored = if part:IsA("BasePart") then part.Anchored else nil,
					localTransparencyModifier = part.LocalTransparencyModifier,
				}
			end
		end
		for _, descendant in firstPersonViewmodel:GetDescendants() do
			addPart(descendant)
		end
		state2.descendantAdded = firstPersonViewmodel.DescendantAdded:Connect(addPart)
		state2.descendantRemoving = firstPersonViewmodel.DescendantRemoving:Connect(function(descendant)
			restoreViewmodelPart(state2, descendant) -- inferred equivalent call
			removeCachedViewmodelPart(state2, descendant) -- inferred equivalent call
		end)
		statesByFirstPersonViewmodel[firstPersonViewmodel] = state2
		return state2.parts
	end

	local function clearViewmodelPartState(key)
		local state = statesByFirstPersonViewmodel[key]
		if state == nil then
			return
		end

		state.descendantAdded:Disconnect()
		state.descendantRemoving:Disconnect()
		for k in state.originalProperties do
			restoreViewmodelPart(state, k) -- inferred equivalent call
		end

		statesByFirstPersonViewmodel[key] = nil
	end

	local function clearViewmodelPartStates()
		local v = statesByFirstPersonViewmodel
		statesByFirstPersonViewmodel = {}
		for _, v5 in v do
			v5.descendantAdded:Disconnect()
			v5.descendantRemoving:Disconnect()
			for k in v5.originalProperties do
				restoreViewmodelPart(v5, k) -- inferred equivalent call
			end
		end

		firstPersonViewmodel = nil
		flag = false
		currentFirstPersonViewmodelSet = {}
		if descendantAddedConnection ~= nil then
			descendantAddedConnection:Disconnect()
			descendantAddedConnection = nil
		end
		if descendantRemovingConnection ~= nil then
			descendantRemovingConnection:Disconnect()
			descendantRemovingConnection = nil
		end
	end

	local function clearHiddenAvatarParts() -- 2 equivalent calls inferred from this helper
		for k, localTransparencyModifier in localTransparencyModifiers do
			k.LocalTransparencyModifier = localTransparencyModifier
		end
		localTransparencyModifiers = {}
		lastFoundCharacter = nil
	end

	local function clear() -- 1 equivalent call inferred from this helper
		clearHiddenAvatarParts() -- inferred equivalent call
		clearViewmodelPartStates()
		clearRecordedPovCameraState() -- inferred equivalent call
		hasSyncedRecordedCamera = false
		lastCFrame = nil
		v2 = nil
		v3 = false
		count = 0
		flag2 = false
		count2 = 0
		recordedReticleAlignment.clear()
		flag3 = false
	end

	local function considerFirstPersonViewmodel(model) -- 2 equivalent calls inferred from this helper
		if not model:IsA("Model") or model.Name ~= "FirstPerson" then
			return
		end
		if firstPersonViewmodel ~= nil and firstPersonViewmodel ~= model then
			local currentFirstPersonViewmodel = firstPersonViewmodel
			clearViewmodelPartState(currentFirstPersonViewmodel)
			if currentFirstPersonViewmodel:IsDescendantOf(Workspace) then
				currentFirstPersonViewmodelSet[currentFirstPersonViewmodel] = true
			end
		end
		firstPersonViewmodel = model
		currentFirstPersonViewmodelSet[model] = nil
	end

	local function reconsiderPendingFirstPersonModels(ancestor)
		local previousFirstPersonViewmodelSet = currentFirstPersonViewmodelSet
		currentFirstPersonViewmodelSet = {}

		for instance in previousFirstPersonViewmodelSet do
			if instance:IsDescendantOf(Workspace) and (ancestor == nil or not instance:IsDescendantOf(ancestor)) then
				considerFirstPersonViewmodel(instance) -- inferred equivalent call
			end
		end
	end

	local function findFirstPersonViewmodel()
		if firstPersonViewmodel ~= nil then
			if firstPersonViewmodel:IsDescendantOf(Workspace) then
				return firstPersonViewmodel
			end
			local previousFirstPersonViewmodel = firstPersonViewmodel
			clearViewmodelPartState(previousFirstPersonViewmodel)
			firstPersonViewmodel = nil
			reconsiderPendingFirstPersonModels(previousFirstPersonViewmodel)
		end

		if descendantAddedConnection == nil then
			descendantAddedConnection = Workspace.DescendantAdded:Connect(considerFirstPersonViewmodel)
			descendantRemovingConnection = Workspace.DescendantRemoving:Connect(function(descendant)
				currentFirstPersonViewmodelSet[descendant] = nil
				if descendant == firstPersonViewmodel then
					clearViewmodelPartState(descendant)
					firstPersonViewmodel = nil
					reconsiderPendingFirstPersonModels(descendant)
				end
			end)
		end

		local viewModels = Workspace:FindFirstChild("ViewModels")
		local firstPerson = viewModels and viewModels:FindFirstChild("FirstPerson")
		if firstPerson ~= nil and firstPerson:IsA("Model") then
			firstPersonViewmodel = firstPerson
			currentFirstPersonViewmodelSet[firstPerson] = nil
			return firstPersonViewmodel
		end

		if not flag then
			flag = true
			for _, descendant in Workspace:GetDescendants() do
				considerFirstPersonViewmodel(descendant) -- inferred equivalent call
			end
		end

		return firstPersonViewmodel
	end

	local function findRecordedCamera(currentCamera)
		if v3 and currentCamera.Name == "Camera" and currentCamera.Parent == Workspace then
			instance = currentCamera
			return currentCamera
		end

		local isDescendant = instance ~= nil and instance ~= currentCamera and instance:IsDescendantOf(Workspace)
		if isDescendant and instance.Name == "Camera" then
			return instance
		end

		instance = nil
		for _, camera in Workspace:GetChildren() do
			if camera:IsA("Camera") and camera ~= currentCamera and camera.Name == "Camera" then
				instance = camera
				return instance
			end
		end
		return nil
	end

	local function findRecordedViewport(currentCamera)
		if currentCamera == nil then
			return nil, nil
		end
		local recordedCamera = findRecordedCamera(currentCamera)
		if v4 == nil then
			return recordedCamera, nil
		end

		return recordedCamera, v4.getViewportSize()
	end

	local function isUnsetFocus(focus: CFrame): boolean -- 2 equivalent calls inferred from this helper
		return focus == CFrame.new() or focus == CFrame.new(0, 0, -5)
	end

	local function stepAvatarVisibility(currentCamera)
		if currentCamera == nil then
			return
		end

		local position = currentCamera.CFrame.Position
		local foundCharacter
		local minDistance = 1.8
		for _, player in Players:GetPlayers() do
			local character = player.Character
			if player ~= Players.LocalPlayer and character ~= nil then
				local head = character:FindFirstChild("Head")
				if head ~= nil and head:IsA("BasePart") then
					local distance = (head.Position - position).Magnitude
					if distance < minDistance then
						foundCharacter = character
						minDistance = distance
					end
				end
			end
		end

		if foundCharacter ~= lastFoundCharacter then
			clearHiddenAvatarParts() -- inferred equivalent call
			if foundCharacter ~= nil then
				print("[CAMVIS] hiding camera-occupying avatar distance=" .. tostring(minDistance))
			end
			lastFoundCharacter = foundCharacter
		end
		if lastFoundCharacter == nil then
			return
		end

		for instance, localTransparencyModifier in localTransparencyModifiers do
			if not instance:IsDescendantOf(lastFoundCharacter) then
				instance.LocalTransparencyModifier = localTransparencyModifier
				localTransparencyModifiers[instance] = nil
			end
		end

		for _, descendant in lastFoundCharacter:GetDescendants() do
			if
				(descendant:IsA("BasePart") or descendant:IsA("Decal"))
				and descendant:FindFirstAncestorOfClass("Tool") == nil
			then
				if localTransparencyModifiers[descendant] == nil then
					localTransparencyModifiers[descendant] = descendant.LocalTransparencyModifier
				end
				descendant.LocalTransparencyModifier = 1
			end
		end
	end

	local function syncRecordedCamera()
		local currentCamera = Workspace.CurrentCamera
		if currentCamera == nil then
			return
		end
		local recordedCamera = findRecordedCamera(currentCamera)
		if recordedCamera ~= nil then
			captureRecordedPovCameraState(currentCamera)
			currentCamera.CameraType = Enum.CameraType.Scriptable
			currentCamera.CameraSubject = nil
			if recordedCamera == currentCamera then
				if v2 ~= nil and v2.camera == currentCamera then
					if currentCamera.CFrame ~= v2.cframe then
						currentCamera.CFrame = v2.cframe
					end
					if currentCamera.Focus ~= v2.focus then
						currentCamera.Focus = v2.focus
					end
					if currentCamera.FieldOfView ~= v2.fieldOfView then
						currentCamera.FieldOfView = v2.fieldOfView
					end
				end
				return
			end
			hasSyncedRecordedCamera = true
			currentCamera.CFrame = recordedCamera.CFrame
			local focus = recordedCamera.Focus
			currentCamera.Focus = if isUnsetFocus(focus) then recordedCamera.CFrame else focus -- inferred equivalent call
			currentCamera.FieldOfView = recordedCamera.FieldOfView
		end
	end

	local function stepRecordedPov()
		syncRecordedCamera()
		local currentCamera = Workspace.CurrentCamera
		if FFlagExperienceStateReplayRestoreRecordedClothing then
			stepAvatarVisibility(currentCamera)
		end

		if currentCamera ~= nil and instance == nil then
			local cframe = currentCamera.CFrame
			if lastCFrame ~= nil and cframe ~= lastCFrame then
				count += 1
				if count >= 3 and not hasSyncedRecordedCamera then
					hasSyncedRecordedCamera = true
					print("[CAMDRV] synchronized moving in-place playback camera")
				end
			end
			lastCFrame = cframe
		end
		if defineFastFlag2 and not flag3 then
			local success, result

			if FFlagExperienceStateReplayRecordedViewportEvent then
				success, result = pcall(
					recordedReticleAlignment.step,
					currentCamera,
					findRecordedViewport(currentCamera)
				)
			else
				success, result = pcall(
					recordedReticleAlignment.step,
					currentCamera,
					currentCamera and findRecordedCamera(currentCamera)
				)
			end
			if not success then
				flag3 = true
				warn("[AIMALIGN] reticle correction failed: " .. tostring(result))
			end
		end
		if defineFastFlag then
			count2 += 1
			if count2 % 300 == 1 then
				local success, result

				if FFlagExperienceStateReplayRecordedViewportEvent then
					success, result = pcall(
						AimAlignmentProbe.sample,
						currentCamera,
						findRecordedViewport(currentCamera)
					)
				else
					success, result = pcall(
						AimAlignmentProbe.sample,
						currentCamera,
						currentCamera and findRecordedCamera(currentCamera)
					)
				end
				if not success then
					warn("[AIMALIGN] probe failed: " .. tostring(result))
				end
			end
		end
		if not flag2 then
			return
		end

		local firstPersonViewmodel = findFirstPersonViewmodel()
		if currentCamera == nil then
			return
		end

		local viewmodelParts = if firstPersonViewmodel ~= nil then getViewmodelParts(firstPersonViewmodel) else {}

		for _, part in viewmodelParts do
			if part:IsA("BasePart") then
				part.Anchored = true
			end
			part.LocalTransparencyModifier = 0
		end
	end

	local function activate(text, callback, p)
		clear() -- inferred equivalent call
		v3 = FFlagExperienceStateReplayUseRecordedCurrentCamera and p == true
		text = text or "RECORDED_POV_VIEWMODEL"
		text = string.gsub(text, "^%s+", "")
		text = string.gsub(text, "%s+$", "")
		if text == "" then
			text = "RECORDED_POV_VIEWMODEL"
		end
		if text ~= "RECORDED_POV" and text ~= "RECORDED_POV_VIEWMODEL" then
			warn("Unsupported headless replay camera mode: " .. text .. "; using RECORDED_POV_VIEWMODEL")
			text = "RECORDED_POV_VIEWMODEL"
		end
		flag2 = text == "RECORDED_POV_VIEWMODEL"
		CreateTemporaryOverlay.hideOverlay()
		callback("ReplayCam", Enum.RenderPriority.Last.Value, stepRecordedPov)
		if v3 then
			local currentCamera = Workspace.CurrentCamera
			if currentCamera ~= nil and findRecordedCamera(currentCamera) == currentCamera then
				syncRecordedCamera()
			end
		end
	end

	local function noteAppliedProjection()
		if not v3 then
			return
		end
		local currentCamera = Workspace.CurrentCamera
		if currentCamera == nil or findRecordedCamera(currentCamera) ~= currentCamera then
			return
		end

		local focus = currentCamera.Focus
		v2 = {
			camera = currentCamera,
			cframe = currentCamera.CFrame,
			focus = if isUnsetFocus(focus) then currentCamera.CFrame else focus, -- inferred equivalent call
			fieldOfView = currentCamera.FieldOfView,
		}
		if not hasSyncedRecordedCamera then
			hasSyncedRecordedCamera = true
			print("[CAMDRV] synchronized recorded CurrentCamera from the source clock")
		end
	end

	local function destroy()
		if v4 ~= nil then
			v4.stop()
		end
	end

	return {
		activate = activate,
		clear = clear,
		destroy = destroy,
		resetRecordedScreenContext = if v4 ~= nil then v4.reset else nil,
		hasSyncedRecordedCamera = function()
			return hasSyncedRecordedCamera
		end,
		noteAppliedProjection = noteAppliedProjection,
	}
end

return RecordedPlaybackCamera