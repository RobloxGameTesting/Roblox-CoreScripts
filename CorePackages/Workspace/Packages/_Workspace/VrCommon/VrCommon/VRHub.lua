local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local StarterGui = game:GetService("StarterGui")
local VRService = game:GetService("VRService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")

local Create = require(parent.AppCommonLib).Create

local LaserPointer = require(script.Parent.LaserPointer)

local VRControllerModel = require(script.Parent.VRControllerModel)

local SplashScreenManager = require(parent.SplashScreenManager).SplashScreenManager

local SafetyBubble = require(script.Parent.SafetyBubble)

local VRHub = {}
local dict = {}
local openedModules = {}

local name = HttpService:GenerateGUID(true)

VRHub.LaserPointer = nil

VRHub.ControllerModelsEnabled = false
VRHub.LeftControllerModel = nil
VRHub.RightControllerModel = nil

VRHub.isFPSAtTarget = SplashScreenManager.isFPSAtTarget()
VRHub.SafetyBubble = nil

VRHub.IsFirstPerson = false

StarterGui:RegisterSetCore("VRLaserPointerMode", function(p)
	if not VRHub.LaserPointer then
		return
	end
	if not p or not tostring(p) then
		return
	end
	VRHub.LaserPointer:setMode(LaserPointer.Mode[tostring(p)] or LaserPointer.Mode.Disabled)
end)

local function enableControllerModels(controllerModelsEnabled) -- 1 equivalent call inferred from this helper
	if controllerModelsEnabled ~= VRHub.ControllerModelsEnabled then
		VRHub.ControllerModelsEnabled = controllerModelsEnabled

		if controllerModelsEnabled then
			if not VRHub.LeftControllerModel then
				VRHub.LeftControllerModel = VRControllerModel.new(Enum.UserCFrame.LeftHand)
			end
			VRHub.LeftControllerModel:setEnabled(true)

			if not VRHub.RightControllerModel then
				VRHub.RightControllerModel = VRControllerModel.new(Enum.UserCFrame.RightHand)
			end
			VRHub.RightControllerModel:setEnabled(true)
		else
			if VRHub.LeftControllerModel then
				VRHub.LeftControllerModel:setEnabled(false)
			end
			if VRHub.RightControllerModel then
				VRHub.RightControllerModel:setEnabled(false)
			end
		end
	end
end

StarterGui:RegisterSetCore("VREnableControllerModels", function(flag)
	if flag then
		VRService.ControllerModels = Enum.VRControllerModelMode.Transparent
	else
		VRService.ControllerModels = Enum.VRControllerModelMode.Disabled
	end
end)

VRService:GetPropertyChangedSignal("ControllerModels"):Connect(function()
	enableControllerModels(VRService.ControllerModels == Enum.VRControllerModelMode.Transparent)
end)

local lastTime = tick()
local function onRenderSteppedLast()
	local now = tick()
	local elapsed = now - lastTime
	lastTime = now

	if VRHub.LaserPointer then
		VRHub.LaserPointer:update(elapsed)
	end

	if VRHub.LeftControllerModel then
		VRHub.LeftControllerModel:update(elapsed)
	end
	if VRHub.RightControllerModel then
		VRHub.RightControllerModel:update(elapsed)
	end

	if VRHub.SafetyBubble then
		VRHub.SafetyBubble:update(elapsed)
	end
end

local function onCameraCFrameChanged()
	if VRHub.LaserPointer then
		VRHub.LaserPointer:update(0)
	end
	if VRHub.LeftControllerModel then
		VRHub.LeftControllerModel:update(0)
	end
	if VRHub.RightControllerModel then
		VRHub.RightControllerModel:update(0)
	end
end

local cFrameChangedConnection
local function onCurrentCameraChanged() -- 1 equivalent call inferred from this helper
	if cFrameChangedConnection then
		cFrameChangedConnection:disconnect()
	end
	if workspace.CurrentCamera then
		cFrameChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("CFrame")
			:Connect(onCameraCFrameChanged)
	end
end

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(onCurrentCameraChanged)
onCurrentCameraChanged() -- inferred equivalent call

local function onVREnabledChanged()
	if VRService.VREnabled then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		UserInputService.OverrideMouseIconBehavior = Enum.OverrideMouseIconBehavior.ForceHide

		if not VRHub.LaserPointer then
			VRHub.LaserPointer = LaserPointer.new()
		end

		if VRHub.LaserPointer then
			if VRHub.isFPSAtTarget then
				VRHub.LaserPointer:setMode(LaserPointer.Mode.Navigation)
			else
				VRHub.LaserPointer:setMode(LaserPointer.Mode.Disabled)
			end
		end

		enableControllerModels(VRService.ControllerModels == Enum.VRControllerModelMode.Transparent)

		RunService:BindToRenderStep(name, Enum.RenderPriority.Last.Value, onRenderSteppedLast)

		if VRHub.LaserPointer then
			VRHub.LaserPointer:setForcePointer(true)
		end
		UserInputService.OverrideMouseIconBehavior = Enum.OverrideMouseIconBehavior.ForceHide

		VRHub.SafetyBubble = SafetyBubble.new()

		ContextActionService:BindCoreActivate(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonR2)
	else
		if VRHub.LaserPointer then
			VRHub.LaserPointer:setMode(LaserPointer.Mode.Disabled)
		end
		RunService:UnbindFromRenderStep(name)
	end
