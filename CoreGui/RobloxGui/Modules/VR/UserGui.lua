local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local VRService = game:GetService("VRService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local GamepadService = game:GetService("GamepadService")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui.RobloxGui
local Modules = RobloxGui:WaitForChild("Modules")
local Panel3D = require(CorePackages.Workspace.Packages.VrCommon).Panel3D
local VRHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub
local VirtualKeyboard = require(RobloxGui.Modules.VR.VirtualKeyboard)
local InGameMenuConstants = require(RobloxGui.Modules.InGameMenuConstants)
local IsSpatialRobloxGuiEnabled = require(RobloxGui.Modules.VR.IsSpatialRobloxGuiEnabled)

local CorePackages2 = game:GetService("CorePackages")
local VrCompatibility = require(CorePackages2.Workspace.Packages.VrCompatibility)
local VRConstants = VrCompatibility.VRConstants

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local isInExperienceUIVREnabled = require(CorePackages2.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local FFlagEnableUIManagerPackgify = require(CorePackages2.Workspace.Packages.SharedFlags).FFlagEnableUIManagerPackgify
local panelType, v

if FFlagEnableUIManagerPackgify then
	local VrSpatialUi = require(CorePackages2.Workspace.Packages.VrSpatialUi)
	panelType = VrSpatialUi.Constants.PanelType
	v = VrSpatialUi.UIManager
else
	local uiManager = Modules:WaitForChild("UIManager")
	local Constants = require(uiManager.Constants)
	panelType = Constants.PanelType
	v = require(uiManager.UIManager)
end

local GetFIntVRScaleGuiDistance = require(RobloxGui.Modules.Flags.GetFIntVRScaleGuiDistance) or 100
local v2 = GetFIntVRScaleGuiDistance() * 0.01
local defineFastFlag = game:DefineFastFlag("FixVRActionBinding", false)
local defineFastFlag2 = game:DefineFastFlag("FixUserGuiRenderingAfterVRDisabled", false)

if not VRService.VREnabled then
	warn("UserGui should not be required while not in VR")
	return nil
end

VRService.QuestDisplayRefreshRate = 90

local UserGui = {}
UserGui.ModuleName = "UserGui"
UserGui.KeepVRTopbarOpen = false
UserGui.VRIsExclusive = false
UserGui.VRClosesNonExclusive = false
UserGui.SetVisible = nil
VRHub:RegisterModule(UserGui)

local _ = Vector2.new(4, 3)
local vector2 = Vector2.new(2.66 * v2, 2 * v2)

local userCFrameEnabled = false

local object = Panel3D.Get(UserGui.ModuleName)
object:SetType(Panel3D.Type.NewStandard)
object:GetPart().CanQuery = false

local vector2_2 = Vector2.new(2.7978, 2.09835)
object:ResizeStuds(vector2_2.x, vector2_2.y, 128)

object:SetVisible(false)

local panel

if IsSpatialRobloxGuiEnabled then
	panel = Panel3D.Get(VRConstants.PositionLockedPanelName)
	config = {}
	local v3 = { panelType = panelType.RobloxGui }
	config.uiManagerPanelPart = v.getInstance():createUI(v3).panelObject
	panel:SetType(Panel3D.Type.UIManagerManaged, config)
else
	panel = Panel3D.Get(VRConstants.PositionLockedPanelName)
	panel:SetType(Panel3D.Type.PositionLocked)
end

panel:GetPart().CanQuery = false

panel:ResizeStuds(vector2.x, vector2.y, 128)
panel:SetVisible(false)
panel.showCursor = true

VRHub.ModuleOpened.Event:connect(function(p)
	if p ~= UserGui.ModuleName and VRHub:GetModule(p).VRClosesNonExclusive and object:IsVisible() then
		UserGui:SetVisible(false, nil)
	end
end)

local flag = false
local visible = false

function UserGui:SetVisible(p, object)
	visible = p
	if object then
		object:SetVisible(visible)
	end

	if visible then
		VRHub:FireModuleOpened(UserGui.ModuleName)
	else
		VRHub:FireModuleClosed(UserGui.ModuleName)
	end

	local v = visible and not flag
	if IsSpatialRobloxGuiEnabled then
		CoreGui:SetUserGuiRendering(true, v and object and object:GetPart() or nil, Enum.NormalId.Back)
	else
		CoreGui:SetUserGuiRendering(true, v and object and object:GetPart() or nil, Enum.NormalId.Front)
	end
end

function UserGui:IsVisible()
	return visible
end

function UserGui:Update()
	self:SetVisible(visible)
end

local function onGuiSelection()
	if defineFastFlag2 and not VRService.VREnabled then
		return
	end

	VRHub.LaserPointer:updateInputUserCFrame()

	if VRHub.ShowTopBar then
		UserGui:SetVisible(true, panel)
		panel.initialCFLerp = 1
		panel:ForcePositionUpdate(true)
		panel.distance = 2.5 * v2

		if not userCFrameEnabled then
			panel:StartLerp(vector2)
			userCFrameEnabled = true
		end
	else
		panel:StartLerp(vector2 * 0.25)
		UserGui:SetVisible(false, panel)

		GuiService.SelectedObject = nil
		userCFrameEnabled = false
	end
end

VRHub.ShowTopBarChanged.Event:connect(onGuiSelection)
GuiService:GetPropertyChangedSignal("MenuIsOpen"):Connect(onGuiSelection)
VRService.UserCFrameEnabled:Connect(onGuiSelection)
GuiService.PurchasePromptShown:Connect(function()
	if not VRHub.ShowTopBar then
		VRHub:SetShowTopBar(true)
	end
end)

local function onGuiSelectedObjectChanged(_)
	if (GuiService.SelectedObject or GuiService.SelectedCoreObject) and not VRHub.ShowTopBar then
		VRHub:SetShowTopBar(true)
	end
	GuiService.SelectedObject = nil
	GuiService.SelectedCoreObject = nil
end

GuiService:GetPropertyChangedSignal("SelectedCoreObject"):Connect(onGuiSelectedObjectChanged)
GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(onGuiSelectedObjectChanged)

local InGameMenu = require(RobloxGui.Modules.InGameMenu)

local function onVRMenuClicked(kind: string) -- 1 equivalent call inferred from this helper
	if kind == "OpenVRMenu" then
		if VRHub.ShowTopBar then
			VRHub:SetShowTopBar(false)
			InGameMenu.closeInGameMenu()

			RbxAnalyticsService:ReportCounter("VR-BindAction-ToggleGui-Off")
		else
			VRHub:SetShowTopBar(true)

			RbxAnalyticsService:ReportCounter("VR-BindAction-ToggleGui-On")
		end
	end

	if kind == "OpenIGMenu" then
		if not VRHub.ShowTopBar then
			VRHub:SetShowTopBar(true)
		end

		if not InGameMenu.getOpen() then
			InGameMenu.openInGameMenu(InGameMenuConstants.MainPagePageKey)
		end
	end
end

local function handleAction(p, userInputState, _)
	if userInputState == Enum.UserInputState.Begin then
		onVRMenuClicked(p)
	end
end

if isInExperienceUIVREnabled then
	local InputHandlers = require(CorePackages2.Packages.InputHandlers)
	local flag2 = false
	local flag3 = false

	function UserGui:isInputNeededForOpenVRMenu(input): boolean
		return input.KeyCode == Enum.KeyCode.ButtonSelect
	end

	function UserGui:getOpenVRMenuHandler()
		local fn = InputHandlers.handleInput({
			onPress = function()
				flag2 = true
				flag3 = false
			end,
			hold = {
				durationSeconds = 1,
				onComplete = function()
					flag3 = true
					v.getInstance():resetDragAndDrop()
				end,
				allowReleaseAfterHold = true,
			},
			onRelease = function()
				if not flag3 then
					onVRMenuClicked("OpenVRMenu") -- inferred equivalent call
				end
				flag2 = false
				flag3 = false
			end,
		})
		return function(_, userInputState, _)
			local v = {
				eventData = { UserInputState = userInputState },
			}
			fn(v)
		end
	end
end

if defineFastFlag or isInExperienceUIVREnabled then
	if isInExperienceUIVREnabled then
		ContextActionService:BindCoreAction(
			"OpenVRMenu",
			UserGui:getOpenVRMenuHandler(),
			false,
			Enum.KeyCode.ButtonSelect
		)
	else
		ContextActionService:BindCoreAction("OpenVRMenu", handleAction, false, Enum.KeyCode.ButtonSelect)
	end
else
	ContextActionService:BindAction("OpenVRMenu", handleAction, false, Enum.KeyCode.ButtonSelect)
end
ContextActionService:BindAction("OpenIGMenu", handleAction, false, Enum.KeyCode.ButtonStart)

local function OnVREnabledChanged()
	if VRService.VREnabled then
		UserGui:SetVisible(false, object)
		UserGui:SetVisible(true, panel)
		VRHub:SetShowTopBar(true)
	else
		object:SetVisible(false)
		CoreGui:SetUserGuiRendering(false, nil, Enum.NormalId.Front)
	end
end
VRService:GetPropertyChangedSignal("VREnabled"):connect(OnVREnabledChanged)
OnVREnabledChanged()

VirtualKeyboard.OpenedEvent:connect(function()
	flag = true
	UserGui:Update()
end)

VirtualKeyboard.ClosedEvent:connect(function()
	flag = false
	UserGui:Update()
end)

VRHub:SetShowTopBar(true)
onGuiSelection()

function UserGui:getPanel()
	return panel
end

return UserGui