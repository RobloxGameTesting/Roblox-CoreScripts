local Players = game:GetService("Players")

local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local color = Color3.fromRGB(218, 203, 173)

local color2 = Color3.fromRGB(163, 162, 165)

local function createBodyDescription(data) -- 1 equivalent call inferred from this helper
	local humanoidDescription = Instance.new("HumanoidDescription")
	humanoidDescription.Head = data.head
	humanoidDescription.Torso = data.torso
	humanoidDescription.RightArm = data.rightArm
	humanoidDescription.LeftArm = data.leftArm
	humanoidDescription.RightLeg = data.rightLeg
	humanoidDescription.LeftLeg = data.leftLeg

	humanoidDescription.HeadColor = color2
	humanoidDescription.TorsoColor = color2
	humanoidDescription.RightArmColor = color2
	humanoidDescription.LeftArmColor = color2
	humanoidDescription.RightLegColor = color2
	humanoidDescription.LeftLegColor = color2

	return humanoidDescription
end

local function BodySlot(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local cframe, setCFrame = React.useBinding(CFrame.new())

	React.useLayoutEffect(function()
		if ref.current then
			ref.current.CurrentCamera = ref3.current
		end
	end, {})

	local head = props.head
	local torso = props.torso
	local rightArm = props.rightArm
	local leftArm = props.leftArm
	local rightLeg = props.rightLeg
	local leftLeg = props.leftLeg

	React.useEffect(function()
		local flag = false

		task.spawn(function()
			local success, result = pcall(function()
				return Players:CreateHumanoidModelFromDescriptionAsync(
					createBodyDescription({ -- inferred equivalent call
						head = head,
						torso = torso,
						rightArm = rightArm,
						leftArm = leftArm,
						rightLeg = rightLeg,
						leftLeg = leftLeg,
					}),
					Enum.HumanoidRigType.R15
				)
			end)

			local result2 = if success then result else nil
			local current = ref2.current
			if flag or current == nil then
				if result2 then
					result2:Destroy()
				end
				return
			end

			current:ClearAllChildren()

			if not result2 then
				warn("Players:CreateHumanoidModelFromDescriptionAsync error:", result)
				return
			end

			local humanoidRootPart = result2:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
				humanoidRootPart.Anchored = true
			end

			result2:PivotTo(CFrame.new())
			local pivot = result2:GetPivot()
			setCFrame(
				CFrame.new(pivot.Position + pivot.LookVector * 6, pivot.Position) - Vector3.new(0, 0.75, 0)
			)

			result2.Parent = current
		end)

		return function()
			flag = true
		end
	end, { head, torso, rightArm, leftArm, rightLeg, leftLeg })

	return React.createElement("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		LightColor = color,
		LightDirection = Vector3.new(-1, -1, 2),
		ref = ref,
	}, {
		WorldModel = React.createElement("WorldModel", { ref = ref2 }),

		Camera = React.createElement("Camera", {
			CameraType = Enum.CameraType.Scriptable,
			CFrame = cframe,
			ref = ref3,
		}),
	})
end

return BodySlot