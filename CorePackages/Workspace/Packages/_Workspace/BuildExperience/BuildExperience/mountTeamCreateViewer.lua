local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local BuildModeLaunch = require(parent.BuildExperiencePlaytestLaunch.BuildModeLaunch)
local FFlagBuildExperienceWorldJoystick = require(parent.SharedFlags).FFlagBuildExperienceWorldJoystick
local GetLibraryStore = require(BuildExperience.Stores.GetLibraryStore)
local createTeamCreateFreeCamera = require(BuildExperience.createTeamCreateFreeCamera)
local createWorldTouchInput = require(BuildExperience.WorldTouchControls.createWorldTouchInput)
local mountChatSheet = require(BuildExperience.mountChatSheet)
local mountLibrary = require(BuildExperience.mountLibrary)
local mountWorldTouchControls = require(BuildExperience.mountWorldTouchControls)

local flag = false
local done = false

local function mountTeamCreateViewer(p: number, p2)
	if not flag then
		flag = true
		BuildModeLaunch:applyViewerTheme()
		mountLibrary(nil, BuildModeLaunch:getChatSessionId(p))
	end
	if p2 == nil or done then
		return
	end
	done = true
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	local worldTouchInput = if FFlagBuildExperienceWorldJoystick then createWorldTouchInput() else nil
	local teamCreateFreeCamera
	if worldTouchInput ~= nil then
		teamCreateFreeCamera = createTeamCreateFreeCamera(
			workspace.CurrentCamera,
			p2,
			GetLibraryStore(),
			nil,
			nil,
			worldTouchInput
		)
	else
		teamCreateFreeCamera = createTeamCreateFreeCamera(workspace.CurrentCamera, p2, GetLibraryStore())
	end
	RunService.RenderStepped:Connect(teamCreateFreeCamera.step)
	mountChatSheet()
	if worldTouchInput ~= nil then
		mountWorldTouchControls(worldTouchInput)
	end
end

return mountTeamCreateViewer