end

local function onVRSessionStateChanged()
	if VRService.VRSessionState == Enum.VRSessionState.Focused then
		if VRHub.LaserPointer and VRHub.LaserPointer.Mode.Disabled then
			VRHub.LaserPointer:setMode(LaserPointer.Mode.Navigation)
			enableControllerModels(VRService.ControllerModels == Enum.VRControllerModelMode.Transparent)
		end
		if not VRHub.ControllerModelsEnabled then
			enableControllerModels(VRService.ControllerModels == Enum.VRControllerModelMode.Transparent)
		end
	else
		if VRHub.LaserPointer and VRHub.LaserPointer.Mode.Navigation then
			VRHub.LaserPointer:setMode(LaserPointer.Mode.Disabled)
		end
		if VRHub.ControllerModelsEnabled then
			enableControllerModels(false) -- inferred equivalent call
		end
	end
end

local function onVRPropertyChanged(kind: string)
	if kind == "VREnabled" then
		onVREnabledChanged()
	elseif kind == "VRSessionState" then
		onVRSessionStateChanged()
	end
end

onVREnabledChanged()
VRService.Changed:connect(onVRPropertyChanged)

function VRHub:RegisterModule(p)
	dict[p.ModuleName] = p
end

function VRHub:GetModule(key)
	return dict[key]
end

function VRHub:IsModuleOpened(key): boolean
	return openedModules[key] ~= nil
end

function VRHub:GetOpenedModules()
	local openedModules2 = {}

	for _, openedModule in pairs(openedModules) do
		table.insert(openedModules2, openedModule)
	end

	return openedModules2
end

VRHub.ModuleOpened = Create("BindableEvent")({ Name = "VRModuleOpened" })

function VRHub:FireModuleOpened(key)
	if not dict[key] then
		error("Tried to open module that is not registered: " .. key)
	end

	if openedModules[key] ~= dict[key] then
		openedModules[key] = dict[key]
		VRHub.ModuleOpened:Fire(key)
	end
end

VRHub.ModuleClosed = Create("BindableEvent")({ Name = "VRModuleClosed" })

function VRHub:FireModuleClosed(key)
	if not dict[key] then
		error("Tried to close module that is not registered: " .. key)
	end

	if openedModules[key] ~= nil then
		openedModules[key] = nil
		VRHub.ModuleClosed:Fire(key)
	end
end

function VRHub:KeepVRTopbarOpen(): boolean
	for _, openedModule in pairs(openedModules) do
		if openedModule.KeepVRTopbarOpen then
			return true
		end
	end
	return false
end

VRHub.ShowHighlightedLeaveGameIcon = false

VRHub.ShowHighlightedLeaveGameIconToggled = Create("BindableEvent")({ Name = "ShowHighlightedLeaveGameIconToggled" })

function VRHub:SetShowHighlightedLeaveGameIconToggled(showHighlightedLeaveGameIcon)
	if VRHub.ShowHighlightedLeaveGameIcon ~= showHighlightedLeaveGameIcon then
		VRHub.ShowHighlightedLeaveGameIcon = showHighlightedLeaveGameIcon
		VRHub.ShowHighlightedLeaveGameIconToggled:Fire()
	end
end

VRHub.ShowTopBar = true
VRHub.ShowMoreMenu = false

VRHub.ShowTopBarChanged = Create("BindableEvent")({ Name = "ShowTopBarChanged" })

VRHub.ShowMoreMenuChanged = Create("BindableEvent")({ Name = "ShowMoreMenuChanged" })

function VRHub:SetShowTopBar(showTopBar)
	if VRHub.ShowTopBar ~= showTopBar then
		VRHub.ShowTopBar = showTopBar
		VRHub.ShowTopBarChanged:Fire()
	end
end

function VRHub:SetShowMoreMenu(showMoreMenu)
	if VRHub.ShowMoreMenu ~= showMoreMenu then
		VRHub.ShowMoreMenu = showMoreMenu
		VRHub.ShowMoreMenuChanged:Fire()
	end
end

function VRHub:ToggleSafetyBubble()
	if VRHub.SafetyBubble then
		VRHub.SafetyBubble:ToggleEnabled()
	end
end

function VRHub:GetControllerModel(userCFrame)
	if userCFrame == Enum.UserCFrame.LeftHand then
		return VRHub.LeftControllerModel
	elseif userCFrame == Enum.UserCFrame.RightHand then
		return VRHub.RightControllerModel
	end
	return nil
end

function VRHub:GetControllerButtonPosition(p)
	local buttonPosition = VRHub.LeftControllerModel and VRHub.LeftControllerModel:getButtonPosition(p)
	local buttonPosition2 = VRHub.RightControllerModel and VRHub.RightControllerModel:getButtonPosition(p)
	return buttonPosition, buttonPosition2
end

SplashScreenManager.addStatusChangeListener(function(isFPSAtTarget)
	VRHub.isFPSAtTarget = isFPSAtTarget
	onVREnabledChanged()
end)

return VRHub