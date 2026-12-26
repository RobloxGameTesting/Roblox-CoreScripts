local RunService = game:GetService("RunService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local React = require(parent3.React)
local CharacterUtility = require(parent3.Thumbnailing).CharacterUtility
local CameraUtility = require(parent3.Thumbnailing).CameraUtility
local CFrameUtility = require(parent3.Thumbnailing).CFrameUtility
local EmoteUtility = require(parent3.Thumbnailing).EmoteUtility

local function ModelViewport(props)
	local ref = React.useRef(nil)
	local currentCamera, setCurrentCamera = React.useBinding(nil)
	local ref2 = React.useRef(false)

	React.useEffect(function()
		ref2.current = true
		return function()
			ref2.current = false
		end
	end, {})

	React.useEffect(function()
		task.spawn(function()
			local clone = props.model:Clone()
			local camera = Instance.new("Camera")
			camera.CameraType = Enum.CameraType.Scriptable
			camera.Parent = ref.current
			camera.HeadLocked = true
			camera.VRTiltAndRollEnabled = true
			clone.Parent = ref.current
			if clone:IsA("Model") and clone.PrimaryPart then
				clone:MoveTo(Vector3.zero)

				EmoteUtility.SetPlayerCharacterPoseWithMoodFallback(clone)

				RunService.PostSimulation:Wait()
				if not ref2.current then
					return
				end

				local targetCFrame = CFrameUtility.CalculateTargetCFrame(clone.Head.CFrame)
				local targetCFrame2 = targetCFrame - targetCFrame.Position + clone.PrimaryPart.CFrame.Position

				local minExtent, maxExtent = CharacterUtility.CalculateModelExtents(clone, targetCFrame2)
				local state = {
					optFieldOfView = 30,
					targetCFrame = targetCFrame2,
					minExtent = minExtent,
					maxExtent = maxExtent,
					extentScale = 1,
				}
				state.optCameraXRot = CameraUtility.XRotForFullBody
				state.optCameraDistanceScale = CameraUtility.DistanceScaleForFullBody
				state.extentScale = CameraUtility.DefaultBodyMarginScale
				CameraUtility.SetupCamera(camera, state)
			else
				if not ref2.current then
					return
				end

				local instance = clone
				if not clone:IsA("Model") then
					instance = Instance.new("Model")
					clone.Parent = instance
					instance.Parent = ref.current
				end

				local head = instance:FindFirstChild("Head")
				if head and head:IsA("MeshPart") and not instance:FindFirstChild("HumanoidRootPart") then
					local cframe = head.CFrame

					local minExtent, maxExtent = CharacterUtility.CalculateBodyPartsExtents(cframe, { head })
					local v = {
						optFieldOfView = 30,
						targetCFrame = cframe,
						minExtent = minExtent,
						maxExtent = maxExtent,
						extentScale = 1.2,
						optCameraXRot = 5,
						optCameraYRot = 20,
					}
					CameraUtility.SetupCamera(camera, v)
				else
					CameraUtility.SetupAccessoryCamera(instance, camera)
				end
			end

			setCurrentCamera(camera)
		end)
	end, {})

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = props.Size,
		Position = props.Position,
		LayoutOrder = props.LayoutOrder,
	}, {
		ViewportFrame = React.createElement("ViewportFrame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			LightColor = Color3.fromRGB(240, 240, 240),
			Ambient = Color3.fromRGB(160, 160, 160),
			LightDirection = Vector3.new(9.5, -12, 7.5),
			CurrentCamera = currentCamera,
		}, {
			WorldModel = React.createElement("WorldModel", { ref = ref }),
		}),
	})
end

return ModelViewport