local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Panel3D = require(CorePackages.Workspace.Packages.VrCommon).Panel3D
local VRHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

local isVisible = false

local Recenter = {}
Recenter.ModuleName = "Recenter"
Recenter.KeepVRTopbarOpen = true
Recenter.VRIsExclusive = true
Recenter.VRClosesNonExclusive = false
VRHub:RegisterModule(Recenter)

local recenterCountdown = Panel3D.Get("RecenterCountdown")
recenterCountdown:SetType(Panel3D.Type.HorizontalFollow)
recenterCountdown:ResizeStuds(5, 3, 128)
recenterCountdown:SetCanFade(false)

local textLabel = Create("TextLabel")({
	Parent = recenterCountdown:GetGUI(),

	Position = UDim2.new(0.5, -64, 0.5, -64),
	Size = UDim2.new(0, 128, 0, 128),
	BackgroundTransparency = 0.9,

	BackgroundColor3 = Color3.new(0.2, 0.2, 0.2),

	TextColor3 = Color3.new(1, 1, 1),
	Text = "",
	TextScaled = true,
	Font = Enum.Font.SourceSansBold,
	Visible = true,
})

local _imageLabel = Create("ImageLabel")({
	Parent = recenterCountdown:GetGUI(),

	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Image = "rbxasset://textures/ui/VR/recenterFrame.png",
})

recenterCountdown:SetVisible(false)

local flag = false
local function cancelCountdown() -- 4 equivalent calls inferred from this helper
	flag = false
	recenterCountdown:SetVisible(false)
end

VRHub.ModuleOpened.Event:connect(function(p)
	if p ~= Recenter.ModuleName and VRHub:GetModule(p).VRIsExclusive then
		cancelCountdown() -- inferred equivalent call
	end
end)

function Recenter:SetVisible(visible)
	isVisible = visible

	if isVisible then
		if flag then
			cancelCountdown() -- inferred equivalent call
			VRHub:FireModuleClosed(Recenter.ModuleName)
			return
		end
		VRHub:FireModuleOpened(Recenter.ModuleName)

		spawn(function()
			flag = true
			recenterCountdown:SetVisible(true)

			ContextActionService:BindCoreAction(
				"CancelRecenterShortcut",
				function(_, userInputState, _)
					if userInputState == Enum.UserInputState.Begin then
						cancelCountdown() -- inferred equivalent call
					end
				end,
				false,
				Enum.KeyCode.ButtonB
			)

			for i = 3, 1, -1 do
				if flag then
					textLabel.Text = tostring(i)
					wait(1)
				end
			end

			if flag then
				UserInputService:RecenterUserHeadCFrame()
			end

			recenterCountdown:SetVisible(false)
			flag = false

			ContextActionService:UnbindCoreAction("CancelRecenterShortcut")

			VRHub:FireModuleClosed(Recenter.ModuleName)
		end)
	else
		cancelCountdown() -- inferred equivalent call

		VRHub:FireModuleClosed(Recenter.ModuleName)
	end
end

function Recenter:IsVisible()
	return isVisible
end

return Recenter