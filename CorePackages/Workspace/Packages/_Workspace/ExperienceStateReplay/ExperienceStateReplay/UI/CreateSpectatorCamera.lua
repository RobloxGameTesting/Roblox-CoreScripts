local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

game:DefineFastString("ExperienceStateReplayCameraMode", "RECORDED_POV_VIEWMODEL")

local parent = script.Parent
local CreateTemporaryOverlay = require(parent.CreateTemporaryOverlay)

local FFlagDmctVideoCapturePlaybackClientEnabled = require(parent.Parent.Flags.FFlagDmctVideoCapturePlaybackClientEnabled)

local FFlagExperienceStateReplayRecordedViewportEvent = require(parent.Parent.Flags.FFlagExperienceStateReplayRecordedViewportEvent)

local DisplayName

local cframe

local v = 0
local humanoids = {}
local v2 = 1
local currentHumanoid

local v3 = 50

local vector3 = Vector3.zero
local currentMouseDelta

local CreateSpectatorCamera = {}
local byName = {}
local clears = {}

function CreateSpectatorCamera.createSpectatorCamera(self)
	local v4 = {}
	local function unbindRenderStep(name) -- 5 equivalent calls inferred from this helper
		local entry = byName[name]
		RunService:UnbindFromRenderStep(name)
		byName[name] = nil
		local clear = clears[entry]
		if entry ~= nil and entry ~= v4 and clear ~= nil then
			clear()
		end
	end
	local function bindRenderStep(name, priority, callback) -- 1 equivalent call inferred from this helper
		RunService:BindToRenderStep(name, priority, callback)
		byName[name] = v4
	end
	local function unbindOwnedRenderStep(name) -- 2 equivalent calls inferred from this helper
		if byName[name] == v4 then
			unbindRenderStep(name) -- inferred equivalent call
		end
	end

	local inputFrame = Instance.new("Frame")
	inputFrame.Name = "InputFrame"

	inputFrame.Size = UDim2.new(0.4, 0, 0.15, 0)
	inputFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	inputFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	inputFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
	inputFrame.BackgroundTransparency = 0.4
	inputFrame.BorderSizePixel = 0
	inputFrame.Visible = false
	inputFrame.Parent = self.screenGui

	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, 5)
	uiListLayout.Parent = inputFrame

	local speedLabel = Instance.new("TextLabel")
	speedLabel.Name = "SpeedLabel"

	speedLabel.Size = UDim2.new(0.9, 0, 0.3, 0)

	speedLabel.BackgroundTransparency = 1
	speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	speedLabel.Font = Enum.Font.SourceSans
	speedLabel.TextScaled = true

	speedLabel.Text = "Free Cam Speed (Current: " .. math.floor(v3) .. ") Between 10 And 20000"
	speedLabel.Parent = inputFrame

	local speedTextBox = Instance.new("TextBox")
	speedTextBox.Name = "SpeedTextBox"

	speedTextBox.Size = UDim2.new(0.9, 0, 0.25, 0)

	speedTextBox.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	speedTextBox.BackgroundTransparency = 0
	speedTextBox.Text = tostring(math.floor(v3))
	speedTextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
	speedTextBox.TextScaled = true

	speedTextBox.Font = Enum.Font.SourceSans
	speedTextBox.ClearTextOnFocus = true
	speedTextBox.TextXAlignment = Enum.TextXAlignment.Center
	speedTextBox.Parent = inputFrame

	local applyButton = Instance.new("TextButton")
	applyButton.Name = "ApplyButton"

	applyButton.Size = UDim2.new(0.9, 0, 0.25, 0)

	applyButton.BackgroundColor3 = Color3.fromRGB(70, 130, 180)
	applyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	applyButton.Text = "Apply Speed"
	applyButton.Font = Enum.Font.SourceSansBold
	applyButton.TextScaled = true

	applyButton.Parent = inputFrame

	applyButton.MouseButton1Click:Connect(function()
		local success, result = pcall(tonumber, speedTextBox.Text)
		if success and type(result) == "number" and result >= 10 and result <= 20000 then
			v3 = result
			speedLabel.Text = "Free Cam Speed (Current: " .. math.floor(v3) .. ") Between 10 And 20000"
		else
			warn("Invalid speed input: " .. speedTextBox.Text .. ". Please enter a number between 10 and 20000.")
			speedTextBox.Text = tostring(math.floor(v3))
		end
	end)

	local visible = false

	local function updateHumanoidList()
		humanoids = {}

		for _, humanoid in ipairs(workspace:GetDescendants()) do
			if humanoid:IsA("Humanoid") then
				table.insert(humanoids, humanoid)
			end
		end
	end

	local function getCurrentHumanoid() -- 1 equivalent call inferred from this helper
		updateHumanoidList()
		if #humanoids == 0 then
			return nil
		end
		return humanoids[v2]
	end

	local function getNextHumanoid() -- 1 equivalent call inferred from this helper
		updateHumanoidList()
		if #humanoids == 0 then
			return nil
		end

		v2 = v2 % #humanoids + 1
		return humanoids[v2]
	end

	local function getHumanoidWithName(displayName) -- 1 equivalent call inferred from this helper
		updateHumanoidList()
		if #humanoids == 0 then
			return nil
		end

		for _, humanoid in ipairs(humanoids) do
			if humanoid.DisplayName == displayName then
				return humanoid
			end
		end

		return nil
	end

	local function StepFreecam(dt)
		local v = v3
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
			v = v3 * 3
		end

		local vector3_2 = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			vector3_2 += cframe.LookVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			vector3_2 -= cframe.LookVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then
			vector3_2 += cframe.RightVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			vector3_2 -= cframe.RightVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.E) then
			vector3_2 += Vector3.yAxis
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Q) then
			vector3_2 -= Vector3.yAxis
		end

		if vector3_2.Magnitude > 0 then
			vector3_2 = vector3_2.Unit
		end

		local product = vector3_2 * v

		local alpha = 1 - math.exp(-10 * dt)
		vector3 = vector3:Lerp(product, alpha)

		if product.Magnitude == 0 and vector3.Magnitude < 0.1 then
			vector3 = Vector3.zero
		end

		cframe += vector3 * dt

		if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter

			local mouseDelta = UserInputService:GetMouseDelta()
			local flag = currentMouseDelta == nil and (mouseDelta.X > 700 or mouseDelta.Y > 300)
			local flag2 = currentMouseDelta ~= nil
				and (
					math.abs(mouseDelta.X - currentMouseDelta.X) > 300
					or math.abs(mouseDelta.Y - currentMouseDelta.Y) > 150
				)

			currentMouseDelta = mouseDelta
			if not flag and not flag2 then
				local cframe2 = CFrame.Angles(0, math.rad(-mouseDelta.X * 0.4), 0)
				local cframe3 = CFrame.Angles(math.rad(-mouseDelta.Y * 0.4), 0, 0)

				local position = cframe.Position

				local rotation = cframe.Rotation

				local product2 = cframe2 * rotation * cframe3

				cframe = CFrame.new(position) * product2
			end
		else
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
		Workspace.CurrentCamera.CFrame = cframe
	end

	local recordedPlaybackCamera
	if FFlagDmctVideoCapturePlaybackClientEnabled then
		local RecordedPlaybackCamera = require(parent.RecordedPlaybackCamera)
		recordedPlaybackCamera = RecordedPlaybackCamera.create()
		clears[v4] = recordedPlaybackCamera.clear
	end

	local function setCameraMode(cameraMode)
		if FFlagDmctVideoCapturePlaybackClientEnabled then
			unbindRenderStep("Freecam") -- inferred equivalent call
			unbindRenderStep("ReplayCam") -- inferred equivalent call
			recordedPlaybackCamera.clear()
		else
			RunService:UnbindFromRenderStep("Freecam")
		end

		UserInputService.MouseBehavior = Enum.MouseBehavior.Default

		inputFrame.Visible = false

		if DisplayName == nil then
			if Workspace.CurrentCamera.CameraSubject ~= nil then
				DisplayName = Workspace.CurrentCamera.CameraSubject.DisplayName
			else
				cameraMode = math.max(1, cameraMode)
			end
		end

		if cameraMode == 0 then
			Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
			local humanoid = getHumanoidWithName(DisplayName) -- inferred equivalent call
			if humanoid == nil then
				warn("Default humanoid not found: " .. tostring(DisplayName))
				setCameraMode(1)
			else
				Workspace.CurrentCamera.CameraSubject = humanoid
				CreateTemporaryOverlay.showOverlay(
					"Default Camera",
					2,
					self.screenGui
				)
			end
		elseif cameraMode == 1 then
			Workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
			Workspace.CurrentCamera.CameraSubject = nil
			cframe = Workspace.CurrentCamera.CFrame

			if FFlagDmctVideoCapturePlaybackClientEnabled then
				bindRenderStep("Freecam", Enum.RenderPriority.Camera.Value, StepFreecam) -- inferred equivalent call
			else
				RunService:BindToRenderStep("Freecam", Enum.RenderPriority.Camera.Value, StepFreecam)
			end

			inputFrame.Visible = visible
			speedTextBox.Text = tostring(math.floor(v3))
			speedLabel.Text = "Free Cam Speed (Current: " .. math.floor(v3) .. ") Between 10 And 20000"
			CreateTemporaryOverlay.showOverlay("Free Camera", 2, self.screenGui)
		elseif cameraMode == 2 then
			currentHumanoid = getCurrentHumanoid() -- inferred equivalent call

			if currentHumanoid then
				Workspace.CurrentCamera.CameraType = Enum.CameraType.Follow
				Workspace.CurrentCamera.CameraSubject = currentHumanoid
				CreateTemporaryOverlay.showOverlay(
					"Follow " .. currentHumanoid.DisplayName,
					2,
					self.screenGui
				)
			else
				v = 0
				setCameraMode(0)
			end
		end
	end

	local function cycleCameraMode() -- 1 equivalent call inferred from this helper
		v = (v + 1) % 3
		setCameraMode(v)
	end

	local function onInputBegan(input, gameProcessed)
		if gameProcessed then
			return
		end

		if input.KeyCode == Enum.KeyCode.C then
			cycleCameraMode() -- inferred equivalent call
		end

		if input.KeyCode == Enum.KeyCode.N and v == 2 then
			getNextHumanoid() -- inferred equivalent call
			setCameraMode(2)
		end

		if input.KeyCode == Enum.KeyCode.V and v == 1 then
			visible = not visible
			inputFrame.Visible = visible

			if visible then
				speedTextBox:CaptureFocus()
			else
				speedTextBox:ReleaseFocus()
			end
		end
	end

	updateHumanoidList()

	if FFlagDmctVideoCapturePlaybackClientEnabled then
		local inputBeganConnection = UserInputService.InputBegan:Connect(onInputBegan)

		function self.activateFollowRecordedCamera(flag: boolean?)
			unbindRenderStep("Freecam") -- inferred equivalent call
			unbindRenderStep("ReplayCam") -- inferred equivalent call
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			inputFrame.Visible = false
			recordedPlaybackCamera.activate(
				game:GetFastString("ExperienceStateReplayCameraMode"),
				bindRenderStep,
				flag
			)
		end
		self.hasSyncedRecordedCamera = recordedPlaybackCamera.hasSyncedRecordedCamera
		self.noteSourceClockFrameApplied = recordedPlaybackCamera.noteAppliedProjection
		if FFlagExperienceStateReplayRecordedViewportEvent then
			self.resetRecordedScreenContext = recordedPlaybackCamera.resetRecordedScreenContext
		end

		self.screenGui.Destroying:Connect(function()
			inputBeganConnection:Disconnect()
			if FFlagExperienceStateReplayRecordedViewportEvent then
				recordedPlaybackCamera.destroy()
			end
			self.activateFollowRecordedCamera = nil
			self.hasSyncedRecordedCamera = nil
			self.noteSourceClockFrameApplied = nil
			if FFlagExperienceStateReplayRecordedViewportEvent then
				self.resetRecordedScreenContext = nil
			end

			local flag = byName.Freecam == v4 or byName.ReplayCam == v4
			local clear = clears[v4]
			unbindOwnedRenderStep("Freecam") -- inferred equivalent call
			unbindOwnedRenderStep("ReplayCam") -- inferred equivalent call
			if flag and clear ~= nil then
				clear()
			end
			clears[v4] = nil
		end)
	else
		UserInputService.InputBegan:Connect(onInputBegan)
	end
end

return CreateSpectatorCamera